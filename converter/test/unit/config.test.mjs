import assert from "node:assert/strict";
import test from "node:test";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { spawn } from "node:child_process";
import { conversionPlan, discoverPrograms, discoverTransactions, loadTranspileConfig } from "../../build/src/config.js";
import { convertConfiguredPrograms } from "../../build/src/batch.js";
import { converterRoot } from "../repository.mjs";

const REPORT = (name) => `REPORT ${name}.\nSTART-OF-SELECTION.\nWRITE 'hello'.\n`;

async function workspace(files, config) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-config-"));
  for (const [name, contents] of Object.entries(files)) {
    const target = path.join(root, name);
    await fs.mkdir(path.dirname(target), { recursive: true });
    await fs.writeFile(target, contents, "utf8");
  }
  const configPath = path.join(root, "abap_transpile.json");
  if (config !== undefined) {
    await fs.writeFile(configPath, typeof config === "string" ? config : JSON.stringify(config, null, 2), "utf8");
  }
  return { root, configPath };
}

function codes(diagnostics) {
  return diagnostics.map((item) => item.code).sort();
}

const CONVERTER = { input_folder: ["src"], output_folder: "generated" };
const BASE = { input_folder: ["src"], output_folder: "output", converter: CONVERTER, options: {} };
// The generated folder listed as a transpiler input, so no GGCONV-W110.
const LISTED = { ...BASE, input_folder: ["src", "generated"] };

test("reports a missing configuration file instead of throwing", async () => {
  const config = await loadTranspileConfig(path.join(os.tmpdir(), "ggconv-absent", "abap_transpile.json"));
  assert.equal(config.valid, false);
  assert.deepEqual(codes(config.diagnostics), ["GGCONV-E110"]);
});

test("reports malformed JSON and non-object configurations", async () => {
  const broken = await workspace({}, "{ \"input_folder\": [\"src\"], }");
  const brokenConfig = await loadTranspileConfig(broken.configPath, { cwd: broken.root });
  assert.equal(brokenConfig.valid, false);
  assert.deepEqual(codes(brokenConfig.diagnostics), ["GGCONV-E111"]);

  const array = await workspace({}, "[]");
  const arrayConfig = await loadTranspileConfig(array.configPath, { cwd: array.root });
  assert.equal(arrayConfig.valid, false);
  assert.deepEqual(codes(arrayConfig.diagnostics), ["GGCONV-E111"]);
});

test("accepts input_folder and converter.input_folder as a string or an array", async () => {
  const files = { "src/zone.prog.abap": REPORT("zone") };
  const asString = await workspace(files, { ...BASE, input_folder: "src", converter: { ...CONVERTER, input_folder: "src" } });
  const stringConfig = await loadTranspileConfig(asString.configPath, { cwd: asString.root });
  assert.equal(stringConfig.valid, true);
  assert.equal(stringConfig.inputFolders.length, 1);
  assert.equal(stringConfig.converterInputFolders.length, 1);

  const asArray = await workspace(files, BASE);
  const arrayConfig = await loadTranspileConfig(asArray.configPath, { cwd: asArray.root });
  assert.equal(arrayConfig.valid, true);
  assert.deepEqual(arrayConfig.inputFolders, stringConfig.inputFolders.map((item) => path.join(asArray.root, path.basename(item))));
  assert.deepEqual(arrayConfig.converterInputFolders, arrayConfig.inputFolders);
});

test("uses the transpiler input folders when converter.input_folder is empty", async () => {
  const files = { "src/zone.prog.abap": REPORT("zone") };
  for (const empty of [[], "", "  "]) {
    const project = await workspace(files, { ...BASE, converter: { ...CONVERTER, input_folder: empty } });
    const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
    assert.deepEqual(config.converterInputFolders, config.inputFolders, JSON.stringify(config.diagnostics));
    assert.ok(!config.diagnostics.some((item) => item.code === "GGCONV-E112" && item.construct === "converter.input_folder"));
  }
});

test("requires input_folder and the converter folders, but not output_folder", async () => {
  const files = { "src/zone.prog.abap": REPORT("zone") };
  const check = async (config) => {
    const project = await workspace(files, config);
    return codes((await loadTranspileConfig(project.configPath, { cwd: project.root })).diagnostics);
  };
  assert.deepEqual(await check({ converter: CONVERTER, options: {} }), ["GGCONV-E112"]);
  assert.deepEqual(await check({ input_folder: ["src"], options: {} }), ["GGCONV-E118"]);
  assert.deepEqual(await check({ ...BASE, converter: [] }), ["GGCONV-E118"]);
  assert.deepEqual(await check({ ...BASE, converter: { input_folder: ["src"] } }), ["GGCONV-E113"]);
  assert.deepEqual(await check({ ...BASE, converter: { ...CONVERTER, output_folder: " " } }), ["GGCONV-E113"]);
  assert.deepEqual(await check({ ...LISTED, converter: { output_folder: "generated" } }), ["GGCONV-E112"]);
  // The transpiler's own output folder is not the converter's business.
  assert.deepEqual(await check({ input_folder: ["src", "generated"], converter: CONVERTER, options: {} }), []);
});

test("reports an input folder that does not exist, naming the key", async () => {
  const missing = await workspace({}, { ...BASE, input_folder: ["nowhere"], converter: { ...CONVERTER, input_folder: ["reports"] } });
  const config = await loadTranspileConfig(missing.configPath, { cwd: missing.root });
  assert.equal(config.valid, false);
  const absent = config.diagnostics.filter((item) => item.code === "GGCONV-E112" && /does not exist/.test(item.message));
  assert.deepEqual(absent.map((item) => item.construct).sort(), ["converter.input_folder", "input_folder"]);
});

