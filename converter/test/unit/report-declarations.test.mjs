import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import path from "node:path";
import { convertProgram } from "../../build/src/api.js";
import { generatedSourceConfig, parseSource, readConfig } from "../../build/src/parser.js";
import { repositoryRoot } from "../repository.mjs";

// GGCONV-REG-024 to 035 in fixtures/REGRESSIONS.md: classic report
// declarations and statements that came out of the converter as class source
// abaplint rejects. Each has an example program, examples/zgg_ex_177 to 187,
// whose converted copy npm test also lints and transpiles.

const errors = (result, ...codes) => result.diagnostics.filter((item) => codes.includes(item.code));
const method = (source, name) => new RegExp(`METHOD ${name.replace(/[~]/g, "\\~")}\\.[\\s\\S]*?ENDMETHOD\\.`).exec(source)?.[0] ?? "";
const fixture = (name) => fs.readFile(path.join(repositoryRoot, "converter", "test", "fixtures", name), "utf8");

async function example(number) {
  const filename = path.join(repositoryRoot, "examples", `zgg_ex_${number}.prog.abap`);
  const result = await convertProgram({ source: await fs.readFile(filename, "utf8"), filename, className: `ZCL_GG_EX_${number}` });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E202"), []);
  return result;
}

async function convert(lines, options = {}) {
  return convertProgram({ source: lines.join("\n"), filename: "zreg_decl.prog.abap", ...options });
}

async function assertGeneratedParses(source, filename) {
  const config = generatedSourceConfig(await readConfig(path.join(repositoryRoot, "abaplint.jsonc")));
  assert.deepEqual(parseSource(source, filename, config).diagnostics, []);
}

// GGCONV-REG-024: the helper class's PUBLIC SECTION was found only as written
// PUBLIC SECTION., so PUBLIC SECTION . got a second one ahead of it.
test("a local class's PUBLIC SECTION . gets the helper's members once", async () => {
  const result = await example(177);
  const helper = result.helperSources[0].source;
  assert.equal(helper.match(/SECTION/g).length, 1, helper);
  assert.match(helper, /^ {2}PUBLIC SECTION\.\n {4}METHODS constructor\n/m);
  assert.match(helper, /METHODS on_double_click FOR EVENT double_click OF cl_gui_alv_grid/);
});

// GGCONV-REG-025: abaplint splits a chained BEGIN OF ... OCCURS into one
// statement per component, so text(100) TYPE c became a screen field of a
// global named text that does not exist.
test("components of a BEGIN OF ... OCCURS structure are no screen fields", async () => {
  const result = await example(178);
  assert.doesNotMatch(result.classSource, /'TEXT'|'MATNR'|^\s*(?:text|matnr) = /m);
  assert.match(result.classSource, /DATA: BEGIN OF gt_list_header, matnr TYPE matnr, text\(100\) TYPE c, END OF gt_list_header\./);
});

// GGCONV-REG-026: TYPES came before the TABLES work areas, so LIKE dbtab-field
// named a member not declared yet.
test("TYPES LIKE a TABLES work area's component is typed by the table", async () => {
  const result = await example(179);
  assert.match(result.classSource, /TYPES: BEGIN OF ty_row, msgnr TYPE t100-msgnr, text TYPE t100-text, END OF ty_row\./);
});

// GGCONV-REG-027: LIKE a dictionary structure, table or component is a report
// form; in a class LIKE names a data object.
test("LIKE a dictionary type becomes TYPE, LIKE a data object stays", async () => {
  const result = await example(180);
  assert.match(result.classSource, /DATA gv_text TYPE t100-text\./);
  assert.match(result.classSource, /DATA gt_return TYPE STANDARD TABLE OF bapiret2 WITH DEFAULT KEY\.\n\s+DATA gt_return_header LIKE LINE OF gt_return\./);
  assert.match(result.classSource, /DATA gs_line LIKE LINE OF gt_lines\./);
  const form = method(result.classSource, "form_show");
  assert.match(form, /DATA lv_class TYPE symsg-msgid VALUE 'ZGG'\./);
  assert.match(form, /DATA ls_client TYPE t000\./);
});

