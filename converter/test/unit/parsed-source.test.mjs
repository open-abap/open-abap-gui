import assert from "node:assert/strict";
import test from "node:test";
import { Config } from "@abaplint/core";
import { undeclaredFieldSymbols } from "../../build/src/api.js";
import { ParsedSource } from "../../build/src/emit/parsed-source.js";

const FILENAME = "zcl_parsed.clas.abap";
const source = (...body) => [
  "CLASS zcl_parsed DEFINITION PUBLIC.",
  "  PUBLIC SECTION.",
  "    METHODS run.",
  "ENDCLASS.",
  "CLASS zcl_parsed IMPLEMENTATION.",
  "  METHOD run.",
  ...body,
  "  ENDMETHOD.",
  "ENDCLASS.",
].join("\n");

// What a rule sees: every statement with the tokens and their positions.
const view = ({ file }) => ({
  raw: file.getRaw(),
  structure: file.getStructure()?.getFirstToken().getStr(),
  statements: file.getStatements().map((statement) => [
    statement.get().constructor.name,
    ...statement.getTokens().map((token) => `${token.constructor.name} ${token.getStr()} ${token.getRow()}:${token.getCol()}`),
  ]),
});

function update(before, after) {
  const parsed = new ParsedSource(FILENAME, before);
  const statement = parsed.file.getStatements()[0];
  parsed.update(after);
  assert.deepEqual(view(parsed), view(new ParsedSource(FILENAME, after)));
  return parsed.file.getStatements()[0] === statement;
}

test("keeps the syntax tree when an edit only moves the code", () => {
  const before = source("    foo( a = 1 b = |x{ 2 }| ). \" note", "    DATA: lv_a TYPE i, lv_b TYPE i ##NEEDED.");
  const after = source("    foo(", "      a   = 1", "      b   = |x{ 2 }| ). \" note", "", "  DATA: lv_a TYPE i,", "    lv_b TYPE i ##NEEDED.");
  assert.equal(update(before, after), true);
});

test("parses again when an edit changes the tokens", () => {
  assert.equal(update(source("    lv_a = 1."), source("    lv_a = 2.")), false);
  assert.equal(update(source("    DATA: lv_a TYPE i."), source("    DATA lv_a TYPE i.")), false);
  // Blanks inside a literal are part of it.
  assert.equal(update(source("    lv_a = 'a b'."), source("    lv_a = 'a  b'.")), false);
  // The same characters, but no longer a call.
  assert.equal(update(source("    lv_a = foo( 1 )."), source("    lv_a = foo ( 1 ).")), false);
});

test("parses a source with an unknown statement again", () => {
  assert.equal(update(source("    bar foo moo boo."), source("    bar foo", "      moo boo.")), false);
});

test("its tree finds the same undeclared field symbols as the text", () => {
  const parsed = new ParsedSource(FILENAME, source("    FIELD-SYMBOLS <ls_a> TYPE i. <ls_a> = 1. <ls_b> = 2."));
  parsed.update(source("    FIELD-SYMBOLS <ls_a> TYPE i.", "    <ls_a> = 1.", "", "    <ls_b> = 2."));
  assert.deepEqual(undeclaredFieldSymbols(parsed), [["LS_B", 10]]);
  assert.deepEqual(undeclaredFieldSymbols(parsed), undeclaredFieldSymbols(parsed.source));
});

test("is valid only without errors and for the ABAP it was parsed as", () => {
  const config = Config.getDefault();
  const raw = config.get();
  const older = new Config(JSON.stringify({ ...raw, syntax: { ...raw.syntax, version: "v740sp08" } }));
  const macros = new Config(JSON.stringify({ ...raw, syntax: { ...raw.syntax, globalMacros: ["foo"] } }));
  const valid = new ParsedSource(FILENAME, source("    lv_a = 1."));
  assert.equal(valid.isValidFor(config), true);
  assert.equal(valid.isValidFor(older), false);
  assert.equal(valid.isValidFor(macros), false);
  assert.equal(new ParsedSource(FILENAME, source("    bar foo moo boo.")).isValidFor(config), false);
  assert.equal(new ParsedSource(FILENAME, source("    IF lv_a = 1.")).isValidFor(config), false);
});
