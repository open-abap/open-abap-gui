import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import path from "node:path";
import { convertProgram } from "../../build/src/api.js";
import { defaultClassName } from "../../build/src/options.js";
import { loadDynproMetadata } from "../../build/src/dynpro-metadata.js";
import { COMPATIBILITY_FUNCTION_MODULES } from "../../build/src/function-modules.js";
import { dynamicWriteOperand } from "../../build/src/passes/lower-statements.js";
import { ACTIONABLE_DIAGNOSTIC_CODES } from "../../build/src/capability.js";
import { repositoryRoot } from "../repository.mjs";
import { textLiteral } from "../../build/src/emit/abap-text.js";
import { emitClassXml } from "../../build/src/emit/class-xml.js";

// Generated source breaks calls and definitions over several lines; a check
// of the statement text reads it on one line.
const flat = (source) => source.replace(/\s+/g, " ");

// A bare source has no .prog.xml and so no title; GGCONV-W108 says so.
const untitled = (diagnostics) => diagnostics.filter((item) => item.code !== "GGCONV-W108");

const fixture = (name) => fs.readFile(path.join(repositoryRoot, "examples", name), "utf8");
const compositeFixture = (name) => fs.readFile(path.join(repositoryRoot, "converter", "test", "fixtures", name), "utf8");

test("emits a valid class for empty and implicit-start reports", async () => {
  const empty = await convertProgram({ source: "REPORT zempty.\n", filename: "zempty.prog.abap" });
  assert.equal(empty.supported, true);
  assert.match(empty.classSource, /METHOD zif_gg_report_v1~start_of_selection\./);

  const implicit = await convertProgram({ source: "REPORT zimplicit.\nWRITE 'implicit'.\n", filename: "zimplicit.prog.abap" });
  assert.equal(implicit.supported, true);
  assert.match(implicit.classSource, /METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*implicit/);
});

test("keeps pre-event executable statements in the implicit start event", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zimplicit_init.",
      "DATA gv_value TYPE i.",
      "gv_value = 1.",
      "START-OF-SELECTION.",
      "WRITE gv_value.",
    ].join("\n"),
    filename: "zimplicit_init.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(result.reportIR.events.start_of_selection.map((item) => item.kind), ["Move", "Write"]);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*gv_value = 1\.[\s\S]*write_field/);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~load_of_program\.\s+RETURN\./);
});

test("keeps explicit load initialization in load_of_program without relocating pre-event code", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zexplicit_load.",
      "DATA gv_value TYPE i.",
      "gv_value = 1.",
      "LOAD-OF-PROGRAM.",
      "gv_value = 2.",
      "INITIALIZATION.",
      "gv_value = 3.",
      "START-OF-SELECTION.",
      "WRITE gv_value.",
    ].join("\n"),
    filename: "zexplicit_load.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(result.reportIR.events.load_of_program.map((item) => item.kind), ["Move"]);
  assert.deepEqual(result.reportIR.events.start_of_selection.map((item) => item.kind), ["Move", "Write"]);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~load_of_program\.[\s\S]*gv_value = 2\./);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*gv_value = 1\.[\s\S]*write_field/);
});

test("converts a basic report deterministically", async () => {
  const source = await fixture("zgg_ex_001.prog.abap");
  const first = await convertProgram({ source, filename: "zgg_ex_001.prog.abap" });
  const second = await convertProgram({ source, filename: "zgg_ex_001.prog.abap" });
  assert.equal(first.supported, true);
  assert.equal(first.classSource, second.classSource);
  assert.match(first.classSource, /CLASS zcl_gg_ex_001 DEFINITION/);
  assert.match(first.classSource, /write_field/);
  assert.equal(first.reportIR.capabilities.find((item) => item.kind === "Write")?.loweringRule, "list-write");
  assert.equal(first.manifest.sourceHash, second.manifest.sourceHash);
  assert.deepEqual(first.sourceMap, second.sourceMap);
  assert.equal(first.sourceMap[0].outputStart.line > 0, true);
  assert.equal(first.manifest.sourceToOutput.start_of_selection, "ZCL_GG_EX_001~start_of_selection");
});

test("rejects a source over the line or byte limit", async () => {
  const source = "REPORT z_limit.\n" + "*x\n".repeat(10);
  const lines = await convertProgram({ source, filename: "z_limit.prog.abap", maxSourceLines: 3 });
  assert.equal(lines.supported, false);
  assert.ok(lines.diagnostics.some((item) => item.code === "GGCONV-E108"));
  const bytes = await convertProgram({ source, filename: "z_limit.prog.abap", maxSourceBytes: 10 });
  assert.equal(bytes.supported, false);
  assert.ok(bytes.diagnostics.some((item) => item.code === "GGCONV-E107"));
});

test("lowers a selection parameter into a typed screen definition", async () => {
  const source = await fixture("zgg_ex_015.prog.abap");
  const result = await convertProgram({ source, filename: "zgg_ex_015.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /add_parameter/);
  assert.match(result.classSource, /name = 'P_CARR'/);
  assert.match(result.classSource, /it_values\[ name = 'P_CARR' \]/);
  assert.match(result.classSource, /DATA mv_p_carr TYPE c LENGTH 3\./);
});

test("declares each selection parameter member with the parameter's own type", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zparams.",
      "TABLES sflight.",
      "TYPES ty_status TYPE c LENGTH 2.",
      "CONSTANTS gc_code TYPE c LENGTH 4 VALUE 'ABCD'.",
      "DATA gv_carrid TYPE c LENGTH 3.",
      "DATA lo_writer TYPE i.",
      "PARAMETERS p_count TYPE i DEFAULT 10.",
      "PARAMETERS p_date TYPE d.",
      "PARAMETERS p_amount TYPE p LENGTH 8 DECIMALS 2.",
      "PARAMETERS p_numc TYPE n LENGTH 6.",
      "PARAMETERS p_matnr TYPE matnr OBLIGATORY.",
      "PARAMETERS p_len(10) TYPE c.",
      "PARAMETERS p_plain.",
      "PARAMETERS p_old(4).",
      "PARAMETERS p_aaa LIKE p_zzz.",
      "PARAMETERS p_zzz TYPE i.",
      "PARAMETERS p_like LIKE gv_carrid.",
      "PARAMETERS p_likew LIKE lo_writer.",
      "PARAMETERS p_likec LIKE gc_code.",
      "PARAMETERS p_carr LIKE sflight-carrid.",
      "PARAMETERS p_ddic LIKE mara-matnr.",
      "PARAMETERS p_comp TYPE sflight-connid.",
      "PARAMETERS p_flag AS CHECKBOX DEFAULT 'X'.",
      "PARAMETERS p_rad1 RADIOBUTTON GROUP g1.",
      "PARAMETERS p_stat TYPE ty_status.",
      "PARAMETERS p_list TYPE c LENGTH 5 AS LISTBOX VISIBLE LENGTH 20.",
      "SELECT-OPTIONS s_date FOR p_date.",
      "SELECT-OPTIONS s_dyn FOR (gv_carrid).",
      "SELECT-OPTIONS: s_chain FOR gv_carrid,",
      "  s_last FOR gv_carrid.",
      "RANGES: r_chain FOR gv_carrid,",
      "  r_last FOR gv_carrid.",
      "START-OF-SELECTION.",
      "  p_date = p_date + 1.",
    ].join("\n"),
    filename: "zparams.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const members = result.classSource.split("\n").map((line) => line.trim()).filter((line) => line.startsWith("DATA mv_p_") || line.startsWith("DATA mv_s_"));
  assert.deepEqual(members, [
    "DATA mv_p_zzz TYPE i.",
    // LIKE can only name an attribute declared before it.
    "DATA mv_p_aaa LIKE mv_p_zzz.",
    "DATA mv_p_amount TYPE p LENGTH 8 DECIMALS 2.",
    "DATA mv_p_carr LIKE sflight-carrid.",
    "DATA mv_p_comp TYPE sflight-connid.",
    "DATA mv_p_count TYPE i.",
    "DATA mv_p_date TYPE d.",
    "DATA mv_p_ddic TYPE mara-matnr.",
    "DATA mv_p_flag TYPE c LENGTH 1.",
    "DATA mv_p_len TYPE c LENGTH 10.",
    "DATA mv_p_like LIKE gv_carrid.",
    "DATA mv_p_likec LIKE gc_code.",
    "DATA mv_p_likew LIKE mv_lo_writer.",
    "DATA mv_p_list TYPE c LENGTH 5.",
    "DATA mv_p_matnr TYPE matnr.",
    "DATA mv_p_numc TYPE n LENGTH 6.",
    "DATA mv_p_old TYPE c LENGTH 4.",
    "DATA mv_p_plain TYPE c LENGTH 1.",
    "DATA mv_p_rad1 TYPE c LENGTH 1.",
    "DATA mv_p_stat TYPE ty_status.",
    // Inside a chain the FOR target is followed by a comma.
    "DATA mv_s_chain LIKE RANGE OF gv_carrid.",
    "DATA mv_s_date LIKE RANGE OF mv_p_date.",
    // A dynamic FOR has no static type.
    "DATA mv_s_dyn TYPE RANGE OF string.",
    "DATA mv_s_last LIKE RANGE OF gv_carrid.",
  ]);
  assert.match(result.classSource, /DATA r_chain LIKE RANGE OF gv_carrid\./i);
  assert.match(result.classSource, /DATA r_last LIKE RANGE OF gv_carrid\./i);
  // Assignments keep ABAP's own conversion, and the screen value is only
  // rewritten, in template form, when the program changed it.
  assert.match(result.classSource, /^\s*mv_p_date = mv_p_date \+ 1\.$/m);
  assert.match(result.classSource, /IF ct_values\[ name = 'P_DATE' \]-value <> mv_p_date\.\s+ct_values\[ name = 'P_DATE' \]-value = \|\{ mv_p_date \}\|\.\s+ENDIF\./);
});

test("does not lift selection-screen layout elements into report state", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zlayout.",
      "SELECTION-SCREEN COMMENT /1(30) TEXT-001.",
      "SELECTION-SCREEN SKIP 1.",
      "PARAMETERS p_value TYPE c.",
    ].join("\n"),
    filename: "zlayout.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /DATA mv_cmt1/);
  assert.match(result.classSource, /DATA mv_p_value TYPE c\./);
});

test("applies supplied text-pool labels and warns for unresolved labels", async () => {
  const source = await fixture("zgg_ex_015.prog.abap");
  const resolved = await convertProgram({ source, filename: "zgg_ex_015.prog.abap", textPool: "TEXT-P_CARR = Carrier\n" });
  assert.match(resolved.classSource, /text = 'Carrier'/);
  assert.equal(resolved.diagnostics.some((item) => item.code === "GGCONV-W101"), false);

  const fallback = await convertProgram({ source, filename: "zgg_ex_015.prog.abap" });
  assert.ok(fallback.diagnostics.some((item) => item.code === "GGCONV-W101"));
});

test("skips missing-label warnings for hidden selection fields", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zhidden_labels.",
      "SELECTION-SCREEN BEGIN OF BLOCK visible WITH FRAME TITLE TEXT-001.",
      "PARAMETERS p_hidden TYPE c NO-DISPLAY.",
      "SELECT-OPTIONS s_hidden FOR sy-datum NO-DISPLAY.",
      "PARAMETERS p_visible TYPE c.",
      "SELECT-OPTIONS s_visible FOR sy-datum.",
      "SELECTION-SCREEN END OF BLOCK visible.",
    ].join("\n"),
    filename: "zhidden_labels.prog.abap",
    loadDynproMetadata: false,
  });

  const warnings = result.diagnostics.filter((item) => item.code === "GGCONV-W101");
  assert.deepEqual(warnings.map((item) => item.construct).sort(), ["P_VISIBLE", "S_VISIBLE", "TEXT-001"]);
  assert.equal(result.classSource.match(/no_display = abap_true/g)?.length, 2);
});

test("applies report metadata text symbols to selection labels and transaction headings", async () => {
  const filename = path.join(repositoryRoot, "converter", "test", "fixtures", "text_metadata.prog.abap");
  const result = await convertProgram({
    source: await fs.readFile(filename, "utf8"),
    filename,
  });
  assert.equal(result.supported, true);
  assert.equal(result.reportIR.description, "Metadata-backed selection");
  assert.equal(result.reportIR.selections[0].elements.find((item) => item.kind === "parameter").text, "Text value");
  assert.match(result.classSource, /text = 'Text from metadata'/);
  assert.match(result.classSource, /title = 'Main block heading'/);
  assert.match(result.classSource, /text = 'Apply metadata'/);
  assert.match(result.classSource, /text = 'First tab'/);
  assert.match(result.classSource, /description = 'Metadata-backed selection'/);
  assert.equal(result.diagnostics.some((item) => item.code === "GGCONV-W101"), false);
});

test("keeps the TPOOL report title for page headings when a harness description is supplied", async () => {
  const filename = path.join(repositoryRoot, "converter", "test", "fixtures", "text_metadata.prog.abap");
  const result = await convertProgram({
    source: await fs.readFile(filename, "utf8"),
    filename,
    description: "Harness description",
  });
  assert.equal(result.reportIR.reportTitle, "Metadata-backed selection");
  assert.equal(result.reportIR.description, "Harness description");
  assert.match(result.classSource, /METHOD zif_gg_report_v1~load_of_program\.[\s\S]*set_title\( 'Metadata-backed selection' \)/);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*set_title\( 'Metadata-backed selection' \)/);
});

test("strict mode reports an unsupported program kind without emitting", async () => {
  const result = await convertProgram({ source: "PROGRAM zpool.\nMODULE x INPUT.\nENDMODULE.\n", filename: "zpool.prog.abap" });
  assert.equal(result.supported, false);
  assert.equal(result.classSource, undefined);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E502"));
});

test("partial mode marks unsupported statements instead of dropping them", async () => {
  const result = await convertProgram({ source: "REPORT zpartial.\nPERFORM (lv_form).\n", filename: "zpartial.prog.abap", mode: "partial" });
  assert.equal(result.supported, false);
  assert.match(result.classSource, /TODO GGCONV/);
});

test("safe partial strategy emits a compilable diagnostic skeleton", async () => {
  const result = await convertProgram({
    source: "PROGRAM zpartial_skeleton.\nMODULE x INPUT.\nENDMODULE.\n",
    filename: "zpartial_skeleton.prog.abap",
    mode: "partial",
    partialStrategy: "skeleton",
  });
  assert.equal(result.supported, false);
  assert.match(result.classSource, /Partial conversion preview/);
  assert.doesNotMatch(result.classSource, /GGCONV-E305/);
  assert.doesNotMatch(result.classSource, /(?:^|\n)CLASS lcl_local DEFINITION/);
  assert.equal(result.manifest.partialStrategy, "skeleton");
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E202"));
});

test("partial conversion rejects empty generated dynpro module bodies", async () => {
  const result = await convertProgram({
    source: [
      "PROGRAM zempty_dynpro_modules.",
      "MODULE pbo OUTPUT.",
      "  PERFORM (lv_form).",
      "ENDMODULE.",
      "MODULE pai INPUT.",
      "ENDMODULE.",
    ].join("\n"),
    filename: "zempty_dynpro_modules.prog.abap",
    mode: "partial",
    partialStrategy: "skeleton",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{number: "0100"}],
      flowLogic: [{
        screen: "0100",
        pbo: [{name: "PBO"}],
        pai: [{name: "PAI"}],
        steps: [],
      }],
    },
  });
  assert.equal(result.supported, false);
  assert.equal(result.diagnostics.filter((item) => item.code === "GGCONV-E517").length, 2);
  assert.match(result.diagnostics.find((item) => item.code === "GGCONV-E517")?.suggestion ?? "", /module/i);
});

test("reports unsupported WRITE additions individually", async () => {
  const result = await convertProgram({ source: "REPORT zwrite.\nWRITE 'x' EXPONENT 2.\n", filename: "zwrite.prog.abap", mode: "partial" });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E516"));
  assert.match(result.classSource, /TODO GGCONV-E516: WRITE EXPONENT is unsupported/);
});

test("reports all seven DATASET statements as method safe", async () => {
  const statements = [
    "OPEN DATASET f FOR INPUT IN TEXT MODE ENCODING UTF-8.",
    "READ DATASET f INTO v.",
    "TRANSFER v TO f.",
    "CLOSE DATASET f.",
    "DELETE DATASET f.",
    "GET DATASET f POSITION p.",
    "SET DATASET f POSITION p.",
  ];
  const source = ["REPORT zdataset.", "DATA f TYPE string.", "DATA v TYPE string.", "DATA p TYPE i.", "START-OF-SELECTION.", ...statements].join("\n");
  const result = await convertProgram({source, filename: "zdataset.prog.abap"});
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E516"), JSON.stringify(result.diagnostics));
  const kinds = ["OpenDataset", "ReadDataset", "Transfer", "CloseDataset", "DeleteDataset", "GetDataset", "SetDataset"];
  for (const [index, kind] of kinds.entries()) {
    const capability = result.reportIR.capabilities.find((item) => item.kind === kind);
    assert.equal(capability?.construct, statements[index], kind);
    assert.equal(capability.status, "supported", kind);
  }
});

test("lowers classic named WRITE hotspot and color formatting", async () => {
  const result = await convertProgram({
    source: "REPORT zwrite_classic.\nSTART-OF-SELECTION.\nWRITE 15 'Program' HOTSPOT COLOR COL_KEY.\n",
    filename: "zwrite_classic.prog.abap",
    className: "ZCL_WRITE_CLASSIC",
    transactionCode: "ZWRCLASS",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /GGCONV-E516/);
  assert.match(result.classSource, /format = VALUE #\( color = zif_gg_list_proc_types_v1=>color_key hotspot = abap_true \)/);
});

test("lowers dynamic WRITE color with spacing and intensity additions", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zwrite_dynamic_color.",
      "DATA item_text TYPE string VALUE 'row'.",
      "DATA line_color TYPE i VALUE 5.",
      "START-OF-SELECTION.",
      "  WRITE: / item_text NO-GAP COLOR = line_color INTENSIFIED ON.",
    ].join("\n"),
    filename: "zwrite_dynamic_color.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(result.diagnostics.filter((item) => item.code === "GGCONV-E516"), []);
  assert.match(flat(result.classSource),
    /text = lo_writer->format_value\( iv_value = item_text \) format = VALUE #\( color = line_color intensified = abap_true \) placement = VALUE #\( new_line = abap_true no_gap = abap_true \)/);
});

test("lowers classic list color constants through the scaffold interface", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zwrite_color_constant.",
      "DATA lv_color TYPE i.",
      "START-OF-SELECTION.",
      "  lv_color = COND #( WHEN sy-batch = abap_true THEN col_normal ELSE col_negative ).",
      "  FORMAT COLOR = lv_color.",
      "  WRITE / sy-pagno.",
      "  WRITE lv_color.",
    ].join("\n"),
    filename: "zwrite_color_constant.prog.abap",
    className: "ZCL_WRITE_COLOR_CONSTANT",
    transactionCode: "ZWRCOL",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /abap\.builtin\.col_(?:normal|negative)/);
  assert.match(result.classSource, /zif_gg_list_proc_types_v1=>color_normal/);
  assert.match(result.classSource, /zif_gg_list_proc_types_v1=>color_negative/);
  assert.match(result.classSource, /set_format\( VALUE #\( BASE lo_writer->get_format\( \) color = lv_color \) \)/i);
  assert.match(result.classSource, /io_session->get_list\( \)->get_context\( \)-page/);
});

test("lowers classic currency WRITE formatting and list paging commands", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zwrite_currency LINE-COUNT 10(2).",
      "DATA gv_price TYPE p DECIMALS 2.",
      "DATA gv_currency TYPE c LENGTH 3.",
      "START-OF-SELECTION.",
      "WRITE / 'Currency'.",
      "WRITE 10 gv_price CURRENCY gv_currency.",
      "AT USER-COMMAND.",
      "  CASE sy-ucomm.",
      "    WHEN 'TOP'. SCROLL LIST TO FIRST PAGE.",
      "    WHEN 'BOTTOM'. SCROLL LIST TO LAST PAGE.",
      "  ENDCASE.",
    ].join("\n"),
    filename: "zwrite_currency.prog.abap",
    className: "ZCL_WRITE_CURRENCY",
    transactionCode: "ZWRCUR",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(untitled(result.diagnostics), []);
  assert.match(result.classSource, /write_format = VALUE #\( currency = \|\{ gv_currency \}\| \)/);
  assert.match(result.classSource, /lo_writer->scroll_to_first_page\( \)\./);
  assert.match(result.classSource, /lo_writer->scroll_to_last_page\( \)\./);
});

test("rewrites system fields in every carried-over statement, not only in conditions", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zvalues.",
      "DATA gv_text TYPE string.",
      "DATA gv_program TYPE sy-repid.",
      "START-OF-SELECTION.",
      "  IF sy-ucomm = 'sy-ucomm'.",
      "    gv_text = 'x'.",
      "  ENDIF.",
      "  WRITE 'x'.",
      "AT LINE-SELECTION.",
      "  CHECK sy-lsind < 3.",
      "  WHILE sy-lsind > 5.",
      "  ENDWHILE.",
      "  CONCATENATE 'Level' sy-lsind INTO gv_text SEPARATED BY space.",
    ].join("\n"),
    filename: "zvalues.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const level = "io_session->get_list( )->get_context( )-level";
  assert.ok(result.classSource.includes(`CHECK ${level} < 3.`));
  assert.ok(result.classSource.includes(`WHILE ${level} > 5.`));
  // CONCATENATE takes data objects only, so the session value cannot replace the field.
  assert.ok(result.classSource.includes("CONCATENATE 'Level' sy-lsind INTO gv_text SEPARATED BY space."));
  // START-OF-SELECTION has no iv_ucomm parameter, and a literal is not a field.
  assert.ok(result.classSource.includes("IF sy-ucomm = 'sy-ucomm'."));
  // A declaration keeps naming the system field's type.
  assert.match(result.classSource, /DATA gv_program TYPE sy-repid\./);
});