test("LIKE keeps naming locals, FORM parameters, globals and system fields", async () => {
  const result = await convert([
    "REPORT zreg_decl.",
    "DATA gv_count TYPE i.",
    "DATA gv_ucomm LIKE sy-ucomm.",
    "DATA gv_flag LIKE abap_true.",
    "DATA gt_count LIKE RANGE OF gv_count.",
    "DATA gt_text LIKE RANGE OF t100-text.",
    "FORM run USING iv_value TYPE i.",
    "  DATA lv_value LIKE iv_value.",
    "  DATA lv_copy LIKE lv_value.",
    "  DATA lv_count LIKE gv_count.",
    "  lv_copy = lv_value + lv_count + iv_value.",
    "  WRITE: / lv_copy, gv_ucomm, gv_flag, lines( gt_count ), lines( gt_text ).",
    "ENDFORM.",
    "START-OF-SELECTION.",
    "  PERFORM run USING 1.",
  ]);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /DATA gv_ucomm LIKE sy-ucomm\./);
  assert.match(result.classSource, /DATA gv_flag LIKE abap_true\./);
  assert.match(result.classSource, /DATA gt_count LIKE RANGE OF gv_count\./);
  assert.match(result.classSource, /DATA gt_text TYPE RANGE OF t100-text\./);
  const form = method(result.classSource, "form_run");
  assert.match(form, /DATA lv_value LIKE iv_value\./);
  assert.match(form, /DATA lv_copy LIKE lv_value\./);
  assert.match(form, /DATA lv_count LIKE gv_count\./);
});

// GGCONV-REG-028: a parameter's member is mv_<name>, but LIKE <name> was
// copied as written. The component of the same name stays, see REG-018.
test("LIKE a parameter names its member, declared before it", async () => {
  const result = await example(181);
  const member = result.classSource.indexOf("DATA mv_p_dir TYPE c LENGTH 132.");
  assert.ok(member > 0, result.classSource);
  assert.ok(result.classSource.indexOf("DATA: BEGIN OF gt_hist_header, p_dir LIKE mv_p_dir, END OF gt_hist_header.") > member);
  assert.ok(result.classSource.indexOf("DATA gt_hist LIKE STANDARD TABLE OF gt_hist_header WITH DEFAULT KEY.") > member);
  assert.ok(result.classSource.indexOf("DATA gv_dir LIKE mv_p_dir.") > member);
});

// GGCONV-REG-029: TABLES *dbtab was dropped, and every use of *dbtab with it.
test("TABLES *dbtab is a second work area of dbtab", async () => {
  const result = await example(182);
  assert.match(result.classSource, /DATA t100 TYPE t100\.\n\s+DATA star_t100 TYPE t100\./);
  assert.match(result.classSource, /DATA gv_text TYPE t100-text\./);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /CLEAR star_t100\./);
  assert.match(start, /SELECT SINGLE \* FROM t100 INTO star_t100 WHERE arbgb = '00'\./);
  assert.match(start, /IF star_t100-arbgb = '00'\./);
  assert.match(start, /gv_text = star_t100-text\./);
  assert.match(start, /t100 = star_t100\./);
  assert.doesNotMatch(result.classSource, /\*t100/i);
});

