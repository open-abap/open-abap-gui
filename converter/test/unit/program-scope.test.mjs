import assert from "node:assert/strict";
import test from "node:test";
import { Config } from "@abaplint/core";
import { dictionaryIndex, lazyProgramScope } from "../../build/src/passes/program-scope.js";

const unit = (filename, lines) => ({ filename, source: lines.join("\n"), ancestry: [], newline: "\n" });
const dictionary = () => dictionaryIndex([{
  filename: "zcl_scope_types.clas.abap",
  source: [
    "CLASS zcl_scope_types DEFINITION PUBLIC.",
    "  PUBLIC SECTION.",
    "    TYPES ty_count TYPE i.",
    "    METHODS run.",
    "ENDCLASS.",
    "CLASS zcl_scope_types IMPLEMENTATION.",
    "  METHOD run.",
    "    DATA lv_local TYPE i.",
    "  ENDMETHOD.",
    "ENDCLASS.",
  ].join("\n"),
}]);

const typeOf = (program, name) => program.scope.findVariable(name)?.getType().constructor.name;

test("programs of one dictionary share its parsed objects, not their own files", () => {
  const index = dictionary();
  const config = Config.getDefault();
  const first = lazyProgramScope([
    unit("zscope_a.prog.abap", ["REPORT zscope_a.", "INCLUDE zscope_top.", "DATA gv_count TYPE zcl_scope_types=>ty_count."]),
    unit("zscope_top.prog.abap", ["DATA gv_shared TYPE string."]),
  ], config, index)();
  assert.equal(first.issue, undefined);
  assert.equal(typeOf(first, "gv_count"), "IntegerType");
  assert.equal(typeOf(first, "gv_shared"), "StringType");
  const parsedClass = first.registry.getObject("CLAS", "ZCL_SCOPE_TYPES");

  // The include has the same name and another content.
  const second = lazyProgramScope([
    unit("zscope_b.prog.abap", ["REPORT zscope_b.", "INCLUDE zscope_top.", "DATA gv_count TYPE zcl_scope_types=>ty_count."]),
    unit("zscope_top.prog.abap", ["DATA gv_shared TYPE i."]),
  ], config, index)();
  assert.equal(second.issue, undefined);
  assert.equal(typeOf(second, "gv_count"), "IntegerType");
  assert.equal(typeOf(second, "gv_shared"), "IntegerType");
  assert.equal(second.registry.getObject("CLAS", "ZCL_SCOPE_TYPES"), parsedClass);
  assert.equal(second.registry.getObject("PROG", "ZSCOPE_A"), undefined);
});

test("another configuration or dictionary gets a registry of its own", () => {
  const index = dictionary();
  const units = [unit("zscope_c.prog.abap", ["REPORT zscope_c.", "DATA gv_count TYPE zcl_scope_types=>ty_count."])];
  const raw = Config.getDefault().get();
  const older = new Config(JSON.stringify({ ...raw, syntax: { ...raw.syntax, version: "v740sp08" } }));
  const first = lazyProgramScope(units, Config.getDefault(), index)();
  assert.notEqual(lazyProgramScope(units, older, index)().registry, first.registry);
  assert.notEqual(lazyProgramScope(units, Config.getDefault(), dictionary())().registry, first.registry);
});

test("a comment naming a superclass does not make a class void", () => {
  const index = dictionaryIndex([{
    filename: "zcl_scope_comment.clas.abap",
    source: [
      "* was inheriting from zcl_scope_gone once",
      "CLASS zcl_scope_comment DEFINITION PUBLIC.",
      "  PUBLIC SECTION.",
      "    TYPES ty_count TYPE i.",
      "ENDCLASS.",
      "CLASS zcl_scope_comment IMPLEMENTATION.",
      "ENDCLASS.",
    ].join("\n"),
  }, {
    // Its superclass is really missing, so it is still left out.
    filename: "zcl_scope_orphan.clas.abap",
    source: [
      "CLASS zcl_scope_orphan DEFINITION PUBLIC",
      "  INHERITING FROM zcl_scope_gone.",
      "  PUBLIC SECTION.",
      "    TYPES ty_count TYPE i.",
      "ENDCLASS.",
      "CLASS zcl_scope_orphan IMPLEMENTATION.",
      "ENDCLASS.",
    ].join("\n"),
  }]);
  const program = lazyProgramScope([unit("zscope_d.prog.abap", [
    "REPORT zscope_d.", "DATA gv_count TYPE zcl_scope_comment=>ty_count.", "DATA gv_orphan TYPE zcl_scope_orphan=>ty_count.",
  ])], Config.getDefault(), index)();
  assert.equal(typeOf(program, "gv_count"), "IntegerType");
  assert.equal(typeOf(program, "gv_orphan"), "VoidType");
});
