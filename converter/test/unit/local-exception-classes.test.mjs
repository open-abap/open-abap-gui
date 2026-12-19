import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import path from "node:path";
import { Config, MemoryFile, Registry } from "@abaplint/core";
import { convertProgram } from "../../build/src/api.js";
import { readAbaplintConfig, repositoryRoot } from "../repository.mjs";

// A local exception class keeps the constructor it inherits, or declares,
// unchanged: RAISE EXCEPTION TYPE passes the superclass's parameters, such as
// TEXTID, and never the owner and session the other helper classes take.
const EXCEPTIONS = [
  "REPORT zlx_demo.",
  "DATA gv_count TYPE i.",
  "CLASS lcx_error DEFINITION INHERITING FROM zcx_lx_base.",
  "ENDCLASS.",
  "CLASS lcx_detail DEFINITION INHERITING FROM lcx_error.",
  "  PUBLIC SECTION.",
  "    DATA mv_detail TYPE string.",
  "    METHODS constructor IMPORTING iv_detail TYPE string OPTIONAL msgid TYPE symsgid OPTIONAL.",
  "ENDCLASS.",
  "CLASS lcx_detail IMPLEMENTATION.",
  "  METHOD constructor.",
  "    super->constructor( msgid = msgid ).",
  "    mv_detail = iv_detail.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "CLASS lcl_program DEFINITION.",
  "  PUBLIC SECTION.",
  "    METHODS run RAISING lcx_error.",
  "ENDCLASS.",
  "CLASS lcl_program IMPLEMENTATION.",
  "  METHOD run.",
  "    DATA lx_error TYPE REF TO lcx_error.",
  "    gv_count = gv_count + 1.",
  "    IF gv_count > 3.",
  "      RAISE EXCEPTION TYPE lcx_error EXPORTING msgid = '00' msgno = '398'.",
  "    ENDIF.",
  "    IF gv_count > 2.",
  "      RAISE EXCEPTION TYPE lcx_detail EXPORTING iv_detail = 'detail'.",
  "    ENDIF.",
  "    CREATE OBJECT lx_error EXPORTING msgid = '00'.",
  "    RAISE EXCEPTION NEW lcx_detail( 'other' ).",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "START-OF-SELECTION.",
  "  DATA(lo_program) = NEW lcl_program( ).",
  "  TRY.",
  "      lo_program->run( ).",
  "    CATCH lcx_error.",
  "      WRITE 'error'.",
  "  ENDTRY.",
];

// REUSE_ALV_POPUP_TO_SELECT without ES_SELFIELD and E_EXIT, both optional
// in the function module.
const POPUP = [
  "REPORT zlx_popup.",
  "DATA gt_outtab TYPE STANDARD TABLE OF sflight WITH DEFAULT KEY.",
  "START-OF-SELECTION.",
  "  CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'",
  "    EXPORTING",
  "      i_title  = 'TITLE'",
  "    TABLES",
  "      t_outtab = gt_outtab",
  "    EXCEPTIONS",
  "      program_error = 1",
  "      OTHERS        = 2.",
];

// The scaffold may have no CX_ROOT; stand-ins are enough for the syntax
// check. RAISING takes only subclasses of CX_STATIC_CHECK or CX_DYNAMIC_CHECK.
const ROOT = [
  "CLASS cx_root DEFINITION PUBLIC ABSTRACT CREATE PUBLIC.",
  "ENDCLASS.",
  "CLASS cx_root IMPLEMENTATION.",
  "ENDCLASS.",
].join("\n");

const STATIC_CHECK = [
  "CLASS cx_static_check DEFINITION PUBLIC ABSTRACT INHERITING FROM cx_root CREATE PUBLIC.",
  "ENDCLASS.",
  "CLASS cx_static_check IMPLEMENTATION.",
  "ENDCLASS.",
].join("\n");

// The global exception class the local ones inherit from.
const BASE = [
  "CLASS zcx_lx_base DEFINITION PUBLIC INHERITING FROM cx_static_check CREATE PUBLIC.",
  "  PUBLIC SECTION.",
  "    METHODS constructor IMPORTING textid TYPE scx_t100key OPTIONAL msgid TYPE symsgid OPTIONAL msgno TYPE symsgno OPTIONAL.",
  "ENDCLASS.",
  "CLASS zcx_lx_base IMPLEMENTATION.",
  "  METHOD constructor.",
  "    super->constructor( ).",
  "  ENDMETHOD.",
  "ENDCLASS.",
].join("\n");

const convert = (name, lines) => convertProgram({ source: lines.join("\n"), filename: `${name}.prog.abap` });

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

test("a local exception class gets no owner and session", async () => {
  const result = await convert("zlx_demo", EXCEPTIONS);
  assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const [error, detail, program] = result.helperSources;
  assert.doesNotMatch(error.source, /io_owner|mo_owner|io_session|mo_session|METHOD constructor/i);
  assert.doesNotMatch(detail.source, /io_owner|mo_owner|io_session|mo_session/i);
  assert.match(detail.source, /super->constructor\( msgid = msgid \)/i);
  // The ordinary helper class still takes them.
  assert.match(program.source, /io_owner/);
  assert.doesNotMatch(program.source, /RAISE EXCEPTION[^.]*io_owner/is);
  assert.doesNotMatch(program.source, /CREATE OBJECT lx_error[^.]*io_owner/is);
  assert.doesNotMatch(program.source, /NEW \S+_h2\( io_owner/i);
});

test("generated exception helpers and the ALV popup pass the abaplint syntax check", async () => {
  const results = [await convert("zlx_demo", EXCEPTIONS), await convert("zlx_popup", POPUP)];
  for (const result of results) assert.equal(result.supported, true, JSON.stringify(result.diagnostics));
  const registry = await scaffoldRegistry();
  const generated = results.flatMap(generatedClasses);
  if (!registry.getObject("CLAS", "CX_ROOT")) registry.addFile(new MemoryFile("cx_root.clas.abap", ROOT));
  if (!registry.getObject("CLAS", "CX_STATIC_CHECK")) registry.addFile(new MemoryFile("cx_static_check.clas.abap", STATIC_CHECK));
  registry.addFile(new MemoryFile("zcx_lx_base.clas.abap", BASE));
  for (const item of generated) registry.addFile(new MemoryFile(`${item.name}.clas.abap`, item.source));
  registry.parse();
  const files = new Set(generated.map((item) => `${item.name}.clas.abap`));
  const errors = registry.findIssues()
    .filter((issue) => issue.getKey() === "check_syntax" && files.has(issue.getFilename()))
    .map((issue) => `${issue.getFilename()}:${issue.getStart().getRow()} ${issue.getMessage()}`);
  assert.deepEqual(errors, []);
});
