import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import path from "node:path";
import { convertProgram } from "../../build/src/api.js";
import { generatedSourceConfig, parseSource, readConfig } from "../../build/src/parser.js";
import { isMethodSafeLoop } from "../../build/src/passes/lower-statements.js";
import { syntaxErrors } from "../generated-syntax.mjs";
import { repositoryRoot } from "../repository.mjs";

// GGCONV-REG-023: global field symbols typed generically (TYPE data, any,
// STANDARD TABLE, ANY TABLE) were rejected outright, and one bound in a FORM
// and used in another had no binding to convert (GGCONV-E515). LOOP AT itab[]
// and LOOP AT <table> INTO <wa> were taken for implicit header-line loops
// although their targets are explicit (GGCONV-E516). See
// fixtures/REGRESSIONS.md; the generated behavior test runs the fixture.

const fixture = (name) => fs.readFile(path.join(repositoryRoot, "converter", "test", "fixtures", name), "utf8");
const errors = (result, ...codes) => result.diagnostics.filter((item) => codes.includes(item.code));
const method = (source, name) => new RegExp(`METHOD ${name.replace(/[~]/g, "\\~")}\\.[\\s\\S]*?ENDMETHOD\\.`).exec(source)?.[0] ?? "";

async function assertGeneratedParses(source, filename) {
  const config = generatedSourceConfig(await readConfig(path.join(repositoryRoot, "abaplint.jsonc")));
  assert.deepEqual(parseSource(source, filename, config).diagnostics, []);
}

async function convertFixture() {
  return convertProgram({
    source: await fixture("regression_field_symbols.prog.abap.txt"),
    filename: "zreg_field_symbols.prog.abap",
    transactionCode: "ZREGFSYM",
    resolveInclude: async (name) => ({
      zreg_field_symbols_top: await fixture("regression_field_symbols_top.incl.abap.txt"),
      zreg_field_symbols_forms: await fixture("regression_field_symbols_forms.incl.abap.txt"),
    }[name]),
  });
}

test("generic and LIKE LINE OF field symbols declared in an include are declared in the methods using them", async () => {
  const result = await convertFixture();
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202", "GGCONV-E205"), []);
  assert.deepEqual(result.reportIR.safeFieldSymbols, [
    "GS_PROD_ORD_LIST", "GT_ALV_DYN_TABLE", "GT_DYN_TABLE", "GT_ITAB", "GT_TABLE", "GV_ALV_LINE", "GV_LINE",
    "LS_PROD_ORD_PICK_LIST", "LT_DATA", "LT_TABLE", "LV_DATA", "LV_FIELD", "LV_LINE", "STRUC",
  ]);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  for (const declaration of [
    "FIELD-SYMBOLS <lv_data> TYPE data.",
    "FIELD-SYMBOLS <lv_field> TYPE any.",
    "FIELD-SYMBOLS <gt_itab> TYPE STANDARD TABLE.",
    "FIELD-SYMBOLS <gt_table> TYPE ANY TABLE.",
    "FIELD-SYMBOLS <gt_alv_dyn_table> TYPE STANDARD TABLE.",
    "FIELD-SYMBOLS <gs_prod_ord_list> LIKE LINE OF gt_prod_ord_list.",
    "FIELD-SYMBOLS <struc> TYPE any.",
    "FIELD-SYMBOLS <lt_data> TYPE any.",
  ]) assert.ok(start.includes(declaration), declaration);
  // Each method declares only the field symbols it uses.
  assert.doesNotMatch(start, /<gv_line>|<gt_dyn_table>|<gv_alv_line>/);
  assert.match(method(result.classSource, "form_show_dynamic"), /FIELD-SYMBOLS <gt_dyn_table> TYPE STANDARD TABLE\.\n\s+FIELD-SYMBOLS <gv_alv_line> TYPE any\./);
});