// GGCONV-REG-030: the INTO of a SELECT without one went right after FROM
// dbtab, ahead of CLIENT SPECIFIED and the FROM clause's other additions.
test("the INTO of a SELECT into the TABLES work area follows the FROM clause", async () => {
  const start = method((await example(183)).classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /SELECT SINGLE \* FROM varid CLIENT SPECIFIED INTO varid WHERE report = 'ZGG_EX_183'\./);
  const result = await convert([
    "REPORT zreg_decl.",
    "TABLES t100.",
    "START-OF-SELECTION.",
    "  SELECT SINGLE * FROM t100 BYPASSING BUFFER.",
    "  SELECT * FROM t100 UP TO 2 ROWS ORDER BY PRIMARY KEY.",
    "    WRITE t100-text.",
    "  ENDSELECT.",
  ]);
  assert.deepEqual(errors(result, "GGCONV-E202"), []);
  assert.match(result.classSource, /SELECT SINGLE \* FROM t100 BYPASSING BUFFER INTO t100\./);
  assert.match(result.classSource, /SELECT \* FROM t100 INTO t100 UP TO 2 ROWS ORDER BY PRIMARY KEY\./);
});

// GGCONV-REG-031: PERFORM form(prog) became form_form(prog)( ). with its
// arguments dropped, as did any PERFORM of a FORM the program does not define.
test("PERFORM form(prog) calls the FORM of the other program", async () => {
  const start = method((await example(184)).classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /PERFORM format_time IN PROGRAM zgg_ex_none IF FOUND USING gv_time CHANGING gv_out\./);
});

test("PERFORM of a FORM the program does not define is reported", async () => {
  const result = await convert([
    "REPORT zreg_decl.",
    "DATA gv_value TYPE i.",
    "START-OF-SELECTION.",
    "  PERFORM missing USING gv_value.",
  ], { mode: "partial" });
  assert.equal(result.supported, false);
  assert.match(errors(result, "GGCONV-E516")[0]?.message ?? "", /PERFORM missing names a FORM the program does not define/);
  assert.match(result.classSource, /\* TODO GGCONV-E516: PERFORM of a FORM the program does not define/);
  assert.doesNotMatch(result.classSource, /form_missing/);
});

// GGCONV-REG-032: a function module call's last parameter ran to the
// statement's period, which stood on a line of its own after commented-out
// parameters, so es_variant = gs_variant became gs_variant -report.
test("a function module call's period on a line of its own ends the last parameter", async () => {
  const start = method((await example(185)).classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /is_variant = gs_variant\n/);
  assert.match(start, /cs_variant = gs_variant\n\s+cv_exit\s+= gv_exit \)\./);
  // The adapters share the parameter scan.
  const result = await convert([
    "REPORT zreg_decl.",
    "DATA gv_answer TYPE c LENGTH 1.",
    "START-OF-SELECTION.",
    "  CALL FUNCTION 'POPUP_TO_CONFIRM'",
    "    EXPORTING",
    "      text_question = 'Continue?'",
    "    IMPORTING",
    "      answer        = gv_answer",
    "*    EXCEPTIONS",
    "*      text_not_found = 1",
    "    .",
    "  WRITE gv_answer.",
  ]);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /gv_answer = io_session->get_compatibility\( \)->popup_to_confirm\(/);
});

// GGCONV-REG-033: a PARAMETER without a type was c of length 8; ABAP makes it
// c of length 1, which a typed FORM or method parameter requires.
test("a PARAMETER without a type or length is c of length 1", async () => {
  const result = await example(186);
  assert.match(result.classSource, /DATA mv_p_flag TYPE c LENGTH 1\./);
});

// GGCONV-REG-034: DATA ... VALUE sy-repid was copied; in a class a start value
// is a literal or a constant, and sy-repid would be the class's name.
test("a start value read from sy-repid is assigned after the declaration", async () => {
  const result = await example(187);
  assert.match(result.classSource, /DATA gv_prog TYPE progname\./);
  assert.match(method(result.classSource, "zif_gg_report_v1~load_of_program"), /gv_prog = io_session->get_context\( \)-program-program\./);
  assert.match(method(result.classSource, "form_get_prog"), /DATA lv_prog TYPE progname\.[\s\S]*lv_prog = io_session->get_context\( \)-program-program\.\n\s+lo_writer->/);
  assert.doesNotMatch(result.classSource, /^\s*DATA [^\n]*VALUE sy-repid/im);
});