test("takes the generated folder from converter.output_folder and warns when it is not an input folder", async () => {
  const bare = await workspace({ "src/zone.prog.abap": REPORT("zone") }, BASE);
  const bareConfig = await loadTranspileConfig(bare.configPath, { cwd: bare.root });
  assert.equal(bareConfig.generatedFolder, path.join(bare.root, "generated"));
  assert.equal(bareConfig.valid, true);
  assert.deepEqual(codes(bareConfig.diagnostics), ["GGCONV-W110"]);

  const listed = await workspace({ "src/zone.prog.abap": REPORT("zone") }, { ...LISTED, converter: { ...CONVERTER, output_folder: "generated/" } });
  const listedConfig = await loadTranspileConfig(listed.configPath, { cwd: listed.root });
  assert.equal(listedConfig.generatedFolder, path.join(listed.root, "generated"), "a trailing separator is dropped");
  assert.deepEqual(listedConfig.diagnostics, []);
});

// A full run deletes the generated folder, so it must not be, contain or sit
// inside a folder of sources.
test("rejects a converter output folder that overlaps an input folder", async () => {
  const files = { "src/zone.prog.abap": REPORT("zone"), "lib/zlib.prog.abap": "WRITE 'x'.\n" };
  const check = async (config) => {
    const project = await workspace(files, config);
    const loaded = await loadTranspileConfig(project.configPath, { cwd: project.root });
    return loaded.diagnostics.filter((item) => item.code === "GGCONV-E119").map((item) => item.message);
  };
  assert.equal((await check({ ...LISTED, converter: { ...CONVERTER, output_folder: "src" } })).length, 1, "the converter input itself");
  assert.equal((await check({ ...LISTED, converter: { ...CONVERTER, output_folder: "src/generated" } })).length, 1, "inside the converter input");
  assert.ok((await check({ ...LISTED, converter: { ...CONVERTER, output_folder: "." } })).length, "above the converter input");
  const transpilerInput = await check({
    ...BASE,
    input_folder: ["src", "lib", "lib/generated"],
    converter: { ...CONVERTER, output_folder: "lib/generated" },
  });
  assert.equal(transpilerInput.length, 1, "inside a transpiler input other than the generated folder");
  assert.match(transpilerInput[0], /overlaps input_folder entry lib;/);
  assert.deepEqual(await check(LISTED), [], "the generated folder listed as a transpiler input is expected");
});

// abap_transpile globs `<input_folder>/**` from process.cwd(), so a config
// stored away from the sources it names still resolves them against the
// working directory. The checked-in gg-gui config depends on exactly this: it
// lives in converter/gg-gui-validation/ and names `src` at the repository root.
test("resolves folders against the working directory, like abap_transpile", async () => {
  const workspaceRoot = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-cwd-"));
  await fs.mkdir(path.join(workspaceRoot, "src"), { recursive: true });
  await fs.mkdir(path.join(workspaceRoot, "nested", "deep"), { recursive: true });
  await fs.writeFile(path.join(workspaceRoot, "src", "zone.prog.abap"), REPORT("zone"), "utf8");
  const configPath = path.join(workspaceRoot, "nested", "deep", "abap_transpile.json");
  await fs.writeFile(configPath, JSON.stringify(BASE), "utf8");

  const config = await loadTranspileConfig(configPath, { cwd: workspaceRoot });
  assert.equal(config.root, workspaceRoot);
  assert.deepEqual(config.inputFolders, [path.join(workspaceRoot, "src")], "input_folder is relative to the working directory");
  assert.deepEqual(config.converterInputFolders, [path.join(workspaceRoot, "src")], "so is converter.input_folder");
  assert.equal(config.generatedFolder, path.join(workspaceRoot, "generated"));
  assert.deepEqual((await discoverPrograms(config)).map((item) => item.programName), ["ZONE"]);
});

// The transpiler's filters choose what abap_transpile compiles; the converter
// input is a folder of its own, so they do not narrow it.
test("discovers programs only in converter.input_folder, ignoring the transpiler's filters", async () => {
  const project = await workspace({
    "reports/zalpha.prog.abap": REPORT("zalpha"),
    "reports/zbeta.prog.abap": REPORT("zbeta"),
    "src/zother.prog.abap": REPORT("zother"),
  }, {
    ...BASE,
    input_filter: ["zalpha\\.prog\\.abap$", "z(broken"],
    exclude_filter: ["zbeta"],
    converter: { ...CONVERTER, input_folder: ["reports"] },
  });
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  assert.equal(config.valid, true, "a filter the converter does not use is not validated");
  const programs = await discoverPrograms(config);
  assert.deepEqual(programs.map((item) => item.programName), ["ZALPHA", "ZBETA"]);
});