test("a global field symbol bound in one FORM and used in another keeps its binding in the class", async () => {
  const result = await convertFixture();
  const source = result.classSource;
  // Only the field symbols some method uses without binding them first.
  assert.deepEqual(Object.keys(result.reportIR.fieldSymbolReferences), ["GS_PROD_ORD_LIST", "GT_DYN_TABLE", "GV_LINE"]);
  assert.match(source, /DATA mr_ggconv_gt_dyn_table TYPE REF TO data\./);
  assert.doesNotMatch(source, /mr_ggconv_lv_field|mr_ggconv_gv_alv_line/);

  // The FORM binding it hands the binding over, and takes none first.
  const build = method(source, "form_build_dynamic");
  assert.match(build, /ASSIGN gr_table->\* TO <gt_dyn_table>\.\n\s+IF <gt_dyn_table> IS ASSIGNED\.\n\s+GET REFERENCE OF <gt_dyn_table> INTO mr_ggconv_gt_dyn_table\.\n\s+ENDIF\./);
  assert.doesNotMatch(build, /lv_ggconv_subrc/);

  // The FORM using it takes the binding over before its first statement,
  // keeping sy-subrc.
  assert.match(method(source, "form_fill_dynamic"), /DATA lv_ggconv_subrc TYPE sy-subrc\.\n\s+lv_ggconv_subrc = sy-subrc\.\n\s+IF mr_ggconv_gt_dyn_table IS BOUND\.\n\s+ASSIGN mr_ggconv_gt_dyn_table->\* TO <gt_dyn_table>\.\n\s+ELSE\.\n\s+UNASSIGN <gt_dyn_table>\.\n\s+ENDIF\.\n\s+IF mr_ggconv_gv_line IS BOUND\.[\s\S]*?sy-subrc = lv_ggconv_subrc\.\n\s+ASSIGN COMPONENT 'ID' OF STRUCTURE <gv_line> TO <lv_field>\./);

  // UNASSIGN drops the binding for every method.
  assert.match(method(source, "form_release_order"), /UNASSIGN <gs_prod_ord_list>\.\n\s+CLEAR mr_ggconv_gs_prod_ord_list\./);

  // The event takes the binding over again after a PERFORM that may change
  // it, and only after one.
  const start = method(source, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /form_bind_order\( io_session = io_session \)\.\n\s+lv_ggconv_subrc = sy-subrc\.\n\s+IF mr_ggconv_gs_prod_ord_list IS BOUND\./);
  assert.match(start, /form_release_order\( io_session = io_session \)\.\n\s+lv_ggconv_subrc = sy-subrc\./);
  assert.match(start, /form_pick_list\( io_session = io_session \)\.\n\s+form_dynamic_into\( io_session = io_session \)\./);
  assert.equal(start.match(/lv_ggconv_subrc = sy-subrc\./g).length, 3);

  // A local class reaches the binding through its owner.
  const helper = result.helperSources.map((item) => item.source).join("\n");
  assert.match(method(helper, "current_qty"), /ASSIGN mo_owner->mr_ggconv_gs_prod_ord_list->\* TO <gs_prod_ord_list>\.[\s\S]*rv_qty = <gs_prod_ord_list>-qty\./);
});

test("LOOP ... ASSIGNING hands each row's binding over inside the loop", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfs_loop_keep.",
      "DATA gt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "FIELD-SYMBOLS <gv_row> TYPE i.",
      "START-OF-SELECTION.",
      "  gt_rows = VALUE #( ( 1 ) ( 2 ) ).",
      "  PERFORM last.",
      "  WRITE <gv_row>.",
      "FORM last.",
      "  LOOP AT gt_rows[] ASSIGNING <gv_row>.",
      "  ENDLOOP.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zfs_loop_keep.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(method(result.classSource, "form_last"), /LOOP AT gt_rows\[\] ASSIGNING <gv_row>\.\n\s+IF <gv_row> IS ASSIGNED\.\n\s+GET REFERENCE OF <gv_row> INTO mr_ggconv_gv_row\.\n\s+ENDIF\.\n\s+ENDLOOP\./);
});

test("LOOP AT itab[] and LOOP AT <table> INTO <wa> keep their explicit targets", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfs_loops.",
      "TYPES: BEGIN OF ty_pick, id TYPE i, END OF ty_pick.",
      "START-OF-SELECTION.",
      "  PERFORM run.",
      "FORM run.",
      "  DATA lt_prod_ord_pick_list TYPE STANDARD TABLE OF ty_pick WITH DEFAULT KEY.",
      "  DATA lt_rows TYPE STANDARD TABLE OF string WITH DEFAULT KEY.",
      "  DATA lv_work TYPE string.",
      "  FIELD-SYMBOLS <ls_prod_ord_pick_list> LIKE LINE OF lt_prod_ord_pick_list.",
      "  FIELD-SYMBOLS: <lt_table> TYPE ANY TABLE,",
      "                 <lv_line> TYPE any.",
      "  LOOP AT lt_prod_ord_pick_list[] ASSIGNING <ls_prod_ord_pick_list>.",
      "    <ls_prod_ord_pick_list>-id = 1.",
      "  ENDLOOP.",
      "  LOOP AT lt_prod_ord_pick_list[] ASSIGNING <ls_prod_ord_pick_list>.",
      "    WRITE / <ls_prod_ord_pick_list>-id.",
      "  ENDLOOP.",
      "  ASSIGN lt_rows TO <lt_table>.",
      "  ASSIGN lv_work TO <lv_line>.",
      "  LOOP AT <lt_table> INTO <lv_line>.",
      "    WRITE / lv_work.",
      "  ENDLOOP.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zfs_loops.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202"), []);
  const form = method(result.classSource, "form_run");
  assert.equal(form.match(/LOOP AT lt_prod_ord_pick_list\[\] ASSIGNING <ls_prod_ord_pick_list>\./g).length, 2);
  assert.match(form, /LOOP AT <lt_table> INTO <lv_line>\.\n\s+lo_writer->write_field/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("a LOOP is method-safe when it names a target, whatever its table operand", () => {
  const loop = (text) => isMethodSafeLoop({ kind: "Loop", text });
  for (const text of [
    "LOOP AT lt_prod_ord_pick_list[] ASSIGNING <ls_prod_ord_pick_list>.",
    "LOOP AT lt_rows FROM gv_from ASSIGNING <ls_row>.",
    "LOOP AT lt_rows[] ASSIGNING <ls_row> WHERE id = 1.",
    "LOOP AT lt_rows[] INTO ls_row.",
    "LOOP AT lt_rows[] INTO DATA(ls_row).",
    "LOOP AT <lt_table> INTO <lv_line>.",
    "LOOP AT <lt_table> INTO <ls_line>-component.",
    "LOOP AT <lt_table>[] REFERENCE INTO lr_row.",
    "LOOP AT lo_model->mt_rows[] ASSIGNING FIELD-SYMBOL(<ls_row>).",
    "LOOP AT lt_rows[] TRANSPORTING NO FIELDS WHERE id = 1.",
  ]) assert.equal(loop(text), true, text);
  // Without a target the loop reads the header line.
  for (const text of [
    "LOOP AT lt_rows.",
    "LOOP AT lt_rows[].",
    "LOOP AT lt_rows WHERE id = 1.",
    "LOOP AT <lt_table>.",
    "LOOP AT SCREEN INTO screen.",
  ]) assert.equal(loop(text), false, text);
});

test("an explicit LOOP target after FROM keeps the starting index and row binding", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfs_loop_from.",
      "DATA gt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "DATA gv_from TYPE i VALUE 2.",
      "FIELD-SYMBOLS <row> TYPE i.",
      "START-OF-SELECTION.",
      "  LOOP AT gt_rows FROM gv_from ASSIGNING <row>.",
      "    <row> = <row> + 1.",
      "  ENDLOOP.",
    ].join("\n"),
    filename: "zfs_loop_from.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202"), []);
  assert.match(method(result.classSource, "zif_gg_report_v1~start_of_selection"),
    /LOOP AT gt_rows FROM gv_from ASSIGNING <row>\.[\s\S]*<row> = <row> \+ 1\.[\s\S]*ENDLOOP\./);
});