test("writes NO-GROUPING fields without the addition", async () => {
  const result = await convertProgram({
    source: [
      "REPORT znogrouping.",
      "TYPES: BEGIN OF ty_date, count TYPE i, END OF ty_date.",
      "DATA ls_date TYPE ty_date.",
      "START-OF-SELECTION.",
      "  WRITE ls_date-count NO-GROUPING.",
      "  WRITE: / ls_date-count NO-GROUPING NO-ZERO, 20 ls_date-count NO-GROUPING.",
    ].join("\n"),
    filename: "znogrouping.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /lo_writer->write_field\( VALUE #\( text = lo_writer->format_value\( iv_value = ls_date-count \) \) \)\./);
  assert.match(result.classSource, /text = lo_writer->format_value\( iv_value = ls_date-count \) placement = VALUE #\( new_line = abap_true \) write_format = VALUE #\( no_zero = abap_true \)/);
  assert.match(result.classSource, /text = lo_writer->format_value\( iv_value = ls_date-count \) placement = VALUE #\( position = 20 \)/);
  assert.doesNotMatch(result.classSource, /NO-GROUPING|TODO GGCONV/i);
});

test("writes INVERSE and INTENSIFIED as field format", async () => {
  const result = await convertProgram({
    source: "REPORT zwrite_inverse.\nSTART-OF-SELECTION.\nWRITE 'A' INVERSE.\nWRITE 'B' INTENSIFIED ON INVERSE ON.\n",
    filename: "zwrite_inverse.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /text = 'A' format = VALUE #\( inverse = abap_true \)/);
  assert.match(result.classSource, /text = 'B' format = VALUE #\( intensified = abap_true inverse = abap_true \)/);
  assert.doesNotMatch(result.classSource, /\bINVERSE\b|\bINTENSIFIED\b|\bON \}/);
});

test("rejects WRITE format switches the writer cannot turn off", async () => {
  for (const addition of ["INVERSE OFF", "INTENSIFIED = gv_flag", "HOTSPOT OFF"]) {
    const result = await convertProgram({
      source: `REPORT zwrite_off.\nDATA gv_flag TYPE abap_bool.\nSTART-OF-SELECTION.\nWRITE 'A' ${addition}.\n`,
      filename: "zwrite_off.prog.abap",
      mode: "partial",
    });
    assert.match(result.classSource, new RegExp(`TODO GGCONV-E516: WRITE ${addition.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")} is unsupported`), addition);
    const diagnostic = result.diagnostics.find((item) => item.code === "GGCONV-E516");
    assert.match(diagnostic?.message ?? "", new RegExp(`WRITE ${addition.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}`), addition);
  }
});

test("lowers ULINE position and length with and without AT", async () => {
  const result = await convertProgram({
    source: "REPORT zuline.\nSTART-OF-SELECTION.\nULINE AT /1(40).\nULINE /5(10).\nULINE AT 3.\nULINE (20).\nULINE.\n",
    filename: "zuline.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const ulines = [...result.classSource.matchAll(/lo_writer->uline\( VALUE #\((.*?)\) \)/g)].map((match) => match[1].trim());
  assert.deepEqual(ulines, ["position = 1 length = 40", "position = 5 length = 10", "position = 3", "length = 20", ""]);
});

test("keeps the event signature of a static event handler and binds owner and session on SET HANDLER", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zevt.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "DATA gv_count TYPE i.",
      "CLASS lcl_events DEFINITION.",
      "  PUBLIC SECTION.",
      "    CLASS-METHODS handle_toolbar",
      "                FOR EVENT toolbar OF cl_gui_alv_grid",
      "      IMPORTING e_object e_interactive.",
      "    CLASS-METHODS add IMPORTING iv_value TYPE i.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD handle_toolbar.",
      "    add( 1 ).",
      "    MESSAGE 'toolbar' TYPE 'S'.",
      "  ENDMETHOD.",
      "  METHOD add.",
      "    gv_count = gv_count + iv_value.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  SET HANDLER lcl_events=>handle_toolbar FOR go_grid.",
    ].join("\n"),
    filename: "zevt.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const helper = result.helperSources.find((item) => item.className === "ZCL_EVT_H1").source;
  assert.match(helper, /CLASS-METHODS handle_toolbar FOR EVENT toolbar OF cl_gui_alv_grid IMPORTING e_object e_interactive\./);
  assert.match(helper, /CLASS-DATA go_owner TYPE REF TO zcl_evt\./);
  assert.match(helper, /CLASS-DATA go_session TYPE REF TO zif_gg_session_v1\./);
  // Other static methods keep the bridge parameters, and calls to them pass the stored pair.
  assert.match(flat(helper), /CLASS-METHODS add IMPORTING iv_value TYPE i io_owner TYPE REF TO zcl_evt io_session TYPE REF TO zif_gg_session_v1\./);
  assert.match(flat(helper), / add\( io_owner = go_owner io_session = go_session iv_value = 1 \)\./);
  assert.match(helper, /go_session->message\(/);
  assert.match(result.classSource, /zcl_evt_h1=>go_owner = me\.\s+zcl_evt_h1=>go_session = io_session\.\s+SET HANDLER zcl_evt_h1=>handle_toolbar FOR go_grid\./);
});

test("accepts LOOP TRANSPORTING NO FIELDS and REFERENCE INTO without a work area", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zloopnofields.",
      "TYPES: BEGIN OF ty_row, configuration TYPE i, client_id TYPE i, END OF ty_row.",
      "DATA gt_old TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.",
      "DATA ls_data TYPE ty_row.",
      "DATA gv_count TYPE i.",
      "START-OF-SELECTION.",
      "  LOOP AT gt_old TRANSPORTING NO FIELDS",
      "      WHERE configuration <> ls_data-configuration",
      "      AND client_id = ls_data-client_id.",
      "    gv_count = gv_count + 1.",
      "  ENDLOOP.",
      "  LOOP AT gt_old REFERENCE INTO DATA(lr_row).",
      "    gv_count = gv_count + lr_row->client_id.",
      "  ENDLOOP.",
    ].join("\n"),
    filename: "zloopnofields.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /LOOP AT gt_old TRANSPORTING NO FIELDS WHERE configuration <> ls_data-configuration AND client_id = ls_data-client_id\./);
  assert.match(result.classSource, /DATA lr_row TYPE REF TO ty_row\./);
  assert.match(result.classSource, /LOOP AT gt_old REFERENCE INTO lr_row\./);
});

test("keeps INCLUDE TYPE and INCLUDE STRUCTURE inside their structure", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zincl.",
      "TYPES: BEGIN OF ty_alv,",
      "         show_payload TYPE icon_d.",
      "         INCLUDE TYPE zlog.",
      "TYPES END OF ty_alv.",
      "TYPES: BEGIN OF ty_renamed.",
      "         INCLUDE TYPE zlog AS log RENAMING WITH SUFFIX _l.",
      "TYPES:   extra TYPE i,",
      "       END OF ty_renamed.",
      "DATA: BEGIN OF gs_row.",
      "        INCLUDE STRUCTURE zlog.",
      "DATA:   flag TYPE c LENGTH 1,",
      "      END OF gs_row.",
      "START-OF-SELECTION.",
      "  PERFORM fill.",
      "FORM fill.",
      "  TYPES: BEGIN OF ty_local,",
      "           id TYPE i.",
      "           INCLUDE TYPE zlog.",
      "  TYPES END OF ty_local.",
      "  DATA ls_local TYPE ty_local.",
      "  CLEAR ls_local.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zincl.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /TYPES: BEGIN OF ty_alv, show_payload TYPE icon_d\.\s+INCLUDE TYPE zlog\.\s+TYPES END OF ty_alv\./);
  assert.match(result.classSource, /TYPES BEGIN OF ty_renamed\.\s+INCLUDE TYPE zlog AS log RENAMING WITH SUFFIX _l\.\s+TYPES: extra TYPE i, END OF ty_renamed\./);
  assert.match(result.classSource, /DATA BEGIN OF gs_row\.\s+INCLUDE STRUCTURE zlog\.\s+DATA: flag TYPE c LENGTH 1, END OF gs_row\./);
  assert.match(result.classSource, /TYPES BEGIN OF ty_local\.\s+TYPES id TYPE i\.\s+INCLUDE TYPE zlog\.\s+TYPES END OF ty_local\./);
  // ty_alv and the FORM-local copy; INCLUDE must not leak into event methods.
  assert.equal(result.classSource.match(/INCLUDE TYPE zlog\./g).length, 2);
});

test("terminates each element of a chained statement", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zchain.",
      "DATA: gv_a TYPE i, gv_b TYPE string, gt_c TYPE STANDARD TABLE OF i WITH EMPTY KEY.",
      "START-OF-SELECTION.",
      "  CLEAR: gv_a, gv_b.",
      "  ADD: 1 TO gv_a, 2 TO gv_a.",
      "  APPEND: 1 TO gt_c, 2 TO gt_c.",
      "  CONDENSE: gv_b, gv_b NO-GAPS.",
    ].join("\n"),
    filename: "zchain.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  for (const statement of ["CLEAR gv_a.", "CLEAR gv_b.", "ADD 1 TO gv_a.", "ADD 2 TO gv_a.", "APPEND 1 TO gt_c.", "APPEND 2 TO gt_c.", "CONDENSE gv_b.", "CONDENSE gv_b NO-GAPS."]) {
    assert.ok(result.classSource.includes(`    ${statement}\n`), `expected ${statement} in the generated class`);
  }
  assert.doesNotMatch(result.classSource, /^\s+(CLEAR|ADD|APPEND|CONDENSE)\b.*,$/m);
});

test("carries statements without a lowering rule over as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zno_rule.",
      "DATA gv_start TYPE i.",
      "DATA gv_text TYPE string.",
      "START-OF-SELECTION.",
      "  GET RUN TIME FIELD gv_start.",
      "  CONCATENATE 'a' 'b' INTO gv_text.",
      "  CONDENSE gv_text.",
      "  WHILE gv_start < 10.",
      "    gv_start = gv_start + 1.",
      "  ENDWHILE.",
      "  WAIT UP TO 1 SECONDS.",
    ].join("\n"),
    filename: "zno_rule.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(untitled(result.diagnostics).filter((item) => item.severity !== "info"), []);
  for (const statement of ["GET RUN TIME FIELD gv_start.", "CONCATENATE 'a' 'b' INTO gv_text.", "CONDENSE gv_text.", "WHILE gv_start < 10.", "ENDWHILE.", "WAIT UP TO 1 SECONDS."]) {
    assert.ok(result.classSource.includes(statement), `expected ${statement} in the generated class`);
  }
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("marks dynamic WRITE calls before lowering", () => {
  const dynamic = dynamicWriteOperand({kind: "Write", text: "WRITE (get_target( ))."});
  assert.equal(dynamic?.supported, false);
});

test("lowers dynamic WRITE substring operands without treating them as calls", async () => {
  const result = await convertProgram({
    source: "REPORT zdynamic_write_substring.\nDATA gv_name TYPE string.\nWRITE (gv_name(10)).\n",
    filename: "zdynamic_write_substring.prog.abap",
    transactionCode: "ZDWSUB",
    mode: "partial",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /dynamic WRITE operand/);
  assert.match(result.classSource, /CASE gv_name\(10\)\./);
});

test("evaluates unsupported dynamic WRITE operands once before guarded fallback assignment", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_write_fallback.",
      "DATA gv_name TYPE string.",
      "DATA gv_offset TYPE i.",
      "START-OF-SELECTION.",
      "  WRITE / (gv_name+gv_offset(8)).",
    ].join("\n"),
    filename: "zdynamic_write_fallback.prog.abap",
    className: "ZDYNWFALLBACK",
    transactionCode: "ZDYNWFALL",
    mode: "partial",
  });
  assert.equal(result.supported, false);
  assert.match(result.classSource, /DATA lv_ggconv_dynamic_name TYPE string\.[\s\S]*lv_ggconv_dynamic_name = gv_name\+gv_offset\(8\)\./);
  assert.match(result.classSource, /ASSIGN \(lv_ggconv_dynamic_name\) TO <ggconv_dynamic_value>\./);
  assert.equal((result.classSource.match(/gv_name\+gv_offset\(8\)/g) ?? []).length, 1);
  assert.match(result.classSource, /TODO GGCONV-E501: dynamic WRITE target/);
});

test("lowers balanced dynamic WRITE name expressions without duplicating them", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_write_expression.",
      "DATA gv_prefix TYPE string.",
      "DATA gv_value TYPE string.",
      "START-OF-SELECTION.",
      "  gv_prefix = 'XGV_VALUE'.",
      "  gv_value = 'expression'.",
      "  WRITE / (gv_prefix+1(8)).",
    ].join("\n"),
    filename: "zdynamic_write_expression.prog.abap",
    className: "ZDYNWRITEEXPR",
    transactionCode: "ZDYNWEXPR",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /CASE gv_prefix\+1\(8\)\./);
  assert.equal((result.classSource.match(/gv_prefix\+1\(8\)/g) ?? []).length, 1);
  assert.match(result.classSource, /write_field\( VALUE #\( text = lo_writer->format_value\( iv_value = gv_value \)/);
});

test("lowers dynamic WRITE variable names with a guarded known-target dispatch", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_write_supported.",
      "DATA gv_name TYPE string.",
      "DATA gv_value TYPE string.",
      "START-OF-SELECTION.",
      "  gv_name = 'GV_VALUE'.",
      "  WRITE / (gv_name).",
    ].join("\n"),
    filename: "zdynamic_write_supported.prog.abap",
    transactionCode: "ZDYNWRITE",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /dynamic WRITE operand/);
  assert.match(result.classSource, /CASE gv_name\.[\s\S]*WHEN 'GV_VALUE'\.[\s\S]*write_field\( VALUE #\( text = lo_writer->format_value\( iv_value = gv_value \) placement = VALUE #\( new_line = abap_true \) \) \)\.[\s\S]*WHEN OTHERS\.[\s\S]*ENDCASE\./);
});

test("keeps lowered dynamic WRITE expression exceptions inside their source TRY block", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_write_exception.",
      "DATA gv_prefix TYPE string.",
      "DATA gv_value TYPE string.",
      "START-OF-SELECTION.",
      "TRY.",
      "  WRITE / (gv_prefix+1(8)).",
      "CATCH cx_sy_range_out_of_bounds.",
      "  gv_value = 'range-error'.",
      "ENDTRY.",
    ].join("\n"),
    filename: "zdynamic_write_exception.prog.abap",
    transactionCode: "ZDYNWEXC",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /TRY\.[\s\S]*CASE gv_prefix\+1\(8\)\.[\s\S]*CATCH cx_sy_range_out_of_bounds\.[\s\S]*ENDTRY\./);
});

test("preserves shipped frontend service operations", async () => {
  const result = await convertProgram({
    source: "REPORT zdesktop.\nCALL METHOD cl_gui_frontend_services=>execute.\n",
    filename: "desktop.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E514|TODO GGCONV-E501/);
  assert.match(result.classSource, /cl_gui_frontend_services=>execute/);
});

test("diagnoses dynamic PERFORM instead of emitting a guessed call", async () => {
  const result = await convertProgram({ source: "REPORT zperform.\nPERFORM (lv_form).\n", filename: "zperform.prog.abap", mode: "partial" });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E401"));
  assert.match(result.classSource, /TODO GGCONV-E401/);
  const diagnostic = result.diagnostics.find((item) => item.code === "GGCONV-E401");
  assert.match(diagnostic?.message ?? "", /runtime PERFORM name \(lv_form\) cannot be proven/);
  assert.match(diagnostic?.suggestion ?? "", /host adapter/);

});

test("dispatches a dynamic PERFORM when a by-value FORM parameter has a closed set of local targets", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_perform_dispatch.",
      "DATA gv_result TYPE i.",
      "START-OF-SELECTION.",
      "  PERFORM route USING 'top-of-page'.",
      "  PERFORM route USING 'display-count'.",
      "FORM route USING VALUE(iv_form) TYPE string.",
      "  PERFORM (iv_form) IF FOUND CHANGING gv_result.",
      "ENDFORM.",
      "FORM top-of-page CHANGING cv_result TYPE i.",
      "  cv_result = cv_result + 1.",
      "ENDFORM.",
      "FORM display-count CHANGING cv_result TYPE i.",
      "  cv_result = cv_result + 2.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zdynamic_perform_dispatch.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(result.diagnostics.filter((item) => item.code === "GGCONV-E401" || item.code === "GGCONV-E202"), []);
  const route = flat(result.classSource).match(/METHOD form_route\.[\s\S]*?ENDMETHOD\./)?.[0] ?? "";
  assert.match(route, /CASE to_upper\( condense\( val = iv_form \) \)\./);
  assert.match(route, /WHEN 'TOP-OF-PAGE'\.[\s\S]*form_top_of_page\([\s\S]*cv_result = gv_result/);
  assert.match(route, /WHEN 'DISPLAY-COUNT'\.[\s\S]*form_display_count\([\s\S]*cv_result = gv_result/);
  assert.match(route, /WHEN OTHERS\.\s+sy-subrc = 4\./);
  assert.deepEqual(result.reportIR.routines.map((routine) => routine.methodName), ["form_route", "form_top_of_page", "form_display_count"]);
});

test("carries object creation and method calls over as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zcalls.",
      "DATA go_calc TYPE REF TO zcl_calc.",
      "DATA go_any TYPE REF TO object.",
      "DATA gv_method TYPE string VALUE 'RUN'.",
      "START-OF-SELECTION.",
      "  CREATE OBJECT go_calc.",
      "  CREATE OBJECT go_any TYPE zcl_calc EXPORTING iv_start = 1.",
      "  zcl_calc=>reset( ).",
      "  CALL METHOD zcl_calc=>log EXPORTING iv_text = 'x'.",
      "  go_calc->add( 2 ).",
      "  CALL METHOD go_any->(gv_method).",
      "  CALL METHOD (gv_method).",
      "  cl_gui_frontend_services=>clipboard_export( ).",
    ].join("\n"),
    filename: "zcalls.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /CREATE OBJECT go_calc\./);
  assert.match(result.classSource, /CREATE OBJECT go_any TYPE zcl_calc\s+EXPORTING iv_start = 1\./);
  assert.match(result.classSource, /zcl_calc=>reset\( \)\./);
  assert.match(result.classSource, /CALL METHOD zcl_calc=>log EXPORTING iv_text = 'x'\./);
  assert.match(result.classSource, /go_calc->add\( 2 \)\./);
  assert.match(result.classSource, /CALL METHOD go_any->\(gv_method\)\./);
  assert.match(result.classSource, /CALL METHOD \(gv_method\)\./);
  assert.match(result.classSource, /cl_gui_frontend_services=>clipboard_export\( \)\./);
});

test("still rewrites object creation for report-local classes", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zlocalcreate.",
      "CLASS lcl_app DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_app IMPLEMENTATION.",
      "  METHOD run.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "DATA go_app TYPE REF TO lcl_app.",
      "START-OF-SELECTION.",
      "  CREATE OBJECT go_app.",
      "  go_app->run( ).",
    ].join("\n"),
    filename: "zlocalcreate.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(flat(result.classSource), /CREATE OBJECT go_app EXPORTING io_owner = me io_session = io_session\./);
  assert.match(result.classSource, /go_app->run\( \)\./);
});

test("passes the owner and session to inferred constructors inside local methods", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zinferred_create.",
      "CLASS lcl_item DEFINITION.",
      "  PUBLIC SECTION.",
      "ENDCLASS.",
      "CLASS lcl_item IMPLEMENTATION.",
      "ENDCLASS.",
      "CLASS lcl_events DEFINITION.",
      "  PUBLIC SECTION.",
      "    CLASS-METHODS create.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD create.",
      "    DATA lo_item TYPE REF TO lcl_item.",
      "    lo_item = NEW #( ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  lcl_events=>create( ).",
    ].join("\n"),
    filename: "zinferred_create.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(flat(result.helperSources[1].source), /lo_item = NEW #\( io_owner = io_owner io_session = io_session \)\./i);
});