// GGCONV-REG-035: strict mode wrote a class that failed the converter's own
// parser validation, GGCONV-E202, although it returns no class source for an
// error diagnostic.
test("strict mode returns no class whose generated source fails validation", async () => {
  const lines = [
    "REPORT zreg_decl.",
    "INTERFACE lif.",
    "  METHODS m.",
    "ENDINTERFACE.",
    "CLASS lcl DEFINITION.",
    "  PUBLIC SECTION.",
    "    INTERFACES lif.",
    "ENDCLASS.",
    "CLASS lcl IMPLEMENTATION.",
    "  METHOD lif~m.",
    "  ENDMETHOD.",
    "ENDCLASS.",
    "START-OF-SELECTION.",
    "  NEW lcl( )->lif~m( ).",
  ];
  const partial = await convert(lines, { mode: "partial" });
  assert.ok(errors(partial, "GGCONV-E202").length);
  assert.ok(partial.classSource);
  const strict = await convert(lines, { mode: "strict" });
  assert.ok(errors(strict, "GGCONV-E202").length);
  assert.equal(strict.supported, false);
  assert.equal(strict.classSource, undefined);
  assert.equal(strict.helperSources, undefined);
});

// GGCONV-REG-052: DATA lv_count(10) TYPE i was copied into the class as
// written; a report ignores a length on a type whose length is fixed, a class
// rejects it ("Lengths specified in combination with type "I" are ignored").
// examples/zgg_ex_216 is the program whose converted class npm test lints.
test("a length on a fixed-length built-in type is dropped, c, n, x and p keep theirs", async () => {
  const result = await example(216);
  assert.match(result.classSource, /^ {4}DATA gv_count TYPE i\.$/m);
  assert.match(result.classSource, /^ {4}DATA gv_name\(10\) TYPE c\.$/m);
  assert.match(result.classSource, /^ {4}DATA gv_amount\(8\) TYPE p DECIMALS 2\.$/m);
  assert.match(result.classSource, /^ {4}CONSTANTS gc_start TYPE d VALUE '20240101'\.$/m);
  assert.match(result.classSource, /^ {4}TYPES ty_time TYPE t\.$/m);
  assert.match(result.classSource, /DATA: BEGIN OF gs_line, id TYPE i, text\(20\) TYPE c, END OF gs_line\./);
  assert.match(method(result.classSource, "form_show"), /DATA lv_calls TYPE i\./);
  assert.doesNotMatch(result.classSource, /\(\d+\) TYPE (?:i|d|t)\b/i);
});

test("component-shaped FORM names map to legal method parameters by position", async () => {
  const result = await convertProgram({
    source: await fixture("regression_form_component_parameters.prog.abap.txt"),
    filename: "zreg_form_component.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E202", "GGCONV-E205"), []);
  const parameters = result.reportIR.routines[0].parameters;
  assert.deepEqual(parameters.map(({ sourceName, name }) => [sourceName, name]), [
    ["ls_parameter-input", "iv_form_parameter_1"],
    ["ls_parameter-output", "cv_form_parameter_2"],
  ]);
  assert.match(result.classSource, /METHODS form_calculate[\s\S]*?iv_form_parameter_1 TYPE any[\s\S]*?cv_form_parameter_2 TYPE any\./);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /form_calculate\([\s\S]*iv_form_parameter_1 = gs_actual-input[\s\S]*cv_form_parameter_2 = gs_actual-output[\s\S]*\)\./);
  assert.match(method(result.classSource, "form_calculate"), /cv_form_parameter_2 = iv_form_parameter_1\./);
  assert.doesNotMatch(result.classSource, /(?:METHODS form_calculate|form_calculate\()[^\n]*ls_parameter-(?:input|output)/);
  await assertGeneratedParses(result.classSource, "zreg_form_component.clas.abap");
});

