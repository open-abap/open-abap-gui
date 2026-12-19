import assert from "node:assert/strict";
import test from "node:test";
import { execFileSync } from "node:child_process";
import fs from "node:fs/promises";
import { existsSync } from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { discoverPrograms, loadTranspileConfig } from "../../build/src/config.js";
import { convertConfiguredPrograms } from "../../build/src/batch.js";
import { loadLibraries } from "../../build/src/libs.js";

const MAIN = "REPORT zmain.\nINCLUDE zlib_inc.\nSTART-OF-SELECTION.\nWRITE 'hello'.\n";
const LIB_FILES = {
  "src/sub/zlib_inc.prog.abap": "WRITE 'from lib'.\n",
  "src/zlib_report.prog.abap": "REPORT zlib_report.\nWRITE 'lib'.\n",
};
const BASE = {
  input_folder: ["src", "generated"],
  output_folder: "output",
  converter: { input_folder: ["src"], output_folder: "generated" },
  options: {},
};

async function writeFiles(root, files) {
  for (const [name, contents] of Object.entries(files)) {
    const target = path.join(root, name);
    await fs.mkdir(path.dirname(target), { recursive: true });
    await fs.writeFile(target, contents, "utf8");
  }
}

async function project(libs, extraFiles = {}) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-libs-"));
  await writeFiles(root, { "src/zmain.prog.abap": MAIN, ...extraFiles });
  const configPath = path.join(root, "abap_transpile.json");
  await fs.writeFile(configPath, JSON.stringify({ ...BASE, libs }), "utf8");
  return { root, config: await loadTranspileConfig(configPath, { cwd: root }) };
}

async function convertWithLibraries(config) {
  const libraries = loadLibraries(config);
  config.libraryFolders = libraries.folders;
  config.libraryFiles = libraries.files;
  try {
    return { libraries, summary: await convertConfiguredPrograms({ config, write: false }) };
  } finally {
    libraries.cleanup();
  }
}

test("parses libs and reports entries it cannot use", async () => {
  const { config } = await project([
    { url: "https://example.invalid/lib", exclude_filter: ["zskip"] },
    { folder: "deps/lib", files: "/src/**/*.abap" },
    {},
    "not an object",
  ]);
  assert.equal(config.valid, false);
  assert.deepEqual(config.diagnostics.map((item) => item.code), ["GGCONV-E117", "GGCONV-E117"]);
  assert.equal(config.libs.length, 2);
  assert.deepEqual(config.libs[0].files, ["/src/**"]);
  assert.ok(config.libs[0].excludeFilters[0].test("/x/ZSKIP.prog.abap"));
  assert.deepEqual(config.libs[1].files, ["/src/**/*.abap"]);

  const notArray = await project({ url: "https://example.invalid/lib" });
  assert.deepEqual(notArray.config.diagnostics.map((item) => item.code), ["GGCONV-E117"]);
});

test("resolves includes from a lib folder without converting the lib's programs", async () => {
  const { config } = await project([{ folder: "deps/lib" }], Object.fromEntries(
    Object.entries(LIB_FILES).map(([name, contents]) => [`deps/lib/${name}`, contents])));
  assert.equal(config.valid, true);

  const withoutLibs = await convertConfiguredPrograms({ config, write: false });
  assert.ok(withoutLibs.programs[0].diagnostics.some((item) => item.code === "GGCONV-E102"), "the include is only in the lib");

  const { libraries, summary } = await convertWithLibraries(config);
  assert.deepEqual(libraries.folders, [path.join(config.root, "deps", "lib", "src"), path.join(config.root, "deps", "lib", "src", "sub")]);
  assert.deepEqual(summary.programs.map((item) => item.programName), ["ZMAIN"]);
  assert.ok(!summary.programs[0].diagnostics.some((item) => item.code === "GGCONV-E102"));
  assert.ok(existsSync(path.join(config.root, "deps", "lib")), "a lib folder is not the converter's to delete");
});

test("applies the lib files patterns and exclude_filter", async () => {
  const { config } = await project(
    [{ folder: "deps/lib", files: ["/src/sub/**"], exclude_filter: ["zlib_other"] }],
    {
      "deps/lib/src/sub/zlib_inc.prog.abap": "WRITE 'x'.\n",
      "deps/lib/src/sub/skipped/zlib_other.prog.abap": "WRITE 'x'.\n",
      "deps/lib/src/zlib_report.prog.abap": "REPORT zlib_report.\n",
    },
  );
  const libraries = loadLibraries(config);
  assert.deepEqual(libraries.folders, [path.join(config.root, "deps", "lib", "src", "sub")]);
});

test("reports a lib folder that does not exist and has no url", async () => {
  const { config } = await project([{ folder: "deps/missing" }]);
  assert.throws(() => loadLibraries(config), /lib folder not found/);
});