test("carries event registrations over as written", async () => {
  const source = [
    "REPORT zglobalhandler.",
    "CLASS lcl_events DEFINITION.",
    "  PUBLIC SECTION.",
    "    METHODS on_changed FOR EVENT changed OF zcl_model IMPORTING sender.",
    "    CLASS-METHODS on_created FOR EVENT created OF zcl_model.",
    "ENDCLASS.",
    "CLASS lcl_events IMPLEMENTATION.",
    "  METHOD on_changed.",
    "  ENDMETHOD.",
    "  METHOD on_created.",
    "  ENDMETHOD.",
    "ENDCLASS.",
    "DATA go_model TYPE REF TO zcl_model.",
    "DATA go_events TYPE REF TO lcl_events.",
    "DATA go_logger TYPE REF TO zcl_logger.",
    "START-OF-SELECTION.",
    "  go_model = NEW #( ).",
    "  go_events = NEW #( ).",
    "  SET HANDLER go_events->on_changed FOR go_model.",
    "  SET HANDLER go_events->on_changed FOR ALL INSTANCES ACTIVATION abap_false.",
    "  SET HANDLER lcl_events=>on_created.",
    "  SET HANDLER go_logger->on_changed go_logger->on_deleted FOR ALL INSTANCES.",
    "  SET HANDLER go_unknown->(lv_name) FOR go_anything.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zglobalhandler.prog.abap" });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(flat(result.classSource), /go_events = NEW #\( io_owner = me io_session = io_session \)\./i);
  assert.match(flat(result.classSource), /go_model = NEW #\( \)\./i);
  assert.match(result.classSource, /SET HANDLER go_events->on_changed FOR go_model\./);
  assert.match(result.classSource, /SET HANDLER go_events->on_changed FOR ALL INSTANCES ACTIVATION abap_false\./);
  assert.match(result.classSource, /SET HANDLER zcl_globalhandler_h1=>on_created\./);
  assert.match(result.classSource, /SET HANDLER go_logger->on_changed go_logger->on_deleted FOR ALL INSTANCES\./);
  assert.match(result.classSource, /SET HANDLER go_unknown->\(lv_name\) FOR go_anything\./);
});

test("converts local FORM parameters to typed methods and PERFORM calls", async () => {
  const source = [
    "REPORT zform.",
    "DATA gv_result TYPE i.",
    "FORM add USING iv_left TYPE i CHANGING cv_result TYPE i.",
    "  cv_result = iv_left.",
    "ENDFORM.",
    "START-OF-SELECTION.",
    "PERFORM add USING 1 CHANGING gv_result.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zform.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /METHODS form_add[\s\S]*IMPORTING[\s\S]*io_session\s+TYPE REF TO zif_gg_session_v1[\s\S]*iv_left\s+TYPE i[\s\S]*CHANGING[\s\S]*cv_result\s+TYPE i/);
  assert.match(result.classSource, /form_add\([\s\S]*EXPORTING[\s\S]*io_session\s*=\s*io_session[\s\S]*iv_left\s*=\s*1[\s\S]*CHANGING[\s\S]*cv_result\s*=\s*gv_result/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("normalizes BOM and newline variants before hashing", async () => {
  const lf = "REPORT znewline.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n";
  const crlf = `\uFEFF${lf.replaceAll("\n", "\r\n")}`;
  const first = await convertProgram({ source: lf, filename: "znewline.prog.abap" });
  const second = await convertProgram({ source: crlf, filename: "znewline.prog.abap" });
  assert.equal(first.manifest.sourceHash, second.manifest.sourceHash);
  assert.equal(first.classSource, second.classSource);
  assert.equal(first.sourceMap[0].start.line, 3);
  assert.deepEqual(first.sourceMap, second.sourceMap);
});

test("preserves UTF-8 literals and comments through the parser adapter", async () => {
  const result = await convertProgram({
    source: "REPORT zutf8.\n* Grüße 世界\nSTART-OF-SELECTION.\nWRITE 'Grüße 世界'.\n",
    filename: "zutf8.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /Grüße 世界/);
  assert.match(result.classSource, /\* Grüße 世界/);
});

test("reports parser locations and include cycles", async () => {
  const malformed = await convertProgram({ source: "REPORT zbad.\nTHIS IS NOT ABAP.\n", filename: "zbad.prog.abap" });
  assert.equal(malformed.supported, false);
  assert.equal(malformed.diagnostics.find((item) => item.code === "GGCONV-E201").start.line, 2);

  const cycle = await convertProgram({
    source: "REPORT zcycle.\nINCLUDE one.\n",
    filename: "zcycle.prog.abap",
    resolveInclude: async (name) => name === "one" ? "INCLUDE two.\n" : "INCLUDE one.\n",
  });
  assert.ok(cycle.diagnostics.some((item) => item.code === "GGCONV-E104"));
});

test("anchors include diagnostics on the INCLUDE line", async () => {
  const missing = await convertProgram({
    source: "REPORT zinc.\nDATA gv_x TYPE i.\n\nINCLUDE zmissing.\n",
    filename: "zinc.prog.abap",
    resolveInclude: async () => undefined,
  });
  const diagnostic = missing.diagnostics.find((item) => item.code === "GGCONV-E102");
  assert.ok(diagnostic);
  assert.equal(diagnostic.start.line, 4);
});

test("attempts optional INCLUDE ... IF FOUND and tolerates a missing one", async () => {
  const content = "DATA gv_from_include TYPE i.\n";
  const resolvable = await convertProgram({
    source: "REPORT zinc_optional.\nINCLUDE zoptional IF FOUND.\n",
    filename: "zinc_optional.prog.abap",
    resolveInclude: async (name) => name === "zoptional" ? content : undefined,
  });
  assert.ok(!resolvable.diagnostics.some((item) => item.code === "GGCONV-E102"));
  assert.match(resolvable.classSource, /gv_from_include/);

  const absent = await convertProgram({
    source: "REPORT zinc_optional_missing.\nINCLUDE zabsent IF FOUND.\n",
    filename: "zinc_optional_missing.prog.abap",
    resolveInclude: async () => undefined,
  });
  assert.ok(!absent.diagnostics.some((item) => item.code === "GGCONV-E102"));
});

test("keeps dynamic MESSAGE DISPLAY LIKE out of the text and into display_like", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zmsg_display.",
      "DATA gv_text TYPE string.",
      "START-OF-SELECTION.",
      "  MESSAGE gv_text TYPE 'S' DISPLAY LIKE 'E'.",
    ].join("\n"),
    filename: "zmsg_display.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /is_message = VALUE #\( type = zif_gg_session_types_v1=>message_type_success display_like = zif_gg_session_types_v1=>message_type_error \)\s+ia_text {4}= gv_text \)\./);
  assert.doesNotMatch(result.classSource, /DISPLAY LIKE/);

  const literal = await convertProgram({
    source: "REPORT zmsg_display_lit.\nSTART-OF-SELECTION.\nMESSAGE 'looks like an error' TYPE 'S' DISPLAY LIKE 'E'.\n",
    filename: "zmsg_display_lit.prog.abap",
  });
  assert.match(literal.classSource, /type = zif_gg_session_types_v1=>message_type_success text = 'looks like an error' display_like = zif_gg_session_types_v1=>message_type_error/);
});

test("lowers a tabbed selection block and tracks its active tab", async () => {
  const result = await convertProgram({
    source: [
      "REPORT ztabbed.",
      "SELECTION-SCREEN BEGIN OF SCREEN 101 AS SUBSCREEN.",
      "PARAMETERS p_one TYPE i.",
      "SELECTION-SCREEN END OF SCREEN 101.",
      "SELECTION-SCREEN BEGIN OF SCREEN 102 AS SUBSCREEN.",
      "SELECTION-SCREEN BEGIN OF BLOCK b2.",
      "PARAMETERS p_two TYPE i.",
      "SELECTION-SCREEN END OF BLOCK b2.",
      "SELECTION-SCREEN END OF SCREEN 102.",
      "SELECTION-SCREEN BEGIN OF TABBED BLOCK tabs FOR 5 LINES.",
      "SELECTION-SCREEN TAB (20) tab1 USER-COMMAND ucomm1 DEFAULT SCREEN 101.",
      "SELECTION-SCREEN TAB (20) tab2 USER-COMMAND ucomm2 DEFAULT SCREEN 102.",
      "SELECTION-SCREEN END OF BLOCK tabs.",
      "INITIALIZATION.",
      "  tabs-activetab = 'UCOMM1'.",
      "AT SELECTION-SCREEN.",
      "  CASE tabs-activetab.",
      "    WHEN 'UCOMM2'.",
      "      MESSAGE 'second' TYPE 'S'.",
      "  ENDCASE.",
      "START-OF-SELECTION.",
      "  WRITE p_one.",
    ].join("\n"),
    filename: "ztabbed.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  // END OF BLOCK closes the tabbed block, and still closes a plain one.
  assert.match(result.classSource, /add_tab\( VALUE #\( name = 'TAB2'[^\n]*\n\s*io_builder->end_tabbed_block\( \)\./);
  assert.match(result.classSource, /name = 'P_TWO'[^\n]*\n\s*io_builder->end_block\( \)\./);
  assert.match(result.classSource, /IF iv_ucomm = 'UCOMM1' OR iv_ucomm = 'UCOMM2'\.\s+mv_active_tab = iv_ucomm\.\s+ENDIF\./);
  assert.match(result.classSource, /^\s*CASE mv_active_tab\.$/m);
  assert.match(result.classSource, /IF mv_active_tab IS INITIAL\.\s+mv_active_tab = 'UCOMM1'\./);
  assert.doesNotMatch(result.classSource, /tabs-activetab/i);
});

test("keeps selection subscreen 100 apart from the standard selection screen", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zsubscreen100.",
      "SELECTION-SCREEN BEGIN OF SCREEN 100 AS SUBSCREEN.",
      "PARAMETERS p_one TYPE i.",
      "SELECTION-SCREEN END OF SCREEN 100.",
      "SELECTION-SCREEN BEGIN OF TABBED BLOCK tabs FOR 5 LINES.",
      "SELECTION-SCREEN TAB (20) tab1 USER-COMMAND ucomm1 DEFAULT SCREEN 100.",
      "SELECTION-SCREEN END OF BLOCK tabs.",
      "PARAMETERS p_main TYPE i.",
    ].join("\n"),
    filename: "zsubscreen100.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /begin_screen\( VALUE #\( number = '0100' as_subscreen = abap_true \) \)\.\s+io_builder->add_parameter\( VALUE #\( name = 'P_ONE'[^\n]*\n\s*io_builder->end_screen\( \)\./);
  // The tabbed block and P_MAIN belong to the standard selection screen.
  assert.match(result.classSource, /build_screen\.\s+io_builder->begin_tabbed_block\(/);
  assert.match(result.classSource, /end_tabbed_block\( \)\.\s+io_builder->add_parameter\( VALUE #\( name = 'P_MAIN'/);
});

test("passes an integer selection default as text without the sign blank", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zintdefault.",
      "PARAMETERS p_count TYPE i DEFAULT 3.",
      "SELECT-OPTIONS s_count FOR p_count DEFAULT 1 TO 9.",
    ].join("\n"),
    filename: "zintdefault.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /name = 'P_COUNT'[^\n]*default = '3' \)/);
  assert.match(result.classSource, /name = 'S_COUNT'[^\n]*low = '1' high = '9' \)/);
});

test("lowers selection-screen PAI details the way SAP runs them", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zpai_details.",
      "TABLES sscrfields.",
      "DATA gt_values TYPE STANDARD TABLE OF ddshretval WITH DEFAULT KEY.",
      "PARAMETERS p_show AS CHECKBOX USER-COMMAND toggle.",
      "PARAMETERS p_det TYPE c LENGTH 10 MODIF ID det.",
      "PARAMETERS p_list TYPE c LENGTH 5 AS LISTBOX VISIBLE LENGTH 10 OBLIGATORY.",
      "SELECTION-SCREEN BEGIN OF BLOCK b1.",
      "PARAMETERS p_blk TYPE c LENGTH 10.",
      "SELECTION-SCREEN END OF BLOCK b1.",
      "AT SELECTION-SCREEN OUTPUT.",
      "  LOOP AT SCREEN.",
      "    IF screen-group1 = 'DET'.",
      "      screen-active = 0.",
      "      screen-required = 1.",
      "      screen-input = COND #( WHEN p_show = abap_true THEN 1 ELSE 0 ).",
      "      MODIFY SCREEN.",
      "    ENDIF.",
      "  ENDLOOP.",
      "AT SELECTION-SCREEN ON BLOCK b1.",
      "  IF sy-ucomm = 'ONLI'.",
      "    PERFORM check USING p_blk.",
      "  ENDIF.",
      "AT SELECTION-SCREEN ON p_det.",
      "  MESSAGE 'Wrong detail' TYPE 'E'.",
      "AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_det.",
      "  p_det = 'picked'.",
      "AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_blk.",
      "  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST' EXPORTING retfield = 'X' dynprofield = 'P_BLK' TABLES value_tab = gt_values.",
      "AT SELECTION-SCREEN.",
      "  IF sscrfields-ucomm = 'TOGGLE'.",
      "    CLEAR p_det.",
      "  ENDIF.",
      "FORM check USING iv_value TYPE csequence.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zpai_details.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  // SCREEN flags become abap_bool, quoted or not.
  assert.match(result.classSource, /<ls_state>-visible = abap_false\./);
  assert.match(result.classSource, /<ls_state>-obligatory = abap_true\./);
  assert.match(result.classSource, /<ls_state>-input = xsdbool\( mv_p_show = abap_true \)\./);
  // Only AT SELECTION-SCREEN has iv_ucomm; the other events ask the session.
  assert.match(result.classSource, /IF io_session->get_context\( \)-selection-ucomm = 'ONLI'\./);
  assert.match(result.classSource, /IF iv_ucomm = 'TOGGLE'\./);
  // A FORM call with importing parameters only leaves out EXPORTING.
  assert.match(result.classSource, /form_check\(\n\s+io_session = io_session\n\s+iv_value\s+= mv_p_blk \)\./);
  // A message of ON <field> belongs to that field.
  assert.match(result.classSource, /text = 'Wrong detail' field = iv_name \)/);
  // A value request runs as written and offers the value it assigns.
  assert.match(result.classSource, /mv_p_det = 'picked'\.\s+IF mv_p_det <> it_values\[ name = 'P_DET' \]-value\./);
  // RETURN_TAB is optional.
  assert.match(result.classSource, /f4_table_value_request\(\s+[\s\S]*?CHANGING\s+ct_value_tab = gt_values \)\./);
  assert.match(result.classSource, /add_listbox\( VALUE #\( name = 'P_LIST'[^\n]*obligatory = abap_true/);
});

test("lowers classic list statements the way SAP runs them", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zlist_details.",
      "DATA gv_node TYPE string.",
      "DATA gv_amount TYPE p LENGTH 8 DECIMALS 2.",
      "DATA gs_row TYPE zrow.",
      "START-OF-SELECTION.",
      "  gv_node = 'A'.",
      "  WRITE / 'first' QUICKINFO 'Tip'.",
      "  HIDE: gv_node, gs_row-id.",
      "  WRITE: /(10) gv_amount, 14(8) gv_node.",
      "  WRITE icon_green_light AS ICON QUICKINFO 'Icon'.",
      "  HIDE gv_node.",
      "AT LINE-SELECTION.",
      "  WRITE / gv_node.",
      "  MODIFY LINE 2 LINE FORMAT COLOR COL_NEGATIVE INVERSE.",
    ].join("\n"),
    filename: "zlist_details.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  // HIDE belongs to the line just written, a chained HIDE in one group.
  assert.match(result.classSource.replace(/\s+/g, ' '), /text = 'first' format = VALUE #\( quickinfo = 'Tip' \) placement = VALUE #\( new_line = abap_true \) hide = VALUE #\( \( name = 'GV_NODE' value = \|\{ gv_node \}\| \) \( name = 'GS_ROW-ID' value = \|\{ gs_row-id \}\| \) \) \) \)\./);
  assert.match(result.classSource, /write_icon\( VALUE #\( name = 'ICON_GREEN_LIGHT' quickinfo = 'Icon' hide = VALUE #\( \( name = 'GV_NODE'/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
  // WRITE /(10) f gives an output length.
  assert.match(result.classSource, /text = lo_writer->format_value\( iv_value = gv_amount \) placement = VALUE #\( length = 10 new_line = abap_true \)/);
  // Choosing a line restores the hidden globals.
  assert.match(result.classSource, /IF line_exists\( is_line-fields\[ name = 'GS_ROW-ID' \] \)\.\s+gs_row-id = is_line-fields\[ name = 'GS_ROW-ID' \]-value\./);
  // MODIFY LINE n reads line n itself; a bare INVERSE means ON.
  assert.match(result.classSource, /DATA\(ls_modify_line_1\) = io_session->get_list\( \)->read_line\( iv_index\s+= 2\s+iv_change\s+= abap_true \)\.\s+ls_modify_line_1-format-inverse = abap_true\.\s+ls_modify_line_1-format-color = zif_gg_list_proc_types_v1=>color_negative\.\s+io_session->get_list\( \)->modify_line\( ls_modify_line_1 \)\./);
});

test("types untyped FORM parameters generically", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zform_generic.",
      "DATA gv_action TYPE i.",
      "DATA gv_rc TYPE i.",
      "DATA gt_mara TYPE STANDARD TABLE OF mara.",
      "START-OF-SELECTION.",
      "  PERFORM get_path CHANGING gv_action.",
      "  PERFORM mixed TABLES gt_mara gt_mara USING 'A' 1 gv_rc CHANGING gv_rc.",
      "FORM get_path CHANGING pv_action.",
      "  CLEAR pv_action.",
      "ENDFORM.",
      "FORM mixed TABLES pt_any pt_mara STRUCTURE mara",
      "           USING pv_a TYPE c VALUE(pv_b) TYPE i pv_c",
      "           CHANGING cv_rc LIKE sy-subrc.",
      "  cv_rc = lines( pt_mara ).",
      "ENDFORM.",
    ].join("\n"),
    filename: "zform_generic.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /METHODS form_get_path\s+IMPORTING\s+io_session TYPE REF TO zif_gg_session_v1\s+CHANGING\s+pv_action\s+TYPE any\./);
  // A typed parameter no longer hides the untyped ones in its section.
  // TABLES ... STRUCTURE keeps its line type in a named table type.
  assert.match(result.classSource, /pv_a\s+TYPE c\s+VALUE\(pv_b\)\s+TYPE i\s+pv_c\s+TYPE any\s+CHANGING\s+pt_any\s+TYPE STANDARD TABLE\s+pt_mara\s+TYPE ty_pt_mara\s+cv_rc\s+TYPE i\./);
  assert.match(result.classSource, /TYPES ty_pt_mara TYPE STANDARD TABLE OF mara WITH DEFAULT KEY\./);
  // TABLES and CHANGING arguments keep their own positions.
  assert.match(result.classSource, /CHANGING\s+pt_any\s+= gt_mara\s+pt_mara\s+= gt_mara\s+cv_rc\s+= gv_rc \)\./);
});

test("keeps multi-word FORM parameter typings and VALUE parameters", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zform_typing.",
      "TYPES ty_t TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "DATA gt TYPE ty_t.",
      "DATA gr TYPE REF TO data.",
      "DATA gv TYPE i.",
      "START-OF-SELECTION.",
      "  PERFORM f USING gt gt gt gt gt gt gv gv gr 1 CHANGING gt gv.",
      "FORM f USING pt_any TYPE ANY TABLE",
      "             pt_std TYPE STANDARD TABLE",
      "             pt_idx TYPE INDEX TABLE",
      "             pt_hsh TYPE HASHED TABLE",
      "             pt_srt TYPE SORTED TABLE",
      "             pt_of TYPE STANDARD TABLE OF i",
      "             pr_data TYPE REF TO data",
      "             VALUE(pv_u) TYPE i",
      "        CHANGING VALUE(pt_c) TYPE ty_t",
      "             VALUE(pv_c) TYPE i.",
      "  pv_u = pv_u + lines( pt_any ).",
      "ENDFORM.",
    ].join("\n"),
    filename: "zform_typing.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  for (const [name, type] of [["pt_any", "ANY TABLE"], ["pt_std", "STANDARD TABLE"], ["pt_idx", "INDEX TABLE"],
    ["pt_hsh", "HASHED TABLE"], ["pt_srt", "SORTED TABLE"], ["pr_data", "REF TO data"],
    ["pt_of", "STANDARD TABLE"], ["of", "any"], ["i", "any"],
    ["VALUE\\(pv_u\\)", "i"], ["VALUE\\(pt_c\\)", "ty_t"], ["VALUE\\(pv_c\\)", "i"]]) {
    assert.match(result.classSource, new RegExp(`^\\s+${name}\\s+TYPE ${type}\\.?$`, "m"), name);
  }
  // As on SAP, TYPE STANDARD TABLE OF i is no FORM typing: pt_of is a generic
  // standard table, OF and i are two more untyped parameters.
  assert.doesNotMatch(result.classSource, /TYPES ty_pt_of/);
});

test("keeps LIKE and resolves STRUCTURE in FORM parameter typings", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zform_like.",
      "TYPES: BEGIN OF ty_s,",
      "         a TYPE i,",
      "       END OF ty_s.",
      "DATA gs TYPE ty_s.",
      "DATA gt TYPE STANDARD TABLE OF ty_s WITH DEFAULT KEY.",
      "DATA gt_srt TYPE SORTED TABLE OF ty_s WITH UNIQUE KEY a.",
      "DATA: BEGIN OF gt_old OCCURS 0,",
      "        a TYPE i,",
      "      END OF gt_old.",
      "DATA gr TYPE REF TO ty_s.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "START-OF-SELECTION.",
      "  PERFORM f TABLES gt gt_old gt USING gs gs gs gs gt gs-a gr gr go_grid gt_srt gs gs.",
      "FORM f TABLES pt_s STRUCTURE gs",
      "              pt_old STRUCTURE gt_old",
      "              pt_ddic STRUCTURE mara",
      "       USING ps_like LIKE gs",
      "             ps_struc STRUCTURE gs",
      "             ps_old STRUCTURE gt_old",
      "             ps_line LIKE LINE OF gt",
      "             pt_like LIKE gt",
      "             pv_a LIKE gs-a",
      "             pr_like LIKE gr",
      "             pr_ref LIKE REF TO gs",
      "             po_grid LIKE go_grid",
      "             pt_srt TYPE SORTED TABLE OF ty_s.",
      "  po_grid->refresh_table_display( ).",
      "ENDFORM.",
    ].join("\n"),
    filename: "zform_like.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  for (const [name, typing] of [["pt_s", "TYPE ty_pt_s"], ["pt_old", "TYPE ty_pt_old"], ["pt_ddic", "TYPE ty_pt_ddic"],
    ["ps_like", "LIKE gs"], ["ps_struc", "LIKE gs"], ["ps_old", "LIKE LINE OF gt_old"], ["ps_line", "LIKE LINE OF gt"],
    ["pt_like", "LIKE gt"], ["pv_a", "LIKE gs-a"], ["pr_like", "LIKE gr"], ["pr_ref", "TYPE ty_pr_ref"],
    ["po_grid", "LIKE go_grid"], ["pt_srt", "TYPE SORTED TABLE"], ["of", "TYPE any"], ["ty_s", "TYPE any"]]) {
    assert.match(result.classSource, new RegExp(`^\\s+${name}\\s+${typing}\\.?$`, "m"), name);
  }
  // STRUCTURE names a line type, of a data object, a header-line table or the
  // dictionary; a table of it, LIKE REF TO and SORTED TABLE OF get named types.
  for (const types of [
    "TYPES ty_pt_s LIKE STANDARD TABLE OF gs WITH DEFAULT KEY.",
    "TYPES ty_pt_old_line LIKE LINE OF gt_old.",
    "TYPES ty_pt_old TYPE STANDARD TABLE OF ty_pt_old_line WITH DEFAULT KEY.",
    "TYPES ty_pt_ddic TYPE STANDARD TABLE OF mara WITH DEFAULT KEY.",
    "TYPES ty_pr_ref LIKE REF TO gs.",
  ]) {
    assert.ok(result.classSource.includes(types), types);
  }
});

test("rejects TYPE TABLE OF in a FORM signature", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zform_table_of.",
      "DATA gt TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "  PERFORM f USING gt.",
      "FORM f USING pt TYPE TABLE OF i.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zform_table_of.prog.abap",
  });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E201"), JSON.stringify(result.diagnostics));
});