test("converter.exclude_filter drops programs by their path relative to the working directory", async () => {
  const project = await workspace({
    "reports/zalpha.prog.abap": REPORT("zalpha"),
    "reports/zbeta.prog.abap": REPORT("zbeta"),
    "reports/legacy/zgamma.prog.abap": REPORT("zgamma"),
  }, { ...BASE, input_folder: ["src", "reports", "generated"], converter: { ...CONVERTER, input_folder: ["reports"], exclude_filter: ["ZBETA", "^reports/legacy/"] } });
  await fs.mkdir(path.join(project.root, "src"));
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  assert.deepEqual(config.diagnostics, []);
  assert.deepEqual((await discoverPrograms(config)).map((item) => item.programName), ["ZALPHA"]);

  // A full run clears the generated folder, so an excluded program's old class goes too.
  await fs.mkdir(config.generatedFolder);
  await fs.writeFile(path.join(config.generatedFolder, "zcl_beta.clas.abap"), "* old\n", "utf8");
  await convertConfiguredPrograms({ config });
  assert.deepEqual((await fs.readdir(config.generatedFolder)).filter((name) => name.endsWith(".clas.abap")), ["zcl_alpha.clas.abap"]);

  const invalid = await workspace({ "src/zone.prog.abap": REPORT("zone") }, { ...LISTED, converter: { ...CONVERTER, exclude_filter: ["z(broken"] } });
  const invalidConfig = await loadTranspileConfig(invalid.configPath, { cwd: invalid.root });
  assert.deepEqual(codes(invalidConfig.diagnostics), ["GGCONV-E114"]);
  assert.equal(invalidConfig.valid, false);
});

test("ignores configuration keys the converter does not use", async () => {
  const extended = await workspace({ "src/zone.prog.abap": REPORT("zone") }, {
    ...BASE,
    libs: [{ url: "https://example.invalid/lib" }],
    write_unit_tests: true,
    some_future_transpiler_key: { nested: true },
  });
  const config = await loadTranspileConfig(extended.configPath, { cwd: extended.root });
  assert.equal(config.valid, true);
  assert.deepEqual(codes(config.diagnostics), ["GGCONV-W110"]);
});

test("discovers executable programs and skips include-only sources", async () => {
  const project = await workspace({
    "src/zreport.prog.abap": REPORT("zreport"),
    "src/zmodule.prog.abap": "PROGRAM zmodule.\n",
    "src/zinclude.prog.abap": "WRITE 'include body'.\n",
    "src/zhelper.clas.abap": "CLASS zhelper DEFINITION.\nENDCLASS.\n",
  }, BASE);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const programs = await discoverPrograms(config);
  assert.deepEqual(programs.map((item) => item.programName), ["ZMODULE", "ZREPORT"]);
  assert.deepEqual(programs.map((item) => item.relativePath), ["src/zmodule.prog.abap", "src/zreport.prog.abap"]);
});

test("sorts discovered programs deterministically", async () => {
  const project = await workspace({
    "src/zalpha.prog.abap": REPORT("zalpha"),
    "src/nested/zgamma.prog.abap": REPORT("zgamma"),
  }, BASE);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const programs = await discoverPrograms(config);
  // The order is the sorted relative path, so a nested folder sorts before a
  // sibling file whose name begins with a later letter.
  assert.deepEqual(programs.map((item) => item.relativePath), ["src/nested/zgamma.prog.abap", "src/zalpha.prog.abap"]);
});

test("de-duplicates overlapping converter input folders", async () => {
  const project = await workspace(
    { "src/nested/zone.prog.abap": REPORT("zone") },
    { ...BASE, converter: { ...CONVERTER, input_folder: ["src", "src/nested"] } },
  );
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const programs = await discoverPrograms(config);
  assert.equal(programs.length, 1);
});

test("conversion plan derives include paths and names, and lets overrides win", async () => {
  const project = await workspace({
    "reports/zone.prog.abap": REPORT("zone"),
    "src/zhelper.clas.abap": "CLASS zhelper DEFINITION.\nENDCLASS.\n",
  }, { ...BASE, input_folder: ["src", "reports"], converter: { ...CONVERTER, input_folder: ["reports"] } });
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const [program] = await discoverPrograms(config);

  const derived = conversionPlan(config, program, {});
  assert.deepEqual(derived.includePaths, [path.join(config.root, "reports"), path.join(config.root, "src")],
    "the converter input first, then the transpiler inputs, each once");
  assert.equal(derived.configPath, path.join(config.root, "abaplint.jsonc"));
  assert.equal(derived.className, undefined);
  assert.equal(derived.mode, "strict");
  assert.ok(!("description" in derived));

  const overridden = conversionPlan(config, program, {
    className: (name) => `ZCL_CV_${name}`,
    transactionCode: "ZTX",
    mode: "partial",
  });
  assert.equal(overridden.className, "ZCL_CV_ZONE");
  assert.equal(overridden.transactionCode, "ZTX");
  assert.equal(overridden.mode, "partial");
});

