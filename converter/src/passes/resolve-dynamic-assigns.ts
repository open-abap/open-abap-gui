import { BasicTypes, Position, Expressions, Nodes } from "@abaplint/core";
import type { AbstractType, ISpaghettiScopeNode } from "@abaplint/core";
import { dynamicAssignOperand, dynamicPerformOperand, hasDynamicPerform, performArguments, performedForm } from "../abap/statements.js";
import { statementAst } from "../abap/ast.js";
import type { Declaration, ReportIR, Routine, Statement } from "../types.js";
import { BLOCK_BRANCHES, BLOCK_CLOSERS, BLOCK_ENDS } from "./blocks.js";
import type { ProgramScopeGetter } from "./program-scope.js";

const DATA_KINDS = new Set(["data", "static", "constant", "tables", "ranges", "parameter", "select-option"]);
const SIMPLE_NAME = "[A-Z][A-Z0-9_]*";
const DYNAMIC_ROOT = `(?:${SIMPLE_NAME}|<[A-Z][A-Z0-9_]*>)`;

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

function variableType(scope: ISpaghettiScopeNode, name: string): AbstractType | undefined {
  const upper = name.toUpperCase();
  const candidates = upper.startsWith("<") ? [upper, upper.slice(1, -1)] : [upper];
  for (const candidate of candidates) {
    const type = scope.findVariable(candidate)?.getType();
    if (type) return type;
  }
  return undefined;
}