test("lowers a USING parameter its FORM writes to CHANGING", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zusing_write.",
      "CONSTANTS gc_max TYPE i VALUE 5.",
      "DATA gt_t000 TYPE STANDARD TABLE OF t000 WITH DEFAULT KEY.",
      "DATA gv_n TYPE i.",
      "START-OF-SELECTION.",
      "  DATA lv_subrc TYPE sy-subrc.",
      "  PERFORM get_dai USING lv_subrc CHANGING gt_t000.",
      "  PERFORM count USING gv_n 'X' gc_max gv_n.",
      "  PERFORM count USING 3 'Y' gv_n gv_n.",
      "  PERFORM count USING gc_max 'Z' gv_n gv_n.",
      "  PERFORM aliased USING gv_n.",
      "FORM get_dai USING pv_subrc TYPE sy-subrc CHANGING pt_t000 LIKE gt_t000.",
      "  CLEAR: pt_t000, pv_subrc.",
      "  SELECT * FROM t000 INTO TABLE @pt_t000.",
      "  pv_subrc = sy-subrc.",
      "ENDFORM.",
      "FORM count USING pv_total TYPE i pv_flag VALUE(pv_max) TYPE i pv_untyped.",
      "  pv_total = pv_total + 1.",
      "  pv_max = pv_max - 1.",
      "  pv_untyped = pv_flag.",
      "ENDFORM.",
      "FORM aliased USING pv_x TYPE i.",
      "  FIELD-SYMBOLS <lv> TYPE i.",
      "  ASSIGN pv_x TO <lv>.",
      "  <lv> = 1.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zusing_write.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /METHODS form_get_dai\s+IMPORTING\s+io_session TYPE REF TO zif_gg_session_v1\s+CHANGING\s+pv_subrc\s+TYPE i\s+pt_t000/);
  // Read only stays IMPORTING, VALUE() stays by value, a write through ASSIGN counts.
  assert.match(result.classSource, /METHODS form_count\s+IMPORTING\s+io_session\s+TYPE REF TO zif_gg_session_v1\s+pv_flag\s+TYPE any\s+VALUE\(pv_max\) TYPE i\s+CHANGING\s+pv_total\s+TYPE i\s+pv_untyped\s+TYPE any\./);
  assert.match(result.classSource, /METHODS form_aliased\s+IMPORTING\s+io_session TYPE REF TO zif_gg_session_v1\s+CHANGING\s+pv_x\s+TYPE i\./);
  assert.match(result.classSource, /form_get_dai\(\s+EXPORTING\s+io_session = io_session\s+CHANGING\s+pv_subrc\s+= lv_subrc\s+pt_t000\s+= gt_t000 \)\./);
  // A literal or a constant cannot take the write, so the call passes a temporary.
  // The declaration stands at the top of the method.
  assert.match(result.classSource, /DATA lv_perform_1 TYPE i\.[\s\S]*?lv_perform_1 = 3\.\s+form_count\(\s+EXPORTING\s+io_session = io_session\s+pv_flag\s+= 'Y'\s+pv_max\s+= gv_n\s+CHANGING\s+pv_total\s+= lv_perform_1/);
  assert.match(result.classSource, /DATA lv_perform_2 TYPE i\.[\s\S]*?lv_perform_2 = gc_max\./);
  const warnings = result.diagnostics.filter((item) => item.code === "GGCONV-W111");
  assert.deepEqual(warnings.map((item) => item.construct), ["PERFORM count USING 3 'Y' gv_n gv_n.", "PERFORM count USING gc_max 'Z' gv_n gv_n."]);
  assert.ok(warnings.every((item) => item.severity === "warning"));
});

test("converts function module actuals for string-typed compatibility parameters", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfm_string_args.",
      "CONSTANTS: BEGIN OF gc_vrm_id,",
      "             emode TYPE vrm_id VALUE 'P_RMODE',",
      "           END OF gc_vrm_id.",
      "DATA gt_values TYPE vrm_values.",
      "DATA gv_objid TYPE c LENGTH 40.",
      "DATA gv_url TYPE string.",
      "PARAMETERS p_rmode TYPE c LENGTH 1 AS LISTBOX VISIBLE LENGTH 10.",
      "INITIALIZATION.",
      "  CALL FUNCTION 'VRM_SET_VALUES' EXPORTING id = gc_vrm_id-emode values = gt_values.",
      "  CALL FUNCTION 'VRM_SET_VALUES' EXPORTING id = |P_RMODE| values = gt_values.",
      "  CALL FUNCTION 'VRM_SET_VALUES' EXPORTING values = gt_values.",
      "  CALL FUNCTION 'VRM_REFRESH_VALUES'.",
      "START-OF-SELECTION.",
      "  CALL FUNCTION 'DP_PUBLISH_WWW_URL' EXPORTING objid = gv_objid lifetime = 'T' IMPORTING url = gv_url.",
    ].join("\n"),
    filename: "zfm_string_args.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /set_selection_list_values\(\s+iv_id\s+= CONV string\( gc_vrm_id-emode \)\s+it_values = gt_values \)\./);
  // A string template is a string already, and the missing id falls back to ''.
  assert.match(result.classSource, /iv_id\s+= \|P_RMODE\|/);
  assert.match(result.classSource, /iv_id\s+= ''\s+it_values/);
  assert.match(result.classSource, /io_session->get_compatibility\( \)->refresh_selection_list_values\( \)\./);
  assert.match(result.classSource, /gv_url = io_session->get_compatibility\( \)->publish_url\(\s+iv_object\s+= CONV string\( gv_objid \)\s+iv_lifetime = 'T' \)\./);
});

test("renames inside string template expressions only, never in template text", async () => {
  const result = await convertProgram({
    source: [
      "REPORT ztemplate_text.",
      "DATA gv_text TYPE string.",
      "PARAMETERS p_rmode TYPE c LENGTH 1.",
      "START-OF-SELECTION.",
      "  gv_text = |P_RMODE is { p_rmode }|.",
      String.raw`  WRITE |it's { p_rmode } and \| p_rmode \{ p_rmode \}|.`,
      "  WRITE `p_rmode`.",
      "  WRITE |{ |nested p_rmode { p_rmode }| }|.",
    ].join("\n"),
    filename: "ztemplate_text.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /gv_text = \|P_RMODE is \{ mv_p_rmode \}\|\./);
  assert.ok(result.classSource.includes(String.raw`|it's { mv_p_rmode } and \| p_rmode \{ p_rmode \}|`));
  assert.ok(result.classSource.includes("`p_rmode`"));
  assert.ok(result.classSource.includes("|{ |nested p_rmode { mv_p_rmode }| }|"));
});

test("keeps CONSTANTS and STATICS BEGIN OF structures together", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zconst_struct.",
      "CONSTANTS: BEGIN OF gc_vrm_id,",
      "             emode   TYPE vrm_id VALUE 'P_RMODE',",
      "             grp_int TYPE vrm_id VALUE 'P_GRPINT',",
      "           END OF gc_vrm_id.",
      "START-OF-SELECTION.",
      "  WRITE gc_vrm_id-grp_int.",
      "  PERFORM f.",
      "FORM f.",
      "  STATICS: BEGIN OF ls_count,",
      "             n TYPE i,",
      "           END OF ls_count.",
      "  ls_count-n = ls_count-n + 1.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zconst_struct.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /^\s*CONSTANTS: BEGIN OF gc_vrm_id, emode TYPE vrm_id VALUE 'P_RMODE', grp_int TYPE vrm_id VALUE 'P_GRPINT', END OF gc_vrm_id\.$/m);
  // Neither the components nor the BEGIN OF and END OF lines stay elsewhere.
  assert.doesNotMatch(result.classSource, /^\s*CONSTANTS (?:emode|grp_int|BEGIN OF|END OF)\b/m);
  assert.match(result.classSource, /DATA BEGIN OF ls_count\.\s+DATA n TYPE i\.\s+DATA END OF ls_count\./);
});

test("ends every part of a chained MOVE with a period", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zmove_chain.",
      "DATA: lv_datab TYPE d, lv_datbi TYPE d.",
      "DATA: BEGIN OF ls_cond, datab TYPE d, datbi TYPE d, END OF ls_cond.",
      "START-OF-SELECTION.",
      "  MOVE: lv_datab TO ls_cond-datab,",
      "        lv_datbi TO ls_cond-datbi.",
    ].join("\n"),
    filename: "zmove_chain.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /^\s*MOVE lv_datab TO ls_cond-datab\.$/m);
  assert.match(result.classSource, /^\s*MOVE lv_datbi TO ls_cond-datbi\.$/m);
});

test("takes the message class of a short MESSAGE from REPORT ... MESSAGE-ID", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zmsg_short MESSAGE-ID zmsg.",
      "DATA gv_x TYPE string.",
      "START-OF-SELECTION.",
      "  MESSAGE e017.",
      "  MESSAGE s018 WITH gv_x 'two' DISPLAY LIKE 'E'.",
      "  MESSAGE w020(other).",
      "  MESSAGE i021 INTO gv_x.",
    ].join("\n"),
    filename: "zmsg_short.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /io_session->message\( VALUE #\( type = zif_gg_session_types_v1=>message_type_error id = 'ZMSG' number = '017' \) \)\./);
  assert.match(result.classSource, /type = zif_gg_session_types_v1=>message_type_success id = 'ZMSG' number = '018' v1 = gv_x v2 = 'two' display_like = zif_gg_session_types_v1=>message_type_error/);
  assert.match(result.classSource, /id = 'OTHER' number = '020'/);
  assert.match(result.classSource, /^\s*MESSAGE i021\(zmsg\) INTO gv_x\.$/m);
  assert.doesNotMatch(result.classSource, /ia_text\s+= e017/);
});

test("lowers MESSAGE ID ... TYPE ... NUMBER with dynamic parts", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zmsg_dynamic_id.",
      "START-OF-SELECTION.",
      "  MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno",
      "          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 DISPLAY LIKE 'E'.",
      "  MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno WITH sy-msgv1.",
      "  MESSAGE 'set TYPE e here' TYPE 'W'.",
    ].join("\n"),
    filename: "zmsg_dynamic_id.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(flat(result.classSource), /io_session->message\( VALUE #\( type = zif_gg_session_types_v1=>message_type_info id = sy-msgid number = sy-msgno v1 = sy-msgv1 v2 = sy-msgv2 v3 = sy-msgv3 v4 = sy-msgv4 display_like = zif_gg_session_types_v1=>message_type_error \) \)\./);
  // The s of sy-msgty is not a literal type S.
  assert.match(result.classSource, /io_session->message\( VALUE #\( type = sy-msgty id = sy-msgid number = sy-msgno v1 = sy-msgv1 \) \)\./);
  assert.match(result.classSource, /type = zif_gg_session_types_v1=>message_type_warning text = 'set TYPE e here'/);
});

test("emits valid hoisted local classes for chained declarations and divider comments", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zhoist_bugs.",
      "CLASS lcl_bug DEFINITION.",
      "  PRIVATE SECTION.",
      "************** divider",
      "  DATA: lv_repo_key    TYPE string,",
      "        lv_package     TYPE devclass,",
      "        lv_package_adt TYPE devclass.",
      "  TYPES: BEGIN OF ty_row,",
      "           id TYPE i,",
      "         END OF ty_row.",
      "  DATA: BEGIN OF ls_row,",
      "          id TYPE i,",
      "        END OF ls_row.",
      "  METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_bug IMPLEMENTATION.",
      "  METHOD run.",
      "    DATA: lv_a TYPE i,",
      "          lv_b TYPE i.",
      "    MESSAGE lv_a TYPE 'S' DISPLAY LIKE 'E'.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  WRITE 'x'.",
    ].join("\n"),
    filename: "zhoist_bugs.prog.abap",
    className: "ZCL_HOIST_BUGS",
    transactionCode: "ZHOISTBUG",
    mode: "partial",
  });
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E202"));
  const helper = result.helperSources[0].source;
  assert.match(helper, /DATA lv_repo_key TYPE string\./);
  assert.match(helper, /DATA lv_package TYPE devclass\./);
  assert.match(helper, /DATA lv_package_adt TYPE devclass\./);
  assert.doesNotMatch(helper, /DATA lv_package TYPE devclass,/);
  assert.match(helper, /^[*]+ divider$/m);
  assert.match(helper, /TYPES: BEGIN OF ty_row, id TYPE i, END OF ty_row\./);
  assert.match(helper, /DATA: BEGIN OF ls_row, id TYPE i, END OF ls_row\./);
  assert.match(helper, /DATA lv_a TYPE i\./);
  assert.match(helper, /DATA lv_b TYPE i\./);
  assert.match(helper, /message_type_success display_like = zif_gg_session_types_v1=>message_type_error \)\s+ia_text {4}= lv_a \)\./);
});

test("emits valid hoisted structures for non-chained BEGIN OF declarations", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zhoist_classic.",
      "CLASS lcl_bug DEFINITION.",
      "  PRIVATE SECTION.",
      "  DATA BEGIN OF gs_old.",
      "  DATA fld1 TYPE i.",
      "  DATA fld2 TYPE string.",
      "  DATA END OF gs_old.",
      "  TYPES BEGIN OF ty_old.",
      "  TYPES c1 TYPE i.",
      "  TYPES END OF ty_old.",
      "  METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_bug IMPLEMENTATION.",
      "  METHOD run.",
      "    gs_old-fld1 = 1.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  WRITE 'x'.",
    ].join("\n"),
    filename: "zhoist_classic.prog.abap",
    className: "ZCL_HOIST_CLASSIC",
    transactionCode: "ZHOISTCL",
    mode: "partial",
  });
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E202"));
  const helper = result.helperSources[0].source;
  assert.match(helper, /DATA: BEGIN OF gs_old, fld1 TYPE i, fld2 TYPE string, END OF gs_old\./);
  assert.match(helper, /TYPES: BEGIN OF ty_old, c1 TYPE i, END OF ty_old\./);
});

test("comments out the whole block when a block opener cannot be lowered, and keeps blocks without a rule", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdroploop.",
      "CLASS lcl_bug DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_bug IMPLEMENTATION.",
      "  METHOD run.",
      "    DATA lt_packages TYPE STANDARD TABLE OF string WITH DEFAULT KEY.",
      "    DATA lv_value TYPE string.",
      "    LOOP AT lt_packages.",
      "      IF lt_packages IS NOT INITIAL.",
      "        lv_value = lt_packages.",
      "      ENDIF.",
      "    ENDLOOP.",
      "    WHILE lv_value IS INITIAL.",
      "      lv_value = 'x'.",
      "    ENDWHILE.",
      "    CLEAR lv_value.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  WRITE 'x'.",
    ].join("\n"),
    filename: "zdroploop.prog.abap",
    className: "ZCL_DROPLOOP",
    transactionCode: "ZDROPLOOP",
    mode: "partial",
  });
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E202"));
  const helper = result.helperSources[0].source;
  assert.match(helper, /TODO GGCONV-E501: unsupported statement omitted: LOOP AT lt_packages/);
  for (const omitted of ["IF lt_packages IS NOT INITIAL.", "lv_value = lt_packages.", "ENDIF.", "ENDLOOP."]) {
    assert.ok(helper.includes(`* ${omitted}`), `expected commented-out source for ${omitted}`);
  }
  assert.doesNotMatch(helper, /^\s+END(LOOP|IF)\.$/m);
  // WHILE has no lowering rule, so the block is carried over as written.
  assert.match(helper, /^\s+WHILE lv_value IS INITIAL\.\n\s+lv_value = 'x'\.\n\s+ENDWHILE\.$/m);
  // Statements after the omitted blocks still lower normally.
  assert.match(helper, /^\s+CLEAR lv_value\.$/m);
});

test("converts LOOP AT with an ASSIGNING target instead of omitting it", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zassignloop.",
      "CLASS lcl_demo DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_demo IMPLEMENTATION.",
      "  METHOD run.",
      "    DATA lt_packages TYPE STANDARD TABLE OF string WITH DEFAULT KEY.",
      "    DATA lv_value TYPE string.",
      "    LOOP AT lt_packages ASSIGNING FIELD-SYMBOL(<lv_inline>).",
      "      lv_value = <lv_inline>.",
      "    ENDLOOP.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  WRITE 'x'.",
    ].join("\n"),
    filename: "zassignloop.prog.abap",
    className: "ZCL_ASSIGNLOOP",
    transactionCode: "ZASSIGNLP",
    mode: "partial",
  });
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E202"));
  const helper = result.helperSources[0].source;
  assert.match(helper, /^\s+LOOP AT lt_packages ASSIGNING FIELD-SYMBOL\(<lv_inline>\)\.$/m);
  assert.match(helper, /^\s+lv_value = <lv_inline>\.$/m);
  assert.match(helper, /^\s+ENDLOOP\.$/m);
  assert.doesNotMatch(helper, /TODO GGCONV-E501/);

  // The declared-field-symbol form was rejected by the same regex.
  const declared = await convertProgram({
    source: [
      "REPORT zassignloop2.",
      "DATA gt_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "FIELD-SYMBOLS <lv_value> TYPE i.",
      "START-OF-SELECTION.",
      "LOOP AT gt_values ASSIGNING <lv_value>.",
      "  WRITE / <lv_value>.",
      "ENDLOOP.",
    ].join("\n"),
    filename: "zassignloop2.prog.abap",
    mode: "partial",
  });
  assert.ok(!declared.diagnostics.some((item) => item.code === "GGCONV-E516" && item.message.includes("implicit-header-table LOOP")));
  assert.match(declared.classSource, /^\s+LOOP AT gt_values ASSIGNING <lv_value>\.$/m);
});

test("preserves method-safe LOOP AT over a statically named component table", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zcomponentloop.",
      "CLASS lcl_demo DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS run IMPORTING er_data_changed TYPE REF TO cl_alv_changed_data_protocol.",
      "ENDCLASS.",
      "CLASS lcl_demo IMPLEMENTATION.",
      "  METHOD run.",
      "    LOOP AT er_data_changed->mt_mod_cells INTO DATA(ls_cell).",
      "      CONTINUE.",
      "    ENDLOOP.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  WRITE 'x'.",
    ].join("\n"),
    filename: "zcomponentloop.prog.abap",
    className: "ZCL_COMPONENTLOOP",
    mode: "partial",
  });
  assert.equal(result.supported, true);
  assert.ok(!result.diagnostics.some((item) => item.message.includes("implicit-header-table LOOP")));
  const helper = result.helperSources.find((item) => item.className === "ZCL_COMPONENTLOOP_H1")?.source ?? "";
  assert.match(helper, /LOOP AT er_data_changed->mt_mod_cells INTO DATA\(ls_cell\)\./);
  assert.doesNotMatch(helper, /TODO GGCONV-E501: unsupported statement omitted: LOOP AT er_data_changed/);
});

test("converts composite fixtures with nested includes, routines, and database access", async () => {
  const nested = await convertProgram({
    source: await compositeFixture("composite_nested_includes.abap.txt"),
    filename: "zcomposite_nested.prog.abap",
    resolveInclude: async (name) => ({
      zcomposite_top: "DATA gv_total TYPE i.\nINCLUDE zcomposite_form.",
      zcomposite_form: "FORM add_value USING iv_value TYPE i CHANGING cv_total TYPE i.\n  ADD iv_value TO cv_total.\nENDFORM.",
    }[name]),
  });
  assert.equal(nested.supported, true);
  assert.match(nested.classSource, /METHOD form_add_value/);
  assert.match(nested.classSource, /PERFORM|form_add_value/);

  const localClass = await convertProgram({
    source: await compositeFixture("composite_local_class.abap.txt"),
    filename: "zcomposite_local_class.prog.abap",
    transactionCode: "ZCOMPLOCAL",
    mode: "partial",
  });
  assert.equal(localClass.supported, true);
  assert.equal(localClass.helperSources.length, 1);
  assert.match(localClass.classSource, /GLOBAL FRIENDS zcl_composite_local_clas_h1/);
  assert.match(localClass.helperSources[0].source, /CLASS zcl_composite_local_clas_h1 DEFINITION PUBLIC/);

  const database = await convertProgram({
    source: await compositeFixture("composite_sql_form.abap.txt"),
    filename: "zcomposite_sql_form.prog.abap",
    ddicTypes: { ZSFLIGHT: { type: "zsflight" } },
  });
  assert.equal(database.supported, true);
  assert.match(database.classSource, /SELECT \* FROM zsflight/);
  assert.match(database.classSource, /METHOD form_add_value/);
});

