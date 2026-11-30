import fs from "node:fs";
import path from "node:path";
import {fileURLToPath} from "node:url";

const repository = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

// abaplint.jsonc may hold comments, which JSON.parse rejects. They are dropped
// outside of strings, so "https://..." in a string stays.
export function stripJsonComments(text) {
  return text.replace(/"(?:[^"\\]|\\.)*"|\/\/[^\n]*|\/\*[\s\S]*?\*\//g, (match) => match.startsWith("\"") ? match : "");
}

export function readAbaplintConfig() {
  return JSON.parse(stripJsonComments(fs.readFileSync(path.join(repository, "abaplint.jsonc"), "utf8")));
}