test("takes the transaction code and text from a transaction that starts the program", async () => {
  const tran = (tcode, program, text) => [
    '<?xml version="1.0" encoding="utf-8"?>',
    '<abapGit version="v1.0.0" serializer="LCL_OBJECT_TRAN" serializer_version="v1.0.0">',
    ' <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">',
    "  <asx:values>",
    `   <TSTC><TCODE>${tcode}</TCODE>${program ? `<PGMNA>${program}</PGMNA>` : ""}</TSTC>`,
    `   <TSTCT><SPRSL>E</SPRSL><TCODE>${tcode}</TCODE><TTEXT>${text}</TTEXT></TSTCT>`,
    "  </asx:values>",
    " </asx:abap>",
    "</abapGit>",
  ].join("\n");
  const project = await workspace({
    "src/zreport_with_a_very_long_name.prog.abap": REPORT("zreport_with_a_very_long_name"),
    "src/zlong_b.tran.xml": tran("ZLONG_B", "ZREPORT_WITH_A_VERY_LONG_NAME", "Second"),
    "src/zlong_a.tran.xml": tran("ZLONG_A", "ZREPORT_WITH_A_VERY_LONG_NAME", "First"),
    "src/zparam.tran.xml": tran("ZPARAM", undefined, "Parameter transaction"),
    "src/zbroken.tran.xml": "<abapGit>",
  }, BASE);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const transactions = await discoverTransactions(config);
  assert.deepEqual([...transactions.keys()], ["ZREPORT_WITH_A_VERY_LONG_NAME"]);
  assert.deepEqual(transactions.get("ZREPORT_WITH_A_VERY_LONG_NAME"), {
    transactionCode: "ZLONG_A",
    program: "ZREPORT_WITH_A_VERY_LONG_NAME",
    description: "First",
  });

  const [program] = await discoverPrograms(config);
  const derived = conversionPlan(config, program, { transactions });
  assert.equal(derived.transactionCode, "ZLONG_A");
  assert.equal(derived.description, "First");
  assert.ok(!("transactions" in derived));
  const overridden = conversionPlan(config, program, { transactions, transactionCode: "ZOWN", description: "Own" });
  assert.equal(overridden.transactionCode, "ZOWN");
  assert.equal(overridden.description, "Own");

  const summary = await convertConfiguredPrograms({ config, write: false });
  assert.equal(summary.programs[0].transactionCode, "ZLONG_A");
  assert.ok(!summary.programs[0].diagnostics.some((item) => item.code === "GGCONV-W105"));
});

test("batch conversion overwrites on a second run and clears stale classes", async () => {
  const project = await workspace(
    { "src/zone.prog.abap": REPORT("zone") },
    LISTED,
  );
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const first = await convertConfiguredPrograms({ config });
  const generatedFile = path.join(config.generatedFolder, "zcl_one.clas.abap");
  const before = await fs.readFile(generatedFile, "utf8");

  await fs.writeFile(path.join(config.generatedFolder, "zcl_stale.clas.abap"), "* stale\n", "utf8");
  const second = await convertConfiguredPrograms({ config });

  assert.equal(await fs.readFile(generatedFile, "utf8"), before);
  assert.deepEqual(second.programs, first.programs);
  const remaining = await fs.readdir(config.generatedFolder);
  assert.ok(!remaining.includes("zcl_stale.clas.abap"), "the generated folder should not keep classes no program produces");
});

