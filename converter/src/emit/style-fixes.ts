import { ArtifactsRules, Comment, Expressions, Nodes, Statements } from "@abaplint/core";
import type { ABAPFile, ABAPObject, IEdit, Issue, Position, Token } from "@abaplint/core";
import {textLiteral} from "./abap-text.js";
import {parsesAsStatement} from "../abap/ast.js";
import {BLOCK_BRANCHES, BLOCK_ENDS} from "../passes/blocks.js";
import {wrapLongLines} from "./line-wrap.js";
import {ParsedSource} from "./parsed-source.js";

const DECLARATIONS = new Set([
  "Data", "DataBegin", "DataEnd", "Constant", "ConstantBegin", "ConstantEnd", "Static", "StaticBegin", "StaticEnd",
  "ClassData", "ClassDataBegin", "ClassDataEnd", "Parameter", "SelectOption", "Type", "TypeBegin", "TypeEnd", "MethodDef",
]);

// Lowering writes each statement on one line. The quick fixes of these
// abaplint rules give a call with several parameters one line per parameter,
// aligned, drop a chain colon that chains nothing, and align the TYPE of a
// structure a method declares one component per statement, as the
// repository's lint configuration asks.
const RULES = ["line_break_multiple_parameters", "align_parameters", "unnecessary_chaining", "align_type_expressions", "indentation"];
const MAX_EDITS = 500;

// The rules check one parsed file; run() would take the files of the object,
// which ParsedSource does not update when it only moves the code.
type FileRule = ReturnType<typeof ArtifactsRules.getRules>[number] & {
  runParsed(file: ABAPFile, object: ABAPObject): Issue[];
};

// Building every abaplint rule is costly; they are reused, a rule being
// initialized for each registry it runs on.
let rules: FileRule[] | undefined;

function ruleInstances() {
  return rules ??= ArtifactsRules.getRules()
    .filter((rule) => RULES.includes(rule.getMetadata().key))
    .map((rule) => {
      const config = rule.getConfig() as unknown as { maxIssuesPerFile?: number };
      // By default the rule stops after ten lines; lowering leaves the
      // indentation of every block to it.
      if (rule.getMetadata().key === "indentation") config.maxIssuesPerFile = Number.MAX_SAFE_INTEGER;
      rule.setConfig(config as never);
      return rule as FileRule;
    });
}

// The fixes of the first rule with issues whose rows neither overlap nor touch,
// so applying them together leaves each as it would be on its own. The others
// are found again on the next pass.
function nextFixes(parsed: ParsedSource): IEdit[] {
  for (const rule of ruleInstances()) {
    rule.initialize(parsed.registry);
    const fixes = rule.runParsed(parsed.file, parsed.object).map((issue) => issue.getDefaultFix()).filter((fix): fix is IEdit => Boolean(fix));
    if (!fixes.length) continue;
    const taken: [number, number][] = [];
    return fixes.filter((fix) => {
      const rows = Object.values(fix).flat().map((edit): [number, number] => [edit.range.start.getRow(), edit.range.end.getRow()]);
      if (rows.some(([start, end]) => taken.some(([from, to]) => start <= to + 1 && from <= end + 1))) return false;
      taken.push(...rows);
      return true;
    });
  }
  return [];
}

function lineOffsets(source: string): number[] {
  const offsets: number[] = [];
  let offset = 0;
  for (const line of source.split("\n")) { offsets.push(offset); offset += line.length + 1; }
  return offsets;
}

// The edits do not overlap, so the last is applied first and leaves the
// positions of the others as they are.
function withFixes(source: string, fixes: IEdit[]): string {
  const offsets = lineOffsets(source);
  const offsetOf = (position: Position) => offsets[position.getRow() - 1] + position.getCol() - 1;
  const edits = fixes.flatMap((fix) => Object.values(fix).flat())
    .map(({range, newText}) => ({start: offsetOf(range.start), end: offsetOf(range.end), newText}))
    .sort((a, b) => b.start - a.start);
  for (const {start, end, newText} of edits) source = source.slice(0, start) + newText + source.slice(end);
  return source;
}