function resolveTarget(scope: ISpaghettiScopeNode, text: string, ir?: ReportIR): string | undefined {
  const value = text.trim().toUpperCase();
  const tableBody = new RegExp(`^(${SIMPLE_NAME})\\[\\]$`).exec(value);
  if (tableBody) {
    const table = variableType(scope, tableBody[1]);
    return table instanceof BasicTypes.TableType || isSelectionTable(ir, tableBody[1])
      ? `${tableBody[1].toLowerCase()}[]` : undefined;
  }
  const target = new RegExp(`^(${DYNAMIC_ROOT})((?:-${SIMPLE_NAME})*)$`).exec(value);
  if (!target) return undefined;
  let type = variableType(scope, target[1]);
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

// Split only ABAP string concatenation at its top-level operator. Anything
// more involved is deliberately left to the runtime diagnostic.
function concatPieces(text: string): string[] | undefined {
  const pieces: string[] = [];
  let quote: "'" | "|" | undefined;
  let start = 0;
  for (let index = 0; index < text.length; index++) {
    const char = text[index];
    if (quote === "'" && char === "'" && text[index + 1] === "'") { index++; continue; }
    if (quote === "|" && char === "|" && text[index + 1] === "|") { index++; continue; }
    if (quote) {
      if (char === quote) quote = undefined;
      continue;
    }
    if (char === "'" || char === "|") { quote = char; continue; }
    if (text.slice(index, index + 2) === "&&") {
      pieces.push(text.slice(start, index).trim());
      start = index + 2;
      index++;
    }
  }
  if (quote) return undefined;
  pieces.push(text.slice(start).trim());
  return pieces.every(Boolean) ? pieces : undefined;
}

function expressionValue(
  ir: ReportIR,
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  routine: Routine | undefined,
  statement: Statement,
  expression: string,
  active: Set<string>,
): string | undefined {
  const literal = unquote(expression);
  if (literal !== undefined) return literal;
  const pieces = concatPieces(expression);
  if (pieces?.length && pieces.length > 1) {
    const values = pieces.map((piece) => expressionValue(ir, scope, statements, routine, statement, piece, active));
    return values.every((value) => value !== undefined) ? values.join("") : undefined;
  }
  const name = expression.trim().toUpperCase();
  if (!new RegExp(`^${SIMPLE_NAME}$`).test(name) || !scope.findVariable(name)) return undefined;
  const declaration = visibleDeclaration(ir, statements, routine, name);
  if (declaration?.kind === "constant") return initialStringValue(declaration);
  if (active.has(name)) return undefined;
  active.add(name);
  const value = valueImmediatelyBefore(ir, scope, statements, routine, statement, name, active);
  active.delete(name);
  return value;
}

function previousMeaningful(statements: Statement[], statement: Statement): Statement | undefined {
  const index = statements.indexOf(statement);
  return index < 0 ? undefined : statements.slice(0, index).reverse().find((item) => item.kind !== "Comment");
}

function crossesControlFlow(statements: Statement[], from: Statement, to: Statement): boolean {
  const start = statements.indexOf(from);
  const end = statements.indexOf(to);
  if (start < 0 || end < 0 || start >= end) return true;
  return statements.slice(start + 1, end).some((item) => BLOCK_CLOSERS.has(item.kind)
    || BLOCK_ENDS.has(item.kind) || BLOCK_BRANCHES.has(item.kind));
}

function moveParts(statement: Statement): { target: string; value: string } | undefined {
  if (statement.kind !== "Move") return undefined;
  const ast = statementAst(statement.text);
  const target = ast?.findDirect(Expressions.Target);
  const source = ast?.findDirect(Expressions.Source);
  return ast && target && source ? { target: ast.source(target).toUpperCase(), value: ast.source(source) } : undefined;
}

function concatenateParts(statement: Statement): { target: string; sources: string[]; separator?: string } | undefined {
  if (statement.kind !== "Concatenate") return undefined;
  const ast = statementAst(statement.text);
  const target = ast?.findDirect(Expressions.Target);
  if (!ast || !target) return undefined;
  const children = ast.node.getChildren();
  const sources = children.filter((child) => child instanceof Nodes.ExpressionNode && child.get() instanceof Expressions.SimpleSource3)
    .map((child) => ast.source(child));
  const separator = ast.hasPhrase("SEPARATED BY")
    ? sources.pop()
    : undefined;
  return { target: ast.source(target).toUpperCase(), sources, ...(separator ? { separator } : {}) };
}

function valueImmediatelyBefore(
  ir: ReportIR,
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  routine: Routine | undefined,
  statement: Statement,
  variable: string,
  active: Set<string>,
): string | undefined {
  const previous = previousMeaningful(statements, statement);
  if (!previous) return undefined;
  if (crossesControlFlow(statements, previous, statement)) return undefined;
  const moved = moveParts(previous);
  if (moved?.target === variable) return expressionValue(ir, scope, statements, routine, previous, moved.value, active);
  const concatenated = concatenateParts(previous);
  if (concatenated?.target !== variable || concatenated.separator !== undefined) return undefined;
  const values = concatenated.sources.map((part) => expressionValue(ir, scope, statements, routine, previous, part, active));
  return values.length && values.every((value) => value !== undefined) ? values.join("") : undefined;
}

function targetPrefix(expression: string): string | undefined {
  const pieces = concatPieces(expression);
  const first = pieces?.[0];
  const prefix = first ? unquote(first) : undefined;
  return prefix && new RegExp(`^${DYNAMIC_ROOT}-$`, "i").test(prefix) ? prefix.slice(0, -1).toUpperCase() : undefined;
}

function constructedRoot(
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  statement: Statement,
  holder: string,
): { root: string; targets: { name: string; source: string }[] } | undefined {
  const previous = previousMeaningful(statements, statement);
  if (!previous) return undefined;
  if (crossesControlFlow(statements, previous, statement)) return undefined;
  const moved = moveParts(previous);
  const concatenated = concatenateParts(previous);
  const expression = moved?.target === holder ? moved.value
    : concatenated?.target === holder && concatenated.separator === undefined ? concatenated.sources[0]
      : undefined;
  const root = expression && targetPrefix(expression);
  if (!root) return undefined;
  const type = variableType(scope, root);
  if (!(type instanceof BasicTypes.StructureType)) return undefined;
  const targets = componentTargets(root, type);
  return targets ? { root, targets } : undefined;
}

function parameterChangedBefore(routine: Routine, statement: Statement, name: string): boolean {
  const before = routine.statements.slice(0, routine.statements.indexOf(statement));
  return before.some((item) => {
    const moved = moveParts(item);
    if (moved?.target === name) return true;
    const concatenated = concatenateParts(item);
    if (concatenated?.target === name) return true;
    const mutating = /^(?:ADD|APPEND|CLEAR|COLLECT|COMPUTE|CONDENSE|DIVIDE|FREE|INSERT|MULTIPLY|READ\s+TABLE|REPLACE|SELECT|SHIFT|SPLIT|SUBTRACT|TRANSLATE)\b/i.test(item.text.trim());
    if (mutating && new RegExp(`(?:^|[^A-Z0-9_])${name}(?:$|[^A-Z0-9_])`, "i").test(item.text)) return true;
    if (item.kind === "Perform") {
      return Object.values(performArguments(item.text)).some((actuals) => actuals.some((actual) => actual.trim().toUpperCase() === name));
    }
    return false;
  });
}

function boundedCallValues(
  ir: ReportIR,
  routine: Routine,
  parameter: NonNullable<Routine["parameters"]>[number],
  valueAt: (statement: Statement, operand: string, seen: Set<string>) => string | undefined,
  seen: Set<string>,
  resolvingDynamicPerform?: Statement,
): string[] | undefined {
  const calls = (ir.statements ?? []).filter((statement) => statement.kind === "Perform" && performedForm(statement.text) === routine.name);
  if (!calls.length || seen.has(routine.name)) return undefined;
  if ((ir.statements ?? []).some((statement) => statement !== resolvingDynamicPerform
      && statement.kind === "Perform" && hasDynamicPerform(statement.text))) return undefined;
  const section = parameter.section;
  const parameterIndex = routine.parameters?.filter((item) => item.section === section).indexOf(parameter) ?? -1;
  if (parameterIndex < 0) return undefined;
  const values: string[] = [];
  const nextSeen = new Set(seen).add(routine.name);
  for (const call of calls) {
    const actual = performArguments(call.text)[section]?.[parameterIndex];
    if (actual === undefined) return undefined;
    const value = valueAt(call, actual, nextSeen);
    if (value === undefined) return undefined;
    values.push(value);
  }
  return [...new Set(values)];
}

function stringValue(
  ir: ReportIR,
  programScope: ProgramScopeGetter,
  scope: ISpaghettiScopeNode,
  statements: Statement[],
  routine: Routine | undefined,
  statement: Statement,
  expression: string,
  seen: Set<string> = new Set(),
): string | undefined {
  const known = expressionValue(ir, scope, statements, routine, statement, expression, new Set());
  if (known !== undefined) return known;
  const name = expression.trim().toUpperCase();
  const parameter = routine?.parameters?.find((item) => (item.sourceName ?? item.name).toUpperCase() === name);
  if (!routine || !parameter || parameterChangedBefore(routine, statement, name)) return undefined;
  const values = boundedCallValues(ir, routine, parameter, (call, actual, active) => {
    const callOwner = owner(ir, call);
    const callScope = visibleScope(programScope, call);
    return callScope ? stringValue(ir, programScope, callScope, callOwner.statements, callOwner.routine, call, actual, active) : undefined;
  }, seen);
  return values?.length === 1 ? values[0] : undefined;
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
    const resolved = stringValue(ir, programScope, scope, current.statements, current.routine, statement, operand);
    const target = resolved === undefined ? undefined : resolveTarget(scope, resolved, ir);
    if (target) {
      statement.resolvedAssignSource = target;
      continue;
    }
    const holder = operand.trim().toUpperCase();
    if (new RegExp(`^${SIMPLE_NAME}$`).test(holder)) {
      const constructed = constructedRoot(scope, current.statements, statement, holder);
      if (constructed?.targets.length) {
        statement.dynamicAssignTargets = constructed.targets;
        continue;
      }
      const formal = current.routine?.parameters?.find((item) => (item.sourceName ?? item.name).toUpperCase() === holder);
      if (current.routine && formal && !parameterChangedBefore(current.routine, statement, holder)) {
        const values = boundedCallValues(ir, current.routine, formal, (call, actual, seen) => {
          const callOwner = owner(ir, call);
          const callScope = visibleScope(programScope, call);
          return callScope ? stringValue(ir, programScope, callScope, callOwner.statements, callOwner.routine, call, actual, seen) : undefined;
        }, new Set());
        if (values?.length) {
          const targets = values.map((value) => resolveTarget(scope, value, ir));
          if (targets.every((item): item is string => Boolean(item))) {
            statement.dynamicAssignTargets = [...new Set(targets)].map((source) => ({ name: source.toUpperCase(), source }));
          }
        }
      }
    }
  }
}