test("generates a report without a transaction code as a program", async () => {
  for (const [input, program, diagnostics] of [
    [{ source: "REPORT zreport_name_over_twenty.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n" }, "ZREPORT_NAME_OVER_TWENTY", []],
    [{ source: "REPORT zshort.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n" }, "ZSHORT", []],
    [{ source: "REPORT zshort.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n", transactionCode: "not valid" }, "ZSHORT", [["GGCONV-W105", "warning"]]],
  ]) {
    const result = await convertProgram({ ...input, filename: "zreport.prog.abap" });
    assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
    assert.deepEqual(untitled(result.diagnostics).map((item) => [item.code, item.severity]), diagnostics);
    // No transaction code is made up from the report name.
    assert.equal(result.reportIR.transactionCode, undefined);
    assert.equal(result.manifest.transactionCode, undefined);
    assert.doesNotMatch(result.classSource, /zif_gg_transaction_v1/);
    assert.match(result.classSource, /INTERFACES zif_gg_report_v1\.\n    INTERFACES zif_gg_program_v1\./);
    assert.ok(result.classSource.includes(`rs_program = VALUE #( program = '${program}' description = `), result.classSource);
  }

  const transaction = await convertProgram({
    source: "REPORT zshort.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n",
    filename: "zshort.prog.abap",
    transactionCode: "ZSH",
  });
  assert.match(transaction.classSource, /rs_transaction = VALUE #\( tcode = 'ZSH' description = '[^']*' program = 'ZSHORT' \)\./);
  assert.doesNotMatch(transaction.classSource, /zif_gg_program_v1/);
});

test("validates explicit class and transaction names", async () => {
  const result = await convertProgram({
    source: "REPORT zvalid.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n",
    filename: "zvalid.prog.abap",
    className: "Z_THIS_CLASS_NAME_IS_TOO_LONG_FOR_ABAP",
    transactionCode: "not valid",
  });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E101"));
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-W105" && item.severity === "warning"));

  // A taken default name is renamed; an explicit one stays an error.
  const collision = await convertProgram({
    source: "REPORT zvalid.\nWRITE 'ok'.\n",
    filename: "zvalid.prog.abap",
    existingClassNames: ["ZCL_VALID", "ZCL_VALID_1"],
    existingClassFiles: { ZCL_VALID: "src/zcl_valid.clas.abap" },
  });
  assert.equal(collision.supported, true, JSON.stringify(collision.diagnostics));
  assert.equal(collision.reportIR.targetClassName, "ZCL_VALID_2");
  assert.deepEqual(untitled(collision.diagnostics).map((item) => [item.code, item.severity]), [["GGCONV-W106", "warning"]]);
  assert.match(untitled(collision.diagnostics)[0].message, /ZCL_VALID already exists in src\/zcl_valid\.clas\.abap; the report is generated as ZCL_VALID_2 instead, and SUBMIT finds it through the program registry/);
  assert.match(collision.classSource, /rs_program = VALUE #\( program = 'ZVALID' description = '[^']*' \)\./);

  const explicit = await convertProgram({
    source: "REPORT zvalid.\nWRITE 'ok'.\n",
    filename: "zvalid.prog.abap",
    className: "ZCL_VALID",
    existingClassNames: ["ZCL_VALID"],
  });
  assert.equal(explicit.supported, false);
  assert.ok(explicit.diagnostics.some((item) => item.code === "GGCONV-E106" && item.severity === "error"));

  // The suffix never takes the name past 30 characters.
  const long = await convertProgram({
    source: "REPORT zabcdefghijklmnopqrstuvwxyz.\nWRITE 'ok'.\n",
    filename: "zlong.prog.abap",
    transactionCode: "ZLONG",
    existingClassNames: ["ZCL_ABCDEFGHIJKLMNOPQRSTUVWXYZ"],
  });
  assert.equal(long.reportIR.targetClassName, "ZCL_ABCDEFGHIJKLMNOPQRSTUVWX_1");
});

test("shortens a default class name past 30 characters, keeping long names apart", async () => {
  const convert = (name) => convertProgram({
    source: `REPORT ${name}.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n`,
    filename: `${name}.prog.abap`,
  });
  const result = await convert("zrlx_sdfddddd_date_cond_promo");
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const className = result.reportIR.targetClassName;
  assert.match(className, /^ZCL_RLX_SDFDDDDD_DATE_CON_[0-9A-F]{4}$/);
  assert.equal(className.length, 30);
  assert.deepEqual(untitled(result.diagnostics).map((item) => [item.code, item.severity]), [["GGCONV-W107", "warning"]]);
  assert.match(untitled(result.diagnostics)[0].message, /ZCL_RLX_SDFDDDDD_DATE_COND_PROMO exceeds 30 characters; the report is generated as ZCL_RLX_SDFDDDDD_DATE_CON_[0-9A-F]{4} instead, and SUBMIT finds it through the program registry/);
  assert.match(result.classSource, /rs_program = VALUE #\( program = 'ZRLX_SDFDDDDD_DATE_COND_PROMO'/);

  // Deterministic, and a name differing only in the cut-off tail gets its own class.
  assert.equal((await convert("zrlx_sdfddddd_date_cond_promo")).reportIR.targetClassName, className);
  assert.notEqual((await convert("zrlx_sdfddddd_date_cond_promo2")).reportIR.targetClassName, className);
});

test("lowers interactive list context and keeps GET CURSOR in its list event", async () => {
  const source = await fixture("zgg_ex_047.prog.abap");
  const result = await convertProgram({ source, filename: "zgg_ex_047.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /METHOD zif_gg_list_processing_v1~at_line_selection\./);
  assert.match(result.classSource, /gv_field = io_session->get_list\( \)->get_cursor\( \)-field\./);
  assert.equal(Object.hasOwn(result.reportIR.events, "at_get"), false);
});

test("lowers resumable report transfers and captures nested selection state", async () => {
  const source = await fixture("zgg_ex_051.prog.abap");
  const result = await convertProgram({ source, filename: "zgg_ex_051.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /INTERFACES zif_gg_resumable_v1/);
  assert.match(result.classSource, /call_selection_screen/);
  assert.match(result.classSource, /mv_p_b = ct_values/);
  assert.match(result.classSource, /METHOD zif_gg_resumable_v1~resume/);
  assert.match(result.classSource, /is_resume-subrc = 0/);
  assert.ok(result.reportIR.continuations[0].liveVariables.includes("P_B"));
  assert.ok(result.scaffoldIR.continuations[0].capturedVariables.includes("mv_p_b"));
  assert.ok(result.scaffoldIR.sessionOperations.some((item) => item.kind === "dialog-call-selection-screen"));
});

test("uses explicit dynpro metadata for module-pool conversion", async () => {
  const source = await fixture("zgg_ex_058.prog.abap");
  const result = await convertProgram({
    source,
    filename: "zgg_ex_058.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Main" }, { number: "0200", title: "Next" }],
      flowLogic: [{ screen: "0100", pai: [{ name: "USER_COMMAND_0100" }] }],
    },
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /INTERFACES zif_gg_dynpro_v1/);
  assert.equal(result.reportIR.dynproIR.kind, "dynpro-program");
  assert.match(result.classSource, /rv_screen = '0100'/);
  assert.match(result.classSource, /set_next_screen\( '0200' \)/);
  assert.match(result.classSource, /leave_to_screen\( '0000' \)/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E502/);
});

test("partial skeleton strategy keeps runnable content for optional gaps", async () => {
  const result = await convertProgram({
    source: "REPORT zpartial_content.\nPERFORM (lv_form).\nWRITE 'entry'.\n",
    filename: "zpartial_content.prog.abap",
    mode: "partial",
    partialStrategy: "skeleton",
  });
  assert.equal(result.supported, false);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~start_of_selection\./);
  assert.match(result.classSource, /Application content is available/);
  assert.doesNotMatch(result.classSource, /Partial conversion preview/);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E401"));
});

test("discovers each screen's OK-code field in the screen XML and binds it in the screen metadata", async () => {
  const programFilename = path.join(repositoryRoot, "converter", "test", "examples", "dynpro_ok_code_field", "input", "zexample_okcode.prog.abap");
  const metadata = await loadDynproMetadata({ filename: programFilename });
  assert.deepEqual(metadata.screens.map((screen) => [screen.number, screen.okCode]), [["0100", "OK_CODE"], ["0200", "GV_DETAIL_OK"]]);

  const converted = await convertProgram({ source: await fs.readFile(programFilename, "utf8"), filename: programFilename });
  assert.equal(converted.supported, true);
  assert.match(converted.classSource, /begin_screen\( VALUE #\( number = '0100' [^)]*ok_code = 'OK_CODE' /);
  assert.match(converted.classSource, /begin_screen\( VALUE #\( number = '0200' [^)]*ok_code = 'GV_DETAIL_OK' /);
  // The PAI module reads the field the host fills, not a fixed name.
  assert.match(converted.classSource, /ok_code = ct_values\[ name = 'OK_CODE' \]-value\./);

  const withoutOkCode = await loadDynproMetadata({
    filename: path.join(repositoryRoot, "converter", "test", "fixtures", "dynpro_metadata.prog.abap"),
  });
  assert.deepEqual(withoutOkCode.screens.map((screen) => screen.okCode), [undefined, undefined]);
  // Every module the fixture's flow logic calls, see GGCONV-E518.
  const modules = [["status_0100", "OUTPUT"], ...["exit_0100", "validate_input", "user_command_0100", "f4_input", "dialog_command_0200", "f1_input"].map((name) => [name, "INPUT"])];
  const plain = await convertProgram({
    source: `PROGRAM zdynpro_metadata.\n${modules.map(([name, direction]) => `MODULE ${name} ${direction}.\nENDMODULE.\n`).join("")}`,
    filename: path.join(repositoryRoot, "converter", "test", "fixtures", "dynpro_metadata.prog.abap"),
  });
  assert.doesNotMatch(plain.classSource, /ok_code =/);

  // Metadata supplied without XML declares the field through its element.
  const supplied = await convertProgram({
    source: "PROGRAM zsupplied.\nDATA save_ok TYPE sy-ucomm.\nMODULE user_command_0100 INPUT.\nENDMODULE.\n",
    filename: "zsupplied.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Supplied", elements: [{ kind: "okcode", name: "save_ok" }] }],
      flowLogic: [{ screen: "0100", pbo: [], pai: [{ name: "USER_COMMAND_0100" }] }],
    },
  });
  assert.match(supplied.classSource, /begin_screen\( VALUE #\( number = '0100' [^)]*ok_code = 'SAVE_OK' /);
});

test("passes the resizing attributes of a custom control to the dynpro builder", async () => {
  const container = (name, line, resizable) => ({
    kind: "cust_ctrl", type: "CUST_CTRL", name, elementOf: "SCREEN",
    line, column: 1, length: 118, height: 21, position: { line, column: 1, width: 118, height: 21 }, resizable,
  });
  const converted = await convertProgram({
    source: "PROGRAM zresizing.\nMODULE status_0100 OUTPUT.\nENDMODULE.\n",
    filename: "zresizing.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Resizing", elements: [], containers: [
        container("CC_MAIN", 1, { vertical: true, horizontal: true, minLines: 9, minColumns: 35 }),
        container("CC_FIXED", 23, { vertical: false, horizontal: false }),
      ] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }], pai: [] }],
    },
  });
  // Long statements are wrapped: compare them as one line, a statement ending
  // at its period.
  assert.match(flat(converted.classSource),
    /add_custom_control\( VALUE #\( control = VALUE #\( name = 'CC_MAIN' [^.]* \) resizing = VALUE #\( vertical = abap_true min_height = 234 horizontal = abap_true min_width = 350 \) \) \)\./);
  assert.match(flat(converted.classSource), /add_custom_control\( VALUE #\( control = VALUE #\( name = 'CC_FIXED' [^.]*\) \) \) \)\./);
  assert.doesNotMatch(flat(converted.classSource), /name = 'CC_FIXED'[^.]*resizing/);
});

test("loads report-owned dynpro XML and every matching screen flow file", async () => {
  const metadataFilename = path.join(repositoryRoot, "converter", "test", "fixtures", "dynpro_metadata.prog.xml");
  const metadata = await loadDynproMetadata({
    filename: metadataFilename.replace(/\.prog\.xml$/i, ".prog.abap"),
  });
  assert.equal(metadata.programName, "ZDYNPRO_METADATA");
  assert.deepEqual(metadata.screens.map((screen) => screen.number), ["0100", "0200"]);
  assert.deepEqual(metadata.screens[0].geometry, { width: 80, height: 12, columns: 80, lines: 12 });
  assert.equal(metadata.screens[0].containers[0].kind, "subscreen");
  assert.equal(metadata.screens[0].containers[0].resizable.horizontal, true);
  assert.equal(metadata.screens[0].elements[1].text, "Export XML");
  assert.equal(metadata.screens[0].elements[2].kind, "input-output");
  assert.equal(metadata.screens[0].elements[2].required, true);
  assert.equal(metadata.screens[0].elements[3].ucomm, "APPLY");
  assert.equal(metadata.screens[0].elements[4].kind, "frame");
  assert.equal(metadata.screens[0].elements[4].text, "Input elements");
  assert.equal(metadata.screens[1].modal, true);
  assert.equal(metadata.screens[1].nextScreen, "0000");
  assert.deepEqual(metadata.flowLogic[0].pbo.map((item) => item.name), ["STATUS_0100"]);
  assert.equal(metadata.flowLogic[0].pai[0].atExitCommand, true);
  assert.equal(metadata.flowLogic[0].pai[1].field, "GV_INPUT");
  assert.equal(metadata.flowLogic[0].pov.field, "GV_INPUT");
  assert.equal(metadata.flowLogic[1].poh.modules[0].name, "F1_INPUT");
  assert.equal(metadata.guiStatuses.MAIN.activeUcomm[0], "APPLY");
  assert.equal(metadata.titlebars.TITLE_0100.text, "Metadata sample");
  assert.equal(metadata.screens[0].titlebar.text, "Metadata sample");
  assert.equal(metadata.textPool.GV_INPUT, "Input value");
  assert.equal(metadata.textPool.UNDERSCORE, "File_name");
  assert.equal(metadata.files.screens.length, 2);

  // abapGit fails the import of a dynpro without its flow logic file.
  await assert.rejects(loadDynproMetadata({
    filename: metadataFilename.replace(/\.prog\.xml$/i, ".prog.abap"),
    screenFiles: [{ filename: "dynpro_metadata.prog.screen_0100.abap", source: "PROCESS BEFORE OUTPUT.\nPROCESS AFTER INPUT.\n" }],
  }), /flow logic file not found: dynpro_metadata\.prog\.screen_0200\.abap$/);

  metadata.screens[0].elements[2].visibleLength = 8;
  metadata.screens[0].elements[2].position.visibleWidth = 8;

  const converted = await convertProgram({
    source: "PROGRAM zdynpro_metadata.\nMODULE user_command_0100 INPUT.\nENDMODULE.\n",
    filename: metadataFilename.replace(/\.prog\.xml$/i, ".prog.abap"),
  });
  assert.equal(converted.reportIR.dynproMetadata.screens.length, 2);
  assert.equal(converted.reportIR.dynproMetadata.flowLogic[0].pai[0].name, "EXIT_0100");

  const report = await convertProgram({
    source: "REPORT zscreen_provider.\nDATA gv_value TYPE i.\nMODULE user_command INPUT.\ngv_value = 1.\nENDMODULE.\nSTART-OF-SELECTION.\nWRITE 'ok'.\n",
    filename: "zscreen_provider.prog.abap",
    screenMetadata: metadata,
  });
  assert.equal(report.supported, true);
  assert.ok(report.reportIR.interfaces.includes("zif_gg_report_v1"));
  assert.ok(report.reportIR.interfaces.includes("zif_gg_screen_provider_v1"));
  assert.doesNotMatch(report.classSource, /INTERFACES zif_gg_dynpro_v1/);
  assert.match(report.classSource, /METHOD zif_gg_screen_provider_v1~build_screens\./);
  assert.match(report.classSource, /METHOD zif_gg_screen_provider_v1~process_input_module\.[\s\S]*WHEN 'USER_COMMAND'\.[\s\S]*gv_value = 1\./);
  assert.match(report.classSource, /name = 'GV_INPUT' position = VALUE #\( row = 36 column = 115 width = 80 height = 26 \)/);
  assert.equal(report.diagnostics.some((item) => item.code === "GGCONV-E501" && item.construct.includes("MODULE")), false);
  assert.equal(report.manifest.metadataInputs.screenProvider, true);
});

test("keeps report IR serializable and renames generated-name collisions", async () => {
  const result = await convertProgram({
    source: "REPORT zcollision.\nDATA lo_writer TYPE i.\nSTART-OF-SELECTION.\nWRITE lo_writer.\n",
    filename: "zcollision.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.equal(result.reportIR.statements.some((statement) => Object.hasOwn(statement, "node")), false);
  assert.equal(result.manifest.identifierRenames.LO_WRITER, "mv_lo_writer");
  assert.match(result.classSource, /DATA mv_lo_writer TYPE i/);
  assert.match(result.classSource, /text = lo_writer->format_value\( iv_value = mv_lo_writer \)/);
  assert.doesNotThrow(() => JSON.stringify(result.reportIR));
  assert.equal(result.scaffoldIR.kind, "scaffold-class");
  assert.doesNotThrow(() => JSON.stringify(result.scaffoldIR));
  assert.ok(result.scaffoldIR.methods.some((item) => item.name.endsWith("~start_of_selection")));
  assert.equal(result.scaffoldIR.definition.final, true);
  assert.equal(result.scaffoldIR.transaction.tcode, undefined);
  assert.ok(result.scaffoldIR.interfaces.includes("zif_gg_program_v1"));
  assert.ok(result.scaffoldIR.methods.some((item) => item.name === "zif_gg_program_v1~get_program"));
  assert.ok(Array.isArray(result.scaffoldIR.screenBuilder.operations));
  assert.ok(result.scaffoldIR.methods.find((item) => item.name.endsWith("~start_of_selection")).operations.some((item) => item.kind === "list-write"));
});

test("preserves constants and converts static attributes to class state", async () => {
  const result = await convertProgram({
    source: "REPORT zdecl.\nCONSTANTS gc_value TYPE i VALUE 1.\nSTATICS gv_static TYPE i.\nWRITE gc_value.\n",
    filename: "zdecl.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /CONSTANTS gc_value TYPE i VALUE 1/);
  assert.match(result.classSource, /DATA gv_static TYPE i/);
  assert.match(result.classSource, /text = lo_writer->format_value\( iv_value = gc_value \)/);
});

test("lowers method-local field symbols only when static binding is provable", async () => {
  const safe = await convertProgram({
    source: [
      "REPORT zfields.",
      "DATA gv_value TYPE i.",
      "START-OF-SELECTION.",
      "FIELD-SYMBOLS <value> TYPE i.",
      "ASSIGN gv_value TO <value>.",
      "<value> = 2.",
      "WRITE <value>.",
    ].join("\n"),
    filename: "zfields.prog.abap",
  });
  assert.equal(safe.supported, true);
  assert.deepEqual(safe.reportIR.safeFieldSymbols, ["VALUE"]);
  assert.match(safe.classSource, /FIELD-SYMBOLS <value> TYPE i/);
  assert.match(safe.classSource, /ASSIGN gv_value TO <value>/);
  assert.doesNotMatch(safe.classSource, /TODO GGCONV/);

  // An unknown runtime value is dispatched over the data objects in scope,
  // including the variable named by its own initial value.
  const unsafe = await convertProgram({
    source: "REPORT zfields.\nDATA gv_name TYPE string VALUE 'GV_NAME'.\nFIELD-SYMBOLS <value> TYPE any.\nSTART-OF-SELECTION.\n  ASSIGN (gv_name) TO <value>.\n  WRITE <value>.\n",
    filename: "zfields.prog.abap",
    mode: "partial",
  });
  assert.equal(unsafe.supported, true);
  assert.ok(!unsafe.diagnostics.some((item) => item.code === "GGCONV-E515" && item.construct.startsWith("ASSIGN (gv_name)")));
  assert.ok(!unsafe.diagnostics.some((item) => item.code === "GGCONV-E515" && item.construct.startsWith("FIELD-SYMBOLS")));
  assert.deepEqual(unsafe.reportIR.safeFieldSymbols, ["VALUE"]);
  assert.match(unsafe.classSource, /WHEN 'GV_NAME'\.\n\s+ASSIGN gv_name TO <value>\./);

  const dereferenced = await convertProgram({
    source: [
      "REPORT zfield_deref.",
      "DATA lr_value TYPE REF TO data.",
      "START-OF-SELECTION.",
      "FIELD-SYMBOLS <value> TYPE string.",
      "CREATE DATA lr_value TYPE string.",
      "ASSIGN lr_value->* TO <value>.",
      "<value> = 'ok'.",
      "WRITE <value>.",
    ].join("\n"),
    filename: "zfield_deref.prog.abap",
  });
  assert.equal(dereferenced.supported, true);
  assert.deepEqual(dereferenced.reportIR.safeFieldSymbols, ["VALUE"]);
  assert.match(dereferenced.classSource, /ASSIGN lr_value->\* TO <value>/);
  assert.doesNotMatch(dereferenced.classSource, /TODO GGCONV/);
});

test("keeps generically typed field symbols declared inside a FORM", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfs_generic.",
      "DATA gt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "  PERFORM run.",
      "FORM run.",
      "  FIELD-SYMBOLS: <table> TYPE STANDARD TABLE .",
      "  FIELD-SYMBOLS: <any_table> TYPE ANY TABLE, <row> TYPE any.",
      "  ASSIGN gt_rows TO <table>.",
      "  WRITE lines( <table> ).",
      "  ASSIGN gt_rows TO <any_table>.",
      "  LOOP AT <any_table> ASSIGNING <row>.",
      "  ENDLOOP.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zfs_generic.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(result.reportIR.safeFieldSymbols, ["ANY_TABLE", "ROW", "TABLE"]);
  assert.match(result.classSource, /FIELD-SYMBOLS <table> TYPE STANDARD TABLE \./);
  // A chain arrives split per element; each element ends its own statement.
  assert.match(result.classSource, /FIELD-SYMBOLS <any_table> TYPE ANY TABLE\./);
  assert.match(result.classSource, /FIELD-SYMBOLS <row> TYPE any\./);
  assert.match(result.classSource, /LOOP AT <any_table> ASSIGNING <row>\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("carries over a static ASSIGN of a table expression like any other statement", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zassign_expr.",
      "TYPES: BEGIN OF ty_legag,",
      "         werks TYPE c LENGTH 4,",
      "         lgort TYPE c LENGTH 4,",
      "       END OF ty_legag.",
      "DATA lt_legag_cms TYPE STANDARD TABLE OF ty_legag WITH DEFAULT KEY.",
      "DATA lt_marc TYPE STANDARD TABLE OF ty_legag WITH DEFAULT KEY.",
      "FIELD-SYMBOLS <declared> TYPE LINE OF lt_legag_cms.",
      "START-OF-SELECTION.",
      "  PERFORM run.",
      "FORM run.",
      "  LOOP AT lt_marc ASSIGNING FIELD-SYMBOL(<update_marc>).",
      "    ASSIGN lt_legag_cms[ werks = <update_marc>-werks ]-lgort TO FIELD-SYMBOL(<lgort>).",
      "    IF sy-subrc = 0.",
      "      WRITE <lgort>.",
      "    ENDIF.",
      "  ENDLOOP.",
      "  ASSIGN lt_legag_cms[ 1 ] TO <declared>.",
      "  WRITE <declared>-werks.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zassign_expr.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.deepEqual(result.reportIR.safeFieldSymbols, ["DECLARED"]);
  assert.match(result.classSource, /ASSIGN lt_legag_cms\[ werks = <update_marc>-werks \]-lgort TO FIELD-SYMBOL\(<lgort>\)\./);
  assert.match(result.classSource, /ASSIGN lt_legag_cms\[ 1 \] TO <declared>\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);

  // The runtime dispatch currently requires a declared field-symbol target;
  // an inline target stays an explicit diagnostic.
  const dynamic = await convertProgram({
    source: [
      "REPORT zassign_dynamic.",
      "DATA gv_name TYPE string VALUE 'GV_TEXT'.",
      "DATA gv_text TYPE string.",
      "START-OF-SELECTION.",
      "  ASSIGN (gv_name) TO FIELD-SYMBOL(<value>).",
      "  WRITE <value>.",
    ].join("\n"),
    filename: "zassign_dynamic.prog.abap",
    mode: "partial",
  });
  assert.equal(dynamic.supported, false);
  assert.ok(dynamic.diagnostics.some((item) => item.code === "GGCONV-E515"));
  assert.ok(!dynamic.diagnostics.some((item) => item.code === "GGCONV-E205"));
  assert.match(dynamic.classSource, /TODO GGCONV-E515: statement omitted, field symbol <value> has no convertible binding/);
});

test("renders an honest boundary for an unsupported dynamic ALV table", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_grid.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "DATA gv_status TYPE string.",
      "DATA gv_detail TYPE string.",
      "FIELD-SYMBOLS <gt_output> TYPE STANDARD TABLE.",
      "FORM display.",
      "  CREATE OBJECT go_grid.",
      "  go_grid->set_table_for_first_display( CHANGING it_outtab = <gt_output> ).",
      "ENDFORM.",
      "FORM append.",
      "  APPEND INITIAL LINE TO <gt_output>.",
      "  gv_status = 'A row was appended'.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zdynamic_grid.prog.abap",
    mode: "partial",
  });

  assert.match(result.classSource, /go_grid->show_capability_boundary/);
  assert.match(result.classSource, /Dynamic ALV output unavailable/);
  assert.match(result.classSource, /browser converter cannot safely reproduce/);
  assert.match(result.classSource, /Dynamic ALV action not applied: generic field-symbol table operations are unsupported/);
  assert.match(result.classSource, /No table rows or cell styles were changed/);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E515"));
});

test("keeps HTML tags literal inside ABAP string templates", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zhtml_template.",
      "DATA gv_frontend TYPE string.",
      "FORM build.",
      "  APPEND |<p><strong>Detected:</strong> { gv_frontend }</p>| TO ct_html.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zhtml_template.prog.abap",
    mode: "partial",
  });
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E515/);
  assert.match(result.classSource, /<p><strong>Detected:<\/strong>/);
});

test("lowers dynamic SET CURSOR field and line operands", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zcursor.",
      "DATA gv_cursor_field TYPE c LENGTH 40 VALUE 'GS_ROW-NAME'.",
      "DATA gv_cursor_line TYPE i VALUE 1.",
      "START-OF-SELECTION.",
      "  SET CURSOR FIELD gv_cursor_field LINE gv_cursor_line.",
    ].join("\n"),
    filename: "zcursor.prog.abap",
    mode: "partial",
  });
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E516: dynamic SET CURSOR/);
  assert.match(result.classSource, /set_cursor\( VALUE #\( field = CONV string\( gv_cursor_field \) row = gv_cursor_line \) \)/);
});

test("lowers the finite dynamic ALV field-catalog pattern to a typed table", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdynamic_typed_grid.",
      "DATA gt_fieldcat TYPE lvc_t_fcat.",
      "DATA gr_table TYPE REF TO data.",
      "DATA gv_style_field TYPE lvc_fname.",
      "FIELD-SYMBOLS <gt_output> TYPE STANDARD TABLE.",
      "FORM display.",
      "  gt_fieldcat = VALUE #( ( fieldname = 'ID' inttype = 'C' intlen = 8 ) ( fieldname = 'ACTIVE' inttype = 'C' intlen = 1 checkbox = abap_true edit = abap_true ) ).",
      "  cl_alv_table_create=>create_dynamic_table( EXPORTING it_fieldcatalog = gt_fieldcat i_style_table = abap_true IMPORTING ep_table = gr_table e_style_fname = gv_style_field ).",
      "  ASSIGN gr_table->* TO <gt_output>.",
      "  APPEND INITIAL LINE TO <gt_output>.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zdynamic_typed_grid.prog.abap",
    mode: "partial",
  });
  assert.ok(result.reportIR.dynamicAlv);
  assert.deepEqual(result.reportIR.safeFieldSymbols, ["GT_OUTPUT"]);
  assert.match(result.classSource, /TYPES: BEGIN OF ty_dynamic_alv_row/);
  assert.match(result.classSource, /active\s+TYPE c LENGTH 1/);
  assert.match(result.classSource, /DATA gt_output TYPE ty_dynamic_alv_rows/);
  assert.match(result.classSource, /GET REFERENCE OF gt_output INTO gr_table/);
  assert.doesNotMatch(result.classSource, /Dynamic ALV output unavailable|TODO GGCONV/);
});

