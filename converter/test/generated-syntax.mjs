import fs from "node:fs/promises";
import path from "node:path";
import { Config, MemoryFile, Registry } from "@abaplint/core";
import { readAbaplintConfig, repositoryRoot } from "./repository.mjs";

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

let scaffold;

/** The check_syntax issues of generated classes, `{ name, source }`, next to the scaffold. */
export async function syntaxErrors(classes) {
  const registry = await (scaffold ??= scaffoldRegistry());
  const files = classes.map((item) => new MemoryFile(`${item.name}.clas.abap`, item.source));
  for (const file of files) registry.addFile(file);
  try {
    registry.parse();
    // Only the generated classes are checked; the scaffold is linted on its own.
    return classes.flatMap((item) => [...registry.findIssuesObject(registry.getObject("CLAS", item.name.toUpperCase()))])
      .filter((issue) => issue.getKey() === "check_syntax")
      .map((issue) => `${issue.getFilename()}:${issue.getStart().getRow()} ${issue.getMessage()}`);
  } finally {
    for (const file of files) registry.removeFile(file);
  }
}