test("field symbols and loops with no class equivalent are still reported", async () => {
  // A STRUCTURE-typed field symbol has no class counterpart. An untyped one is
  // TYPE any, see GGCONV-REG-046.
  for (const [declaration, rejected] of [["FIELD-SYMBOLS <ls_row>.", false], ["FIELD-SYMBOLS <ls_row> STRUCTURE gs_row DEFAULT gs_row.", true]]) {
    const result = await convertProgram({
      source: `REPORT zfs_untyped.\nDATA gs_row TYPE i.\n${declaration}\nSTART-OF-SELECTION.\n  ASSIGN gs_row TO <ls_row>.\n  WRITE <ls_row>.`,
      filename: "zfs_untyped.prog.abap",
      mode: "partial",
    });
    assert.equal(errors(result, "GGCONV-E515").some((item) => item.message === "field-symbol declarations require method-local binding analysis"), rejected, declaration);
  }
  // An unknown runtime name is dispatched over the data objects visible in
  // the FORM, and its global field-symbol binding survives the call.
  const dynamic = await convertProgram({
    source: "REPORT zfs_dynamic.\nDATA gv_name TYPE string.\nFIELD-SYMBOLS <gv_any> TYPE any.\nSTART-OF-SELECTION.\n  PERFORM bind.\n  WRITE <gv_any>.\nFORM bind.\n  ASSIGN (gv_name) TO <gv_any>.\nENDFORM.",
    filename: "zfs_dynamic.prog.abap",
    mode: "partial",
  });
  assert.equal(errors(dynamic, "GGCONV-E515").some((item) => item.construct.startsWith("ASSIGN (gv_name)")), false);
  assert.ok(dynamic.reportIR.statements.find((item) => item.text.trim().startsWith("ASSIGN (gv_name)"))?.dynamicAssignTargets?.length);
  assert.equal(errors(dynamic, "GGCONV-E515").some((item) => item.construct.startsWith("FIELD-SYMBOLS <gv_any>")), false);
  assert.ok(dynamic.reportIR.fieldSymbolReferences.GV_ANY);
  // A loop over a table without a header line, and without a target.
  const implicit = await convertProgram({
    source: "REPORT zfs_implicit.\nDATA lt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.\nSTART-OF-SELECTION.\n  LOOP AT lt_rows[].\n  ENDLOOP.",
    filename: "zfs_implicit.prog.abap",
    mode: "partial",
  });
  assert.ok(errors(implicit, "GGCONV-E516").some((item) => item.message.includes("implicit-header-table LOOP")));
});

test("dynamic ASSIGNs with known string targets keep local and global binding state", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_static.prog.abap.txt"),
    filename: "zreg_fs_runtime.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202", "GGCONV-E205"), []);
  assert.deepEqual(result.reportIR.statements.filter((item) => item.resolvedAssignSource)
    .map((item) => [item.text.trim(), item.resolvedAssignSource]), [
    ["ASSIGN (gv_target) TO <gv_alias>.", "gv_global"],
    ["ASSIGN (gc_local_target) TO <item>.", "lv_local"],
  ]);
  // The global symbol hands the reference from the FORM back to its caller;
  // unassigning it clears that stored reference before the next check.
  assert.match(method(result.classSource, "form_bind_global"), /ASSIGN gv_global TO <gv_alias>\.\n\s+sy-subrc = 0\.\n\s+IF <gv_alias> IS ASSIGNED\.\n\s+GET REFERENCE OF <gv_alias> INTO mr_ggconv_gv_alias\./);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /form_bind_global\( io_session = io_session \)\.[\s\S]*IF mr_ggconv_gv_alias IS BOUND\.[\s\S]*ASSIGN mr_ggconv_gv_alias->\* TO <gv_alias>\./);
  assert.match(start, /UNASSIGN <gv_alias>\.\n\s+CLEAR mr_ggconv_gv_alias\./);

  const local = method(result.classSource, "form_local_scope");
  assert.match(local, /FIELD-SYMBOLS <item> TYPE any\./);
  assert.match(local, /ASSIGN lv_local TO <item>\./);
  assert.match(local, /UNASSIGN <item>\.[\s\S]*IF <item> IS ASSIGNED\./);
  assert.match(local, /ASSIGN lv_local TO FIELD-SYMBOL\(<inline_item>\)\./);
  assert.match(local, /UNASSIGN <inline_item>\.[\s\S]*IF <inline_item> IS ASSIGNED\./);
  await assertGeneratedParses(result.classSource, "zreg_fs_runtime.clas.abap");
});

