import { BasicTypes, Position } from "@abaplint/core";
import type { AbstractType, ISpaghettiScopeNode } from "@abaplint/core";
import { dynamicAssignOperand } from "../abap/statements.js";
import type { Declaration, ReportIR, Routine, Statement } from "../types.js";
import type { ProgramScopeGetter } from "./program-scope.js";

const DATA_KINDS = new Set(["data", "static", "constant", "tables", "ranges", "parameter", "select-option"]);
const SIMPLE_NAME = "[A-Z][A-Z0-9_]*";

function declares(item: Declaration, name: string): boolean {
  return [...(item.names ?? []), ...(item.name ? [item.name] : [])]
    .some((candidate) => candidate.toUpperCase() === name);
}

function owner(ir: ReportIR, statement: Statement): { statements: Statement[]; routine?: Routine } {
  const routine = (ir.routines ?? []).find((item) => item.statements?.includes(statement));
  if (routine) return { statements: routine.statements, routine };
  const event = (ir.eventBlocks ?? []).find((item) => item.statements?.includes(statement));
  if (event) return { statements: event.statements };
  const method = (ir.localClasses ?? []).flatMap((item) => item.methods ?? []).find((item) => item.statements?.includes(statement));
  return { statements: method?.statements ?? [] };
}

function unquote(value: string): string | undefined {
  const text = value.trim();
  if (/^'(?:''|[^'])*'$/.test(text)) return text.slice(1, -1).replace(/''/g, "'");
  if (/^\|(?:\|\||[^|{}])*\|$/.test(text)) return text.slice(1, -1).replace(/\|\|/g, "|");
  return undefined;
}

function initialStringValue(declaration: Declaration): string | undefined {
  const match = /\bVALUE\s+('(?:''|[^'])*'|\|(?:\|\||[^|{}])*\|)/i.exec(declaration.raw);
  return match ? unquote(match[1]) : undefined;
}

function localDeclarations(ir: ReportIR, statements: Statement[], name: string): Declaration[] {
  const owned = new Set(statements);
  return (ir.declarations ?? []).filter((item) => item.statement?.scope === "local"
    && owned.has(item.statement) && DATA_KINDS.has(item.kind)
    && declares(item, name));
}

function globalDeclarations(ir: ReportIR, name: string): Declaration[] {
  return (ir.declarations ?? []).filter((item) => item.statement?.scope !== "local" && !item.statement?.localClassName
    && DATA_KINDS.has(item.kind) && declares(item, name));
}

function hasParameter(routine: Routine | undefined, name: string): boolean {
  return (routine?.parameters ?? []).some((parameter) => (parameter.sourceName ?? parameter.name).toUpperCase() === name);
}

function visibleDeclaration(ir: ReportIR, statements: Statement[], routine: Routine | undefined, name: string): Declaration | undefined {
  return localDeclarations(ir, statements, name)[0] ?? (hasParameter(routine, name) ? undefined : globalDeclarations(ir, name)[0]);
}

function currentAssignmentValue(statements: Statement[], statement: Statement, variable: string): string | undefined {
  const index = statements.indexOf(statement);
  const previous = statements.slice(0, index).reverse().find((item) => item.kind !== "Comment");
  if (!previous || previous.kind !== "Move") return undefined;
  const literal = "('(?:''|[^'])*'|\\|(?:\\|\\||[^|{}])*\\|)";
  const match = new RegExp(`^\\s*${variable}\\s*=\\s*${literal}\\s*[.,]?\\s*$`, "i").exec(previous.text);
  return match ? unquote(match[1]) : undefined;
}

function dynamicValue(ir: ReportIR, scope: ISpaghettiScopeNode, statements: Statement[], routine: Routine | undefined, statement: Statement, operand: string): string | undefined {
  const literal = unquote(operand);
  if (literal !== undefined) return literal;
  const holder = operand.toUpperCase();
  if (!new RegExp(`^${SIMPLE_NAME}$`).test(holder)) return undefined;
  if (!scope.findVariable(holder)) return undefined;
  const declaration = visibleDeclaration(ir, statements, routine, holder);
  // Only an immutable constant or a direct assignment immediately before the
  // ASSIGN proves the runtime string. A DATA VALUE initializer may be changed
  // through ordinary code or an alias, so it remains dynamic.
  if (declaration?.kind === "constant") return initialStringValue(declaration);
  return currentAssignmentValue(statements, statement, holder);
}

function visibleScope(programScope: ProgramScopeGetter, statement: Statement): ISpaghettiScopeNode | undefined {
  const program = programScope();
  if (!program) return undefined;
  return program.spaghetti.lookupPosition(new Position(statement.span.start.line, statement.span.start.column), statement.filename);
}

