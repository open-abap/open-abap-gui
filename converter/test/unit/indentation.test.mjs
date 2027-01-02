import assert from "node:assert/strict";
import test from "node:test";
import { applyStyleFixes } from "../../build/src/emit/style-fixes.js";
import { convertProgram } from "../../build/src/index.js";

const method = (lines) => ["CLASS zcl_indent DEFINITION PUBLIC.", "  PUBLIC SECTION.", "    METHODS run.", "ENDCLASS.",
  "CLASS zcl_indent IMPLEMENTATION.", "  METHOD run.", ...lines, "  ENDMETHOD.", "ENDCLASS.", ""].join("\n");

test("indents blocks and the comments within them", () => {
  const expected = [
    "    DATA lv_a TYPE i.",
    "    \" before",
    "    IF lv_a = 1.",
    "      \" in if",
    "      lv_a = 2.",
    "      \" end of branch",
    "    ELSE.",
    "* column one",
    "      CASE lv_a.",
    "        WHEN 1.",
    "          lv_a = 3.",
    "          \" end of case",
    "      ENDCASE.",
    "    ENDIF.",
    "    TRY.",
    "        lv_a = 4.",
    "      CATCH cx_root.",
    "        lv_a = 5.",
    "        \" end of try",
    "    ENDTRY.",
    "    \" last",
  ];
  // As the emitter writes a method body, see indent() in class-source.ts.
  const flat = expected.map((line) => line.startsWith("*") ? line : `${line.trim().startsWith("\"") ? "   " : "    "}${line.trim()}`);
  assert.equal(applyStyleFixes(method(flat), "zcl_indent").source, method(expected));
});

test("a comment at the end of a branch is indented with the branch", async () => {
  const branches = [
    "IF gv_a = 1.",
    "  gv_a = 2.",
    "  \" end of branch",
    "ELSE.",
    "  gv_a = 3.",
    "  \" end of if",
    "ENDIF.",
  ];
  const result = await convertProgram({
    source: ["REPORT zcomments.", "DATA gv_a TYPE i.", "START-OF-SELECTION.", "  PERFORM run.", "FORM run.", ...branches.map((line) => `  ${line}`), "ENDFORM.", ""].join("\n"),
    filename: "zcomments.prog.abap",
  });
  const lines = result.classSource.split("\n");
  const start = lines.findIndex((line) => line.trim() === "IF gv_a = 1.");
  assert.deepEqual(lines.slice(start, start + branches.length), branches.map((line) => `    ${line}`));
});

test("indents every line of a long method", () => {
  const body = Array.from({ length: 3000 }, (_, index) => `lv_a = ${index}.`);
  const source = (indent) => method(["    DATA lv_a TYPE i.", "    DO 2 TIMES.", ...body.map((line) => indent + line), "    ENDDO."]);
  assert.equal(applyStyleFixes(source("    "), "zcl_indent").source, source("      "));
});