test("component and table-body dynamic ASSIGNs resolve in local procedure scope", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_targets.prog.abap.txt"),
    filename: "zreg_fs_targets.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202", "GGCONV-E205"), []);
  const assigns = result.reportIR.statements.filter((item) => item.kind === "Assign");
  assert.deepEqual(assigns.map((item) => item.resolvedAssignSource), [undefined, "ls_row-comp_a", undefined, undefined, "so_filter[]"]);
  assert.deepEqual(assigns[0].dynamicAssignTargets.map((item) => item.name), ["LS_ROW-COMP_A"]);
  assert.deepEqual(assigns[2].dynamicAssignTargets.map((item) => item.name), [
    "GS_OPTIONS-COMP_A", "GS_OPTIONS-COMP_B",
  ]);
  assert.deepEqual(assigns[3].dynamicAssignTargets, assigns[2].dynamicAssignTargets);
  const form = method(result.classSource, "form_bind_targets");
  assert.match(form, /ASSIGN ls_row-comp_a TO <component_fs>\./);
  assert.match(form, /DATA\(lv_ggconv_asgn_\d+\) = to_upper\( name \)\.[\s\S]*?WHEN 'GS_OPTIONS-COMP_B'\.[\s\S]*?ASSIGN gs_options-comp_b TO <component_fs>\.[\s\S]*?WHEN OTHERS\.[\s\S]*?sy-subrc = 4\./);
  assert.match(form, /ASSIGN (?:mv_)?so_filter\[\] TO <table_fs>\./);
  assert.match(form, /FIELD-SYMBOLS <component_fs> TYPE any\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
  const helper = result.helperSources.map((item) => item.source).join("\n");
  assert.match(method(helper, "bind"), /DATA\(lv_ggconv_asgn_\d+\) = to_upper\( name \)\.[\s\S]*?WHEN 'LS_ROW-COMP_A'\.[\s\S]*?ASSIGN ls_row-comp_a TO <method_fs>\./);
  await assertGeneratedParses(result.classSource, "zreg_fs_targets.clas.abap");
  for (const helperSource of result.helperSources) await assertGeneratedParses(helperSource.source, `${helperSource.className}.clas.abap`);
});

test("bounded dynamic ASSIGN handles concatenation, typed field-symbol roots, FORM arguments and table bodies", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_bounded.prog.abap.txt"),
    filename: "zreg_dynamic_assign_bounded.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202", "GGCONV-E205"), []);
  const assigns = result.reportIR.statements.filter((item) => item.kind === "Assign");
  assert.deepEqual(assigns.map((item) => item.resolvedAssignSource ?? item.dynamicAssignTargets?.map((target) => target.name)), [
    ["GS_ROW-COMPONENT_A", "GS_ROW-COMPONENT_B"],
    ["GS_ROW-COMPONENT_A", "GS_ROW-COMPONENT_B"],
    ["GS_ROW-COMPONENT_A", "GS_ROW-COMPONENT_B"],
    ["GS_ROW-COMPONENT_A", "GS_ROW-COMPONENT_B"],
    undefined,
    ["<ROW>-COMPONENT_A", "<ROW>-COMPONENT_B"],
    "gt_rows[]",
    "gt_rows[]",
    ["GS_ROW-COMPONENT_A", "GS_ROW-COMPONENT_B"],
  ]);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /WHEN 'GS_ROW-COMPONENT_A'\.[\s\S]*ASSIGN gs_row-component_a TO <value>\.[\s\S]*sy-subrc = 0\./);
  assert.match(start, /WHEN OTHERS\.[\s\S]*sy-subrc = 4\./);
  assert.match(start, /IF sy-subrc = 4 AND <value> IS ASSIGNED\.[\s\S]*<value> = 'previous-binding'\./);
  const firstDynamicCase = start.match(/DATA\(lv_ggconv_asgn_\d+\) = to_upper\( lv_name \)\.[\s\S]*?ENDCASE\./)?.[0] ?? "";
  assert.doesNotMatch(firstDynamicCase, /WHEN OTHERS\.[\s\S]*UNASSIGN <value>/);
  assert.match(start, /WHEN OTHERS\.[\s\S]*UNASSIGN <value>\.[\s\S]*sy-subrc = 4\./);
  assert.match(start, /IF <row> IS ASSIGNED\.[\s\S]*ASSIGN <row>-component_a TO <value>\.[\s\S]*sy-subrc = 0\.[\s\S]*ELSE\.[\s\S]*sy-subrc = 4\./);
  assert.match(start, /ASSIGN gt_rows\[\] TO <table>\.[\s\S]*sy-subrc = 0\./);
  assert.match(method(result.classSource, "form_bind_by_name"), /FIELD-SYMBOLS <table> TYPE ANY TABLE\.[\s\S]*ASSIGN gt_rows\[\] TO <table>\.[\s\S]*sy-subrc = 0\./);
  assert.match(method(result.classSource, "form_bind_from_calls"), /WHEN 'GS_ROW-COMPONENT_A'\.[\s\S]*ASSIGN gs_row-component_a TO <value>\.[\s\S]*WHEN 'GS_ROW-COMPONENT_B'\.[\s\S]*ASSIGN gs_row-component_b TO <value>\./);
  await assertGeneratedParses(result.classSource, "zreg_dynamic_assign_bounded.clas.abap");
});