test("hyphenated FORM names map consistently to valid collision-safe methods", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zform_method_names.",
      "START-OF-SELECTION.",
      "  PERFORM top-of-page.",
      "  PERFORM top_of_page.",
      "FORM top-of-page.",
      "  WRITE / 'hyphenated'.",
      "ENDFORM.",
      "FORM top_of_page.",
      "  WRITE / 'underscored'.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zform_method_names.prog.abap",
    className: "ZCL_FORM_METHOD_NAMES",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(errors(result, "GGCONV-E202", "GGCONV-E401"), []);
  assert.deepEqual(result.reportIR.routines.map((routine) => routine.methodName), ["form_top_of_page", "form_top_of_page_2"]);
  const start = method(result.classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /form_top_of_page\( io_session = io_session \)\./);
  assert.match(start, /form_top_of_page_2\( io_session = io_session \)\./);
  assert.match(result.classSource, /METHOD form_top_of_page\./);
  assert.match(result.classSource, /METHOD form_top_of_page_2\./);
  assert.equal(result.manifest.sourceToOutput["TOP-OF-PAGE"], "ZCL_FORM_METHOD_NAMES~form_top_of_page");
  assert.equal(result.manifest.sourceToOutput.TOP_OF_PAGE, "ZCL_FORM_METHOD_NAMES~form_top_of_page_2");
  assert.ok(result.sourceMap.some((segment) => segment.source === "TOP-OF-PAGE"
    && segment.output === "ZCL_FORM_METHOD_NAMES~form_top_of_page"));
  await assertGeneratedParses(result.classSource, "zform_method_names.clas.abap");
});

test("every fixed-length built-in type loses its length, whatever declares it", async () => {
  const fixed = ["i", "int8", "b", "s", "f", "d", "t", "decfloat16", "decfloat34", "string", "xstring", "utclong"];
  const result = await convert([
    "REPORT zreg_decl.",
    ...fixed.map((type, index) => `DATA gv_${index}(4) TYPE ${type.toUpperCase()}.`),
    "DATA gv_n(4) TYPE n.",
    "DATA gv_x(4) TYPE x.",
    "DATA gv_ref TYPE REF TO i.",
    "TYPES ty_count(10) TYPE i.",
    "CONSTANTS gc_count(10) TYPE i VALUE 1.",
    "FORM run.",
    "  STATICS sv_count(10) TYPE i.",
    "  DATA lv_text(10) TYPE string.",
    "  sv_count = gc_count.",
    "  lv_text = 'A'.",
    "  WRITE: / sv_count, lv_text, gv_n, gv_x.",
    "ENDFORM.",
    "START-OF-SELECTION.",
    "  PERFORM run.",
  ]);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  fixed.forEach((type, index) => assert.match(result.classSource, new RegExp(`DATA gv_${index} TYPE ${type}\.`, "i")));
  assert.match(result.classSource, /DATA gv_n\(4\) TYPE n\./);
  assert.match(result.classSource, /DATA gv_x\(4\) TYPE x\./);
  assert.match(result.classSource, /DATA gv_ref TYPE REF TO i\./);
  assert.match(result.classSource, /TYPES ty_count TYPE i\./);
  assert.match(result.classSource, /CONSTANTS gc_count TYPE i VALUE 1\./);
  const form = method(result.classSource, "form_run");
  assert.match(form, /DATA sv_count TYPE i\./);
  assert.match(form, /DATA lv_text TYPE string\./);
});

