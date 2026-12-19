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

test("regression fixture omits uses of a field symbol whose binding cannot be lowered", async () => {
  const result = await convertProgram({
    source: await fixture("regression_field_symbol_dynamic.abap.txt"),
    filename: "regression_field_symbol_dynamic.prog.abap",
    mode: "partial",
  });
  assert.equal(result.supported, false);
  assert.ok(result.diagnostics.some((item) => item.code === "GGCONV-E515"));
  // The declaration itself is valid; the unsupported binding and every use
  // that depends on it are omitted.
  assert.ok(!result.diagnostics.some((item) => item.code === "GGCONV-E205"));
  assert.match(result.classSource, /FIELD-SYMBOLS <lv_parameters> TYPE string\./);
  assert.match(result.classSource, /TODO GGCONV-E515: statement omitted, field symbol <lv_parameters> has no convertible binding: gv_text = <lv_parameters>\./);
  assert.match(result.classSource, /TODO GGCONV-E515: statement omitted, field symbol <lv_parameters> has no convertible binding: CLEAR <lv_parameters>\./);
  for (const line of result.classSource.split("\n")) {
    if (line.trimStart().startsWith("*") || /^\s*FIELD-SYMBOLS </.test(line)) continue;
    assert.doesNotMatch(line, /<lv_parameters>/);
  }
  // Statements that do not depend on the field symbol still convert.
  assert.match(result.classSource, /write_field\(.*gv_text/);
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
