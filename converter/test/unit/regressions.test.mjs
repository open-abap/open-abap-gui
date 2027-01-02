import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { convertProgram, undeclaredFieldSymbols } from "../../build/src/api.js";
import { repositoryRoot } from "../repository.mjs";

const fixture = (name) => fs.readFile(path.join(repositoryRoot, "converter", "test", "fixtures", name), "utf8");

test("regression fixture keeps nested continuation branch context", async () => {
  const result = await convertProgram({
    source: await fixture("regression_nested_continuation.abap.txt"),
    filename: "regression_nested_continuation.prog.abap",
    transactionCode: "ZREGNEST",
  });
  assert.equal(result.supported, true);
  assert.equal(result.diagnostics.some((item) => item.code === "GGCONV-W402"), false);
  const start = result.classSource.match(/METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*?ENDMETHOD\./)?.[0] ?? "";
  const resume = result.classSource.match(/METHOD zif_gg_resumable_v1~resume\.[\s\S]*?ENDMETHOD\./)?.[0] ?? "";
  // The ELSE branch runs when gv_value <> 0, so it stays in the event; only
  // the path taken after the suspension leaves it out.
  assert.match(start, /sibling branch/);
  assert.match(start, /after conditional/);
  assert.match(resume, /after conditional/);
  assert.doesNotMatch(resume, /sibling branch/);
});

test("regression fixture keeps report-only loop legality explicit", async () => {
  const result = await convertProgram({
    source: await fixture("regression_implicit_loop.abap.txt"),
    filename: "regression_implicit_loop.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E516" && item.message.includes("implicit-header-table LOOP")));
  assert.match(result.classSource, /TODO GGCONV-E501/);
});

