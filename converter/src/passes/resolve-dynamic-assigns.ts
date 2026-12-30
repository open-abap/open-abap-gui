import { BasicTypes, IdentifierMeta, Position, Expressions, Nodes } from "@abaplint/core";
import type { AbstractType, ISpaghettiScopeNode, TypedIdentifier } from "@abaplint/core";
import { assignTarget, dynamicAssignOperand, dynamicPerformOperand, hasDynamicPerform, inlineFieldSymbolsIn, performArguments, performedForm } from "../abap/statements.js";
import { statementAst } from "../abap/ast.js";
import type { Declaration, ReportIR, Routine, Statement } from "../types.js";
import { BLOCK_BRANCHES, BLOCK_CLOSERS, BLOCK_ENDS } from "./blocks.js";
import { fitsFieldSymbol } from "./field-symbol-typing.js";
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

function findVariable(scope: ISpaghettiScopeNode, name: string): TypedIdentifier | undefined {
  const upper = name.toUpperCase();
  const candidates = upper.startsWith("<") ? [upper, upper.slice(1, -1)] : [upper];
  for (const candidate of candidates) {
    const variable = scope.findVariable(candidate);
    if (variable?.getType()) return variable;
  }
  return undefined;
}

function variableType(scope: ISpaghettiScopeNode, name: string): AbstractType | undefined {
  return findVariable(scope, name)?.getType();
}

// TYPE c, n, x or p without a length: the type has a default length, only the
// variable tells that it is generic.
function hasGenericLength(variable: TypedIdentifier | undefined): boolean {
  return variable?.getMeta().includes(IdentifierMeta.GenericLength) ?? false;
}

function targetType(scope: ISpaghettiScopeNode, text: string, ir?: ReportIR): { type?: AbstractType; table: boolean } | undefined {
  const value = text.trim().toUpperCase();
  const tableBody = new RegExp(`^(${DYNAMIC_ROOT}(?:-${SIMPLE_NAME})*)\\[\\]$`).exec(value);
  if (tableBody) {
    const table = targetType(scope, tableBody[1], ir);
    return table?.table || isSelectionTable(ir, tableBody[1])
      ? { type: table?.type, table: true } : undefined;
  }
  const target = new RegExp(`^(${DYNAMIC_ROOT})((?:-${SIMPLE_NAME})*)$`).exec(value);
  if (!target) return undefined;
  let type = variableType(scope, target[1]);
  if (!type) return undefined;
  const components = target[2].match(new RegExp(`-${SIMPLE_NAME}`, "g")) ?? [];
  for (const component of components) {
    // Declared, but typed by an object the converter was not given: the
    // component cannot be checked here. The generated ASSIGN names it
    // statically, so the class's own syntax check does, where the original
    // looked it up at runtime.
    if (type instanceof BasicTypes.VoidType || type instanceof BasicTypes.UnknownType) return { type, table: false };
    if (!(type instanceof BasicTypes.StructureType)) return undefined;
    type = type.getComponentByName(component.slice(1));
    if (!type) return undefined;
  }
  return { type, table: type instanceof BasicTypes.TableType };
}

function resolveTarget(scope: ISpaghettiScopeNode, text: string, ir?: ReportIR): string | undefined {
  return targetType(scope, text, ir) ? text.trim().toLowerCase() : undefined;
}

function visibleVariableNames(scope: ISpaghettiScopeNode): string[] {
  const names = new Set<string>();
  for (let current: ISpaghettiScopeNode | undefined = scope; current; current = current.getParent()) {
    for (const name of Object.keys(current.getData().vars)) {
      const upper = name.toUpperCase();
      if (new RegExp(`^(?:${DYNAMIC_ROOT})$`).test(upper)) names.add(upper);
    }
  }
  return [...names].sort();
}

// For an unconstrained runtime name, the spaghetti scope is the complete set
// of ABAP data objects visible here. Lower it as a dispatch over that set so
// valid names keep working and invalid names still take the ASSIGN failure
// path. Only the names the field symbol accepts become branches, the rest
// fail as they would in ABAP, and the limit, which applies to the branches,
// avoids generating an unreasonably large CASE statement.
function visibleTargets(
  scope: ISpaghettiScopeNode,
  ir: ReportIR,
  accepts: (target: { name: string; source: string }) => boolean,
): { name: string; source: string }[] | undefined {
  const targets = new Map<string, { name: string; source: string }>();
  const add = (name: string, source: string): boolean => {
    const target = { name: name.toUpperCase(), source: source.toLowerCase() };
    if (accepts(target)) targets.set(target.name, target);
    return targets.size <= 512;
  };

  for (const name of visibleVariableNames(scope)) {
    const type = variableType(scope, name);
    const direct = resolveTarget(scope, name, ir);
    if (direct && !add(direct, direct)) return undefined;
    if (type instanceof BasicTypes.StructureType) {
      const components = componentTargets(name, type, Infinity);
      if (components) {
        for (const component of components) if (!add(component.name, component.source)) return undefined;
      }
    }
    if (type instanceof BasicTypes.TableType || isSelectionTable(ir, name)) {
      const body = resolveTarget(scope, `${name}[]`, ir);
      if (body && !add(body, body)) return undefined;
    }
  }
  return [...targets.values()];
}