/** Resolve only local dynamic PERFORM names that have a complete static value set. */
export function resolveDynamicPerforms(ir: ReportIR, programScope: ProgramScopeGetter): void {
  const routines = new Map((ir.routines ?? []).map((routine) => [routine.name.toUpperCase(), routine]));
  for (const statement of ir.statements ?? []) {
    if (statement.kind !== "Perform") continue;
    const operand = dynamicPerformOperand(statement.text);
    if (!operand) continue;
    const ast = statementAst(statement.text);
    if (!ast || ast.hasPhrase("IN PROGRAM")) continue;
    const scope = visibleScope(programScope, statement);
    if (!scope) continue;
    const current = owner(ir, statement);
    let values: string[] | undefined;
    const known = stringValue(ir, programScope, scope, current.statements, current.routine, statement, operand);
    if (known !== undefined) values = [known];
    else {
      const name = operand.trim().toUpperCase();
      const parameter = current.routine?.parameters?.find((item) => (item.sourceName ?? item.name).toUpperCase() === name);
      if (!current.routine || !parameter?.byValue || parameterChangedBefore(current.routine, statement, name)) continue;
      values = boundedCallValues(ir, current.routine, parameter, (call, actual, seen) => {
        const callOwner = owner(ir, call);
        const callScope = visibleScope(programScope, call);
        return callScope ? stringValue(ir, programScope, callScope, callOwner.statements, callOwner.routine, call, actual, seen) : undefined;
      }, new Set(), statement);
    }
    if (!values?.length || values.length > 128) continue;
    const names = [...new Set(values.map((value) => value.toUpperCase()))];
    if (!names.every((name) => routines.has(name))) continue;
    statement.resolvedPerformNames = names;
  }
}