test("preserves chained and table-shaped global declarations", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdecl.",
      "DATA: gv_count TYPE i, gt_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "  APPEND 1 TO gt_values.",
      "  gv_count = lines( gt_values ).",
      "  WRITE gv_count.",
    ].join("\n"),
    filename: "declarations.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /gv_count/);
  assert.match(result.classSource, /gt_values/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E501/);
});

test("preserves method-safe arithmetic and internal-table statements", async () => {
  const result = await convertProgram({
    source: [
      "REPORT ztable_ops.",
      "DATA: gv_value TYPE i, gt_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "  APPEND 1 TO gt_values.",
      "  READ TABLE gt_values INTO gv_value INDEX 1.",
      "  ADD 1 TO gv_value.",
      "  INSERT gv_value INTO TABLE gt_values.",
      "  MODIFY gt_values FROM gv_value INDEX 1.",
      "  DELETE gt_values INDEX 1.",
      "  CLEAR gv_value.",
    ].join("\n"),
    filename: "table-ops.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /READ TABLE gt_values INTO gv_value INDEX 1/);
  assert.match(result.classSource, /INSERT gv_value INTO TABLE gt_values/);
  assert.match(result.classSource, /DELETE gt_values INDEX 1/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E501/);
});

test("preserves structured, table, reference, and elementary type declarations", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdecl_shapes.",
      "TYPES: BEGIN OF ty_row,",
      "         id TYPE i,",
      "         text TYPE string,",
      "       END OF ty_row.",
      "DATA gs_row TYPE ty_row.",
      "DATA gt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.",
      "DATA gr_row TYPE REF TO ty_row.",
      "FORM use_local_type.",
      "  TYPES ty_local TYPE i.",
      "  DATA lv_local TYPE ty_local.",
      "  lv_local = gs_row-id.",
      "ENDFORM.",
      "START-OF-SELECTION.",
      "  gs_row-id = 1.",
      "  APPEND gs_row TO gt_rows.",
      "  PERFORM use_local_type.",
      "  WRITE lines( gt_rows ).",
    ].join("\n"),
    filename: "zdecl_shapes.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /TYPES: BEGIN OF ty_row/);
  assert.match(result.classSource, /DATA gs_row TYPE ty_row/);
  assert.match(result.classSource, /DATA gt_rows TYPE STANDARD TABLE OF ty_row/);
  assert.match(result.classSource, /DATA gr_row TYPE REF TO ty_row/);
  assert.match(result.classSource, /METHOD form_use_local_type[\s\S]*TYPES ty_local TYPE i[\s\S]*DATA lv_local TYPE ty_local/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("lowers global declaration families into ordered class-pool members", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zglobal_declarations.",
      "DATA gv_first TYPE i VALUE 1.",
      "TYPES: BEGIN OF ty_row,",
      "         id TYPE i,",
      "         text TYPE string,",
      "       END OF ty_row.",
      "TYPES ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.",
      "TYPES ty_range TYPE RANGE OF i.",
      "CONSTANTS gc_value TYPE i VALUE 2.",
      "DATA gs_row TYPE ty_row.",
      "DATA gt_rows TYPE ty_rows.",
      "STATICS gv_second TYPE i VALUE 3.",
      "RANGES r_value FOR gv_first.",
      "FIELD-SYMBOLS <gv_ref> TYPE i.",
      "START-OF-SELECTION.",
      "  ASSIGN gv_first TO <gv_ref>.",
      "  <gv_ref> = gc_value.",
      "  APPEND gs_row TO gt_rows.",
      "  WRITE gv_second.",
    ].join("\n"),
    filename: "global-declarations.prog.abap",
  });
  assert.equal(result.supported, true);
  const privateSection = result.classSource.slice(result.classSource.indexOf("PRIVATE SECTION."), result.classSource.indexOf("ENDCLASS."));
  assert.ok(privateSection.indexOf("TYPES: BEGIN OF ty_row") < privateSection.indexOf("DATA gv_first"));
  assert.ok(privateSection.indexOf("DATA gv_first") < privateSection.indexOf("DATA gv_second"));
  assert.match(privateSection, /TYPES ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY\./);
  assert.match(privateSection, /TYPES ty_range TYPE RANGE OF i\./);
  assert.match(privateSection, /CONSTANTS gc_value TYPE i VALUE 2\./);
  assert.match(privateSection, /DATA r_value LIKE RANGE OF gv_first\./);
  assert.doesNotMatch(privateSection, /FIELD-SYMBOLS/);
  assert.match(result.classSource, /METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*FIELD-SYMBOLS <gv_ref> TYPE i\.[\s\S]*ASSIGN gv_first TO <gv_ref>/);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("does not duplicate WRITE operands or rewrite short-circuit conditions", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zexpression_order.",
      "DATA gt_rows TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "DATA gv_left TYPE i.",
      "DATA gv_right TYPE i.",
      "START-OF-SELECTION.",
      "  IF gv_left = 0 AND gv_right = lines( gt_rows ).",
      "    WRITE: gv_left, lines( gt_rows ).",
      "  ENDIF.",
    ].join("\n"),
    filename: "zexpression_order.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /IF gv_left = 0 AND gv_right = lines\( gt_rows \)\./);
  assert.equal((result.classSource.match(/text = lo_writer->format_value\( iv_value = lines\( gt_rows \) \)/g) ?? []).length, 1);
  assert.ok(result.classSource.indexOf("text = lo_writer->format_value( iv_value = gv_left )") < result.classSource.indexOf("text = lo_writer->format_value( iv_value = lines( gt_rows ) )"));
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("preserves static and dynamic Open SQL as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zsql.",
      "DATA lt_flights TYPE STANDARD TABLE OF zsflight WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "SELECT * FROM zsflight INTO TABLE @lt_flights WHERE carrid = 'LH'.",
      "LOOP AT lt_flights INTO DATA(ls_flight).",
      "  WRITE / ls_flight-carrid.",
      "ENDLOOP.",
      "INSERT zsflight FROM @lt_flights[ 1 ].",
    ].join("\n"),
    filename: "zsql.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /SELECT \* FROM zsflight INTO TABLE @lt_flights/);
  assert.match(result.classSource, /LOOP AT lt_flights INTO DATA\(ls_flight\)/);
  assert.match(result.classSource, /INSERT zsflight FROM @lt_flights/);

  const dynamic = await convertProgram({
    source: "REPORT zdynamic_sql.\nSTART-OF-SELECTION.\nSELECT * FROM (lv_table) INTO TABLE @lt_rows.",
    filename: "zdynamic_sql.prog.abap",
  });
  assert.equal(dynamic.supported, true, JSON.stringify(dynamic.diagnostics));
  assert.match(dynamic.classSource, /SELECT \* FROM \(lv_table\) INTO TABLE @lt_rows\./);
});

test("diagnoses report-only method legality gaps instead of claiming support", async () => {
  const implicitLoop = await convertProgram({
    source: [
      "REPORT zimplicit_loop.",
      "DATA gt_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "LOOP AT gt_values.",
      "  WRITE / gt_values.",
      "ENDLOOP.",
    ].join("\n"),
    filename: "zimplicit_loop.prog.abap",
    mode: "partial",
  });
  assert.equal(implicitLoop.supported, false);
  assert.ok(implicitLoop.diagnostics.some((item) => item.code === "GGCONV-E516" && item.message.includes("implicit-header-table LOOP")));
  assert.match(implicitLoop.classSource, /TODO GGCONV-E501: unsupported statement omitted: LOOP AT gt_values/i);
  // The dropped opener takes its body and its ENDLOOP with it, otherwise the
  // generated method no longer balances.
  assert.match(implicitLoop.classSource, /^\* WRITE \/ gt_values\.$/m);
  assert.match(implicitLoop.classSource, /^\* ENDLOOP\.$/m);
  assert.doesNotMatch(implicitLoop.classSource, /^\s+ENDLOOP\.$/m);
  assert.ok(!implicitLoop.diagnostics.some((item) => item.code === "GGCONV-E202"));

});

test("carries statements that are valid in a method over as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zas_written.",
      "DATA lr_value TYPE REF TO data.",
      "DATA lv_type TYPE string VALUE 'I'.",
      "DATA gt_rows TYPE STANDARD TABLE OF i WITH EMPTY KEY.",
      "START-OF-SELECTION.",
      "  CALL FUNCTION 'Z_CUSTOM' EXPORTING iv_program = sy-repid.",
      "  CREATE DATA lr_value TYPE (lv_type).",
      "  FREE gt_rows.",
      "  PERFORM external_form IN PROGRAM zother_program IF FOUND.",
    ].join("\n"),
    filename: "zas_written.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /CALL FUNCTION 'Z_CUSTOM' EXPORTING iv_program = io_session->get_context\( \)-program-program\./);
  assert.match(result.classSource, /CREATE DATA lr_value TYPE \(lv_type\)\./);
  assert.match(result.classSource, /FREE gt_rows\./);
  assert.match(result.classSource, /PERFORM external_form IN PROGRAM zother_program IF FOUND\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("calls function modules that open-abap-core implements as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zalpha.",
      "DATA gv_matnr TYPE c LENGTH 18.",
      "START-OF-SELECTION.",
      "  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT' EXPORTING input = gv_matnr IMPORTING output = gv_matnr.",
      "  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT' EXPORTING input = gv_matnr IMPORTING output = gv_matnr.",
    ].join("\n"),
    filename: "zalpha.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT' EXPORTING input = gv_matnr IMPORTING output = gv_matnr\./);
  assert.match(result.classSource, /CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT' EXPORTING input = gv_matnr IMPORTING output = gv_matnr\./);
  assert.deepEqual(result.manifest.metadataInputs.compatibilityAdapters, []);
});

test("lowers the finite gg-gui function-module families through typed adapters", async () => {
  const source = [
    "REPORT zcompatibility.",
    "START-OF-SELECTION.",
    "CALL FUNCTION 'POPUP_TO_CONFIRM' EXPORTING titlebar = 'Confirm' text_question = 'Continue?' IMPORTING answer = lv_answer.",
    "CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST' EXPORTING retfield = 'VALUE' TABLES value_tab = lt_values return_tab = lt_return.",
    "CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY' EXPORTING i_grid_title = 'Grid' is_layout = gs_layout it_fieldcat = gt_fieldcat i_save = 'A' TABLES t_outtab = gt_rows.",
    "CALL FUNCTION 'SELECT_OPTIONS_RESTRICT' EXPORTING restriction = ls_restriction.",
    "CALL FUNCTION 'RS_VARIANT_CONTENTS' EXPORTING report = sy-repid variant = p_variant TABLES valutab = lt_params.",
    "CALL FUNCTION 'DP_PUBLISH_WWW_URL' EXPORTING objid = 'OBJECT' lifetime = 'T' IMPORTING url = lv_url.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zcompatibility.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /get_compatibility\( \)->popup_to_confirm/);
  assert.match(result.classSource, /get_compatibility\( \)->f4_table_value_request/);
  assert.match(result.classSource, /get_compatibility\( \)->alv_display/);
  assert.match(result.classSource, /save = 'A'/);
  assert.match(result.classSource, /is_layout\s+= gs_layout/);
  assert.match(result.classSource, /it_fieldcat\s+= gt_fieldcat/);
  assert.match(result.classSource, /get_compatibility\( \)->select_options_restrict/);
  assert.match(result.classSource, /get_compatibility\( \)->variant_contents/);
  assert.match(result.classSource, /get_compatibility\( \)->publish_url/);
  assert.deepEqual(result.manifest.metadataInputs.compatibilityAdapters, [
    "DP_PUBLISH_WWW_URL",
    "F4IF_INT_TABLE_VALUE_REQUEST",
    "POPUP_TO_CONFIRM",
    "REUSE_ALV_GRID_DISPLAY",
    "RS_VARIANT_CONTENTS",
    "SELECT_OPTIONS_RESTRICT",
  ]);
  assert.equal(Object.keys(COMPATIBILITY_FUNCTION_MODULES).length, 40);
});

test("keeps scaffold-owned control constructors and methods type-aware", async () => {
  const source = [
    "REPORT zcontrol_objects.",
    "DATA go_host TYPE REF TO cl_gui_custom_container.",
    "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
    "START-OF-SELECTION.",
    "CREATE OBJECT go_host EXPORTING container_name = 'ROOT'.",
    "CREATE OBJECT go_grid EXPORTING i_parent = go_host.",
    "CALL METHOD go_grid->refresh_table_display.",
    "FREE go_grid.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zcontrol_objects.prog.abap" });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E501: unsupported (?:CreateObject|Call|Free)/);
  assert.match(result.classSource, /CREATE OBJECT go_host\s+EXPORTING container_name = 'ROOT'\./);
  assert.match(result.classSource, /CREATE OBJECT go_grid\s+EXPORTING i_parent = go_host\./);
  assert.match(result.classSource, /CALL METHOD go_grid->refresh_table_display\./);
  assert.match(result.classSource, /CLEAR go_grid\./);
});

test("resolves event-handler control parameters and hoisted local event classes", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zevent_control_types.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "DATA go_events TYPE REF TO lcl_events.",
      "CLASS lcl_events DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    METHODS on_toolbar FOR EVENT toolbar OF cl_gui_alv_grid IMPORTING e_object.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD on_toolbar.",
      "    e_object->add_button( fcode = 'ZTEST' icon = '@01@' text = 'Test' quickinfo = 'Test' ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "CREATE OBJECT go_grid.",
      "CREATE OBJECT go_events.",
      "SET HANDLER go_events->on_toolbar FOR go_grid.",
    ].join("\n"),
    filename: "zevent_control_types.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E(?:510|511|512)/);
  assert.match(flat(result.classSource), /CREATE OBJECT go_events EXPORTING io_owner = me io_session = io_session\./);
  assert.match(result.classSource, /SET HANDLER go_events->on_toolbar FOR go_grid\./);
  assert.match(result.helperSources[0].source, /e_object->add_button/);
});

test("resolves event parameters inherited by runtime controls", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zinherited_event_control.",
      "DATA go_tree TYPE REF TO cl_gui_column_tree.",
      "DATA go_events TYPE REF TO lcl_events.",
      "CLASS lcl_events DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    METHODS on_node_menu FOR EVENT node_context_menu_request OF cl_gui_column_tree IMPORTING menu.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD on_node_menu.",
      "    menu->add_function( fcode = 'NODE_INFO' text = 'Node info' ).",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "CREATE OBJECT go_tree.",
      "CREATE OBJECT go_events.",
      "SET HANDLER go_events->on_node_menu FOR go_tree.",
    ].join("\n"),
    filename: "zinherited_event_control.prog.abap",
    transactionCode: "ZINHEVENT",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E511/);
  assert.match(result.helperSources[0].source, /menu->add_function/);
});

test("bridges local static methods through their generated helper owner", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zstatic_bridge.",
      "DATA gv_log TYPE string.",
      "CLASS lcl_log DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    CLASS-METHODS add IMPORTING text TYPE string.",
      "ENDCLASS.",
      "CLASS lcl_log IMPLEMENTATION.",
      "  METHOD add.",
      "    gv_log = text.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "lcl_log=>add( 'ok' ).",
    ].join("\n"),
    filename: "zstatic_bridge.prog.abap",
    transactionCode: "ZSTATIC",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E501: local static method/);
  assert.match(flat(result.classSource), /zcl_static_bridge_h1=>add\( io_owner = me io_session = io_session TEXT = 'ok' \)/i);
  assert.match(flat(result.helperSources[0].source), /CLASS-METHODS add IMPORTING text TYPE string io_owner TYPE REF TO zcl_static_bridge io_session TYPE REF TO zif_gg_session_v1/);
});

test("adds the owner and session ahead of RETURNING and RAISING", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zbridge_order.",
      "DATA gv_count TYPE i.",
      "CLASS lcl_calc DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    METHODS constructor RAISING cx_static_check.",
      "    CLASS-METHODS count RETURNING VALUE(rv_count) TYPE i RAISING cx_static_check.",
      "    CLASS-METHODS add",
      "      IMPORTING iv_value TYPE i",
      "      RETURNING VALUE(rv_count) TYPE i.",
      "ENDCLASS.",
      "CLASS lcl_calc IMPLEMENTATION.",
      "  METHOD constructor.",
      "  ENDMETHOD.",
      "  METHOD count.",
      "    rv_count = gv_count.",
      "  ENDMETHOD.",
      "  METHOD add.",
      "    gv_count = gv_count + iv_value.",
      "    rv_count = gv_count.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  gv_count = lcl_calc=>add( 1 ).",
    ].join("\n"),
    filename: "zbridge_order.prog.abap",
    transactionCode: "ZBRIDGE",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const helper = result.helperSources[0].source.replace(/\s+/g, " ");
  const bridge = "io_owner TYPE REF TO zcl_bridge_order io_session TYPE REF TO zif_gg_session_v1";
  assert.ok(helper.includes(`METHODS constructor IMPORTING ${bridge} RAISING cx_static_check.`), helper);
  assert.ok(helper.includes(`CLASS-METHODS count IMPORTING ${bridge} RETURNING VALUE(rv_count) TYPE i RAISING cx_static_check.`), helper);
  assert.ok(helper.includes(`CLASS-METHODS add IMPORTING iv_value TYPE i ${bridge} RETURNING VALUE(rv_count) TYPE i.`), helper);
});

test("passes the owner and session to every local static method call", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zbridge_calls.",
      "DATA gv_count TYPE i.",
      "CLASS lcl_calc DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    CLASS-METHODS count RETURNING VALUE(rv_count) TYPE i.",
      "    CLASS-METHODS add IMPORTING iv_value TYPE i.",
      "    CLASS-METHODS run.",
      "    METHODS go.",
      "ENDCLASS.",
      "CLASS lcl_calc IMPLEMENTATION.",
      "  METHOD count.",
      "    rv_count = gv_count.",
      "  ENDMETHOD.",
      "  METHOD add.",
      "    gv_count = gv_count + iv_value.",
      "  ENDMETHOD.",
      "  METHOD run.",
      "    DATA(lv_count) = count( ).",
      "    IF count( ) > 1.",
      "      add( count( ) ).",
      "    ENDIF.",
      "    add( EXPORTING iv_value = 2 ).",
      "    DATA(lv_text) = |count( { count( ) }|.",
      "  ENDMETHOD.",
      "  METHOD go.",
      "    CALL METHOD lcl_calc=>add EXPORTING iv_value = 3.",
      "    CALL METHOD run.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  gv_count = lcl_calc=>count( ).",
      "  NEW lcl_calc( )->go( ).",
    ].join("\n"),
    filename: "zbridge_calls.prog.abap",
    transactionCode: "ZBRIDGE",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const main = result.classSource.replace(/\s+/g, " ");
  const helper = result.helperSources[0].source.replace(/\s+/g, " ");
  assert.ok(main.includes("gv_count = zcl_bridge_calls_h1=>count( io_owner = me io_session = io_session )."), main);
  const statics = "io_owner = io_owner io_session = io_session";
  assert.ok(helper.includes(`DATA(lv_count) = count( ${statics} ).`), helper);
  assert.ok(helper.includes(`IF count( ${statics} ) > 1.`), helper);
  assert.ok(helper.includes(`add( ${statics} iv_value = count( ${statics} ) ).`), helper);
  assert.ok(helper.includes(`add( EXPORTING ${statics} iv_value = 2 ).`), helper);
  assert.ok(helper.includes(`DATA(lv_text) = |count( { count( ${statics} ) }|.`), helper);
  const instance = "io_owner = mo_owner io_session = mo_session";
  assert.ok(helper.includes(`CALL METHOD zcl_bridge_calls_h1=>add EXPORTING ${instance} iv_value = 3.`), helper);
  assert.ok(helper.includes(`CALL METHOD run EXPORTING ${instance}.`), helper);
});

test("resolves FORM parameters and inline runtime event sources", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zsalv_scope_types.",
      "DATA go_salv TYPE REF TO cl_salv_table.",
      "DATA go_events TYPE REF TO lcl_events.",
      "CLASS lcl_events DEFINITION FINAL.",
      "  PUBLIC SECTION.",
      "    METHODS on_added_function FOR EVENT added_function OF cl_salv_events IMPORTING e_salv_function.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD on_added_function.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "FORM configure USING io_salv TYPE REF TO cl_salv_table.",
      "  DATA(lo_event_source) = go_salv->get_event( ).",
      "  io_salv->get_sorts( )->add_sort( columnname = 'NAME' sequence = 1 position = 1 ).",
      "  SET HANDLER go_events->on_added_function FOR lo_event_source.",
      "ENDFORM.",
      "START-OF-SELECTION.",
      "  CREATE OBJECT go_salv.",
      "  CREATE OBJECT go_events.",
      "  PERFORM configure USING go_salv.",
    ].join("\n"),
    filename: "zsalv_scope_types.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E(?:511|512)/);
  assert.match(result.classSource, /io_salv->get_sorts\( \)->add_sort/);
  assert.match(result.classSource, /SET HANDLER go_events->on_added_function FOR lo_event_source\./);
});