function breakRemainingExpressions(parsed: ParsedSource): void {
  const file = parsed.file;
  let source = parsed.source;
  const lines = source.split("\n");
  const offsets = lineOffsets(source);
  const inserts = new Map<number, string>();
  const before = (token: Token, indent: number) => {
    const pos = token.getStart();
    const line = lines[pos.getRow() - 1];
    const column = pos.getCol() - 1;
    if (!line.slice(0, column).trim()) return;
    inserts.set(offsets[pos.getRow() - 1] + column, "\n" + " ".repeat(indent));
  };
  const visit = (node: Nodes.StatementNode | Nodes.ExpressionNode, indent: number) => {
    const children = node.getChildren();
    if (node.get() instanceof Expressions.MethodParameters) {
      const sections = children.filter((child) => /^(EXPORTING|IMPORTING|CHANGING|RECEIVING|EXCEPTIONS)$/i.test(child.concatTokens()));
      if (sections.length > 1) {
        for (const section of sections) before(section.getFirstToken(), indent + 2);
        for (const child of children) {
          if (!(child instanceof Nodes.ExpressionNode)) continue;
          for (const parameter of child.getChildren()) {
            if (parameter instanceof Nodes.ExpressionNode && (parameter.get() instanceof Expressions.ParameterS || parameter.get() instanceof Expressions.ParameterT)) before(parameter.getFirstToken(), indent + 4);
          }
        }
      }
    } else if (node.get() instanceof Expressions.ValueBody) {
      const rows = children.filter((child) => child instanceof Nodes.ExpressionNode && child.get() instanceof Expressions.ValueBodyLine);
      if (rows.length > 1) for (const row of rows) before(row.getFirstToken(), indent + 2);
    }
    for (const child of children) if (!(child instanceof Nodes.TokenNode)) visit(child, indent);
  };
  for (const statement of file.getStatements()) {
    const indent = statement.getFirstToken().getStart().getCol() - 1;
    visit(statement, indent);
    const tokens = statement.getTokens();
    if (statement.get().constructor.name === "MethodDef") {
      // A definition with several parameters on a line gets one line each.
      const parameters = [Expressions.MethodParam, Expressions.MethodDefReturning].flatMap((type) => statement.findAllExpressions(type));
      const rows = parameters.map((parameter) => parameter.getFirstToken().getStart().getRow());
      if (new Set(rows).size < rows.length) {
        for (const parameter of parameters) {
          const first = parameter.getFirstToken();
          if (first.getStr().toUpperCase() !== "RETURNING") before(first, indent + 6);
        }
        for (const [index, token] of tokens.entries()) {
          if (index > 1 && /^(IMPORTING|EXPORTING|CHANGING|RETURNING|RAISING|EXCEPTIONS)$/i.test(token.getStr())) {
            before(token, indent + 4);
            const next = tokens[index + 1];
            if (next) before(next, indent + 6);
          }
        }
      }
    }
    if (statement.get().constructor.name === "CreateObject") {
      const section = tokens.find(token => token.getStr().toUpperCase() === "EXPORTING");
      if (section) before(section, indent + 2);
    }
    for (const token of tokens) if (token.getStr() === "&&") before(token, indent + 2);
  }
  if (!inserts.size) return;
  for (const [position, value] of [...inserts].sort((a, b) => b[0] - a[0])) source = source.slice(0, position) + value + source.slice(position);
  parsed.update(source);
}

// The indentation rule leaves comments where they are. One on a line of its own
// in a method is indented as the statement after it, or as the block that
// statement ends or branches. A comment inside a statement moves with it, and a
// * comment stays in column one.
function indentComments(parsed: ParsedSource): void {
  const lines = parsed.source.split("\n");
  let inMethod = false;
  let previousEnd = 0;
  let comments: number[] = [];
  for (const statement of parsed.file.getStatements()) {
    const start = statement.getFirstToken().getStart();
    if (statement.get() instanceof Comment) {
      if (inMethod && lines[start.getRow() - 1].trimStart().startsWith('"')) comments.push(start.getRow());
      continue;
    }
    const kind = statement.get().constructor.name;
    // The bodies of CASE and TRY are two levels below their end.
    const deeper = kind === "EndCase" || kind === "EndTry" ? 4 : BLOCK_ENDS.has(kind) || BLOCK_BRANCHES.has(kind) || kind === "EndMethod" ? 2 : 0;
    for (const row of comments) {
      if (row > previousEnd && row < start.getRow()) lines[row - 1] = " ".repeat(start.getCol() - 1 + deeper) + lines[row - 1].trimStart();
    }
    comments = [];
    previousEnd = statement.getLastToken().getEnd().getRow();
    if (statement.get() instanceof Statements.MethodImplementation) inMethod = true;
    else if (statement.get() instanceof Statements.EndMethod) inMethod = false;
  }
  parsed.update(lines.join("\n"));
}