function genericTableAccess(ir: ReportIR, statement: Statement, name: string): string | undefined {
  const declarations = (ir.declarations ?? []).filter((item) => item.kind === "field-symbol" && declares(item, name));
  const owned = new Set(owner(ir, statement).statements);
  const declaration = declarations.find((item) => item.statement?.scope === "local" && owned.has(item.statement))
    ?? declarations.find((item) => item.statement?.scope !== "local" && !item.statement?.localClassName);
  if (!declaration || /\bOF\b/i.test(declaration.raw)) return undefined;
  return /\bTYPE\s+(ANY|STANDARD|SORTED|HASHED|INDEX)\s+TABLE\b/i.exec(declaration.raw)?.[1].toUpperCase();
}

// Which targets the ASSIGN's field symbol accepts. A static ASSIGN of a data
// object that does not fit the field symbol's type is a syntax error, so those
// names are kept out of the generated ASSIGN statements and take the failure
// path, sy-subrc 4. That is a simplification: ABAP finds the data object and
// raises the uncatchable runtime error ASSIGN_TYPE_CONFLICT.
function fieldSymbolAccepts(
  scope: ISpaghettiScopeNode,
  statement: Statement,
  ir: ReportIR,
): (target: { name: string; source: string }) => boolean {
  const fieldSymbol = assignTarget(statement.text);
  if (fieldSymbol && inlineFieldSymbolsIn(statement.text).includes(fieldSymbol)) return () => false;
  const variable = fieldSymbol ? findVariable(scope, `<${fieldSymbol}>`) : undefined;
  if (!fieldSymbol || !variable) return () => false;
  const type = variable.getType();
  if (!(type instanceof BasicTypes.TableType)) {
    // CASTING gives the memory the field symbol's type, whatever it had.
    if (statementAst(statement.text)?.hasPhrase("CASTING")) return () => true;
    const typing = { type, genericLength: hasGenericLength(variable) };
    return (target) => {
      let source = targetType(scope, target.source, ir)?.type;
      if (!source) return true;
      // Without [], the name of a table with a header line is the header line.
      if (source instanceof BasicTypes.TableType && source.isWithHeader() && !target.source.endsWith("[]")) source = source.getRowType();
      return fitsFieldSymbol(source, typing, hasGenericLength(findVariable(scope, target.source)));
    };
  }
  const genericAccess = genericTableAccess(ir, statement, fieldSymbol);
  return (target) => {
    const selectionBody = new RegExp(`^(${SIMPLE_NAME})\\[\\]$`).exec(target.source.toUpperCase());
    if (selectionBody && isSelectionTable(ir, selectionBody[1])) {
      return genericAccess === "ANY" || genericAccess === "STANDARD";
    }
    const candidate = targetType(scope, target.source, ir);
    if (!candidate?.table) return false;
    if (genericAccess) {
      const expectedAccess = genericAccess;
      const actualAccess = candidate.type instanceof BasicTypes.TableType ? candidate.type.getAccessType() : undefined;
      return expectedAccess === "ANY" || Boolean(expectedAccess && expectedAccess === actualAccess);
    }
    return candidate.type instanceof BasicTypes.TableType && candidate.type.toABAP() === type.toABAP();
  };
}

// Whether no fitting target means that the ASSIGN fails: the field symbol is
// declared and not typed as a table, so fieldSymbolAccepts() rejects only what
// is known not to fit.
function rejectsOnlyMismatches(scope: ISpaghettiScopeNode, statement: Statement): boolean {
  const fieldSymbol = assignTarget(statement.text);
  if (!fieldSymbol || inlineFieldSymbolsIn(statement.text).includes(fieldSymbol)) return false;
  const type = variableType(scope, `<${fieldSymbol}>`);
  return type !== undefined && !(type instanceof BasicTypes.TableType);
}

function targetsForFieldSymbol(
  scope: ISpaghettiScopeNode,
  statement: Statement,
  ir: ReportIR,
  targets: { name: string; source: string }[],
): { name: string; source: string }[] {
  return targets.filter(fieldSymbolAccepts(scope, statement, ir));
}

