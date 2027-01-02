import assert from "node:assert/strict";
import test from "node:test";
import { applyStyleFixes } from "../../build/src/emit/style-fixes.js";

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
  const flat = expected.map((line) => line.startsWith("*") ? line : `    ${line.trim()}`);
  assert.equal(applyStyleFixes(method(flat), "zcl_indent").source, method(expected));
});

test("indents every line of a long method", () => {
  const body = Array.from({ length: 3000 }, (_, index) => `lv_a = ${index}.`);
  const source = (indent) => method(["    DATA lv_a TYPE i.", "    DO 2 TIMES.", ...body.map((line) => indent + line), "    ENDDO."]);
  assert.equal(applyStyleFixes(source("    "), "zcl_indent").source, source("      "));
});