test("regression fixture keeps row-typed field symbols bound by LOOP and READ TABLE", async () => {
  const result = await convertProgram({
    source: await fixture("regression_field_symbol_row.abap.txt"),
    filename: "regression_field_symbol_row.prog.abap",
    transactionCode: "ZREGFSROW",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(result.reportIR.safeFieldSymbols, ["LS_FOUND", "LS_PACKAGE"]);
  // Both the declarations and the statements that use them are emitted.
  assert.match(result.classSource, /FIELD-SYMBOLS <ls_package> LIKE LINE OF gt_packages\./);
  assert.match(result.classSource, /FIELD-SYMBOLS <ls_found> TYPE LINE OF gt_packages\./);
  assert.match(result.classSource, /LOOP AT gt_packages ASSIGNING <ls_package>\./);
  assert.match(result.classSource, /READ TABLE gt_packages ASSIGNING <ls_found> INDEX 1\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("regression fixture lowers runtime ASSIGN over visible names and retains field-symbol uses", async () => {
  const result = await convertProgram({
    source: await fixture("regression_field_symbol_dynamic.abap.txt"),
    filename: "regression_field_symbol_dynamic.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, true);
  assert.equal(result.diagnostics.some((item) => item.code === "GGCONV-E515"), false);
  assert.deepEqual(result.reportIR.safeFieldSymbols, ["LV_PARAMETERS"]);
  // The runtime name dispatches only to objects visible in this scope. The
  // undeclared GS_CONTEXT name takes the failed-ASSIGN branch at runtime.
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E205"));
  assert.match(result.classSource, /FIELD-SYMBOLS <lv_parameters> TYPE string\./);
  assert.match(result.classSource, /CASE lv_ggconv_asgn_\d+\.[\s\S]*?WHEN OTHERS\.[\s\S]*?sy-subrc = 4\.[\s\S]*?ENDCASE\./);
  assert.match(result.classSource, /gv_text = <lv_parameters>\./);
  assert.match(result.classSource, /CLEAR <lv_parameters>\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E515/);
});

test("the post-emit gate reports field symbols used without a declaration", () => {
  // The shape the parser validation behind GGCONV-E202 accepts but activation
  // rejects: a surviving use whose declaration was dropped.
  assert.deepEqual(undeclaredFieldSymbols([
    "CLASS zcl_gap IMPLEMENTATION.",
    "  METHOD run.",
    "* FIELD-SYMBOLS <lv_commented> TYPE string.",
    "    LOOP AT gt_rows ASSIGNING <ls_row>.",
    "      WRITE <lv_commented>.",
    "    ENDLOOP.",
    "  ENDMETHOD.",
    "ENDCLASS.",
  ].join("\n")), [["LS_ROW", 4], ["LV_COMMENTED", 5]]);

  // Declared inline, in a chain that wraps, and inside a literal.
  assert.deepEqual(undeclaredFieldSymbols([
    "METHOD run.",
    "  FIELD-SYMBOLS: <ls_a> TYPE ty_row,",
    "                 <ls_b> TYPE ty_row.",
    "  LOOP AT gt_rows ASSIGNING FIELD-SYMBOL(<ls_c>).",
    "    lv_html = '<b> markup </b>'.",
    "    lv_x = <ls_a>-id + <ls_b>-id + <ls_c>-id.",
    "  ENDLOOP.",
    "ENDMETHOD.",
  ].join("\n")), []);
});

test("resolves abapGit repository-layout includes without a custom resolver", async () => {
  const repository = path.join(repositoryRoot, "converter", "test", "fixtures", "repository");
  const main = path.join(repository, "src", "zrepo_main.prog.abap");
  // `<name>.prog.abap` beside the parent is how abapGit serialises an INCLUDE
  // program; the second one only resolves through the search path.
  const result = await convertProgram({
    source: await fs.readFile(main, "utf8"),
    filename: main,
    includePaths: [path.join(repository, "shared")],
    transactionCode: "ZREPOMAIN",
  });
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E102"), JSON.stringify(result.diagnostics));
  assert.equal(result.supported, true);
  assert.match(result.classSource, /local include/);
  assert.match(result.classSource, /shared include/);

  const withoutSearchPath = await convertProgram({
    source: await fs.readFile(main, "utf8"),
    filename: main,
    transactionCode: "ZREPOMAIN",
    mode: "partial",
  });
  const unresolved = withoutSearchPath.diagnostics.filter((item) => item.code === "GGCONV-E102");
  assert.equal(unresolved.length, 1);
  assert.match(unresolved[0].message, /zrepo_shared_f02/);
});

test("source hash does not depend on where an include was found", async () => {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-include-hash-"));
  try {
    const convertFrom = async (folder, include) => {
      await fs.mkdir(path.join(root, folder), { recursive: true });
      await fs.writeFile(path.join(root, folder, "zhash_top.prog.abap"), include);
      const result = await convertProgram({
        source: "REPORT zhash.\nINCLUDE zhash_top.\nSTART-OF-SELECTION.\nWRITE gv_text.\n",
        filename: "src/zhash.prog.abap",
        includePaths: [path.join(root, folder)],
      });
      assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E102"), JSON.stringify(result.diagnostics));
      return result.manifest.sourceHash;
    };
    const include = "DATA gv_text TYPE string VALUE 'x'.\n";
    const first = await convertFrom("checkout-a", include);
    assert.equal(await convertFrom(path.join("elsewhere", "checkout-b"), include), first);
    assert.notEqual(await convertFrom("checkout-c", "DATA gv_text TYPE string VALUE 'y'.\n"), first);
  } finally {
    await fs.rm(root, { recursive: true, force: true });
  }
});

// SCREEN-INVISIBLE masks the content of a field that stays on the screen and is
// the only way a classic report models a password entry; SCREEN-ACTIVE = 0 is
// what removes a field. The dynpro branch used to map INVISIBLE onto no_display,
// which hid the field instead of masking it.
test("regression fixture maps SCREEN-INVISIBLE to password in dynpro modules", async () => {
  const result = await convertProgram({
    source: await fixture("regression_screen_invisible.prog.abap.txt"),
    filename: "regression_screen_invisible.prog.abap",
    transactionCode: "ZREGINVIS",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Invisible", elements: [{ kind: "output", name: "GV_COUNTER" }] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }] }],
    },
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /<ls_state>-password = abap_true\./);
  assert.match(result.classSource, /<ls_state>-visible = abap_false\./);
  assert.doesNotMatch(result.classSource, /no_display/);
});

// SCREEN is a program global: a FORM performed from AT SELECTION-SCREEN OUTPUT
// or a PBO module loops over the same table as the event. The FORM's method
// has no ct_states parameter, so LOOP AT SCREEN used to reference an undefined
// ct_states there.
test("regression fixture lets a FORM performed from AT SELECTION-SCREEN OUTPUT loop at screen", async () => {
  const result = await convertProgram({
    source: await fixture("regression_screen_form.prog.abap.txt"),
    filename: "regression_screen_form.prog.abap",
    transactionCode: "ZREGSFORM",
  });
  assert.equal(result.supported, true);
  const source = result.classSource;
  assert.match(source, /DATA mr_selection_states TYPE REF TO zif_gg_selection_screen_types=>ty_states\./);
  assert.doesNotMatch(source, /mr_dynpro_states/);
  assert.match(source, /METHOD zif_gg_report_v1~at_selection_screen_output\.\n\s+mr_selection_states = REF #\( ct_states \)\./);
  const form = /METHOD form_hide_text\.[\s\S]*?ENDMETHOD\./.exec(source)?.[0] ?? "";
  assert.match(form, /IF mr_selection_states IS BOUND\.\n\s+LOOP AT mr_selection_states->\* ASSIGNING FIELD-SYMBOL\(<ls_state>\)\./);
  assert.match(form, /<ls_state>-obligatory = abap_true\./);
  assert.match(form, /ENDLOOP\.\n\s+ENDIF\./);
  assert.doesNotMatch(form, /ct_states/);
});

test("regression fixture lets a FORM performed from a PBO module loop at screen", async () => {
  const result = await convertProgram({
    source: await fixture("regression_screen_form_dynpro.prog.abap.txt"),
    filename: "regression_screen_form_dynpro.prog.abap",
    transactionCode: "ZREGDFORM",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Form", elements: [{ kind: "output", name: "GV_COUNTER" }] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }], pai: [{ name: "USER_COMMAND_0100" }] }],
    },
  });
  assert.equal(result.supported, true);
  const source = result.classSource;
  assert.match(source, /DATA mr_dynpro_states TYPE REF TO zif_gg_dynpro_types_v1=>ty_states\./);
  assert.doesNotMatch(source, /mr_selection_states/);
  assert.match(source, /METHOD zif_gg_dynpro_v1~process_output_module\.\n(?:\s+DATA [^\n]+\n)*\s+mr_dynpro_states = REF #\( ct_states \)\.\n\s+mv_dynpro_row = is_context-row\./);
  const form = /METHOD form_hide_secret\.[\s\S]*?ENDMETHOD\./.exec(source)?.[0] ?? "";
  assert.match(form, /LOOP AT mr_dynpro_states->\* ASSIGNING FIELD-SYMBOL\(<ls_state>\) WHERE row = mv_dynpro_row\./);
  assert.doesNotMatch(form, /ct_states/);
});

test("LOOP AT SCREEN directly in a PBO event keeps using ct_states", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zreg_screen_direct.",
      "PARAMETERS p_text TYPE c LENGTH 10 MODIF ID txt.",
      "AT SELECTION-SCREEN OUTPUT.",
      "  LOOP AT SCREEN.",
      "    screen-active = '0'.",
      "    MODIFY SCREEN.",
      "  ENDLOOP.",
    ].join("\n"),
    filename: "zreg_screen_direct.prog.abap",
    transactionCode: "ZREGSDIR",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /LOOP AT ct_states ASSIGNING FIELD-SYMBOL\(<ls_state>\)\./);
  assert.doesNotMatch(result.classSource, /mr_selection_states|mr_dynpro_states/);
});

test("a FORM that loops at screen for both selection screens and dynpros is flagged", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zreg_screen_both.",
      "PARAMETERS p_text TYPE c LENGTH 10 MODIF ID txt.",
      "AT SELECTION-SCREEN OUTPUT.",
      "  PERFORM hide.",
      "START-OF-SELECTION.",
      "  CALL SCREEN 100.",
      "MODULE status_0100 OUTPUT.",
      "  PERFORM hide.",
      "ENDMODULE.",
      "FORM hide.",
      "  LOOP AT SCREEN.",
      "    screen-active = '0'.",
      "    MODIFY SCREEN.",
      "  ENDLOOP.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zreg_screen_both.prog.abap",
    transactionCode: "ZREGSBOTH",
    mode: "partial",
    screenMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Both", elements: [] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }] }],
    },
  });
  assert.equal(result.supported, false);
  assert.match(result.classSource, /TODO GGCONV-E501: FORM HIDE is called for both selection screens and dynpros/);
});

test("regression fixture emits dynpro state helpers", async () => {
  const result = await convertProgram({
    source: await fixture("regression_dynpro_state.prog.abap.txt"),
    filename: "regression_dynpro_state.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "State", elements: [{ kind: "output", name: "GV_COUNTER" }] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }], pai: [{ name: "USER_COMMAND_0100" }] }],
      statuses: { "0100": { status: "STATE", activeUcomm: ["NEXT", "BACK"] } },
    },
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /METHOD zif_gg_dynpro_v1~process_output_module\./);
  assert.match(result.classSource, /gv_counter = ct_values\[ name = 'GV_COUNTER' \]-value\./);
  assert.match(result.classSource, /value = gv_counter \)/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

// A chained WRITE is split into one WRITE per operand at its commas, but a
// comma inside a string template, a backtick string or a quoted text is part
// of the operand: WRITE: / |a { x }, { y }|. used to become two broken
// templates the post-emit parse refused (GGCONV-E202).
test("chained WRITE keeps a comma inside a template or a literal", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zwrite_comma.",
      "DATA x TYPE i VALUE 1.",
      "DATA y TYPE i VALUE 2.",
      "START-OF-SELECTION.",
      "  WRITE: / |a { x }, { y }|, `b,c`, 'd,''e'.",
      "",
    ].join("\n"),
    filename: "zwrite_comma.prog.abap",
  });
  assert.ok(!result.diagnostics.some((item) => item.severity === "error"), JSON.stringify(result.diagnostics));
  const writes = result.classSource.split("\n").filter((line) => line.includes("write_field("));
  assert.equal(writes.length, 3, writes.join("\n"));
  assert.match(writes[0], /\|a \{ x \}, \{ y \}\|/);
  assert.match(writes[1], /lo_writer->format_value\( iv_value = `b,c` \)/);
  assert.match(writes[2], /'d,''e'/);
});