test("lowers chained FREE statements when a control reference is resolved", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zfree_controls.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "DATA go_other TYPE REF TO cl_gui_toolbar.",
      "DATA gv_value TYPE i.",
      "START-OF-SELECTION.",
      "FREE: go_grid, go_other, gv_value.",
    ].join("\n"),
    filename: "zfree_controls.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /CLEAR: go_grid, go_other, gv_value\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E516: FREE/);
});

test("lowers ABAP memory statements onto the execution session", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zabap_memory.",
      "DATA gv_count TYPE i.",
      "DATA gv_text TYPE string.",
      "START-OF-SELECTION.",
      "EXPORT gv_count gv_text TO MEMORY ID 'ZGG_MEMORY'.",
      "IMPORT gv_count gv_text FROM MEMORY ID 'ZGG_MEMORY'.",
      "FREE MEMORY ID 'ZGG_MEMORY'.",
    ].join("\n"),
    filename: "zabap_memory.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(flat(result.classSource), /io_session->export_memory\( iv_id = 'ZGG_MEMORY' iv_name = 'GV_COUNT' iv_value = gv_count \)\./);
  assert.match(flat(result.classSource), /io_session->import_memory\( EXPORTING iv_id = 'ZGG_MEMORY' iv_name = 'GV_TEXT' CHANGING cv_value = gv_text \)\./);
  assert.match(flat(result.classSource), /io_session->free_memory\( iv_id = 'ZGG_MEMORY' \)\./);
});

test("keeps type-pool declarations as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT ztype_pools.",
      "TYPE-POOLS: sdydo, cndd.",
      "TYPES ty_flavors TYPE cndd_flavors.",
      "DATA gv_text TYPE sdydo_text_element.",
      "START-OF-SELECTION.",
      "gv_text = 'ok'.",
    ].join("\n"),
    filename: "ztype_pools.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /TYPES ty_flavors TYPE cndd_flavors\./);
});

test("preserves the small static statement tail with explicit rules", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zstatement_tail.",
      "DATA gv_value TYPE i.",
      "DATA lr_value TYPE REF TO data.",
      "FIELD-SYMBOLS <fs> TYPE i.",
      "START-OF-SELECTION.",
      "CREATE DATA lr_value TYPE i.",
      "GET REFERENCE OF gv_value INTO lr_value.",
      "SORT gt_values BY value.",
      "ASSIGN gv_value TO <fs>.",
      "UNASSIGN <fs>.",
      "CONTINUE.",
      "EXIT.",
    ].join("\n"),
    filename: "zstatement_tail.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.doesNotMatch(result.classSource, /TODO GGCONV-E(?:501|515|516)/);
  assert.match(result.classSource, /CREATE DATA lr_value TYPE i\./);
  assert.match(result.classSource, /GET REFERENCE OF gv_value INTO lr_value\./);
});

test("covers PLAN9 lowering and adapter rules with a minimal extracted fixture", async () => {
  const source = await compositeFixture("plan9_minimal_constructs.prog.abap");
  const result = await convertProgram({ source, filename: "plan9_minimal_constructs.prog.abap", transactionCode: "ZPLAN9MIN" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /TYPES: BEGIN OF ty_row/);
  assert.match(result.classSource, /DATA r_value LIKE RANGE OF gv_value/);
  assert.match(result.classSource, /FIELD-SYMBOLS <lv_value> TYPE i/);
  assert.match(result.classSource, /get_compatibility\( \)->popup_to_confirm/);
  assert.match(result.classSource, /get_compatibility\( \)->publish_url/);
  // The fixture predates RPY_TRANSACTION_READ, which example 172 covers.
  assert.deepEqual(result.manifest.metadataInputs.compatibilityAdapters,
    Object.keys(COMPATIBILITY_FUNCTION_MODULES).filter((name) => name !== "RPY_TRANSACTION_READ").sort());
});

test("classifies former E501 gaps by actionable operation family", async () => {
  const cases = [
    ["ASSIGN (lv_name) TO <lv_any>.", ACTIONABLE_DIAGNOSTIC_CODES.dynamicType],
    ["LOOP AT gt_values.\nENDLOOP.", ACTIONABLE_DIAGNOSTIC_CODES.unsupportedStatement],
  ];
  for (const [statement, code] of cases) {
    const result = await convertProgram({
      source: `REPORT zdiagnostic_family.\n${statement}`,
      filename: "zdiagnostic_family.prog.abap",
      mode: "partial",
    });
    assert.ok(result.diagnostics.some((item) => item.code === code && item.category), `${statement} was not classified as ${code}`);
  }
});

test("records typed symbol read and write references", async () => {
  const result = await convertProgram({
    source: "REPORT zrefs.\nDATA gv_count TYPE i.\nPARAMETERS p_limit TYPE i.\nSTART-OF-SELECTION.\ngv_count = p_limit + 1.\nWRITE gv_count.",
    filename: "zrefs.prog.abap",
  });
  assert.deepEqual(result.reportIR.references.statements.find((item) => item.kind === "Move").writes, ["GV_COUNT"]);
  assert.ok(result.reportIR.references.statements.find((item) => item.kind === "Move").reads.includes("P_LIMIT"));
  assert.ok(result.reportIR.references.selections.some((item) => item.name === "P_LIMIT"));
});

test("resolves supplied DDIC table and field metadata", async () => {
  const result = await convertProgram({
    source: "REPORT zddic.\nTABLES zsflight.\nSELECT-OPTIONS s_carr FOR zsflight-carrid.\n",
    filename: "zddic.prog.abap",
    ddicTypes: { ZSFLIGHT: { type: "zsflight", fields: { CARRID: { type: "c", length: 3 } } } },
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /DATA zsflight TYPE zsflight/);
  assert.match(result.classSource, /name = 'S_CARR'[\s\S]*typ = 'C'[\s\S]*length = 3/);

  const unsupplied = await convertProgram({ source: "REPORT zddic.\nTABLES zsflight.\n", filename: "zddic.prog.abap" });
  assert.equal(unsupplied.supported, true, JSON.stringify(unsupplied.diagnostics));
  assert.match(unsupplied.classSource, /DATA zsflight TYPE zsflight\./);
});

test("assumes referenced types exist and emits them as written", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zassumed_types.",
      "TABLES: sflight.",
      "TYPES ty_nodes TYPE treev_ntab.",
      "TYPES ty_keys TYPE STANDARD TABLE OF salv_de_node_key WITH EMPTY KEY.",
      "TYPES ty_products TYPE zcl_gg_gui_demo_data=>ty_products.",
      "TYPES ty_unknown TYPE zsome_type_nobody_supplied.",
      "START-OF-SELECTION.",
      "sflight-carrid = 'LH'.",
    ].join("\n"),
    filename: "zassumed_types.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(untitled(result.diagnostics).filter((item) => item.severity !== "info"), []);
  assert.match(result.classSource, /DATA sflight TYPE sflight\./);
  assert.match(result.classSource, /TYPES ty_nodes TYPE treev_ntab\./);
  assert.match(result.classSource, /TYPES ty_keys TYPE STANDARD TABLE OF salv_de_node_key WITH EMPTY KEY\./);
  assert.match(result.classSource, /TYPES ty_products TYPE zcl_gg_gui_demo_data=>ty_products\./);
  assert.match(result.classSource, /TYPES ty_unknown TYPE zsome_type_nobody_supplied\./);
});

test("classifies non-report program kinds and rejects duplicate singleton events", async () => {
  const functionPool = await convertProgram({ source: "FUNCTION-POOL zf.\n", filename: "zf.fugr.abap" });
  assert.equal(functionPool.supported, false);
  assert.equal(functionPool.reportIR.programKind, "function-pool");
  assert.ok(functionPool.diagnostics.some((item) => item.code === "GGCONV-E102"));

  const duplicate = await convertProgram({ source: "REPORT zdup.\nSTART-OF-SELECTION.\nWRITE 'one'.\nSTART-OF-SELECTION.\nWRITE 'two'.\n", filename: "zdup.prog.abap" });
  assert.equal(duplicate.supported, false);
  assert.ok(duplicate.diagnostics.some((item) => item.code === "GGCONV-E203"));
});

test("does not emit statements after a top-level STOP", async () => {
  const source = await fixture("zgg_ex_014.prog.abap");
  const result = await convertProgram({ source, filename: "zgg_ex_014.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /stop\( \)\./);
  assert.doesNotMatch(result.classSource, /never reached/);
});

test("diagnoses duplicate routines after include expansion", async () => {
  const source = "REPORT zduproutine.\nFORM run.\nENDFORM.\nFORM run.\nENDFORM.\n";
  const result = await convertProgram({ source, filename: "zduproutine.prog.abap" });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E204"));
});

test("splits nested conditional continuations and skips sibling branches", async () => {
  const result = await convertProgram({
    source: [
      "REPORT znested.",
      "DATA gv_value TYPE i.",
      "START-OF-SELECTION.",
      "IF gv_value = 0.",
      "  IF abap_true = abap_true.",
      "    CALL SCREEN 100.",
      "    WRITE 'after inner'.",
      "  ENDIF.",
      "  WRITE 'after outer'.",
      "ELSE.",
      "  WRITE 'sibling branch'.",
      "ENDIF.",
      "WRITE 'after conditional'.",
    ].join("\n"),
    filename: "znested.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.equal(result.diagnostics.some((item) => item.code === "GGCONV-W402"), false);
  assert.match(result.classSource, /CALL SCREEN[\s\S]*END IF|call_screen[\s\S]*ENDIF\./i);
  const start = result.classSource.match(/METHOD zif_gg_report_v1~start_of_selection\.[\s\S]*?ENDMETHOD\./)?.[0] ?? "";
  // The rest of the suspension's own block runs from its continuation only.
  assert.match(start, /call_screen[\s\S]*ENDIF\.[\s\S]*after outer[\s\S]*ELSE\.[\s\S]*sibling branch[\s\S]*ENDIF\.[\s\S]*after conditional/);
  assert.doesNotMatch(start, /after inner/);
  const resume = result.classSource.match(/METHOD zif_gg_resumable_v1~resume\.[\s\S]*?ENDMETHOD\./)?.[0] ?? "";
  assert.match(resume, /after inner/);
  assert.match(resume, /after outer/);
  assert.match(resume, /after conditional/);
  assert.doesNotMatch(resume, /sibling branch/);
});

test("warns about continuations inside loops and exception blocks", async () => {
  const loop = await convertProgram({ source: "REPORT zloop.\nSTART-OF-SELECTION.\nDO 2 TIMES.\n  CALL SCREEN 100.\nENDDO.\n", filename: "zloop.prog.abap" });
  assert.equal(loop.supported, true, JSON.stringify(loop.diagnostics));
  assert.deepEqual(untitled(loop.diagnostics).map((item) => [item.code, item.severity]), [["GGCONV-W402", "warning"]]);
  assert.match(loop.classSource, /DO 2 TIMES\.\s+io_session->get_dialog\( \)->call_screen\(/);
});

test("marks unsupported statements instead of silently dropping them", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zunsupported_marker.",
      "DATA gt_values TYPE STANDARD TABLE OF i WITH DEFAULT KEY.",
      "START-OF-SELECTION.",
      "LOOP AT gt_values.",
      "ENDLOOP.",
    ].join("\n"),
    filename: "zunsupported_marker.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E516"));
  assert.match(result.classSource, /TODO GGCONV-E501: unsupported/);
});

test("preserves method-safe exception blocks", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zexception_block.",
      "DATA gv_value TYPE i.",
      "START-OF-SELECTION.",
      "TRY.",
      "  gv_value = 1.",
      "CATCH cx_root.",
      "  gv_value = 2.",
      "CLEANUP.",
      "  CLEAR gv_value.",
      "ENDTRY.",
      "WRITE gv_value.",
    ].join("\n"),
    filename: "zexception_block.prog.abap",
  });
  assert.equal(result.supported, true);
  // cx_root gets a target so it can pass the host's control-flow unwinding on.
  assert.match(result.classSource, /TRY\.[\s\S]*CATCH cx_root INTO lx_ggconv_caught\.[\s\S]*CLEANUP\.[\s\S]*ENDTRY\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("preserves ordered qualified selection handlers", async () => {
  const source = [
    "REPORT zqual.",
    "PARAMETERS p_a TYPE c.",
    "PARAMETERS p_b TYPE c.",
    "AT SELECTION-SCREEN ON p_a.",
    "WRITE / 'a'.",
    "AT SELECTION-SCREEN ON p_b.",
    "WRITE / 'b'.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zqual.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /iv_name = 'P_A'[\s\S]*text = 'a'[\s\S]*iv_name = 'P_B'[\s\S]*text = 'b'/);
});

test("preserves routine-local declarations and recursive FORM calls", async () => {
  const source = [
    "REPORT zrecursive.",
    "FORM recur USING iv_n TYPE i.",
    "  DATA lv_local TYPE i.",
    "  lv_local = iv_n.",
    "  IF iv_n > 0.",
    "    PERFORM recur USING iv_n.",
    "  ENDIF.",
    "ENDFORM.",
    "START-OF-SELECTION.",
    "PERFORM recur USING 1.",
  ].join("\n");
  const result = await convertProgram({ source, filename: "zrecursive.prog.abap" });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /METHOD form_recur[\s\S]*DATA lv_local TYPE i[\s\S]*form_recur\(/);
});

test("preserves dynamic MESSAGE operands", async () => {
  const result = await convertProgram({
    source: "REPORT zmsg.\nDATA gv_value TYPE string.\nMESSAGE i001(zmsg) WITH gv_value 'fixed'.\n",
    filename: "zmsg.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /v1 = gv_value/);
  assert.match(result.classSource, /v2 = 'fixed'/);
});

test("assumes message classes are known", async () => {
  const result = await convertProgram({
    source: "REPORT zmsgmeta.\nSTART-OF-SELECTION.\nMESSAGE i001(zmsg) WITH 'value'.\nMESSAGE e002(zmsg).",
    filename: "zmsgmeta.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(untitled(result.diagnostics), []);
});

test("drops DEFERRED and LOAD forward declarations", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zdefer.",
      "CLASS lcl_status DEFINITION DEFERRED.",
      "CLASS lcl_other DEFINITION DEFERRED PUBLIC.",
      "INTERFACE lif_status DEFERRED.",
      "CLASS cl_abap_typedescr DEFINITION LOAD.",
      "INTERFACE if_t100_message LOAD.",
      "DATA go_status TYPE REF TO lcl_status.",
      "CLASS lcl_status DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS run.",
      "ENDCLASS.",
      "CLASS lcl_status IMPLEMENTATION.",
      "  METHOD run.",
      "    WRITE 'run'.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "START-OF-SELECTION.",
      "  CREATE OBJECT go_status.",
      "  go_status->run( ).",
    ].join("\n"),
    filename: "zdefer.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  for (const source of [result.classSource, ...(result.helperSources ?? []).map((helper) => helper.source)]) {
    assert.doesNotMatch(source, /\bDEFERRED\b|\bLOAD\s*\./i);
  }
});

test("carries MESSAGE ... INTO over unchanged", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zmsginto.",
      "DATA ls_message TYPE bal_s_msg.",
      "START-OF-SELECTION.",
      "  MESSAGE ID ls_message-msgid",
      "        TYPE ls_message-msgty NUMBER ls_message-msgno",
      "        WITH ls_message-msgv1 ls_message-msgv2 ls_message-msgv3 ls_message-msgv4",
      "        INTO DATA(lv_message).",
      "  MESSAGE e001(zmsg) WITH 'INTO' INTO DATA(lv_other).",
      "  MESSAGE i002(zmsg) WITH 'INTO'.",
    ].join("\n"),
    filename: "zmsginto.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /^\s*MESSAGE ID ls_message-msgid TYPE ls_message-msgty NUMBER ls_message-msgno WITH ls_message-msgv1 ls_message-msgv2 ls_message-msgv3 ls_message-msgv4 INTO lv_message\.$/m);
  assert.match(result.classSource, /^\s*MESSAGE e001\(zmsg\) WITH 'INTO' INTO lv_other\.$/m);
  // INTO inside a literal is not the addition; that message is still sent.
  assert.match(result.classSource, /io_session->message\( VALUE #\( type = zif_gg_session_types_v1=>message_type_info id = 'ZMSG' number = '002' v1 = 'INTO' \) \)\./);
});

test("emits every top-level continuation in a deterministic resume dispatcher", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zrepeat.",
      "START-OF-SELECTION.",
      "  CALL SCREEN 100.",
      "  CALL SCREEN 200.",
      "  WRITE 'done'.",
    ].join("\n"),
    filename: "zrepeat.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.equal(result.reportIR.continuations.length, 2);
  assert.match(result.classSource, /WHEN 'AFTER_0100'\./);
  assert.match(result.classSource, /WHEN 'AFTER_0200'\./);
  assert.doesNotMatch(result.classSource, /TODO GGCONV/);
});

test("hoists local classes into collision-free helper class sources", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zlocal.",
      "DATA go_events TYPE REF TO lcl_events.",
      "CLASS lcl_events DEFINITION FINAL INHERITING FROM cl_super.",
      "  PUBLIC SECTION.",
      "    DATA mv_public TYPE i READ-ONLY.",
      "    METHODS on_event FOR EVENT changed OF cl_gui_alv_grid IMPORTING sender.",
      "  PRIVATE SECTION.",
      "    DATA mv_private TYPE i.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD on_event.",
      "    mv_private = 1.",
      "  ENDMETHOD.",
      "ENDCLASS.",
    ].join("\n"),
    filename: "zlocal.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.equal(result.diagnostics.some((item) => item.code === "GGCONV-E305"), false);
  assert.equal(result.reportIR.localClasses.length, 1);
  assert.equal(result.reportIR.localClasses[0].generatedName, "ZCL_LOCAL_H1");
  assert.match(result.classSource, /DATA go_events TYPE REF TO zcl_local_h1\./);
  assert.match(result.classSource, /CLASS zcl_local DEFINITION PUBLIC FINAL CREATE PUBLIC GLOBAL FRIENDS zcl_local_h1\./);
  assert.equal(result.helperSources.length, 1);
  assert.match(result.helperSources[0].source, /CLASS zcl_local_h1 DEFINITION PUBLIC FINAL INHERITING FROM cl_super CREATE PUBLIC\./);
  assert.match(result.helperSources[0].source, /METHODS on_event FOR EVENT changed OF cl_gui_alv_grid IMPORTING sender\./);
  assert.match(result.helperSources[0].source, /PRIVATE SECTION\.[\s\S]*DATA mv_private TYPE i/);
  assert.match(result.helperSources[0].source, /METHOD on_event\.[\s\S]*mv_private = 1\./);

  const collision = await convertProgram({
    source: result.reportIR.source.source,
    filename: "zlocal.prog.abap",
    className: "ZCL_LOCAL",
    transactionCode: "ZLOCAL",
    existingClassNames: ["ZCL_LOCAL_H1"],
  });
  assert.equal(collision.reportIR.localClasses[0].generatedName, "ZCL_LOCAL_H1_1");
  assert.match(collision.classSource, /GLOBAL FRIENDS zcl_local_h1_1\./);
});

test("renames hoisted local classes in FORM parameter types", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zlocalparm.",
      "CLASS lcl_events DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS on_toolbar FOR EVENT toolbar OF cl_gui_alv_grid IMPORTING e_object.",
      "ENDCLASS.",
      "CLASS lcl_events IMPLEMENTATION.",
      "  METHOD on_toolbar.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "DATA go_events TYPE REF TO lcl_events.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "START-OF-SELECTION.",
      "  PERFORM register USING go_events go_grid.",
      "FORM register USING po_events TYPE REF TO lcl_events",
      "                    po_grid TYPE REF TO cl_gui_alv_grid.",
      "  SET HANDLER po_events->on_toolbar FOR po_grid.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zlocalparm.prog.abap",
  });
  assert.equal(result.supported, true);
  assert.match(result.classSource, /po_events\s+TYPE REF TO zcl_localparm_h1/i);
  assert.doesNotMatch(result.classSource, /lcl_events/i);
});