test("clones a lib url, resolves its includes, and removes the clone afterwards", async () => {
  const repository = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-libs-repo-"));
  await writeFiles(repository, LIB_FILES);
  const git = (...args) => execFileSync("git", ["-c", "user.name=test", "-c", "user.email=test@example.invalid", ...args], { cwd: repository, stdio: "ignore" });
  git("init", "--quiet");
  git("add", ".");
  git("commit", "--quiet", "-m", "lib");

  const messages = [];
  const { config } = await project([{ url: pathToFileURL(repository).href }]);
  const libraries = loadLibraries(config, { log: (message) => messages.push(message) });
  config.libraryFolders = libraries.folders;
  const clone = path.dirname(libraries.folders[0]);
  let classSource;
  try {
    assert.match(messages[0], /^Clone: file:/);
    assert.ok(existsSync(path.join(clone, "src", "sub", "zlib_inc.prog.abap")));
    const summary = await convertConfiguredPrograms({ config, write: false });
    assert.ok(!summary.programs[0].diagnostics.some((item) => item.code === "GGCONV-E102"));
    classSource = summary.results[0].result.classSource;
  } finally {
    libraries.cleanup();
  }
  assert.ok(!existsSync(clone), "the clone is removed by cleanup()");

  // Every run clones to a folder of its own, so runs at the same time never
  // remove each other's clone; the generated class is the same regardless.
  const again = await convertWithLibraries(config);
  assert.notDeepEqual(again.libraries.folders, libraries.folders);
  assert.equal(again.summary.results[0].result.classSource, classSource);
});

test("discovery ignores lib folders", async () => {
  const { config } = await project([{ folder: "deps/lib" }], { "deps/lib/src/zlib_report.prog.abap": "REPORT zlib_report.\n" });
  assert.deepEqual((await discoverPrograms(config)).map((item) => item.programName), ["ZMAIN"]);
});

// GGCONV-REG-056: a lib of type pools, classes or dictionary objects holds no
// include, so none of its files reached the type analysis, and a dynamic
// ASSIGN through data typed by them was reported as GGCONV-E515.
const TYPE_POOL = [
  "TYPE-POOL zgg01.",
  "TYPES: BEGIN OF zgg01_column,",
  "         fieldname  TYPE c LENGTH 30,",
  "         text_short TYPE c LENGTH 10,",
  "         text_long  TYPE c LENGTH 40,",
  "       END OF zgg01_column.",
].join("\n");
const TYPE_POOL_REPORT = [
  "REPORT zgg_r1.",
  "TYPE-POOLS zgg01.",
  "START-OF-SELECTION.",
  "  PERFORM header_text.",
  "FORM header_text.",
  "  STATICS ls_col TYPE zgg01_column.",
  "  DATA lv_name TYPE c LENGTH 40.",
  "  DATA lv_component TYPE string.",
  "  FIELD-SYMBOLS <lv_text>.",
  "  ls_col-text_short = 'Qty'.",
  "  lv_name = 'LS_COL-TEXT_LONG'.",
  "  ASSIGN (lv_name) TO <lv_text>.",
  "  IF <lv_text> IS INITIAL.",
  "    lv_name = 'LS_COL-TEXT_SHORT'.",
  "    ASSIGN (lv_name) TO <lv_text>.",
  "  ENDIF.",
  "  WRITE / <lv_text>.",
  "  lv_component = to_upper( 'fieldname' ).",
  "  lv_name = 'LS_COL-' && lv_component.",
  "  ASSIGN (lv_name) TO <lv_text>.",
  "ENDFORM.",
].join("\n");

test("the CLI types a report's data by a type pool from a lib without includes", async () => {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-libs-cli-"));
  await writeFiles(root, {
    "abap_transpile.json": JSON.stringify({ ...BASE, converter: { input_folder: ["src"], output_folder: "generated" }, libs: [{ folder: "/lib" }] }),
    "lib/src/zgg01.type.abap": TYPE_POOL,
    "src/zgg_r1.prog.abap": TYPE_POOL_REPORT,
  });
  const cli = fileURLToPath(new URL("../../build/bin/convert.js", import.meta.url));
  execFileSync(process.execPath, [cli, "--config", "abap_transpile.json"], { cwd: root, stdio: ["ignore", "pipe", "pipe"] });
  const generated = await fs.readFile(path.join(root, "generated", "zcl_gg_r1.clas.abap"), "utf8");
  // Only the type pool's structure gives the components to dispatch over.
  assert.match(generated, /WHEN 'LS_COL-FIELDNAME'\.\s*ASSIGN ls_col-fieldname TO <lv_text>\.[\s\S]*WHEN 'LS_COL-TEXT_LONG'\.[\s\S]*WHEN OTHERS\./);
  assert.match(generated, /lv_name = 'LS_COL-TEXT_LONG'\.\s*ASSIGN ls_col-text_long TO <lv_text>\.\s*sy-subrc = 0\.\s*IF <lv_text> IS INITIAL\.\s*lv_name = 'LS_COL-TEXT_SHORT'\.\s*ASSIGN ls_col-text_short TO <lv_text>\.\s*sy-subrc = 0\.\s*ENDIF\./);
});