// ABAP's ASSIGN of a name no data object visible there has fails with
// sy-subrc 4 and leaves the field symbol as it was; it is no runtime error.
test("runtime dynamic ASSIGN dispatches visible objects and an undeclared literal name fails as in ABAP", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_unresolved.prog.abap.txt"),
    filename: "zreg_fs_unresolved.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(result.diagnostics.filter((item) => item.severity === "error"), []);
  assert.equal(result.supported, true);
  const runtime = result.reportIR.statements.find((item) => item.text.trim().startsWith("ASSIGN (gv_target)"));
  assert.ok(runtime?.dynamicAssignTargets?.some((target) => target.name === "GV_TARGET"));
  const literal = result.reportIR.statements.find((item) => item.text.trim().startsWith("ASSIGN ('GV_NOT_DECLARED')"));
  assert.deepEqual(literal?.dynamicAssignTargets, []);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /DATA\(lv_ggconv_asgn_\d+\) = to_upper\( gv_target \)\.[\s\S]*?WHEN 'GV_TARGET'\.[\s\S]*?ASSIGN gv_target TO <item>\.[\s\S]*?WHEN OTHERS\.[\s\S]*?sy-subrc = 4\./);
  assert.match(start, /ENDCASE\.\n(\s*)IF <item> IS ASSIGNED\.[\s\S]*?ENDIF\.\n\1sy-subrc = 4\.\n\1IF <missing> IS ASSIGNED\./);
  assert.doesNotMatch(result.classSource, /GV_NOT_DECLARED|to_upper\( 'GV_NOT/i);
  await assertGeneratedParses(result.classSource, "zreg_fs_unresolved.clas.abap");
});