test("converting a subset keeps the classes the subset does not produce", async () => {
  const project = await workspace({
    "src/zone.prog.abap": REPORT("zone"),
    "src/ztwo.prog.abap": REPORT("ztwo"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  await convertConfiguredPrograms({ config });
  assert.deepEqual((await fs.readdir(config.generatedFolder)).filter((name) => name.endsWith(".clas.abap")).sort(),
    ["zcl_one.clas.abap", "zcl_two.clas.abap"]);

  const [first] = await discoverPrograms(config);
  await convertConfiguredPrograms({ config, programs: [first], clear: false });
  assert.deepEqual((await fs.readdir(config.generatedFolder)).filter((name) => name.endsWith(".clas.abap")).sort(),
    ["zcl_one.clas.abap", "zcl_two.clas.abap"], "a subset run must not delete the other program's class");
});

test("batch conversion reports a target class produced by two programs", async () => {
  const project = await workspace({
    "src/zone.prog.abap": REPORT("zone"),
    "src/other/zone.prog.abap": REPORT("zone"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const summary = await convertConfiguredPrograms({ config, write: false });
  assert.deepEqual(codes(summary.diagnostics), ["GGCONV-E115"]);

  // Writing would keep one class and silently lose the other.
  await convertConfiguredPrograms({ config });
  await assert.rejects(() => fs.readdir(config.generatedFolder), "a colliding run must not write a partial class set");
});

const GLOBAL_CLASS = (name) => `CLASS ${name} DEFINITION PUBLIC CREATE PUBLIC.\n  PUBLIC SECTION.\nENDCLASS.\nCLASS ${name} IMPLEMENTATION.\nENDCLASS.\n`;
const REPORT_WITH_LOCAL_CLASS = (name) => [
  `REPORT ${name}.`,
  "CLASS lcl_helper DEFINITION.",
  "  PUBLIC SECTION.",
  "    METHODS run.",
  "ENDCLASS.",
  "CLASS lcl_helper IMPLEMENTATION.",
  "  METHOD run.",
  "  ENDMETHOD.",
  "ENDCLASS.",
  "START-OF-SELECTION.",
  "  NEW lcl_helper( )->run( ).",
  "",
].join("\n");

test("batch conversion renames a default class name that already exists in the sources", async () => {
  const project = await workspace({
    "src/zone.prog.abap": REPORT("zone"),
    "src/lib/zcl_one.clas.abap": GLOBAL_CLASS("zcl_one"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  for (const run of ["first", "second"]) {
    const summary = await convertConfiguredPrograms({ config });
    const [program] = summary.programs;
    assert.equal(program.supported, true, JSON.stringify(program.diagnostics));
    assert.equal(program.targetClass, "ZCL_ONE_1", run);
    const warning = program.diagnostics.find((item) => item.code === "GGCONV-W106");
    assert.equal(warning?.severity, "warning", run);
    assert.match(warning.message, /ZCL_ONE already exists in src\/lib\/zcl_one\.clas\.abap/);
    // abaplint would accept a second file for ZCL_ONE and compile whichever it
    // read first; the previous run's ZCL_ONE_1 must not push the name further.
    assert.deepEqual(await fs.readdir(config.generatedFolder), ["zcl_one_1.clas.abap"], run);
    assert.match(await fs.readFile(path.join(config.generatedFolder, "zcl_one_1.clas.abap"), "utf8"), /program = 'ZONE'/);
  }
});

test("batch conversion keeps an explicit class name that already exists an error", async () => {
  const project = await workspace({
    "src/zone.prog.abap": REPORT("zone"),
    "src/lib/zcl_one.clas.abap": GLOBAL_CLASS("zcl_one"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  for (const mode of ["strict", "partial"]) {
    const summary = await convertConfiguredPrograms({ config, overrides: { mode, className: "ZCL_ONE" } });
    assert.ok(summary.programs[0].diagnostics.some((item) => item.code === "GGCONV-E106"), mode);
    await assert.rejects(() => fs.access(path.join(config.generatedFolder, "zcl_one.clas.abap")), mode);
  }
});

test("batch conversion names helper classes around existing classes", async () => {
  const project = await workspace({
    "src/zone.prog.abap": REPORT_WITH_LOCAL_CLASS("zone"),
    "src/zcl_one_h1.clas.abap": GLOBAL_CLASS("zcl_one_h1"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const summary = await convertConfiguredPrograms({ config });
  assert.equal(summary.programs[0].supported, true, JSON.stringify(summary.programs[0].diagnostics));
  const written = (await fs.readdir(config.generatedFolder)).sort();
  assert.deepEqual(written, ["zcl_one.clas.abap", "zcl_one_h1_1.clas.abap"]);
});

test("batch conversion names a helper class around those of programs converted earlier in the run", async () => {
  // Helper names use the first 24 characters of the target class, which these share.
  const project = await workspace({
    "src/zlong_report_name_abcd_a.prog.abap": REPORT_WITH_LOCAL_CLASS("zlong_report_name_abcd_a"),
    "src/zlong_report_name_abcd_b.prog.abap": REPORT_WITH_LOCAL_CLASS("zlong_report_name_abcd_b"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const summary = await convertConfiguredPrograms({ config, overrides: { transactionCode: (name) => name.slice(-8) } });
  assert.deepEqual(summary.diagnostics, []);
  assert.deepEqual((await fs.readdir(config.generatedFolder)).filter((name) => name.endsWith(".clas.abap")).sort(), [
    "zcl_long_report_name_abc_h1.clas.abap",
    "zcl_long_report_name_abc_h1_1.clas.abap",
    "zcl_long_report_name_abcd_a.clas.abap",
    "zcl_long_report_name_abcd_b.clas.abap",
  ]);
});

function runCli(args, cwd = converterRoot) {
  return new Promise((resolve) => {
    const child = spawn(process.execPath, [path.join(converterRoot, "build", "bin", "convert.js"), ...args], { cwd });
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => { stdout += chunk; });
    child.stderr.on("data", (chunk) => { stderr += chunk; });
    child.once("exit", (code) => resolve({ code, stdout, stderr }));
  });
}

test("the CLI rejects a positional argument and names the replacement", async () => {
  const result = await runCli(["../examples/zgg_ex_001.prog.abap", "--check"]);
  assert.equal(result.code, 2);
  assert.match(result.stderr, /takes no positional arguments/);
  assert.match(result.stderr, /--program/);
});

test("the CLI requires exactly one --program for single-program options", async () => {
  const config = path.join(converterRoot, "test", "fixtures", "check", "abap_transpile.json");
  const none = await runCli(["--config", config, "--class", "ZCL_X", "--check"]);
  assert.equal(none.code, 2);
  assert.match(none.stderr, /require exactly one --program/);

  const one = await runCli(["--config", config, "--program", "ZGG_EX_001", "--class", "ZCL_X", "--check"]);
  assert.equal(one.code, 0);
  assert.match(one.stdout, /"targetClass": "ZCL_X"/);
});

test("the CLI converts every selected program and exits 0 when all are supported", async () => {
  const config = path.join(converterRoot, "test", "fixtures", "check", "abap_transpile.json");
  const result = await runCli(["--config", config, "--check"]);
  assert.equal(result.code, 0);
  const parsed = JSON.parse(result.stdout);
  assert.equal(parsed.summary.programCount, 1, "the check fixture must stay a one-program smoke test");
  assert.equal(parsed.summary.supportedCount, 1);
});

test("reads converter.language and takes transaction texts from I18N_TPOOL in that language", async () => {
  const tran = (tcode, program, texts, translations) => [
    '<?xml version="1.0" encoding="utf-8"?>',
    '<abapGit version="v1.0.0" serializer="LCL_OBJECT_TRAN" serializer_version="v1.0.0">',
    ' <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">',
    "  <asx:values>",
    `   <TSTC><TCODE>${tcode}</TCODE><PGMNA>${program}</PGMNA></TSTC>`,
    ...texts.map(([language, text]) => `   <TSTCT><SPRSL>${language}</SPRSL><TCODE>${tcode}</TCODE><TTEXT>${text}</TTEXT></TSTCT>`),
    `   <I18N_TPOOL>${translations.map(([language, text]) => `<TSTCT><SPRSL>${language}</SPRSL><TCODE>${tcode}</TCODE><TTEXT>${text}</TTEXT></TSTCT>`).join("")}</I18N_TPOOL>`,
    "  </asx:values>",
    " </asx:abap>",
    "</abapGit>",
  ].join("\n");
  const files = {
    "src/zone.prog.abap": REPORT("zone"),
    "src/ztwo.prog.abap": REPORT("ztwo"),
    "src/zone.tran.xml": tran("ZONE", "ZONE", [["D", "Eins"]], [["E", "One"], ["I", "Uno"]]),
    "src/ztwo.tran.xml": tran("ZTWO", "ZTWO", [], [["D", "Zwei"], ["I", "Due"]]),
  };
  const descriptions = async (converter) => {
    const project = await workspace(files, { ...LISTED, converter });
    const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
    assert.deepEqual(codes(config.diagnostics), []);
    const transactions = await discoverTransactions(config);
    return [config.language, transactions.get("ZONE").description, transactions.get("ZTWO").description];
  };
  assert.deepEqual(await descriptions(CONVERTER), [undefined, "One", "Zwei"]);
  assert.deepEqual(await descriptions({ ...CONVERTER, language: "i" }), ["I", "Uno", "Due"]);

  const project = await workspace(files, { ...LISTED, converter: { ...CONVERTER, language: "EN" } });
  const invalid = await loadTranspileConfig(project.configPath, { cwd: project.root });
  assert.deepEqual(codes(invalid.diagnostics), ["GGCONV-E120"]);
  assert.equal(invalid.valid, false);

  // The language reaches each conversion, where it picks the program's texts.
  const italian = await workspace(files, { ...LISTED, converter: { ...CONVERTER, language: "I" } });
  const config = await loadTranspileConfig(italian.configPath, { cwd: italian.root });
  const [program] = await discoverPrograms(config);
  assert.equal(conversionPlan(config, program).language, "I");
  assert.equal(conversionPlan(config, program, { language: "D" }).language, "D");
  assert.ok(!("language" in conversionPlan({ ...config, language: undefined }, program)));
});

const PROG_XML = (name, subc) => [
  '<?xml version="1.0" encoding="utf-8"?>',
  '<abapGit version="v1.0.0" serializer="LCL_OBJECT_PROG" serializer_version="v1.0.0">',
  ' <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">',
  "  <asx:values>",
  `   <PROGDIR><NAME>${name.toUpperCase()}</NAME><SUBC>${subc}</SUBC><FIXPT>X</FIXPT><UCCHECK>X</UCCHECK></PROGDIR>`,
  "  </asx:values>",
  " </asx:abap>",
  "</abapGit>",
].join("\n");

test("names a program after its object, not after a copied REPORT statement", async () => {
  // Copies keep their original's REPORT line; in SAP the object name decides.
  const project = await workspace({
    "src/zstock.prog.abap": REPORT("zstock"),
    "src/zstock_1.prog.abap": REPORT("zstock"),
    "src/zstock_2.prog.abap": REPORT("zstock"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  assert.deepEqual((await discoverPrograms(config)).map((item) => item.programName).sort(), ["ZSTOCK", "ZSTOCK_1", "ZSTOCK_2"]);
  const summary = await convertConfiguredPrograms({ config });
  assert.deepEqual(summary.diagnostics, []);
  assert.deepEqual(summary.programs.map((item) => [item.programName, item.targetClass]).sort(), [
    ["ZSTOCK", "ZCL_STOCK"],
    ["ZSTOCK_1", "ZCL_STOCK_1"],
    ["ZSTOCK_2", "ZCL_STOCK_2"],
  ]);
  assert.match(await fs.readFile(path.join(config.generatedFolder, "zcl_stock_2.clas.abap"), "utf8"), /program = 'ZSTOCK_2'/);
});

test("discovers programs by their program type, so a REPORT in a TOP include is not an entry point", async () => {
  const main = (name) => `INCLUDE ${name}_top.\nINCLUDE ${name}_forms.\nSTART-OF-SELECTION.\n  PERFORM run.\n`;
  const top = (report) => `REPORT ${report}.\nDATA gv_count TYPE i.\n`;
  const forms = "FORM run.\n  gv_count = gv_count + 1.\n  WRITE gv_count.\nENDFORM.\n";
  const project = await workspace({
    "src/zanag.prog.abap": main("zanag"),
    "src/zanag.prog.xml": PROG_XML("zanag", "1"),
    "src/zanag_top.prog.abap": top("zanag"),
    "src/zanag_top.prog.xml": PROG_XML("zanag_top", "I"),
    "src/zanag_forms.prog.abap": forms,
    "src/zanag_forms.prog.xml": PROG_XML("zanag_forms", "I"),
    // A copy whose TOP include still names the original.
    "src/zwarehouse.prog.abap": main("zwarehouse"),
    "src/zwarehouse.prog.xml": PROG_XML("zwarehouse", "1"),
    "src/zwarehouse_top.prog.abap": top("zanag"),
    "src/zwarehouse_top.prog.xml": PROG_XML("zwarehouse_top", "I"),
    "src/zwarehouse_forms.prog.abap": forms,
    "src/zwarehouse_forms.prog.xml": PROG_XML("zwarehouse_forms", "I"),
    // A subroutine pool is not started on its own either.
    "src/zpool.prog.abap": "PROGRAM zpool.\nFORM x.\nENDFORM.\n",
    "src/zpool.prog.xml": PROG_XML("zpool", "S"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  assert.deepEqual((await discoverPrograms(config)).map((item) => item.programName), ["ZANAG", "ZWAREHOUSE"]);
  const summary = await convertConfiguredPrograms({ config });
  assert.deepEqual(summary.diagnostics, []);
  for (const program of summary.programs) {
    assert.equal(program.supported, true, JSON.stringify(program.diagnostics));
    assert.equal(program.programKind, "report");
  }
  assert.deepEqual(summary.programs.map((item) => item.targetClass), ["ZCL_ANAG", "ZCL_WAREHOUSE"]);
  const warehouse = await fs.readFile(path.join(config.generatedFolder, "zcl_warehouse.clas.abap"), "utf8");
  assert.match(warehouse, /program = 'ZWAREHOUSE'/);
  assert.match(warehouse, /METHOD form_run\./, "the sibling includes are converted with the main program");
});

test("batch conversion counts class names handed out earlier in the run as taken", async () => {
  // ZCL_ONE exists, so ZONE falls back to ZCL_ONE_1 - which ZONE_1, converted
  // first, already has as its default name.
  const project = await workspace({
    "src/zone.prog.abap": REPORT("zone"),
    "src/zone_1.prog.abap": REPORT("zone_1"),
    "src/lib/zcl_one.clas.abap": GLOBAL_CLASS("zcl_one"),
  }, LISTED);
  const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const summary = await convertConfiguredPrograms({ config });
  assert.deepEqual(summary.diagnostics, []);
  assert.deepEqual(summary.programs.map((item) => [item.programName, item.targetClass]), [
    ["ZONE_1", "ZCL_ONE_1"],
    ["ZONE", "ZCL_ONE_2"],
  ]);
  assert.deepEqual((await fs.readdir(config.generatedFolder)).filter((name) => name.endsWith(".clas.abap")).sort(),
    ["zcl_one_1.clas.abap", "zcl_one_2.clas.abap"]);

  // The module pool SAPMZTWO and the report ZTWO both default to ZCL_TWO.
  const pair = await workspace({
    "src/sapmztwo.prog.abap": "PROGRAM sapmztwo.\n",
    "src/ztwo.prog.abap": REPORT("ztwo"),
  }, LISTED);
  const pairConfig = await loadTranspileConfig(pair.configPath, { cwd: pair.root });
  const pairSummary = await convertConfiguredPrograms({ config: pairConfig, write: false });
  assert.deepEqual(pairSummary.diagnostics, []);
  assert.deepEqual(pairSummary.programs.map((item) => [item.programName, item.targetClass]), [
    ["SAPMZTWO", "ZCL_TWO"],
    ["ZTWO", "ZCL_TWO_1"],
  ]);
  const renamed = pairSummary.programs[1].diagnostics.find((item) => item.code === "GGCONV-W106");
  assert.match(renamed?.message ?? "", /ZCL_TWO already exists in src\/sapmztwo\.prog\.abap \(converted earlier in this run\)/);
});

test("converts module pools only with converter.module_pools", async () => {
  const files = {
    "src/zreport.prog.abap": REPORT("zreport"),
    "src/zreport.prog.xml": PROG_XML("zreport", "1"),
    "src/sapmzdialog.prog.abap": "PROGRAM sapmzdialog.\n",
    "src/sapmzdialog.prog.xml": PROG_XML("sapmzdialog", "M"),
  };
  const discovered = async (converter) => {
    const project = await workspace(files, { ...LISTED, converter: { ...CONVERTER, ...converter } });
    const config = await loadTranspileConfig(project.configPath, { cwd: project.root });
    return { config, names: (await discoverPrograms(config)).map((item) => item.programName) };
  };

  const byDefault = await discovered({});
  assert.equal(byDefault.config.modulePools, false);
  assert.deepEqual(byDefault.names, ["ZREPORT"]);
  assert.deepEqual((await discovered({ module_pools: false })).names, ["ZREPORT"]);
  assert.deepEqual((await discovered({ module_pools: true })).names, ["SAPMZDIALOG", "ZREPORT"]);

  const invalid = await discovered({ module_pools: "yes" });
  assert.deepEqual(codes(invalid.config.diagnostics), ["GGCONV-E121"]);
  assert.equal(invalid.config.valid, false);
});

// Loads a configuration and returns its folders relative to the workspace.
async function loadFolders(files, config) {
  const project = await workspace(files, config);
  const loaded = await loadTranspileConfig(project.configPath, { cwd: project.root });
  const relative = (folders) => folders.map((folder) => path.relative(project.root, folder).replaceAll("\\", "/"));
  return { ...project, loaded, input: relative(loaded.inputFolders), converterInput: relative(loaded.converterInputFolders) };
}

const GLOB_FILES = {
  "ZBETA/src/zbeta.prog.abap": REPORT("zbeta"),
  "ZALPHA/src/zalpha.prog.abap": REPORT("zalpha"),
  "ZALPHA/doc/readme.md": "x",
  "other/src/zother.prog.abap": REPORT("zother"),
  "deps/zdep.prog.abap": REPORT("zdep"),
  "Zfile": "not a directory",
};

test("expands glob patterns mixed with literal folders, inherited by an empty converter.input_folder", async () => {
  const { loaded, input, converterInput } = await loadFolders(GLOB_FILES, {
    input_folder: ["Z*/src", "deps", "generated"],
    converter: { input_folder: [], output_folder: "generated" },
    output_folder: "output",
  });
  assert.deepEqual(loaded.diagnostics, []);
  assert.deepEqual(input, ["ZALPHA/src", "ZBETA/src", "deps", "generated"]);
  assert.deepEqual(converterInput, ["ZALPHA/src", "ZBETA/src", "deps"]);
  assert.deepEqual((await discoverPrograms(loaded)).map((item) => item.programName), ["ZDEP", "ZALPHA", "ZBETA"], "in the order of their paths");
});

test("supports the transpiler's glob syntax in converter.input_folder", async () => {
  const expected = {
    "Z*/src": ["ZALPHA/src", "ZBETA/src"],
    "./Z*/src/": ["ZALPHA/src", "ZBETA/src"],
    "Z*": ["ZALPHA", "ZBETA"],
    "**/src": ["ZALPHA/src", "ZBETA/src", "other/src"],
    "{ZBETA,other}/src": ["ZBETA/src", "other/src"],
    "Z[A]LPH?/src": ["ZALPHA/src"],
    "!(Z*)/src": ["other/src"],
    "other/**": ["other", "other/src"],
  };
  for (const [pattern, folders] of Object.entries(expected)) {
    const { loaded, converterInput } = await loadFolders(GLOB_FILES, {
      ...LISTED, input_folder: ["deps", "generated"], converter: { ...CONVERTER, input_folder: pattern },
    });
    assert.deepEqual(loaded.diagnostics, [], pattern);
    assert.deepEqual(converterInput, folders, pattern);
  }
});

test("matches an absolute pattern, and a backslash separator on Windows", async () => {
  const { root } = await workspace(GLOB_FILES);
  const configPath = path.join(root, "abap_transpile.json");
  const patterns = [`${root.replaceAll("\\", "/")}/Z*/src`, path.join("Z*", "src")];
  for (const pattern of patterns) {
    await fs.writeFile(configPath, JSON.stringify({ ...BASE, input_folder: [pattern, "generated"], converter: { ...CONVERTER, input_folder: [] } }), "utf8");
    const config = await loadTranspileConfig(configPath, { cwd: root });
    assert.deepEqual(config.diagnostics, [], pattern);
    assert.deepEqual(config.converterInputFolders, [path.join(root, "ZALPHA", "src"), path.join(root, "ZBETA", "src")], pattern);
  }
});

test("reads a folder matched by several entries once, in the place of the first", async () => {
  const { loaded, input } = await loadFolders(GLOB_FILES, {
    ...LISTED, input_folder: ["ZBETA/src", "Z*/src", "**/src", "generated"], converter: { ...CONVERTER, input_folder: [] },
  });
  assert.deepEqual(input, ["ZBETA/src", "ZALPHA/src", "other/src", "generated"]);
  assert.equal((await discoverPrograms(loaded)).length, 3);
});

test("an existing folder with glob characters in its name stays literal", async () => {
  const { loaded, input } = await loadFolders({ "src[1]/zone.prog.abap": REPORT("zone"), "src1/ztwo.prog.abap": REPORT("ztwo") }, {
    ...LISTED, input_folder: ["src[1]", "generated"], converter: { ...CONVERTER, input_folder: [] },
  });
  assert.deepEqual(loaded.diagnostics, []);
  assert.deepEqual(input, ["src[1]", "generated"]);
});

test("reports a pattern that matches no directory, naming the key and the pattern", async () => {
  // Zfile exists, but is a file.
  const { loaded } = await loadFolders(GLOB_FILES, {
    ...LISTED, input_folder: ["Y*/src", "deps", "generated"], converter: { ...CONVERTER, input_folder: ["Zf*"] },
  });
  assert.equal(loaded.valid, false);
  assert.deepEqual(loaded.diagnostics.map((item) => [item.code, item.construct]), [["GGCONV-E112", "input_folder"], ["GGCONV-E112", "converter.input_folder"]]);
  assert.match(loaded.diagnostics[0].message, /^input_folder pattern "Y\*\/src" matches no directory in /);
  assert.match(loaded.diagnostics[1].message, /^converter\.input_folder pattern "Zf\*" matches no directory in /);
});

// The outcome must be the same before the first run and once the folder exists.
test("a pattern that covers the generated folder keeps it out of the sources and the overlap check", async () => {
  for (const extra of [{}, { "generated/zold.prog.abap": REPORT("zold") }]) {
    const files = { ...GLOB_FILES, ...extra };
    const inherited = await loadFolders(files, { ...BASE, input_folder: ["*"], converter: { ...CONVERTER, input_folder: [] } });
    assert.deepEqual(inherited.loaded.diagnostics, [], "the pattern lists the generated folder for the transpiler");
    assert.deepEqual(inherited.input, ["ZALPHA", "ZBETA", "deps", "generated", "other"]);
    assert.deepEqual(inherited.converterInput, ["ZALPHA", "ZBETA", "deps", "other"]);
    assert.ok(!(await discoverPrograms(inherited.loaded)).some((item) => item.programName === "ZOLD"));

    const explicit = await loadFolders(files, { ...LISTED, input_folder: ["deps", "generated"], converter: { ...CONVERTER, input_folder: ["*"] } });
    assert.deepEqual(codes(explicit.loaded.diagnostics), ["GGCONV-E119"], "an explicit converter input");
  }

  const inside = await loadFolders(GLOB_FILES, { ...LISTED, input_folder: ["Z*/src"], converter: { input_folder: [], output_folder: "ZALPHA/src/generated" } });
  assert.ok(codes(inside.loaded.diagnostics).includes("GGCONV-E119"), "inside a matched folder");
  const above = await loadFolders(GLOB_FILES, { ...LISTED, input_folder: ["Z*/src"], converter: { input_folder: [], output_folder: "ZALPHA" } });
  assert.ok(codes(above.loaded.diagnostics).includes("GGCONV-E119"), "above a matched folder");
});