// A method result has no header line, so a loop over one is as safe as a loop
// over a named table; it used to be refused as an implicit header-line loop.
// The helper's method definitions keep one parameter per line.
test("LOOP AT a method result converts, and helper parameters get a line each", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zloop_method.",
      "TYPES ty_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "CLASS lcl_values DEFINITION.",
      "  PUBLIC SECTION.",
      "    CLASS-METHODS get",
      "      IMPORTING",
      "        first         TYPE i",
      "        second        TYPE i OPTIONAL",
      "      RETURNING",
      "        VALUE(result) TYPE ty_values.",
      "ENDCLASS.",
      "CLASS lcl_values IMPLEMENTATION.",
      "  METHOD get.",
      "    result = VALUE #( ( first ) ( second ) ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  LOOP AT lcl_values=>get( first = 1 ) INTO DATA(gv_value).",
      "    WRITE / gv_value.",
      "  ENDLOOP.",
      "",
    ].join("\n"),
    filename: "zloop_method.prog.abap",
  });
  assert.ok(!result.diagnostics.some((item) => item.severity === "error"), JSON.stringify(result.diagnostics));
  const definition = /CLASS-METHODS get[^.]*\./.exec(result.helperSources[0].source)[0].split("\n");
  for (const line of definition) assert.ok((line.match(/\bTYPE\b/g) ?? []).length <= 1, line);
  assert.equal(definition.filter((line) => /\bTYPE\b/.test(line)).length, 5);
});

