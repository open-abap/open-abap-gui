import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import path from "node:path";
import { Config, MemoryFile, Registry } from "@abaplint/core";
import { convertProgram } from "../../build/src/api.js";
import { readAbaplintConfig, repositoryRoot } from "../repository.mjs";

// The generated main class and its helper classes are global, PUBLIC classes.
// A PUBLIC class takes only the addition GLOBAL FRIENDS; FRIENDS alone fails
// the syntax check: Only the addition "GLOBAL FRIENDS" exists for PUBLIC
// classes, not the addition "FRIENDS".

const ALV_HANDLER = [
  "REPORT zgf_alv.",
  "DATA gt_flights TYPE STANDARD TABLE OF sflight WITH DEFAULT KEY.",
  "DATA gv_clicks TYPE i.",
  "DATA go_alv TYPE REF TO cl_salv_table.",
  "CLASS lcl_handler DEFINITION.",
  "  PUBLIC SECTION.",
  "    METHODS on_double_click FOR EVENT double_click OF cl_salv_events_table",
  "      IMPORTING row column.",
  "ENDCLASS.",
  "CLASS lcl_handler IMPLEMENTATION.",
  "  METHOD on_double_click.",
  "    gv_clicks = gv_clicks + 1.",
  "    READ TABLE gt_flights INDEX row TRANSPORTING NO FIELDS.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "START-OF-SELECTION.",
  "  DATA(lo_handler) = NEW lcl_handler( ).",
  "  cl_salv_table=>factory( IMPORTING r_salv_table = go_alv CHANGING t_table = gt_flights ).",
  "  SET HANDLER lo_handler->on_double_click FOR go_alv->get_event( ).",
  "  go_alv->display( ).",
];

// A local class with its own FRIENDS addition naming another local class.
const LOCAL_FRIENDS = [
  "REPORT zgf_friends.",
  "DATA gv_count TYPE i.",
  "CLASS lcl_reader DEFINITION DEFERRED.",
  "CLASS lcl_counter DEFINITION FRIENDS lcl_reader.",
  "  PUBLIC SECTION.",
  "    METHODS run.",
  "  PRIVATE SECTION.",
  "    DATA mv_value TYPE i.",
  "ENDCLASS.",
  "CLASS lcl_reader DEFINITION.",
  "  PUBLIC SECTION.",
  "    METHODS peek IMPORTING io_counter TYPE REF TO lcl_counter RETURNING VALUE(rv_value) TYPE i.",
  "ENDCLASS.",
  "CLASS lcl_counter IMPLEMENTATION.",
  "  METHOD run.",
  "    mv_value = gv_count.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "CLASS lcl_reader IMPLEMENTATION.",
  "  METHOD peek.",
  "    rv_value = io_counter->mv_value.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "START-OF-SELECTION.",
  "  DATA(lo_counter) = NEW lcl_counter( ).",
  "  lo_counter->run( ).",
  "  WRITE NEW lcl_reader( )->peek( lo_counter ).",
];

const convert = (name, lines) => convertProgram({ source: lines.join("\n"), filename: `${name}.prog.abap` });

const header = (source) => source.split("\n").find((line) => /^CLASS \S+ DEFINITION\b/i.test(line)) ?? "";

// The scaffold and the API stubs the generated classes use, with the
// repository's abaplint configuration.
async function scaffoldRegistry() {
  const config = await readAbaplintConfig();
  config.global.files = ["/src/**/*.*", "/framework/**/*.*"];
  const registry = new Registry(new Config(JSON.stringify(config)));
  for (const folder of ["src", "framework"]) {
    const root = path.join(repositoryRoot, folder);
    for (const file of await fs.readdir(root, { recursive: true })) {
      if (!/\.(abap|xml)$/.test(file)) continue;
      registry.addFile(new MemoryFile(path.basename(file), await fs.readFile(path.join(root, file), "utf8")));
    }
  }
  return registry;
}

function generatedClasses(result) {
  return [
    { name: result.reportIR.targetClassName.toLowerCase(), source: result.classSource },
    ...result.helperSources.map((helper) => ({ name: helper.className.toLowerCase(), source: helper.source })),
  ];
}

test("the main class names its helper classes as GLOBAL FRIENDS", async () => {
  const result = await convert("zgf_alv", ALV_HANDLER);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const main = result.reportIR.targetClassName.toLowerCase();
  assert.equal(result.helperSources.length, 1);
  const definition = header(result.classSource);
  assert.match(definition, new RegExp(`^CLASS ${main} DEFINITION PUBLIC FINAL CREATE PUBLIC GLOBAL FRIENDS ${main}_h1\\.$`));
  assert.doesNotMatch(definition, /(?<!GLOBAL) FRIENDS /);
  // The handler reads the report's globals through the owner.
  assert.match(result.helperSources[0].source, /mo_owner->gv_clicks = mo_owner->gv_clicks \+ 1\./);
});

test("a helper keeps its local FRIENDS as GLOBAL FRIENDS of the renamed helpers", async () => {
  const result = await convert("zgf_friends", LOCAL_FRIENDS);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const main = result.reportIR.targetClassName.toLowerCase();
  const [counter, reader] = result.helperSources;
  assert.equal(header(counter.source), `CLASS ${main}_h1 DEFINITION PUBLIC CREATE PUBLIC GLOBAL FRIENDS ${main}_h2.`);
  assert.equal(header(reader.source), `CLASS ${main}_h2 DEFINITION PUBLIC CREATE PUBLIC.`);
  for (const item of generatedClasses(result)) assert.doesNotMatch(header(item.source), /(?<!GLOBAL) FRIENDS |lcl_/i);
});

test("generated main and helper classes pass the abaplint syntax check", async () => {
  const results = [await convert("zgf_alv", ALV_HANDLER), await convert("zgf_friends", LOCAL_FRIENDS)];
  const registry = await scaffoldRegistry();
  const generated = results.flatMap(generatedClasses);
  for (const item of generated) registry.addFile(new MemoryFile(`${item.name}.clas.abap`, item.source));
  registry.parse();
  const files = new Set(generated.map((item) => `${item.name}.clas.abap`));
  const errors = registry.findIssues()
    .filter((issue) => issue.getKey() === "check_syntax" && files.has(issue.getFilename()))
    .map((issue) => `${issue.getFilename()}:${issue.getStart().getRow()} ${issue.getMessage()}`);
  assert.deepEqual(errors, []);
});