// GGCONV-REG-058: in a hoisted local class, a comment between BEGIN OF and
// END OF, a commented-out component or one at the end of a line, closed the
// structure early: the components after it became standalone members and the
// END OF a stray `TYPES END OF x.` (GGCONV-E202).
function commentedStructure(name, declaration, use) {
  return [
    `REPORT ${name}.`,
    "CLASS lcl_app DEFINITION.",
    "  PUBLIC SECTION.",
    ...declaration,
    "    METHODS run.",
    "  PRIVATE SECTION.",
    "    DATA mt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
    "ENDCLASS.",
    "CLASS lcl_app IMPLEMENTATION.",
    "  METHOD run.",
    `    ${use}`,
    "    WRITE / lines( mt_rows ).",
    "  ENDMETHOD.",
    "ENDCLASS.",
    "START-OF-SELECTION.",
    "  NEW lcl_app( )->run( ).",
  ];
}

const COMMENTED_STRUCTURES = [
  ["zgg_c1", "a full-line comment in a chained TYPES", [
    "    TYPES: BEGIN OF ty_row,",
    "             id     TYPE i,",
    "             name   TYPE c LENGTH 20,",
    "*             old_field TYPE c LENGTH 10,",
    "             amount TYPE p LENGTH 8 DECIMALS 2,",
    "           END OF ty_row.",
  ], "DATA(ls_row) = VALUE ty_row( id = 1 amount = 10 ). APPEND ls_row-id TO mt_rows.",
  "TYPES: BEGIN OF ty_row, id TYPE i, name TYPE c LENGTH 20, amount TYPE p LENGTH 8 DECIMALS 2, END OF ty_row."],
  ["zgg_c2", "a commented-out component statement in unchained TYPES", [
    "    TYPES: BEGIN OF ty_row.",
    "    TYPES:  id     TYPE i.",
    "*    TYPES:  old_field TYPE c LENGTH 10.",
    "    TYPES:  amount TYPE p LENGTH 8 DECIMALS 2.",
    "    TYPES: END OF ty_row.",
  ], "DATA(ls_row) = VALUE ty_row( id = 1 amount = 10 ). APPEND ls_row-id TO mt_rows.",
  "TYPES: BEGIN OF ty_row, id TYPE i, amount TYPE p LENGTH 8 DECIMALS 2, END OF ty_row."],
  ["zgg_c3", "a full-line comment in a DATA structure", [
    "    DATA: BEGIN OF ms_row,",
    "             id     TYPE i,",
    "             name   TYPE c LENGTH 20,",
    "*             old_field TYPE c LENGTH 10,",
    "             amount TYPE p LENGTH 8 DECIMALS 2,",
    "           END OF ms_row.",
  ], "ms_row-id = 1. APPEND ms_row-id TO mt_rows.",
  "DATA: BEGIN OF ms_row, id TYPE i, name TYPE c LENGTH 20, amount TYPE p LENGTH 8 DECIMALS 2, END OF ms_row."],
  ["zgg_c4", "a comment at the end of a component line", [
    "    TYPES: BEGIN OF ty_row,",
    "             id     TYPE i,",
    "             name   TYPE c LENGTH 20, \" was old_field",
    "             amount TYPE p LENGTH 8 DECIMALS 2,",
    "           END OF ty_row.",
  ], "DATA(ls_row) = VALUE ty_row( id = 1 amount = 10 ). APPEND ls_row-id TO mt_rows.",
  "TYPES: BEGIN OF ty_row, id TYPE i, name TYPE c LENGTH 20, amount TYPE p LENGTH 8 DECIMALS 2, END OF ty_row."],
  ["zgg_c6", "comments right after BEGIN OF and right before END OF", [
    "    TYPES: BEGIN OF ty_row,",
    "*             first_field TYPE i,",
    "             id     TYPE i,",
    "             amount TYPE p LENGTH 8 DECIMALS 2,",
    "*             last_field TYPE i,",
    "           END OF ty_row.",
  ], "DATA(ls_row) = VALUE ty_row( id = 1 amount = 10 ). APPEND ls_row-id TO mt_rows.",
  "TYPES: BEGIN OF ty_row, id TYPE i, amount TYPE p LENGTH 8 DECIMALS 2, END OF ty_row."],
  ["zgg_c7", "a comment in a CONSTANTS structure", [
    "    CONSTANTS: BEGIN OF gc_mode,",
    "                 display TYPE c LENGTH 1 VALUE 'D',",
    "*                 delete  TYPE c LENGTH 1 VALUE 'X',",
    "                 change  TYPE c LENGTH 1 VALUE 'C',",
    "               END OF gc_mode.",
  ], "IF gc_mode-change = 'C'. APPEND 1 TO mt_rows. ENDIF.",
  "CONSTANTS: BEGIN OF gc_mode, display TYPE c LENGTH 1 VALUE 'D', change TYPE c LENGTH 1 VALUE 'C', END OF gc_mode."],
];