// A structure is written as one chain. Longer than a source line may be, it
// gets a line per component; the class was rejected for its line length before.
test("a structure too long for one line gets a line per component", async () => {
  const components = Array.from({length: 14}, (_, index) => `         component_${index} TYPE c LENGTH 10,`);
  const result = await convertProgram({
    source: ["REPORT zlong_type.", "TYPES: BEGIN OF ty_row,", ...components, "       END OF ty_row.",
      "DATA gs_row TYPE ty_row.", "START-OF-SELECTION.", "  gs_row-component_1 = 'A'.", "  WRITE gs_row-component_1.", ""].join("\n"),
    filename: "zlong_type.prog.abap",
  });
  const lines = /TYPES: BEGIN OF ty_row,[^.]*\./.exec(result.classSource)[0].split("\n");
  assert.equal(lines.length, 16);
  assert.match(lines[1], /^ {13}component_0 +TYPE c LENGTH 10,$/);
  assert.match(lines[15], /^ {11}END OF ty_row\.$/);
});

// A SWITCH in a local class is written as one line; past the limit each branch
// starts a line below the operand.
test("a calculation too long for one line gets a line per operand", async () => {
  const names = Array.from({length: 9}, (_, index) => `gv_long_variable_name_${index}`);
  const result = await convertProgram({
    source: ["REPORT zlong_sum.",
      ...names.map((name) => `DATA ${name} TYPE i.`),
      "DATA gv_total TYPE i.",
      "START-OF-SELECTION.",
      `  gv_total = ${names.join("\n    + ")}.`, ""].join("\n"),
    filename: "zlong_sum.prog.abap",
  });
  assert.ok(!result.diagnostics.some((item) => item.severity === "error"), JSON.stringify(result.diagnostics));
  const lines = result.classSource.split("\n");
  assert.ok(lines.every((line) => line.length <= 220));
  assert.equal(lines.filter((line) => /^\s+\+ .*gv_long_variable_name_\d/.test(line)).length, 8);
});