interface LiteralEdit {
  start: number;
  literal: string;
  replacement: string;
  text?: string;
  quote?: string;
}

/** The source with the fixes applied, parsed. */
export function applyStyleFixes(source: string, className: string): ParsedSource {
  const filename = `${className.toLowerCase()}.clas.abap`;
  const parsed = new ParsedSource(filename, source);
  // Template tokens contain only literal text; embedded expressions have
  // their own tokens, including quoted strings and nested templates.
  const offsets = lineOffsets(source);
  const offsetOf = (position: Position) => offsets[position.getRow() - 1] + position.getCol() - 1;
  const edits: LiteralEdit[] = [];
  let hoisted = 0;
  for (const statement of parsed.file.getStatements()) {
    const statementEdits: LiteralEdit[] = [];
    for (const token of statement.getTokens()) {
      const literal = token.getStr();
      if (!/[^\x00-\x7f]/.test(literal)) continue;
      let replacement: string | undefined;
      let text: string | undefined;
      if (token.constructor.name === "StringToken") {
        const quote = literal[0];
        text = literal.slice(1, -1).replaceAll(quote + quote, quote);
        replacement = textLiteral(text);
      } else if (token.constructor.name.startsWith("StringTemplate")) {
        replacement = literal.replace(/[^\x00-\x7f]+/g, text => `{ ${textLiteral(text)} }`);
      }
      if (replacement) statementEdits.push({start: offsetOf(token.getStart()), literal, replacement, text, quote: literal[0]});
    }
    if (!statementEdits.length) continue;
    // The decoded text is an expression, which only some operand positions
    // accept: CONCATENATE, Open SQL and EXPORTING take data objects. There the
    // text is decoded into a variable first. A declaration cannot be preceded
    // by that, so its VALUE literal keeps its characters.
    const start = offsetOf(statement.getFirstToken().getStart());
    const end = offsetOf(statement.getLastToken().getEnd());
    let inline = source.slice(start, end);
    for (const edit of [...statementEdits].sort((a, b) => b.start - a.start)) {
      inline = inline.slice(0, edit.start - start) + edit.replacement + inline.slice(edit.start - start + edit.literal.length);
    }
    if (parsesAsStatement(inline)) {
      edits.push(...statementEdits);
      continue;
    }
    const kind = statement.get().constructor.name;
    if (DECLARATIONS.has(kind)) continue;
    const indent = " ".repeat(statement.getFirstToken().getStart().getCol() - 1);
    const host = /^Select/.test(kind) && source.slice(start, end).includes("@") ? "@" : "";
    const declarations: string[] = [];
    for (const edit of statementEdits) {
      if (edit.text === undefined) {
        edits.push(edit);
        continue;
      }
      const name = `lv_ggconv_text_${++hoisted}`;
      // A '...' literal is a text field: kept as type c, its trailing blanks
      // are ignored where the literal's would be, as by CONCATENATE.
      const type = edit.quote === "'" ? `c LENGTH ${Math.max(1, edit.text.length)}` : "string";
      declarations.push(`DATA ${name} TYPE ${type}.\n${indent}${name} = ${edit.replacement}.\n${indent}`);
      edits.push({...edit, replacement: `${host}${name}`});
    }
    edits.push({start, literal: "", replacement: declarations.join("")});
  }
  for (const {start, literal, replacement} of edits.sort((a, b) => b.start - a.start)) {
    source = source.slice(0, start) + replacement + source.slice(start + literal.length);
  }
  parsed.update(source);
  breakRemainingExpressions(parsed);
  const fix = () => {
    for (let count = 0; count < MAX_EDITS; count++) {
      const fixes = nextFixes(parsed);
      if (!fixes.length) break;
      parsed.update(withFixes(parsed.source, fixes));
    }
    // The line-break fix leaves the blank before the new line behind.
    parsed.update(parsed.source.replace(/[ \t]+$/gm, ""));
  };
  fix();
  // Lines still too long for the lint, and for SAP, are wrapped, and the
  // parameters the wrapping puts on lines of their own aligned.
  const fixed = parsed.source;
  wrapLongLines(parsed);
  if (parsed.source !== fixed) fix();
  indentComments(parsed);
  return parsed;
}