test("resolves dictionary-typed selection fields to their built-in types through abaplint", async () => {
  const input = path.join(repositoryRoot, "converter", "test", "examples", "ddic_parameter_types", "input");
  const source = await fs.readFile(path.join(input, "zexample_ddic.prog.abap"), "utf8");
  const dictionaryFiles = (await fs.readdir(input)).map((name) => path.join(input, name));
  const resolved = await convertProgram({ source, filename: "zexample_ddic.prog.abap", dictionaryFiles });
  assert.equal(resolved.supported, true, JSON.stringify(resolved.diagnostics));
  const field = (name) => resolved.reportIR.selections.flatMap((screen) => screen.elements).find((item) => item.name === name).dataType;
  assert.deepEqual(field("P_COUNT"), { typ: "I", rollname: "ZEXAMPLE_COUNT" });
  assert.deepEqual(field("P_AMOUNT"), { typ: "P", length: 7, decimals: 2, rollname: "ZEXAMPLE_AMOUNT" });
  assert.deepEqual(field("P_DATE"), { typ: "D", length: 8, rollname: "ZEXAMPLE_DATE" });
  assert.deepEqual(field("P_CARR"), { typ: "C", length: 3, rollname: "ZEXAMPLE_CARRIER" });
  assert.deepEqual(field("S_DATE"), { typ: "D", length: 8, rollname: "ZEXAMPLE_DATE" });
  // The class state keeps the dictionary type; only the screen needs the built-in one.
  assert.match(resolved.classSource, /DATA mv_p_count TYPE zexample_count\./);
  assert.match(resolved.classSource, /name = 'P_COUNT' text = 'P_COUNT' data_type = VALUE #\( rollname = 'ZEXAMPLE_COUNT' typ = 'I' \)/);

  // Sources may be passed in memory, and a domain is found through its data element.
  const inMemory = await convertProgram({
    source: "REPORT zmem.\nPARAMETERS p_qty TYPE zmem_qty.\nSTART-OF-SELECTION.\nWRITE p_qty.\n",
    filename: "zmem.prog.abap",
    dictionaryFiles: await Promise.all(["zexample_count.dtel.xml", "zexample_count.doma.xml"].map(async (name) => ({
      filename: name.replace("zexample_count", "zmem_qty"),
      source: (await fs.readFile(path.join(input, name), "utf8")).replaceAll("ZEXAMPLE_COUNT", "ZMEM_QTY"),
    }))),
  });
  assert.match(inMemory.classSource, /data_type = VALUE #\( rollname = 'ZMEM_QTY' typ = 'I' \)/);

  // Without the dictionary objects the type stays as written.
  const unresolved = await convertProgram({ source, filename: "zexample_ddic.prog.abap" });
  assert.equal(unresolved.supported, true, JSON.stringify(unresolved.diagnostics));
  assert.match(unresolved.classSource, /name = 'P_COUNT' text = 'P_COUNT' data_type = VALUE #\( typ = 'ZEXAMPLE_COUNT' \)/);
});

test("emits a select-option default that is not a literal as an expression", async () => {
  const result = await convertProgram({
    source: "REPORT zsodef.\nSELECT-OPTIONS s_date FOR sy-datum DEFAULT sy-datum.\nSELECT-OPTIONS s_char FOR sy-ucomm DEFAULT 'A' TO 'B'.\nSTART-OF-SELECTION.\nWRITE / 'x'.\n",
    filename: "zsodef.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /default = VALUE #\( sign = 'I' option = 'EQ' low = sy-datum \)/);
  assert.match(result.classSource, /default = VALUE #\( sign = 'I' option = 'BT' low = 'A' high = 'B' \)/);
});

test("takes the text pool from I18N_TPOOL when TPOOL is empty or another language is asked for", async () => {
  const items = (entries) => entries.map(([id, key, entry]) => `<item><ID>${id}</ID>${key ? `<KEY>${key}</KEY>` : ""}<ENTRY>${entry}</ENTRY></item>`).join("");
  const xml = (main, translations) => [
    '<?xml version="1.0" encoding="utf-8"?>',
    '<abapGit version="v1.0.0" serializer="LCL_OBJECT_PROG" serializer_version="v1.0.0">',
    ' <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">',
    "  <asx:values>",
    "   <PROGDIR><NAME>ZI18N</NAME><SUBC>1</SUBC></PROGDIR>",
    main ? `   <TPOOL>${items(main)}</TPOOL>` : "",
    `   <I18N_TPOOL>${translations.map(([language, entries]) => `<item><LANGUAGE>${language}</LANGUAGE><TEXTPOOL>${items(entries)}</TEXTPOOL></item>`).join("")}</I18N_TPOOL>`,
    "  </asx:values>",
    " </asx:abap>",
    "</abapGit>",
  ].join("\n");
  const load = (source, language) => loadDynproMetadata({ filename: "zi18n.prog.abap", readFile: async () => source, screenFiles: [], language });
  const translations = [
    ["D", [["R", "", "Bericht"], ["S", "P_TEXT", "Wert"]]],
    ["E", [["R", "", "Report"], ["S", "P_TEXT", "Value"]]],
    ["I", [["R", "", "Rapporto"], ["S", "P_DATE", "."]]],
  ];

  const english = await load(xml(undefined, translations));
  assert.equal(english.reportTitle, "Report");
  assert.equal(english.textPool.P_TEXT, "Value");
  assert.equal((await load(xml(undefined, translations), "X")).reportTitle, "Report");
  assert.equal((await load(xml(undefined, translations.filter(([language]) => language !== "E")))).reportTitle, "Bericht");

  const main = [["R", "", "Main"], ["S", "P_TEXT", "Main value"], ["S", "P_DATE", "Main date"]];
  const untranslated = await load(xml(main, translations));
  assert.equal(untranslated.reportTitle, "Main");
  assert.equal(untranslated.textPool.P_TEXT, "Main value");
  // The requested translation wins; TPOOL fills in what it lacks.
  const german = await load(xml(main, translations), "d");
  assert.equal(german.reportTitle, "Bericht");
  assert.equal(german.textPool.P_TEXT, "Wert");
  assert.equal(german.textPool.P_DATE, "Main date");

  // A translated selection text with dictionary reference reads the data element's label.
  const italian = await load(xml(undefined, translations), "I");
  const converted = await convertProgram({
    source: "REPORT zi18n.\nPARAMETERS: p_text TYPE c LENGTH 10,\n            p_date TYPE sy-datum.\nSTART-OF-SELECTION.\nWRITE / p_text.\n",
    filename: "zi18n.prog.abap",
    screenMetadata: italian,
  });
  assert.equal(converted.supported, true, JSON.stringify(converted.diagnostics));
  assert.match(converted.classSource, /program = 'ZI18N' description = 'Rapporto'/);
  assert.match(flat(converted.classSource), /name = 'P_DATE' text = io_builder->get_ddic_text\( ig_field = mv_p_date iv_name = 'P_DATE' \)/);
  assert.ok(!converted.diagnostics.some((item) => item.code === "GGCONV-W108"));
});

test("describes a report without any title by its name, and says so", async () => {
  const result = await convertProgram({ source: "REPORT znotitle.\nSTART-OF-SELECTION.\nWRITE / 'x'.\n", filename: "znotitle.prog.abap" });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /program = 'ZNOTITLE' description = 'ZNOTITLE'/);
  assert.deepEqual(result.diagnostics.filter((item) => item.code === "GGCONV-W108").map((item) => item.severity), ["warning"]);
  const described = await convertProgram({ source: "REPORT znotitle.\nSTART-OF-SELECTION.\nWRITE / 'x'.\n", filename: "znotitle.prog.abap", description: "Given" });
  assert.match(described.classSource, /description = 'Given'/);
  assert.ok(!described.diagnostics.some((item) => item.code === "GGCONV-W108"));
});

test("writes a text with characters outside 7-bit ASCII as UTF-8 bytes", () => {
  assert.equal(textLiteral("it's"), "'it''s'");
  assert.equal(textLiteral("ש &"), "cl_abap_codepage=>convert_from( CONV xstring( 'D7A92026' ) )");
  const long = textLiteral("é".repeat(60));
  assert.match(long, /^cl_abap_codepage=>convert_from\( CONV xstring\( '(?:C3A9){50}' && '(?:C3A9){10}' \) \)$/);
});

test("gives a class that uses text symbols the program's text pool", () => {
  const ir = {
    targetClassName: "ZCL_TEXTS",
    description: "Texts & more",
    screenMetadata: {
      textPoolEntries: [
        { id: "R", entry: "Texts & more" },
        { id: "I", key: "001", entry: "<first>", length: 7 },
        { id: "I", key: "002", entry: "unused" },
        { id: "I", key: "003", entry: "third" },
      ],
    },
  };
  const source = "WRITE TEXT-001.\n* TEXT-002 in a comment\nWRITE 'Third'(003).\n";
  const xml = emitClassXml(ir, source, { withUnitTests: true });
  assert.ok(xml.startsWith("﻿<?xml"), "class XML starts with a byte order mark");
  assert.match(xml, /<CLSNAME>ZCL_TEXTS<\/CLSNAME>/);
  assert.match(xml, /<DESCRIPT>Texts &amp; more<\/DESCRIPT>/);
  assert.match(xml, /<WITH_UNIT_TESTS>X<\/WITH_UNIT_TESTS>/);
  assert.match(xml, /<KEY>001<\/KEY>\s*<ENTRY>&lt;first&gt;<\/ENTRY>\s*<LENGTH>7<\/LENGTH>/);
  assert.match(xml, /<KEY>003<\/KEY>/);
  assert.doesNotMatch(xml, /unused/);
  assert.equal(emitClassXml(ir, "WRITE 'no symbols'.\n"), undefined);
});

test("keeps structure components out of the program's symbols", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zcomponents.",
      "DATA: BEGIN OF gt_a OCCURS 0, matnr TYPE c LENGTH 18, maktx TYPE c LENGTH 40, END OF gt_a.",
      "DATA: BEGIN OF gt_b OCCURS 0, matnr TYPE c LENGTH 18, maktx TYPE c LENGTH 40, END OF gt_b.",
      "DATA: BEGIN OF gt_c OCCURS 0.",
      "        INCLUDE STRUCTURE t000.",
      "DATA: maktx TYPE c LENGTH 40.",
      "DATA: END OF gt_c.",
      "PARAMETERS initdir(132) LOWER CASE.",
      "DATA: BEGIN OF history OCCURS 10,",
      "        initdir LIKE initdir,",
      "      END OF history.",
      // The parts of a COMMON PART are data objects of their own.
      "DATA BEGIN OF COMMON PART shared.",
      "DATA gv_shared TYPE i.",
      "DATA END OF COMMON PART shared.",
      "START-OF-SELECTION.",
      "  gt_a-matnr = gt_b-matnr.",
      "AT LINE-SELECTION.",
      "  gt_a-maktx = gt_c-maktx.",
    ].join("\n"),
    filename: "zcomponents.prog.abap",
  });
  assert.deepEqual(result.diagnostics.filter((item) => item.code === "GGCONV-E204"), []);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.deepEqual(result.reportIR.statePlan.globals, ["GV_SHARED"]);
  assert.deepEqual(result.reportIR.sourceIndex.collisions, {});
  // Referenced from two events, a component is still no attribute of its own.
  assert.doesNotMatch(result.classSource, /^\s*DATA (?:matnr|maktx|initdir)\b/im);
  assert.match(flat(result.classSource), /DATA: BEGIN OF gt_a_header, matnr TYPE c LENGTH 18, maktx TYPE c LENGTH 40, END OF gt_a_header\./);
});

test("lowers chained statements one element at a time", async () => {
  const result = await convertProgram({
    source: [
      "REPORT zchains.",
      "CLASS lcl_handler DEFINITION.",
      "  PUBLIC SECTION.",
      "    METHODS on_toolbar FOR EVENT toolbar OF cl_gui_alv_grid.",
      "    METHODS on_command FOR EVENT user_command OF cl_gui_alv_grid.",
      "ENDCLASS.",
      "CLASS lcl_handler IMPLEMENTATION.",
      "  METHOD on_toolbar.",
      "  ENDMETHOD.",
      "  METHOD on_command.",
      "  ENDMETHOD.",
      "ENDCLASS.",
      "DATA lt_a TYPE STANDARD TABLE OF i.",
      "DATA lt_b TYPE STANDARD TABLE OF i.",
      "DATA r_x TYPE RANGE OF i WITH HEADER LINE.",
      "DATA go_handler TYPE REF TO lcl_handler.",
      "DATA go_grid TYPE REF TO cl_gui_alv_grid.",
      "START-OF-SELECTION.",
      "  FREE: lt_a, lt_b.",
      "  FREE: r_x, r_x[].",
      "  SET HANDLER: go_handler->on_toolbar FOR go_grid, go_handler->on_command FOR go_grid.",
      "  PERFORM: first, second USING 1.",
      "FORM first.",
      "  DATA lt_c TYPE STANDARD TABLE OF i.",
      "  FREE: lt_c, lt_a.",
      "ENDFORM.",
      "FORM second USING pv_value TYPE i.",
      "ENDFORM.",
    ].join("\n"),
    filename: "zchains.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /FREE lt_a\.\s+FREE lt_b\./);
  assert.match(result.classSource, /FREE lt_c\.\s+FREE lt_a\./);
  assert.doesNotMatch(result.classSource, /FREE [^.\n]*,/);
  assert.match(result.classSource, /SET HANDLER go_handler->on_toolbar FOR go_grid\.\s+SET HANDLER go_handler->on_command FOR go_grid\./);
  assert.match(flat(result.classSource), /form_first\( io_session = io_session \)\. form_second\( io_session = io_session pv_value = 1 \)\./);
});

test("decodes non-ASCII literals into a variable where an operand cannot be an expression", async () => {
  const result = await convertProgram({
    source: [
      "REPORT znonascii.",
      "CONSTANTS gc_city TYPE string VALUE 'Città'.",
      "DATA gv_line TYPE string.",
      "DATA gv_werks TYPE c LENGTH 4.",
      "DATA gt_parts TYPE STANDARD TABLE OF string.",
      "START-OF-SELECTION.",
      "  CONCATENATE 'Quantità' ';' 'UM' INTO gv_line.",
      "  CONCATENATE 'Più' gv_werks INTO gv_line SEPARATED BY space.",
      "  SPLIT gv_line AT 'à' INTO TABLE gt_parts.",
    ].join("\n"),
    filename: "znonascii.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  // A text field literal stays a text field, so CONCATENATE still ignores its trailing blanks.
  assert.match(result.classSource, /DATA lv_ggconv_text_1 TYPE c LENGTH 8\.\s+lv_ggconv_text_1 = cl_abap_codepage=>convert_from\( CONV xstring\( '5175616E746974C3A0' \) \)\.\s+CONCATENATE lv_ggconv_text_1 ';' 'UM' INTO gv_line\./);
  assert.match(result.classSource, /CONCATENATE lv_ggconv_text_2 gv_werks INTO gv_line SEPARATED BY space\./);
  // SPLIT takes the expression as it is.
  assert.match(result.classSource, /SPLIT gv_line AT cl_abap_codepage=>convert_from\( CONV xstring\( 'C3A0' \) \) INTO TABLE gt_parts\./);
  // A constant's VALUE must be a literal, so it keeps its characters.
  assert.match(result.classSource, /CONSTANTS gc_city TYPE string VALUE 'Città'\./);
});

test("lowers a WRITE with only a line break to a new line", async () => {
  const result = await convertProgram({
    source: "REPORT zbreak.\nSTART-OF-SELECTION.\n  WRITE /.\n  WRITE: / .\n  WRITE 'x'.\n",
    filename: "zbreak.prog.abap",
  });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  assert.match(result.classSource, /lo_writer->new_line\( \)\.\s+lo_writer->new_line\( \)\.\s+lo_writer->write_field/);
  assert.doesNotMatch(result.classSource, /iv_value = \)/);
});

test("names the class of a customer module pool SAPMZ*/SAPMY* after the rest of its name", async () => {
  assert.equal(defaultClassName("SAPMZSTOCK_MONITOR"), "ZCL_STOCK_MONITOR");
  assert.equal(defaultClassName("SAPMYTOOL"), "YCL_TOOL");
  // Shortened like a report's: 25 characters and a hash of the program name.
  assert.match(defaultClassName("SAPMZSTOCK_MONITOR_WITH_A_LONG_NAME"), /^ZCL_STOCK_MONITOR_WITH_A_[0-9A-F]{4}$/);
  assert.equal(defaultClassName("SAPMV45A"), undefined, "SAP's own module pools are not customer programs");
  const result = await convertProgram({ source: "PROGRAM sapmzstock_monitor.\n", filename: "sapmzstock_monitor.prog.abap", loadDynproMetadata: false });
  assert.equal(result.reportIR.targetClassName, "ZCL_STOCK_MONITOR");
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E101"), JSON.stringify(result.diagnostics));
});

test("drops the underscores after the Z/Y prefix when naming the class", async () => {
  assert.equal(defaultClassName("Z_FOOBAR"), "ZCL_FOOBAR");
  assert.equal(defaultClassName("Y__TOOL"), "YCL_TOOL");
  assert.equal(defaultClassName("SAPMZ_DIALOG"), "ZCL_DIALOG");
  assert.equal(defaultClassName("ZFOO_BAR"), "ZCL_FOO_BAR", "underscores inside the name stay");
  assert.equal(defaultClassName("Z_"), undefined, "nothing is left to name the class after");
  const result = await convertProgram({ source: "REPORT z_foobar.\n", filename: "z_foobar.prog.abap" });
  assert.equal(result.reportIR.targetClassName, "ZCL_FOOBAR");
});

test("takes the program name from the caller over the REPORT statement", async () => {
  const result = await convertProgram({ source: "REPORT zoriginal.\nWRITE 'x'.\n", filename: "zcopy.prog.abap", programName: "zcopy" });
  assert.equal(result.reportIR.programName, "ZCOPY");
  assert.equal(result.reportIR.targetClassName, "ZCL_COPY");
  assert.match(result.classSource, /program = 'ZCOPY'/);
});

test("skips the kernel's system includes unless the generated class uses their constants", async () => {
  const convert = (lines) => convertProgram({ source: ["REPORT zsystem.", ...lines].join("\n"), filename: "zsystem.prog.abap" });
  const codesOf = (result) => untitled(result.diagnostics).map((item) => item.code);

  // <icon> is TYPE-POOL icon, <color> the built-in list colors.
  const provided = await convert(["INCLUDE <icon>.", "INCLUDE <color>.", "DATA gv_icon TYPE c LENGTH 4.", "START-OF-SELECTION.", "  gv_icon = icon_green_light.", "  WRITE 'x' COLOR COL_NEGATIVE."]);
  assert.deepEqual(codesOf(provided), []);
  assert.equal(provided.supported, true);

  // WRITE ... AS SYMBOL writes the symbol's name, and line_count is the program's own.
  const unused = await convert(["INCLUDE <symbol>.", "INCLUDE <line>.", "DATA line_count TYPE i.", "START-OF-SELECTION.", "  WRITE sym_phone AS SYMBOL.", "  line_count = 1."]);
  assert.deepEqual(codesOf(unused), ["GGCONV-W109", "GGCONV-W109"]);
  assert.equal(unused.supported, true);

  const used = await convert(["INCLUDE <list>.", "DATA gv_symbol TYPE c LENGTH 4.", "START-OF-SELECTION.", "  gv_symbol = sym_phone."]);
  assert.deepEqual(codesOf(used), ["GGCONV-E102"]);
  assert.match(used.diagnostics.find((item) => item.code === "GGCONV-E102").message, /<list> is not available, and the generated class uses its constant sym_phone/);

  const unknown = await convert(["INCLUDE <cntain>.", "START-OF-SELECTION."]);
  assert.deepEqual(codesOf(unknown), ["GGCONV-E102"]);
});

// GGCONV-REG-057: which screens a report shows decides whether a flow-logic
// call of a module it lacks is an error (GGCONV-E518) or a dropped call of a
// dead screen (GGCONV-W112).
function flowScreen(number, { nextScreen, pbo = [], pai = [], subscreen } = {}) {
  return {
    screen: { number, ...(nextScreen ? { nextScreen } : {}) },
    flow: {
      screen: number,
      pbo: pbo.map((name) => ({ name })),
      pai: pai.map((name) => ({ name })),
      steps: [
        { kind: "process", phase: "pbo" },
        ...pbo.map((name) => ({ kind: "module", phase: "pbo", name })),
        ...(subscreen ? [{ kind: "subscreen", phase: "pbo", area: "AREA", ...subscreen }] : []),
        { kind: "process", phase: "pai" },
        ...pai.map((name) => ({ kind: "module", phase: "pai", name })),
      ],
    },
  };
}

async function undefinedModuleCodes(lines, screens, options = {}) {
  const result = await convertProgram({
    source: lines.join("\n"),
    filename: `${lines[0].split(/\s+/)[1].replace(".", "").toLowerCase()}.prog.abap`,
    mode: "partial",
    [options.modulePool ? "dynproMetadata" : "screenMetadata"]: {
      initialScreen: screens[0].screen.number,
      screens: screens.map((item) => item.screen),
      flowLogic: screens.map((item) => item.flow),
    },
  });
  return Object.fromEntries(result.diagnostics
    .filter((item) => ["GGCONV-E517", "GGCONV-E518", "GGCONV-W112"].includes(item.code))
    .map((item) => [item.construct, item.code]));
}

test("a flow-logic module the program lacks is an error on the screens the program shows and their next screens", async () => {
  const codes = await undefinedModuleCodes([
    "REPORT zreach_chain.",
    "START-OF-SELECTION.",
    "  CALL SCREEN 100.",
    "MODULE leave INPUT.",
    "  SET SCREEN 300.",
    "ENDMODULE.",
  ], [
    flowScreen("0100", { nextScreen: "0200", pai: ["LEAVE"] }),
    flowScreen("0200", { pbo: ["MISSING_200"] }),
    flowScreen("0300", { pbo: ["MISSING_300"], subscreen: { screen: "0310" } }),
    flowScreen("0310", { pbo: ["MISSING_310"] }),
    flowScreen("0400", { pbo: ["MISSING_400"] }),
  ]);
  assert.deepEqual(codes, {
    "screen 0200 MODULE missing_200": "GGCONV-E518",
    "screen 0300 MODULE missing_300": "GGCONV-E518",
    "screen 0310 MODULE missing_310": "GGCONV-E518",
    "screen 0400 MODULE missing_400": "GGCONV-W112",
  });
});

test("a screen number computed at runtime, or a module pool, makes every screen one the program shows", async () => {
  const runtime = await undefinedModuleCodes([
    "REPORT zreach_runtime.",
    "DATA gv_screen TYPE sy-dynnr VALUE '0100'.",
    "START-OF-SELECTION.",
    "  CALL SCREEN gv_screen.",
  ], [flowScreen("0100"), flowScreen("0400", { pbo: ["MISSING_400"] })]);
  assert.deepEqual(runtime, { "screen 0400 MODULE missing_400": "GGCONV-E518" });

  // Any dialog transaction may start a module pool at any of its screens.
  const pool = await undefinedModuleCodes([
    "PROGRAM zreach_pool.",
    "MODULE pbo OUTPUT.",
    "  SET PF-STATUS 'MAIN'.",
    "ENDMODULE.",
  ], [flowScreen("0100", { pbo: ["PBO"] }), flowScreen("0400", { pbo: ["MISSING_400"] })], { modulePool: true });
  assert.deepEqual(pool, { "screen 0400 MODULE missing_400": "GGCONV-E518" });
});

test("passes STARTING AT and ENDING AT to the host with the column first", async () => {
  const converted = await convertProgram({
    source: "PROGRAM zwindow.\nMODULE user_command_0100 INPUT.\n  CALL SCREEN 0200 STARTING AT 10 5 ENDING AT 60 8.\nENDMODULE.\n",
    filename: "zwindow.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Main" }, { number: "0200", title: "Window" }],
      flowLogic: [{ screen: "0100", pbo: [], pai: [{ name: "USER_COMMAND_0100" }] }],
    },
  });
  assert.match(flat(converted.classSource), /modal = VALUE #\( start_row = 5 start_column = 10 end_row = 8 end_column = 60 \)/);
});

test("marks character input fields for upper case unless the screen keeps lower case", async () => {
  const field = (name, line, attributes) => ({
    kind: "input-output", type: "TEMPLATE", name, line, column: 1, length: 20, height: 1,
    position: { line, column: 1, width: 20, height: 1 }, input: true, output: true, attributes,
  });
  const converted = await convertProgram({
    source: "PROGRAM zcase.\nMODULE status_0100 OUTPUT.\nENDMODULE.\n",
    filename: "zcase.prog.abap",
    dynproMetadata: {
      initialScreen: "0100",
      screens: [{ number: "0100", title: "Case", elements: [
        field("GV_UPPER", 1, { format: "CHAR" }), field("GV_MIXED", 2, { format: "CHAR", upLower: "X" }),
      ] }],
      flowLogic: [{ screen: "0100", pbo: [{ name: "STATUS_0100" }], pai: [] }],
    },
  });
  assert.match(flat(converted.classSource), /name = 'GV_UPPER'[^.]*uppercase = abap_true/);
  assert.match(flat(converted.classSource), /name = 'GV_MIXED'/);
  assert.doesNotMatch(flat(converted.classSource), /name = 'GV_MIXED'[^.]*uppercase/);
});
