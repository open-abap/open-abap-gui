import { dynamicAssignOperand } from "../abap/statements.js";
import type { Declaration, ReportIR, Routine, Statement } from "../types.js";

const DATA_KINDS = new Set(["data", "static", "constant", "tables", "ranges", "parameter", "select-option"]);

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
  if (!previous) return undefined;
  const literal = "('(?:''|[^'])*'|\\|(?:\\|\\||[^|{}])*\\|)";
  const match = new RegExp(`^\\s*${variable}\\s*=\\s*${literal}\\s*[.,]?\\s*$`, "i").exec(previous.text);
  return match ? unquote(match[1]) : undefined;
}

function dynamicValue(ir: ReportIR, statements: Statement[], routine: Routine | undefined, statement: Statement, operand: string): string | undefined {
  const literal = unquote(operand);
  if (literal !== undefined) return literal;
  const holder = operand.toUpperCase();
  if (!/^[A-Z][A-Z0-9_]*$/.test(holder)) return undefined;
  const declaration = visibleDeclaration(ir, statements, routine, holder);
  if (!declaration) return undefined;
  // Only an immutable constant or a direct assignment immediately before the
  // ASSIGN proves the runtime string. A DATA VALUE initializer may be changed
  // through ordinary code or an alias, so it remains dynamic.
  if (declaration.kind === "constant") return initialStringValue(declaration);
  return currentAssignmentValue(statements, statement, holder);
}

function targetIsVisible(ir: ReportIR, statements: Statement[], routine: Routine | undefined, name: string): boolean {
  if (!/^[A-Z][A-Z0-9_]*$/.test(name)) return false;
  return Boolean(visibleDeclaration(ir, statements, routine, name) || hasParameter(routine, name));
}

function staticTargetText(ir: ReportIR, statements: Statement[], routine: Routine | undefined, statement: Statement, operand: string): string | undefined {
  const value = dynamicValue(ir, statements, routine, statement, operand);
  if (value === undefined) return undefined;
  const name = value.trim().toUpperCase();
  return targetIsVisible(ir, statements, routine, name) ? name.toLowerCase() : undefined;
}

/** Resolve only dynamic ASSIGN sources whose name and visible data object are provable. */
export function resolveDynamicAssigns(ir: ReportIR): void {
  for (const statement of ir.statements ?? []) {
    if (statement.kind !== "Assign") continue;
    const operand = dynamicAssignOperand(statement.text);
    if (operand === undefined) continue;
    const scope = owner(ir, statement);
    const resolved = staticTargetText(ir, scope.statements, scope.routine, statement, operand);
    if (resolved) statement.resolvedAssignSource = resolved;
  }
}