const INHERITING_REPORT = [
  "REPORT zgg_r2.",
  "CLASS lcx_error DEFINITION INHERITING FROM zcl_gg_base.",
  "ENDCLASS.",
  "CLASS lcl_app DEFINITION.",
  "  PUBLIC SECTION.",
  "    TYPES: BEGIN OF ty_sel,",
  "             p_flag TYPE c LENGTH 1,",
  "             p_name TYPE c LENGTH 20,",
  "           END OF ty_sel.",
  "    TYPES: BEGIN OF ty_param,",
  "             selname TYPE c LENGTH 8,",
  "             low     TYPE c LENGTH 45,",
  "           END OF ty_param.",
  "    METHODS run.",
  "  PROTECTED SECTION.",
  "    DATA gs_sel TYPE ty_sel.",
  "ENDCLASS.",
  "CLASS lcl_app IMPLEMENTATION.",
  "  METHOD run.",
  "    DATA lt_params TYPE STANDARD TABLE OF ty_param WITH DEFAULT KEY.",
  "    APPEND VALUE #( selname = 'P_FLAG' low = 'X' ) TO lt_params.",
  "    LOOP AT lt_params INTO DATA(ls_param).",
  "      DATA lv_field TYPE string.",
  "      FIELD-SYMBOLS <lv_field> TYPE any.",
  "      lv_field = 'gs_sel-' && ls_param-selname.",
  "      ASSIGN (lv_field) TO <lv_field>.",
  "      IF sy-subrc = 0.",
  "        <lv_field> = ls_param-low.",
  "      ENDIF.",
  "    ENDLOOP.",
  "    WRITE / gs_sel-p_flag.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "START-OF-SELECTION.",
  "  NEW lcl_app( )->run( ).",
].join("\n");
const globalClass = (name, superclass) => [
  `CLASS ${name} DEFINITION PUBLIC${superclass ? ` INHERITING FROM ${superclass}` : ""} CREATE PUBLIC.`,
  "  PUBLIC SECTION.",
  "ENDCLASS.",
  `CLASS ${name} IMPLEMENTATION.`,
  "ENDCLASS.",
].join("\n");

test("a local class inheriting from a global one, whose superclass is in a lib, keeps the rest of the program typed", async () => {
  const files = {
    "src/zgg_r2.prog.abap": INHERITING_REPORT,
    "src/zcl_gg_base.clas.abap": globalClass("zcl_gg_base", "zcl_gg_root"),
  };
  const { config } = await project([{ folder: "deps/lib" }], {
    ...files,
    "src/zmain.prog.abap": MAIN.replace("INCLUDE zlib_inc.\n", ""),
    "deps/lib/src/zcl_gg_root.clas.abap": globalClass("zcl_gg_root"),
  });
  const { libraries, summary } = await convertWithLibraries(config);
  assert.deepEqual(libraries.folders, [], "the lib holds no include");
  const program = summary.programs.find((item) => item.programName === "ZGG_R2");
  assert.deepEqual(program.diagnostics.filter((item) => item.severity === "error"), []);
  const { result } = summary.results.find((item) => item.program.programName === "ZGG_R2");
  const sources = [result.classSource, ...(result.helperSources ?? []).map((item) => item.source)].join("\n");
  assert.match(sources, /DATA\(lv_ggconv_asgn_1\) = to_upper\( lv_field \)\.\s*CASE lv_ggconv_asgn_1\.\s*WHEN 'GS_SEL-P_FLAG'\.\s*ASSIGN gs_sel-p_flag TO <lv_field>\.\s*sy-subrc = 0\.\s*WHEN 'GS_SEL-P_NAME'\.\s*ASSIGN gs_sel-p_name TO <lv_field>\.\s*sy-subrc = 0\.\s*WHEN OTHERS\.\s*sy-subrc = 4\.\s*ENDCASE\./);

  // Without the lib, the superclass chain is incomplete: the diagnostic names
  // where the type analysis stopped.
  const alone = await project([], { ...files, "src/zmain.prog.abap": MAIN.replace("INCLUDE zlib_inc.\n", "") });
  const unresolved = (await convertConfiguredPrograms({ config: alone.config, write: false })).programs
    .find((item) => item.programName === "ZGG_R2").diagnostics.find((item) => item.code === "GGCONV-E515");
  assert.match(unresolved?.message ?? "", /type analysis of the program stopped at .*zgg_r2\.prog\.abap:2: Super class "zcl_gg_base" not found/);
});

test("a class in a lib without includes takes its name from a converted report", async () => {
  const { config } = await project([{ folder: "deps/lib" }], {
    "src/zmain.prog.abap": MAIN.replace("INCLUDE zlib_inc.\n", ""),
    "deps/lib/src/zcl_main.clas.abap": "CLASS zcl_main DEFINITION PUBLIC CREATE PUBLIC.\nENDCLASS.\nCLASS zcl_main IMPLEMENTATION.\nENDCLASS.\n",
  });
  const { summary } = await convertWithLibraries(config);
  const program = summary.programs.find((item) => item.programName === "ZMAIN");
  assert.notEqual(program.targetClass, "ZCL_MAIN");
  assert.ok(program.diagnostics.some((item) => item.code === "GGCONV-W106" && /deps\/lib\/src\/zcl_main\.clas\.abap/.test(item.message)));
});