test("dynamic ASSIGN handles component paths, runtime object names, selection tables, and field-symbol rows", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zreg_dynamic_assign_runtime.",
      "TYPES: BEGIN OF ty_column, long_label TYPE string, short_label TYPE string, END OF ty_column.",
      "TYPES ty_string_table TYPE STANDARD TABLE OF string WITH DEFAULT KEY.",
      "TYPES: BEGIN OF ty_selection, scalar TYPE string, rows TYPE ty_string_table, END OF ty_selection.",
      "TYPES: BEGIN OF ty_item, name TYPE string, END OF ty_item.",
      "TYPES: BEGIN OF ty_row, component_name TYPE string, label_a TYPE string, label_b TYPE string, END OF ty_row.",
      "DATA ls_column TYPE ty_column.",
      "DATA gs_selection TYPE ty_selection.",
      "DATA item TYPE ty_item.",
      "DATA row_data TYPE ty_row.",
      "DATA lv_data TYPE string.",
      "DATA gt_data TYPE ty_string_table.",
      "DATA lv_name TYPE string.",
      "PARAMETERS object_name TYPE string.",
      "SELECT-OPTIONS s_first FOR lv_data.",
      "SELECT-OPTIONS s_second FOR lv_data.",
      "FIELD-SYMBOLS <value> TYPE any.",
      "FIELD-SYMBOLS <table> TYPE any table.",
      "FIELD-SYMBOLS <range> TYPE any table.",
      "FIELD-SYMBOLS <row> TYPE ty_row.",
      "START-OF-SELECTION.",
      "  lv_name = 'LS_COLUMN-LONG_LABEL'.",
      "  ASSIGN (lv_name) TO <value>.",
      "  IF <value> IS INITIAL.",
      "    lv_name = 'LS_COLUMN-SHORT_LABEL'.",
      "    ASSIGN (lv_name) TO <value>.",
      "  ENDIF.",
      "  ASSIGN (object_name) TO <table>.",
      "  ASSIGN ('S_FIRST[]') TO <range>.",
      "  ASSIGN ('S_SECOND[]') TO <range>.",
      "  item-name = 'SCALAR'.",
      "  lv_name = 'GS_SELECTION-' && item-name.",
      "  ASSIGN (lv_name) TO <value>.",
      "  item-name = 'ROWS'.",
      "  lv_name = 'GS_SELECTION-' && item-name.",
      "  ASSIGN (lv_name) TO <table>.",
      "  ASSIGN row_data TO <row>.",
      "  <row>-component_name = 'LABEL_A'.",
      "  lv_name = '<ROW>-' && <row>-component_name.",
      "  ASSIGN (lv_name) TO <value>.",
    ].join("\n"),
    filename: "zreg_dynamic_assign_runtime.prog.abap",
  });

  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E515", "GGCONV-E516", "GGCONV-E202", "GGCONV-E205"), []);
  const assigns = result.reportIR.statements.filter((item) => item.kind === "Assign");
  assert.deepEqual(assigns.slice(0, 2).map((item) => item.resolvedAssignSource), ["ls_column-long_label", "ls_column-short_label"]);
  const runtimeTargets = new Set(assigns[2].dynamicAssignTargets?.map((target) => target.name));
  assert.ok(runtimeTargets.has("GT_DATA[]"));
  assert.ok(runtimeTargets.has("S_FIRST[]"));
  assert.ok(runtimeTargets.has("GS_SELECTION-ROWS"));
  assert.deepEqual(assigns.slice(3, 5).map((item) => item.resolvedAssignSource), ["s_first[]", "s_second[]"]);
  assert.deepEqual(assigns[5].dynamicAssignTargets?.map((target) => target.name), ["GS_SELECTION-SCALAR", "GS_SELECTION-ROWS", "GS_SELECTION-ROWS[]"]);
  assert.deepEqual(assigns[6].dynamicAssignTargets?.map((target) => target.name), ["GS_SELECTION-ROWS", "GS_SELECTION-ROWS[]"]);
  assert.deepEqual(assigns[8].dynamicAssignTargets?.map((target) => target.name), ["<ROW>-COMPONENT_NAME", "<ROW>-LABEL_A", "<ROW>-LABEL_B"]);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /DATA\(lv_ggconv_asgn_\d+\) = to_upper\( mv_object_name \)\.[\s\S]*?WHEN 'GT_DATA\[\]'\.[\s\S]*?ASSIGN gt_data\[\] TO <table>\./);
  assert.match(start, /WHEN 'GS_SELECTION-ROWS'\.[\s\S]*?ASSIGN gs_selection-rows TO <table>\./);
  assert.doesNotMatch(start, /WHEN 'GS_SELECTION-SCALAR'\.[\s\S]*?ASSIGN gs_selection-scalar TO <table>\./);
  assert.match(start, /WHEN '<ROW>-LABEL_A'\.[\s\S]*?ASSIGN <row>-label_a TO <value>\./);
  await assertGeneratedParses(result.classSource, "zreg_dynamic_assign_runtime.clas.abap");
});

// GGCONV-REG-056: valid dynamic ASSIGNs reported as GGCONV-E515.
const strictErrors = (result) => result.diagnostics.filter((item) => item.severity === "error");

test("a runtime name dispatches over the tables a table field symbol accepts, however many components are visible", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_table_candidates.prog.abap.txt"),
    filename: "zreg_assign_tables.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(strictErrors(result), []);
  const display = method(result.classSource, "form_display");
  assert.match(display, /DATA\(lv_ggconv_asgn_1\) = to_upper\( iv_table \)\.[\s\S]*WHEN 'GT_ITEMS'\.\s*ASSIGN gt_items TO <lt_any>\.\s*sy-subrc = 0\.[\s\S]*WHEN OTHERS\.\s*sy-subrc = 4\.\s*ENDCASE\./);
  // The 576 components of the work areas cannot be assigned to a table.
  assert.doesNotMatch(display, /GS_AREA/i);
  await assertGeneratedParses(result.classSource, "zreg_assign_tables.clas.abap");
});

test("a literal name no data object visible there has fails the ASSIGN as in ABAP", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_undeclared_name.prog.abap.txt"),
    filename: "zreg_assign_undeclared.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(strictErrors(result), []);
  const apply = method(result.classSource, "form_apply_profile");
  assert.match(apply, /WHEN 'S_CUST'\.[\s\S]*?UNASSIGN <lt_option>\.\s*sy-subrc = 4\.\s*CHECK <lt_option> IS ASSIGNED\./);
  assert.doesNotMatch(apply, /S_CUST\[\]/);
  await assertGeneratedParses(result.classSource, "zreg_assign_undeclared.clas.abap");
});

test("an undeclared literal name stays a diagnostic where the type analysis stopped early", async () => {
  const source = (await fixture("regression_dynamic_assign_undeclared_name.prog.abap.txt"))
    .replace(/^REPORT zreg_assign_undeclared\./m, "REPORT zreg_assign_undeclared.\n\nCLASS lcx_error DEFINITION INHERITING FROM zcl_gg_missing_base.\nENDCLASS.");
  const result = await convertProgram({ source, filename: "zreg_assign_undeclared.prog.abap", mode: "strict" });
  const unresolved = errors(result, "GGCONV-E515").find((item) => item.construct.startsWith("ASSIGN ('S_CUST[]')"));
  assert.ok(unresolved, "the scope after the broken class is missing, so S_CUST may be declared");
  assert.match(unresolved.message, /type analysis of the program stopped at zreg_assign_undeclared\.prog\.abap:3: Super class "zcl_gg_missing_base" not found/);
  assert.equal(result.reportIR.statements.find((item) => item.text.trim().startsWith("ASSIGN ('S_CUST[]')"))?.dynamicAssignTargets, undefined);
  assert.doesNotMatch(method(result.classSource ?? "", "form_apply_profile"), /sy-subrc = 4\.\s*CHECK/);
});

