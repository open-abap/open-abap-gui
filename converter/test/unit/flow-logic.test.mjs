import assert from "node:assert/strict";
import test from "node:test";
import { convertProgram } from "../../build/src/index.js";
import { loadDynproMetadata } from "../../build/src/dynpro-metadata.js";

const XML = `<?xml version="1.0" encoding="utf-8"?>
<abapGit><asx:abap xmlns:asx="http://www.sap.com/abapxml"><asx:values>
<PROGDIR><NAME>ZFLOW</NAME></PROGDIR>
<DYNPROS><item><HEADER><SCREEN>0100</SCREEN></HEADER></item></DYNPROS>
</asx:values></asx:abap></abapGit>`;

const load = (lines) => loadDynproMetadata({
  filename: "zflow.prog.abap",
  screenFiles: [{ filename: "zflow.prog.screen_0100.abap", source: lines.join("\n") }],
  readFile: async () => XML,
});
const flowOf = async (lines) => (await load(lines)).flowLogic[0];
const names = (entries) => entries.map((entry) => entry.name);

test("keeps every module of a line with several statements", async () => {
  const flow = await flowOf(["PROCESS BEFORE OUTPUT.", "  MODULE first. MODULE second.", "PROCESS AFTER INPUT. MODULE third."]);
  assert.deepEqual(names(flow.pbo), ["FIRST", "SECOND"]);
  assert.deepEqual(names(flow.pai), ["THIRD"]);
  assert.deepEqual(flow.pbo.map((entry) => entry.line), [2, 2]);
});

test("keeps every module of a chained MODULE", async () => {
  const flow = await flowOf(["PROCESS BEFORE OUTPUT.", "  MODULE: first, second.", "PROCESS AFTER INPUT.", "  MODULE: leave AT EXIT-COMMAND, third."]);
  assert.deepEqual(names(flow.pbo), ["FIRST", "SECOND"]);
  assert.deepEqual(flow.pai.map((entry) => [entry.name, entry.atExitCommand]), [["LEAVE", true], ["THIRD", false]]);
});

test("the generated class calls the modules of one line", async () => {
  const screenMetadata = await load(["PROCESS BEFORE OUTPUT.", "  MODULE first. MODULE second.", "PROCESS AFTER INPUT."]);
  const result = await convertProgram({
    source: [
      "REPORT zflow.", "DATA gv_a TYPE i.",
      "MODULE first OUTPUT.", "  gv_a = 1.", "ENDMODULE.",
      "MODULE second OUTPUT.", "  gv_a = 2.", "ENDMODULE.",
      "START-OF-SELECTION.", "  CALL SCREEN 100.", "",
    ].join("\n"),
    filename: "zflow.prog.abap",
    screenMetadata,
  });
  assert.match(result.classSource, /add_module\([^.]*'FIRST'[\s\S]*add_module\([^.]*'SECOND'/);
});

test("reads statements over several lines, comments, chains and loops", async () => {
  const flow = await flowOf([
    "PROCESS BEFORE OUTPUT.",
    "* MODULE commented.",
    "  CALL SUBSCREEN: sub INCLUDING sy-repid '0200', \" MODULE no.",
    "                  dyn INCLUDING sy-repid gv_dynnr.",
    "  LOOP AT gt_rows INTO gs_row WITH CONTROL tc",
    "    CURSOR tc-current_line.",
    "  ENDLOOP.",
    "  LOOP WITH CONTROL tc2.",
    "  ENDLOOP.",
    "PROCESS AFTER INPUT.",
    "  CHAIN.",
    "    FIELD: gs_row-a, gs_row-b.",
    "    MODULE check ON CHAIN-REQUEST.",
    "  ENDCHAIN.",
    "  FIELD gv_x",
    "    MODULE check_x ON INPUT.",
    "  MODULE cursor AT CURSOR-SELECTION.",
    "PROCESS ON VALUE-REQUEST.",
    "  FIELD gv_x MODULE f4_x.",
  ]);
  const pick = (step) => Object.fromEntries(Object.entries(step).filter(([key, value]) =>
    ["kind", "area", "screen", "screenField", "table", "tableControl", "field", "name", "onInput", "onRequest", "line"].includes(key) && value));
  assert.deepEqual(flow.steps.map(pick), [
    { kind: "process", line: 1 },
    { kind: "subscreen", area: "SUB", screen: "0200", line: 3 },
    { kind: "subscreen", area: "DYN", screenField: "GV_DYNNR", line: flow.steps[2].line },
    { kind: "table-loop-begin", table: "GT_ROWS", tableControl: "TC", line: 5 },
    { kind: "table-loop-end", line: 7 },
    { kind: "table-loop-begin", tableControl: "TC2", line: 8 },
    { kind: "table-loop-end", line: 9 },
    { kind: "process", line: 10 },
    { kind: "chain-begin", line: 11 },
    { kind: "field", field: "GS_ROW-A", line: 12 },
    { kind: "field", field: "GS_ROW-B", line: 12 },
    { kind: "module", name: "CHECK", onRequest: true, line: 13 },
    { kind: "chain-end", line: 14 },
    { kind: "field-module", field: "GV_X", name: "CHECK_X", onInput: true, line: 15 },
    { kind: "module", name: "CURSOR", line: 17 },
    { kind: "process", line: 18 },
    { kind: "field-module", field: "GV_X", name: "F4_X", line: 19 },
  ]);
  assert.deepEqual(names(flow.pov.modules), ["F4_X"]);
});
