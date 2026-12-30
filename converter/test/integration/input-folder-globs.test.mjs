import assert from "node:assert/strict";
import test from "node:test";
import { spawnSync } from "node:child_process";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { converterRoot } from "../repository.mjs";

const CLI = path.join(converterRoot, "build", "bin", "convert.js");

async function project(config) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-globs-"));
  const files = {
    "abap_transpile.json": JSON.stringify({ output_folder: "output", ...config }),
    "ZONE/src/zone.prog.abap": "REPORT zone.\nINCLUDE zshared.\n",
    "ZTWO/src/sub/ztwo.prog.abap": "REPORT ztwo.\nSTART-OF-SELECTION.\n  WRITE / 'two'.\n",
    "deps/zshared.prog.abap": "START-OF-SELECTION.\n  WRITE / 'shared'.\n",
    "other/src/zother.prog.abap": "REPORT zother.\nSTART-OF-SELECTION.\n  WRITE / 'other'.\n",
  };
  for (const [file, contents] of Object.entries(files)) {
    await fs.mkdir(path.dirname(path.join(root, file)), { recursive: true });
    await fs.writeFile(path.join(root, file), contents, "utf8");
  }
  return root;
}

const cli = (root, ...args) => spawnSync(process.execPath, [CLI, "--config", "abap_transpile.json", ...args], { cwd: root, encoding: "utf8" });

test("converts the programs in folders matched by an inherited pattern, the same on every run", async () => {
  const root = await project({
    input_folder: ["Z*/src", "deps", "generated"],
    converter: { input_folder: [], output_folder: "generated" },
  });
  const generated = async () => {
    const names = (await fs.readdir(path.join(root, "generated"))).sort();
    return Promise.all(names.map(async (name) => [name, await fs.readFile(path.join(root, "generated", name), "utf8")]));
  };
  const first = cli(root);
  assert.equal(first.status, 0, first.stderr);
  const before = await generated();
  assert.deepEqual(before.map(([name]) => name).filter((name) => name.endsWith(".clas.abap")), ["zcl_one.clas.abap", "zcl_two.clas.abap"]);
  assert.match(before.find(([name]) => name === "zcl_one.clas.abap")[1], /shared/, "the INCLUDE comes from the literal folder");

  const second = cli(root);
  assert.equal(second.status, 0, second.stderr);
  assert.deepEqual(await generated(), before);
});

test("fails with GGCONV-E112 and writes nothing when a pattern matches no folder", async () => {
  const root = await project({
    input_folder: ["deps", "generated"],
    converter: { input_folder: ["Y*/src"], output_folder: "generated" },
  });
  const result = cli(root);
  assert.notEqual(result.status, 0);
  assert.match(result.stdout + result.stderr, /GGCONV-E112[\s\S]*Y\*\/src/);
  await assert.rejects(fs.access(path.join(root, "generated")));
});