test("a declaration between building the name and the ASSIGN keeps the name's structure", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynamic_assign_declaration_between.prog.abap.txt"),
    filename: "zreg_assign_decl_between.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(strictErrors(result), []);
  const icons = method(result.classSource, "form_set_icons");
  assert.match(icons, /WHEN '<LS_ROW>-ROUTINE'\.\s*IF <ls_row> IS ASSIGNED\.\s*ASSIGN <ls_row>-routine TO <lv_icon>\.\s*sy-subrc = 0\.\s*ELSE\.\s*sy-subrc = 4\.\s*ENDIF\./);
  assert.match(icons, /WHEN '<LS_ROW>-CHK_B'\.\s*IF <ls_row> IS ASSIGNED\.\s*ASSIGN <ls_row>-chk_b TO <lv_icon>\./);
  assert.doesNotMatch(icons, /GS_AREA/i);
  await assertGeneratedParses(result.classSource, "zreg_assign_decl_between.clas.abap");
});

test("a component of a data object typed by an object the converter was not given is assigned statically", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zreg_assign_void.",
      "TYPE-POOLS zgg01.",
      "START-OF-SELECTION.",
      "  PERFORM header_text.",
      "FORM header_text.",
      "  STATICS ls_col TYPE zgg01_column.",
      "  DATA lv_name TYPE c LENGTH 40.",
      "  FIELD-SYMBOLS <lv_text>.",
      "  lv_name = 'LS_COL-TEXT_LONG'.",
      "  ASSIGN (lv_name) TO <lv_text>.",
      "  WRITE / <lv_text>.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zreg_assign_void.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(strictErrors(result), []);
  assert.match(method(result.classSource, "form_header_text"), /ASSIGN ls_col-text_long TO <lv_text>\.\s*sy-subrc = 0\./);
});

// GGCONV-REG-059: a dynamic ASSIGN got static branches for data objects that
// do not fit the field symbol's type, a syntax error in the class.
const TYPED_ROW = [
  "TYPES: BEGIN OF ty_row,",
  "         id      TYPE i,",
  "         code    TYPE c LENGTH 2,",
  "         created TYPE d,",
  "         field   TYPE c LENGTH 30,",
  "         check_a TYPE c LENGTH 4,",
  "         check_b TYPE c LENGTH 4,",
  "       END OF ty_row.",
  // abaplint does not parse FIELD-SYMBOLS <fs> TYPE c LENGTH 4.
  "TYPES ty_c4 TYPE c LENGTH 4.",
];
const convertTyped = (lines) => convertProgram({
  source: ["REPORT zassign_typed.", ...TYPED_ROW, ...lines].join("\n"), filename: "zassign_typed.prog.abap", mode: "strict",
});
// A global row, a name built from it, and one ASSIGN per field symbol type.
const convertAssigns = (types, name = "'GS_ROW-' && gs_row-field", declarations = [], addition = "") => convertTyped([
  "TYPES ty_x2 TYPE x LENGTH 2.", ...declarations,
  "DATA gs_row TYPE ty_row.", "DATA gv_name TYPE string.",
  "START-OF-SELECTION.",
  ...types.map((type, index) => `  FIELD-SYMBOLS <fs${index}> TYPE ${type}.`),
  ...types.flatMap((_, index) => [`  gv_name = ${name}.`, `  ASSIGN (gv_name) TO <fs${index}>${addition}.`, "  WRITE / sy-subrc."]),
]);
const assignTargets = (result) => result.reportIR.statements.filter((item) => item.kind === "Assign" && item.text.includes("("))
  .map((item) => item.resolvedAssignSource ?? item.dynamicAssignTargets?.map((target) => target.name.replace("GS_ROW-", "")));
const assertSyntax = async (result) => {
  assert.deepEqual(strictErrors(result), []);
  assert.deepEqual(await syntaxErrors([{ name: result.reportIR.targetClassName.toLowerCase(), source: result.classSource }]), []);
};

test("the syntax check of generated classes reports an ASSIGN that does not fit", async () => {
  const source = (type) => ["CLASS zcl_assign_probe DEFINITION PUBLIC.", "  PUBLIC SECTION.", "    METHODS run.", "ENDCLASS.",
    "CLASS zcl_assign_probe IMPLEMENTATION.", "  METHOD run.", "    TYPES ty_c4 TYPE c LENGTH 4.", `    DATA lv_source TYPE ${type}.`,
    "    FIELD-SYMBOLS <fs> TYPE ty_c4.", "    ASSIGN lv_source TO <fs>.", "  ENDMETHOD.", "ENDCLASS."].join("\n");
  assert.match((await syntaxErrors([{ name: "zcl_assign_probe", source: source("i") }])).join(), /does not fit the type/);
  assert.deepEqual(await syntaxErrors([{ name: "zcl_assign_probe", source: source("ty_c4") }]), []);
});