for (const [name, what, declaration, use, expected] of COMMENTED_STRUCTURES) {
  test(`a hoisted class keeps its structure whole across ${what}`, async () => {
    const result = await convertProgram({ source: commentedStructure(name, declaration, use).join("\n"), filename: `${name}.prog.abap`, mode: "strict" });
    assert.deepEqual(result.diagnostics.filter((item) => item.severity === "error"), []);
    const helper = result.helperSources.map((item) => item.source).join("\n");
    const lines = helper.split("\n").map((line) => line.trim());
    assert.ok(lines.includes(expected), `${expected}\nin\n${helper}`);
    assert.doesNotMatch(helper, /^\s*(?:TYPES|DATA|CONSTANTS) END OF/im);
    // The comments come right before the structure.
    const comments = declaration.flatMap((line) => /^\*/.test(line) ? [line.trim()] : /"(.*)$/.test(line) ? [`"${/"(.*)$/.exec(line)[1]}`] : []);
    const at = lines.indexOf(expected);
    assert.deepEqual(lines.slice(at - comments.length, at), comments);
    for (const source of result.helperSources) await assertGeneratedParses(source.source, `${source.className}.clas.abap`);
  });
}

test("a comment in a program-level structure leaves it whole, as before", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zgg_c5.",
      "TYPES: BEGIN OF ty_row,",
      "         id     TYPE i,",
      "*         old_field TYPE c LENGTH 10,",
      "         amount TYPE p LENGTH 8 DECIMALS 2,",
      "       END OF ty_row.",
      "DATA gt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "  APPEND VALUE #( id = 1 amount = 10 ) TO gt_rows.",
      "  WRITE / lines( gt_rows ).",
    ].join("\n"),
    filename: "zgg_c5.prog.abap",
    mode: "strict",
  });
  assert.deepEqual(result.diagnostics.filter((item) => item.severity === "error"), []);
  assert.match(result.classSource, /TYPES: BEGIN OF ty_row, id TYPE i, amount TYPE p LENGTH 8 DECIMALS 2, END OF ty_row\./);
});

// SAP goes on without a GUI status or title the program does not have.
test("a missing title keeps the program's title", async () => {
  const start = method((await example("045")).classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /\* SET TITLEBAR: the program has no title MAIN, so the title stays\./);
  assert.doesNotMatch(start, /set_title\( 'MAIN' \)/);
});

test("a missing GUI status is reported in the status bar", async () => {
  const filename = path.join(repositoryRoot, "examples", "zgg_ex_063.prog.abap");
  const source = (await fs.readFile(filename, "utf8")).replace(/SHELL63/g, "NOT_THERE");
  const result = await convertProgram({ source, filename, className: "ZCL_GG_EX_063" });
  assert.match(result.classSource, /message\( VALUE #\( type = 'S' text = 'Status NOT_THERE of the user interface ZGG_EX_063 missing' \) \)\./);
});

test("RPY_TRANSACTION_READ goes to the transaction registry", async () => {
  const start = method((await example(172)).classSource, "zif_gg_report_v1~start_of_selection");
  assert.match(start, /get_compatibility\( \)->transaction_read\(/);
});