test("a popup in a method of a local class is replayed, not resumed", async () => {
  const result = await convertProgram({
    source: ["REPORT zpopup_method.",
      "CLASS lcl_ask DEFINITION.", "  PUBLIC SECTION.", "    METHODS ask.", "ENDCLASS.",
      "CLASS lcl_ask IMPLEMENTATION.", "  METHOD ask.", "    DATA lv_answer TYPE c LENGTH 1.",
      "    CALL FUNCTION 'POPUP_TO_CONFIRM'", "      EXPORTING", "        text_question = 'Go on?'",
      "      IMPORTING", "        answer        = lv_answer.", "    WRITE lv_answer.", "  ENDMETHOD.", "ENDCLASS.",
      "DATA go_ask TYPE REF TO lcl_ask.", "START-OF-SELECTION.", "  go_ask = NEW #( ).", "  go_ask->ask( ).", ""].join("\n"),
    filename: "zpopup_method.prog.abap",
  });
  assert.ok(!result.diagnostics.some((item) => item.severity === "error"), JSON.stringify(result.diagnostics));
  const sources = [result.classSource, ...result.helperSources.map((item) => item.source)].join("\n");
  assert.match(sources, /popup_to_confirm\(/);
  assert.doesNotMatch(sources, /lx_popup_|~resume/);
});

test("a SWITCH too long for one line gets a line per branch", async () => {
  const branches = Array.from({length: 9}, (_, index) => `      WHEN gc_long_constant_name_${index} THEN gc_long_constant_name_${8 - index}`);
  const result = await convertProgram({
    source: ["REPORT zlong_switch.",
      ...Array.from({length: 9}, (_, index) => `CONSTANTS gc_long_constant_name_${index} TYPE i VALUE ${index}.`),
      "CLASS lcl_next DEFINITION.", "  PUBLIC SECTION.", "    METHODS next.", "  PRIVATE SECTION.", "    DATA mv_mode TYPE i.", "ENDCLASS.",
      "CLASS lcl_next IMPLEMENTATION.", "  METHOD next.", "    mv_mode = SWITCH #( mv_mode", ...branches, "      ELSE gc_long_constant_name_0 ).", "  ENDMETHOD.", "ENDCLASS.",
      "DATA go_next TYPE REF TO lcl_next.", "START-OF-SELECTION.", "  go_next = NEW #( ).", "  go_next->next( ).", ""].join("\n"),
    filename: "zlong_switch.prog.abap",
  });
  assert.ok(!result.diagnostics.some((item) => item.severity === "error"), JSON.stringify(result.diagnostics));
  const lines = result.helperSources.map((item) => item.source).join("\n").split("\n");
  assert.ok(lines.every((line) => line.length <= 220));
  assert.equal(lines.filter((line) => /^\s+(WHEN|ELSE) .*gc_long_constant_name/.test(line)).length, 10);
});

// The status name of SET_SCREEN_STATUS may only be known at runtime, so a
// program that calls it registers all its statuses; other programs do not.
test("SET_SCREEN_STATUS registers the program's GUI statuses", async () => {
  const guiStatuses = {ORDERS: {name: "ORDERS", activeUcomm: ["RELEASE"], activePFKeys: [5], pfActions: [{number: 5, ucomm: "RELEASE"}]}};
  const convert = (statement) => convertProgram({
    source: ["REPORT zown_status.", "DATA go_alv TYPE REF TO cl_salv_table.", "DATA gv_status TYPE c LENGTH 20.", "START-OF-SELECTION.", statement, ""].join("\n"),
    filename: "zown_status.prog.abap",
    guiStatuses,
  });
  const own = await convert("  go_alv->set_screen_status( report = sy-repid pfstatus = gv_status ).");
  const source = own.classSource.replace(/\s+/g, " ");
  assert.match(source, /zcl_gg_gui_runtime=>register_status\( iv_program = io_session->get_context\( \)-program-program/);
  assert.match(source, /status = 'ORDERS' active_ucomm = VALUE #\( \( 'RELEASE' \) \) active_pf_keys = VALUE #\( \( 5 \) \)/);
  const none = await convert("  go_alv->display( ).");
  assert.doesNotMatch(none.classSource, /register_status/);
});

test("a local class hands its owner and constructor down to its subclasses", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zinherit.",
      "CLASS lcl_base DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS constructor IMPORTING iv_a TYPE i.",
      "    METHODS show.",
      "ENDCLASS.",
      "CLASS lcl_base IMPLEMENTATION.",
      "  METHOD constructor.",
      "  ENDMETHOD.",
      "  METHOD show.",
      "    WRITE / 'base'.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "CLASS lcl_sub DEFINITION INHERITING FROM lcl_base.",
      "  PUBLIC SECTION.",
      "    METHODS show REDEFINITION.",
      "ENDCLASS.",
      "CLASS lcl_sub IMPLEMENTATION.",
      "  METHOD show.",
      "    super->show( ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "CLASS lcl_three DEFINITION INHERITING FROM lcl_base.",
      "  PUBLIC SECTION.",
      "    METHODS constructor.",
      "ENDCLASS.",
      "CLASS lcl_three IMPLEMENTATION.",
      "  METHOD constructor.",
      "    super->constructor( 3 ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "CLASS lcl_global DEFINITION INHERITING FROM zcl_parent.",
      "ENDCLASS.",
      "CLASS lcl_global IMPLEMENTATION.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  DATA(lo_sub) = NEW lcl_sub( 5 ).",
      "  lo_sub->show( ).",
    ].join("\n"),
    filename: "zinherit.prog.abap",
    className: "zcl_inherit",
    dictionaryFiles: [{
      filename: "zcl_parent.clas.abap",
      source: "CLASS zcl_parent DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    METHODS constructor\n      IMPORTING\n        !iv_b TYPE i\n      EXCEPTIONS\n        failed.\nENDCLASS.\nCLASS zcl_parent IMPLEMENTATION.\n  METHOD constructor.\n  ENDMETHOD.\nENDCLASS.\n",
    }],
  });
  const helper = (name) => result.helperSources.find((item) => item.sourceName.toUpperCase() === name).source;
  assert.match(result.classSource, /NEW zcl_inherit_h2\( io_owner\s+= me\s+io_session = io_session\s+iv_a\s+= 5 \)/);
  assert.match(helper("LCL_BASE"), /DATA mo_owner/);
  assert.doesNotMatch(helper("LCL_SUB"), /mo_owner|constructor/);
  assert.doesNotMatch(helper("LCL_THREE"), /mo_owner/);
  assert.match(helper("LCL_THREE"), /super->constructor\( io_owner\s+= io_owner\s+io_session = io_session\s+iv_a\s+= 3 \)/);
  assert.match(helper("LCL_GLOBAL"), /iv_b\s+TYPE i\s+io_owner/);
  assert.match(helper("LCL_GLOBAL"), /super->constructor\([\s\S]*iv_b\s+= iv_b[\s\S]*failed\s+= 1[\s\S]*RAISE failed\.[\s\S]*mo_owner = io_owner\./);
});