test("a dynamic ASSIGN gets branches only for components that fit the field symbol's elementary type", async () => {
  const result = await convertTyped([
    "DATA gt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.",
    "START-OF-SELECTION.",
    "  PERFORM run.",
    "FORM run.",
    "  DATA lv_name TYPE string.",
    "  FIELD-SYMBOLS <ls_row> TYPE ty_row.",
    "  FIELD-SYMBOLS <lv_status> TYPE ty_c4.",
    "  LOOP AT gt_rows ASSIGNING <ls_row>.",
    "    lv_name = '<ls_row>-' && <ls_row>-field.",
    "    ASSIGN (lv_name) TO <lv_status>.",
    "    IF sy-subrc <> 0.",
    "      WRITE / 'not found'.",
    "    ENDIF.",
    "  ENDLOOP.",
    "ENDFORM.",
  ]);
  assert.deepEqual(assignTargets(result), [["<LS_ROW>-CHECK_A", "<LS_ROW>-CHECK_B"]]);
  const run = method(result.classSource, "form_run");
  assert.deepEqual([...run.matchAll(/WHEN '([^']+)'/g)].map((match) => match[1]), ["<LS_ROW>-CHECK_A", "<LS_ROW>-CHECK_B"]);
  assert.match(run, /WHEN OTHERS\.\s*sy-subrc = 4\./);
  await assertSyntax(result);
});

test("generic field symbols keep the targets they allow", async () => {
  const result = await convertAssigns(["any", "c", "csequence", "numeric", "clike", "simple"]);
  const all = ["ID", "CODE", "CREATED", "FIELD", "CHECK_A", "CHECK_B"];
  const characters = ["CODE", "FIELD", "CHECK_A", "CHECK_B"];
  assert.deepEqual(assignTargets(result), [all, characters, characters, ["ID"], all.slice(1), all]);
  await assertSyntax(result);
});

test("structures fit by their component types, and never an elementary or generic elementary field symbol", async () => {
  const result = await convertAssigns(["ty_same", "ty_other", "ty_c4", "csequence", "clike", "any"], "'GS_OUTER-' && gs_row-field", [
    "TYPES: BEGIN OF ty_same, a TYPE i, b TYPE c LENGTH 3, END OF ty_same.",
    "TYPES: BEGIN OF ty_other, a TYPE i, b TYPE c LENGTH 5, END OF ty_other.",
    "TYPES: BEGIN OF ty_inner, x TYPE i, y TYPE c LENGTH 3, END OF ty_inner.",
    "TYPES: BEGIN OF ty_outer, inner TYPE ty_inner, END OF ty_outer.",
    "DATA gs_outer TYPE ty_outer.",
  ]);
  const [inner, x, y] = ["GS_OUTER-INNER", "GS_OUTER-INNER-X", "GS_OUTER-INNER-Y"];
  assert.deepEqual(assignTargets(result), [[inner], [], [], [y], [y], [inner, x, y]]);
  await assertSyntax(result);
});

test("a component of an unknown type is still a target of a typed field symbol", async () => {
  const result = await convertAssigns(["ty_c4"], "'GS_OPEN-' && gs_row-field", [
    "TYPES: BEGIN OF ty_open, id TYPE i, open TYPE zgg_not_given, END OF ty_open.",
    "DATA gs_open TYPE ty_open.",
  ]);
  assert.deepEqual(strictErrors(result), []);
  assert.deepEqual(assignTargets(result), [["GS_OPEN-OPEN"]]);
});

test("a known name of a data object that does not fit takes the failure path", async () => {
  const result = await convertAssigns(["ty_c4", "i"], "'GS_ROW-ID'");
  assert.deepEqual(assignTargets(result), [[], "gs_row-id"]);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.doesNotMatch(start, /TO <fs0>/);
  assert.match(start, /sy-subrc = 4\./);
  await assertSyntax(result);
});

test("a FORM argument naming a data object that does not fit gets no branch", async () => {
  const form = (calls) => convertTyped([
    "DATA gs_row TYPE ty_row.",
    "START-OF-SELECTION.",
    ...calls.map((name) => `  PERFORM bind USING '${name}'.`),
    "FORM bind USING iv_name TYPE string.",
    "  FIELD-SYMBOLS <fs> TYPE ty_c4.",
    "  ASSIGN (iv_name) TO <fs>.",
    "  WRITE / sy-subrc.",
    "ENDFORM.",
  ]);
  const mixed = await form(["GS_ROW-ID", "GS_ROW-CHECK_A"]);
  assert.deepEqual(assignTargets(mixed), [["CHECK_A"]]);
  const none = await form(["GS_ROW-ID", "GS_ROW-CODE"]);
  assert.deepEqual(assignTargets(none), [[]]);
  assert.deepEqual([...strictErrors(mixed), ...strictErrors(none)], []);
});

test("a dynamic ASSIGN ... CASTING takes any target and keeps the addition in its branches", async () => {
  const result = await convertAssigns(["ty_x2"], undefined, [], " CASTING");
  assert.deepEqual(assignTargets(result), [["ID", "CODE", "CREATED", "FIELD", "CHECK_A", "CHECK_B"]]);
  assert.match(result.classSource, /WHEN 'GS_ROW-CODE'\.\s*ASSIGN gs_row-code TO <fs0> CASTING\.\s*sy-subrc = 0\./);
  await assertSyntax(result);
});