function componentTargets(root: string, type: AbstractType, limit = 512): { name: string; source: string }[] | undefined {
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
      if (targets.length > limit) overflow = true;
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

// Declarations are not executed: a FORM's or method's data, VALUE included,
// is created when it is called, not where the declaration stands. They do
// not end the straight line of statements that ends in the ASSIGN.
const TRANSPARENT_KINDS = new Set(["Comment", "FieldSymbol",
  "Data", "DataBegin", "DataEnd", "Static", "StaticBegin", "StaticEnd",
  "Constant", "ConstantBegin", "ConstantEnd", "Type", "TypeBegin", "TypeEnd", "IncludeType"]);

function previousMeaningful(statements: Statement[], statement: Statement): Statement | undefined {
  const index = statements.indexOf(statement);
  return index < 0 ? undefined : statements.slice(0, index).reverse().find((item) => !TRANSPARENT_KINDS.has(item.kind));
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

// A name of a data object, not of one in another program, a class attribute
// or the like, whose visibility the program scope cannot decide.
const DATA_OBJECT_NAME = new RegExp(`^(${DYNAMIC_ROOT})(?:-${SIMPLE_NAME})*(?:\\[\\])?$`);

/** Resolve only dynamic ASSIGN sources whose names and target scope are provable. */
export function resolveDynamicAssigns(ir: ReportIR, programScope: ProgramScopeGetter): void {
  for (const statement of ir.statements ?? []) {
    if (statement.kind !== "Assign") continue;
    const operand = dynamicAssignOperand(statement.text);
    if (operand === undefined) continue;
    const scope = visibleScope(programScope, statement);
    if (!scope) continue;
    // Where the check stopped, the scope lacks what follows; an ASSIGN that
    // stays unresolved names it in its diagnostic.
    const issue = programScope()?.issue;
    if (issue) ir.typeAnalysisIssue = issue;
    const current = owner(ir, statement);
    const resolved = stringValue(ir, programScope, scope, current.statements, current.routine, statement, operand);
    const target = resolved === undefined ? undefined : resolveTarget(scope, resolved, ir);
    const directTargets = target ? targetsForFieldSymbol(scope, statement, ir, [{ name: target.toUpperCase(), source: target }]) : [];
    if (directTargets.length) {
      statement.resolvedAssignSource = target;
      continue;
    }
    const mismatchFails = rejectsOnlyMismatches(scope, statement);
    // The name is known and declared, but its type does not fit.
    if (target && mismatchFails) {
      statement.dynamicAssignTargets = [];
      continue;
    }
    const holder = operand.trim().toUpperCase();
    let staticallyBound = resolved !== undefined;
    if (resolved === undefined && new RegExp(`^${SIMPLE_NAME}$`).test(holder)) {
      const constructed = constructedRoot(scope, current.statements, statement, holder);
      if (constructed?.targets.length) {
        staticallyBound = true;
        const targets = targetsForFieldSymbol(scope, statement, ir, constructed.targets);
        if (targets.length || mismatchFails) {
          statement.dynamicAssignTargets = targets;
          continue;
        }
      }
      const formal = current.routine?.parameters?.find((item) => (item.sourceName ?? item.name).toUpperCase() === holder);
      if (current.routine && formal && !parameterChangedBefore(current.routine, statement, holder)) {
        const values = boundedCallValues(ir, current.routine, formal, (call, actual, seen) => {
          const callOwner = owner(ir, call);
          const callScope = visibleScope(programScope, call);
          return callScope ? stringValue(ir, programScope, callScope, callOwner.statements, callOwner.routine, call, actual, seen) : undefined;
        }, new Set());
        if (values?.length) {
          staticallyBound = true;
          const targets = values.map((value) => resolveTarget(scope, value, ir));
          if (targets.every((item): item is string => Boolean(item))) {
            const bounded = [...new Set(targets)].map((source) => ({ name: source.toUpperCase(), source }));
            const compatible = targetsForFieldSymbol(scope, statement, ir, bounded);
            if (compatible.length || mismatchFails) statement.dynamicAssignTargets = compatible;
          }
        }
      }
    }
    // A name that is not statically bounded can still be translated safely
    // when the ABAP scope provides a complete, manageable target set.
    if (!staticallyBound && !statement.dynamicAssignTargets) {
      const targets = visibleTargets(scope, ir, fieldSymbolAccepts(scope, statement, ir));
      // Where the check stopped early, a fitting object may just be missing.
      if (targets?.length || (targets && mismatchFails && !issue)) statement.dynamicAssignTargets = targets;
    }
    // A statically known name of no data object visible here, such as a
    // selection field of another report or a local of another FORM: ABAP's
    // ASSIGN fails, sy-subrc 4, the field symbol keeps its binding. Only
    // where the syntax check ran through the whole program, as a scope it cut
    // short lacks names that are declared.
    const name = resolved?.trim().toUpperCase();
    const root = name === undefined ? undefined : DATA_OBJECT_NAME.exec(name)?.[1];
    if (!issue && root && !target && !statement.dynamicAssignTargets && !variableType(scope, root)) {
      statement.dynamicAssignTargets = [];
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
