import assert from "node:assert/strict";
import test from "node:test";
import { convertProgram } from "../../build/src/api.js";
import { syntaxErrors } from "../generated-syntax.mjs";

// The converted class, one space for each run of white space, checked with abaplint.
async function convert(lines) {
  const result = await convertProgram({ source: ["REPORT zheader_components.", ...lines].join("\n"), filename: "zheader_components.prog.abap" });
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const name = result.reportIR.targetClassName.toLowerCase();
  assert.deepEqual(await syntaxErrors([{ name, source: result.classSource }]), []);
  return result.classSource.replace(/\s+/g, " ");
}

const TABLES = [
  "DATA: BEGIN OF gt_item OCCURS 0.",
  "        INCLUDE STRUCTURE sflight.",
  "DATA:   note TYPE string.",
  "DATA: END OF gt_item.",
  "DATA gt_flight LIKE sflight OCCURS 0 WITH HEADER LINE.",
];

const INCLUDES = [
  "DATA: BEGIN OF gt_out OCCURS 0.",
  "        INCLUDE STRUCTURE gt_item.",
  "DATA:   text TYPE string.",
  "DATA: END OF gt_out.",
  "DATA: BEGIN OF gt_out2 OCCURS 0.",
  "        INCLUDE STRUCTURE gt_flight.",
  "DATA:   text TYPE string.",
  "DATA: END OF gt_out2.",
];

const APPENDS = ["  gt_out-text = 'A'.", "  APPEND gt_out.", "  gt_out2-text = 'B'.", "  APPEND gt_out2."];

const COMPONENTS = [
  "DATA: BEGIN OF gs_like,",
  "        gt_item LIKE gt_item,",
  "        gt_flight TYPE i,",
  "        note LIKE gt_item-note,",
  "        line LIKE LINE OF gt_item,",
  "        body LIKE gt_item[],",
  "        rows LIKE STANDARD TABLE OF gt_flight WITH DEFAULT KEY,",
  "      END OF gs_like.",
];

const inForm = (lines, statements = []) => ["START-OF-SELECTION.", "  PERFORM f.", "FORM f.", ...lines, ...statements, "ENDFORM."];

function assertIncludes(source) {
  assert.match(source, /BEGIN OF gt_item_header\. INCLUDE STRUCTURE sflight\./);
  assert.match(source, /BEGIN OF gt_out_header\. INCLUDE STRUCTURE gt_item_header\./);
  assert.match(source, /BEGIN OF gt_out2_header\. INCLUDE STRUCTURE gt_flight_header\./);
}

function assertComponents(source) {
  for (const component of [
    "gt_item LIKE gt_item_header",
    "gt_flight TYPE i",
    "note LIKE gt_item_header-note",
    "line LIKE LINE OF gt_item",
    "body LIKE gt_item",
    "rows LIKE STANDARD TABLE OF gt_flight_header WITH DEFAULT KEY",
  ]) assert.match(source, new RegExp(`(?:DATA|,) ${component}[,.]`));
}

test("INCLUDE STRUCTURE of a header-line table includes its work area in a global structure", async () => {
  assertIncludes(await convert([...TABLES, ...INCLUDES, "START-OF-SELECTION.", ...APPENDS]));
});

test("INCLUDE STRUCTURE of a header-line table includes its work area in a FORM's structure", async () => {
  assertIncludes(await convert(inForm([...TABLES, ...INCLUDES], APPENDS)));
  assertIncludes(await convert([...TABLES, ...inForm(INCLUDES, APPENDS)]));
});

test("LIKE a header-line table changes the operand and not the component of the same name", async () => {
  const use = "  gs_like-gt_flight = 1.";
  for (const lines of [
    [...TABLES, ...COMPONENTS, "START-OF-SELECTION.", use],
    [...TABLES, ...inForm(COMPONENTS, [use])],
    inForm([...TABLES, ...COMPONENTS], [use]),
  ]) assertComponents(await convert(lines));
});

test("INCLUDE STRUCTURE before a table of the same name is declared is the dictionary structure", async () => {
  const lines = [
    "DATA: BEGIN OF gt_early OCCURS 0.",
    "        INCLUDE STRUCTURE sflight.",
    "DATA: END OF gt_early.",
    "DATA: BEGIN OF sflight OCCURS 0.",
    "        INCLUDE STRUCTURE sflight.",
    "DATA: END OF sflight.",
    "DATA: BEGIN OF gt_late OCCURS 0.",
    "        INCLUDE STRUCTURE sflight.",
    "DATA: END OF gt_late.",
  ];
  for (const source of [await convert([...lines, "START-OF-SELECTION.", "  APPEND sflight."]), await convert(inForm(lines, ["  APPEND sflight."]))]) {
    assert.match(source, /BEGIN OF gt_early_header\. INCLUDE STRUCTURE sflight\./);
    assert.match(source, /BEGIN OF sflight_header\. INCLUDE STRUCTURE sflight\./);
    assert.match(source, /BEGIN OF gt_late_header\. INCLUDE STRUCTURE sflight_header\./);
  }
});

test("a FORM's table of the same name does not hide the global one from a global structure", async () => {
  const source = await convert([...TABLES, ...INCLUDES, ...inForm(["DATA gt_item LIKE sflight OCCURS 0 WITH HEADER LINE."], ["  APPEND gt_item."])]);
  assert.match(source, /BEGIN OF gt_out_header\. INCLUDE STRUCTURE gt_item_header\./);
});

test("data typed LIKE a select-option's header line follows the header line's declaration", async () => {
  const source = await convert([
    "DATA gv_num TYPE i.",
    "SELECT-OPTIONS s_num FOR gv_num.",
    "DATA gv_low LIKE s_num-low.",
    "DATA: BEGIN OF gs_num, low LIKE s_num-low, END OF gs_num.",
    "START-OF-SELECTION.",
    "  gs_num-low = gv_low.",
  ]);
  assert.match(source, /DATA s_num_header LIKE LINE OF mv_s_num\..*DATA gv_low LIKE s_num_header-low\..*low LIKE s_num_header-low, END OF gs_num\./);
});