function isSelectionTable(ir: ReportIR | undefined, name: string): boolean {
  if (!ir) return false;
  return (ir.declarations ?? []).some((item) => item.kind === "select-option"
    && item.statement?.scope !== "local" && declares(item, name));
}

function resolveTarget(scope: ISpaghettiScopeNode, text: string, ir?: ReportIR): string | undefined {
  const value = text.trim().toUpperCase();
  const tableBody = new RegExp(`^(${SIMPLE_NAME})\\[\\]$`).exec(value);
  if (tableBody) {
    const table = scope.findVariable(tableBody[1])?.getType();
    return table instanceof BasicTypes.TableType || isSelectionTable(ir, tableBody[1])
      ? `${tableBody[1].toLowerCase()}[]` : undefined;
  }
  const target = new RegExp(`^(${SIMPLE_NAME})((-${SIMPLE_NAME})*)$`).exec(value);
  if (!target) return undefined;
  let type = scope.findVariable(target[1])?.getType();
  if (!type) return undefined;
  const components = target[2].match(new RegExp(`-${SIMPLE_NAME}`, "g")) ?? [];
  for (const component of components) {
    if (!(type instanceof BasicTypes.StructureType)) return undefined;
    type = type.getComponentByName(component.slice(1));
    if (!type) return undefined;
  }
  return value.toLowerCase();
}

function componentTargets(root: string, type: AbstractType): { name: string; source: string }[] | undefined {
  const targets: { name: string; source: string }[] = [];
  const active = new Set<AbstractType>();
  let overflow = false;
  const visit = (prefix: string, current: AbstractType, depth: number) => {
    if (!(current instanceof BasicTypes.StructureType) || depth > 16 || active.has(current)) return;
    active.add(current);
    for (const component of current.getComponents()) {
      const path = `${prefix}-${component.name.toUpperCase()}`;
      targets.push({ name: path, source: path.toLowerCase() });
      if (component.type instanceof BasicTypes.TableType) {
        targets.push({ name: `${path}[]`, source: `${path.toLowerCase()}[]` });
      }
      if (component.type instanceof BasicTypes.StructureType) visit(path, component.type, depth + 1);
      if (targets.length > 512) overflow = true;
    }
    active.delete(current);
  };
  visit(root.toUpperCase(), type, 0);
  return overflow || !targets.length ? undefined : targets;
}

function computedTargetRoot(
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  statement: Statement,
  holder: string,
): { root: string; targets: { name: string; source: string }[] } | undefined {
  const index = statements.indexOf(statement);
  const previous = statements.slice(0, index).reverse().find((item) => item.kind !== "Comment");
  if (!previous || previous.kind !== "Move") return undefined;
  const expression = new RegExp(
    `^\\s*(${SIMPLE_NAME})\\s*=\\s*'(${SIMPLE_NAME})-'\\s*&&\\s*(${SIMPLE_NAME}(?:-${SIMPLE_NAME})*)\\s*[.,]?\\s*$`,
    "i",
  ).exec(previous.text);
  if (!expression || expression[1].toUpperCase() !== holder.toUpperCase()) return undefined;
  const root = expression[2].toUpperCase();
  // Verify that the runtime suffix is a visible variable/component expression.
  if (!resolveTarget(scope, expression[3])) return undefined;
  const type = scope.findVariable(root)?.getType();
  if (!(type instanceof BasicTypes.StructureType)) return undefined;
  const targets = componentTargets(root, type);
  return targets ? { root, targets } : undefined;
}

function dynamicTargets(
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  statement: Statement,
  operand: string,
): { name: string; source: string }[] | undefined {
  const holder = operand.trim().toUpperCase();
  if (!new RegExp(`^${SIMPLE_NAME}$`).test(holder)) return undefined;
  return computedTargetRoot(scope, statements, statement, holder)?.targets;
}

/** Resolve only dynamic ASSIGN sources whose names and target scope are provable. */
export function resolveDynamicAssigns(ir: ReportIR, programScope: ProgramScopeGetter): void {
  for (const statement of ir.statements ?? []) {
    if (statement.kind !== "Assign") continue;
    const operand = dynamicAssignOperand(statement.text);
    if (operand === undefined) continue;
    const scope = visibleScope(programScope, statement);
    if (!scope) continue;
    const current = owner(ir, statement);
    const resolved = dynamicValue(ir, scope, current.statements, current.routine, statement, operand);
    const target = resolved === undefined ? undefined : resolveTarget(scope, resolved, ir);
    if (target) {
      statement.resolvedAssignSource = target;
      continue;
    }
    const targets = dynamicTargets(scope, current.statements, statement, operand);
    if (targets?.length) statement.dynamicAssignTargets = targets;
  }
}