test("a popup is only resumed where nothing but its own block goes on", async () => {
  const convert = (body, form = "FORM ask.") => convertProgram({
    source: `REPORT zpopup_replay.
DATA gv_answer TYPE c LENGTH 1.
PARAMETERS p_rows TYPE i.
START-OF-SELECTION.
${body}
${form}
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      text_question = 'Go?'
    IMPORTING
      answer        = gv_answer.
  WRITE / gv_answer.
ENDFORM.`,
    filename: "zpopup_replay.prog.abap",
  });
  const resumes = async (...args) => {
    const result = await convert(...args);
    assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
    return /iv_continuation\s*=/.test(result.classSource);
  };
  assert.equal(await resumes("  PERFORM ask."), true);
  // The caller goes on behind the FORM, a loop with its next pass.
  assert.equal(await resumes("  PERFORM ask.\n  WRITE / 'after'."), false);
  assert.equal(await resumes("  DO 2 TIMES.\n    PERFORM ask.\n  ENDDO."), false);
  // The parameters are gone when the program goes on.
  assert.equal(await resumes("  PERFORM ask USING 'A'.", "FORM ask USING iv_text TYPE clike."), false);
});

test("HIDE belongs to the line, also when its WRITE did not run", async () => {
  const result = await convertProgram({
    source: `REPORT zhide_line.
DATA gv_name TYPE c LENGTH 10.
PARAMETERS p_long AS CHECKBOX.
START-OF-SELECTION.
  WRITE / 'row'.
  IF p_long = 'X'.
    WRITE 'more'.
  ENDIF.
  HIDE gv_name.
  WRITE / 'next'.
  HIDE gv_name.
AT LINE-SELECTION.
  WRITE / gv_name.`,
    filename: "zhide_line.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /ENDIF\.\s+lo_writer->hide\( VALUE #\( \( name = 'GV_NAME' value = \|\{ gv_name \}\| \) \) \)\./);
  assert.match(result.classSource, /text = 'next' [^\n]*hide = VALUE #\( \( name = 'GV_NAME'/);
});

test("the field list of a list line ends at the next addition", async () => {
  const result = await convertProgram({
    source: `REPORT zlist_additions.
DATA gv_mark TYPE c LENGTH 1.
DATA gv_text TYPE c LENGTH 10.
DATA gv_field TYPE c LENGTH 30.
START-OF-SELECTION.
  WRITE: / gv_mark AS CHECKBOX, gv_text INPUT ON.
AT LINE-SELECTION.
  READ LINE 1 FIELD VALUE gv_mark INTO gv_field gv_text INDEX 0.
  MODIFY LINE 1 FIELD VALUE gv_mark FROM 'FIELD FORMAT x' gv_text LINE FORMAT INTENSIFIED FIELD FORMAT gv_text INPUT OFF.`,
    filename: "zlist_additions.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const source = result.classSource;
  assert.deepEqual([...new Set([...source.matchAll(/-values\[ name = '(\w+)' \]/g)].map((match) => match[1]))], ["GV_MARK", "GV_TEXT"]);
  assert.match(source, /gv_field = ls_read_line_1-values\[ name = 'GV_MARK' \]-value\./);
  assert.match(source, /gv_text = ls_read_line_1-values\[ name = 'GV_TEXT' \]-value\./);
  assert.match(source, /-values\[ name = 'GV_MARK' \]-value = 'FIELD FORMAT x'\./);
  assert.match(source, /ls_modify_line_2-format-intensified = abap_true\./);
  // INPUT OFF is of the field, not of the line.
  assert.doesNotMatch(source, /ls_modify_line_2-format-input/);
  assert.match(source, /-values\[ name = 'GV_TEXT' \]-format-input = abap_false\./);
});

test("the fields of a list line are read and changed by name", async () => {
  const result = await convertProgram({
    source: `REPORT zlist_fields.
DATA gv_mark TYPE c LENGTH 1.
DATA gv_text TYPE c LENGTH 10.
DATA gv_field TYPE c LENGTH 30.
START-OF-SELECTION.
  WRITE: / gv_mark AS CHECKBOX, gv_text INPUT ON.
AT LINE-SELECTION.
  GET CURSOR FIELD gv_field.
  READ LINE 1 FIELD VALUE gv_mark gv_text INTO gv_field.
  MODIFY LINE 1 FIELD VALUE gv_mark gv_text FROM 'done'.
  MODIFY CURRENT LINE FIELD FORMAT gv_text COLOR COL_POSITIVE.
  MODIFY LINE 1 LINE VALUE FROM gv_field.`,
    filename: "zlist_fields.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const source = result.classSource;
  assert.match(source, /gv_mark = ls_read_line_1-values\[ name = 'GV_MARK' \]-value\./);
  assert.match(source, /gv_field = ls_read_line_1-values\[ name = 'GV_TEXT' \]-value\./);
  assert.match(source, /-values\[ name = 'GV_MARK' \]-value = \|\{ gv_mark \}\|\./);
  assert.match(source, /-values\[ name = 'GV_TEXT' \]-value = 'done'\./);
  // MODIFY LINE starts from sy-lisel or LINE VALUE FROM, which the host fills in.
  assert.match(source, /iv_index\s+= io_session->get_list\( \)->get_context\( \)-selected_line\s+iv_change\s+= abap_true/);
  assert.match(source, /iv_change\s+= abap_true\s+iv_text\s+= CONV string\( gv_field \)/);
  assert.match(source, /-values\[ name = 'GV_TEXT' \]-format-color = zif_gg_list_proc_types_v1=>color_positive\./);
});
