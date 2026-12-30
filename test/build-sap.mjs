import {spawnSync} from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import {fileURLToPath} from "node:url";
import {readAbaplintConfig} from "./abaplint-config.mjs";

// Builds a copy of src, framework and examples (without examples/integration)
// that installs into a real SAP
// system. The SAP-named classes, interfaces and DDIC objects in src clash with
// the system's own, so abaplint renames them (the "rename" patterns in
// abaplint.jsonc) together with every reference to them. The type pools and
// the function group stay SAP's and are left out; the output's abaplint.jsonc
// finds them in this repository, its dependency. The
// example reports keep SAP's names as well: they are the classic programs the
// zcl_gg_ex_* classes are converted from, and run on SAP's own controls. The output
// folder is an abapGit repository with everything under src/ (src/ as
// src/standard/, framework/ as src/framework/, examples/ as src/examples/) and
// a package per folder: push it to a branch and pull it into a local package.
// Its .abapgit.xml and abaplint.jsonc are checked in; the script writes src/
// and assets/, including the package and object XML files abapGit needs.
// The SICF node /sap/zgg_gui/ comes with framework/http/, next to its handler
// zcl_gg_http_handler.

const repository = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const config = readAbaplintConfig();
const output = path.join(repository, config.rename.output);
// Repository folder -> folder in the copy.
const layout = [
  {from: "src", to: "src/standard"},
  {from: "framework", to: "src/framework"},
  {from: "examples", to: "src/examples"},
];

// SAP already ships these under the same names, and nothing in them refers to
// a renamed object. The tables keep their names because examples declare work
// areas for them with TABLES, which are named after the table. They are
// removed after the renames, which need them to resolve every reference.
const sapOwned = [
  "src/standard/ddic/pools",
  "src/standard/fugr",
  "src/standard/ddic/sscrfields.tabl.xml",
  "src/standard/ddic/varid.tabl.xml",
  "src/standard/ddic/varit.tabl.xml",
];

// Left out of the copy. The integration classes exist for the tests on the
// transpiled code; the SE16 unit test needs zcl_gg_db_helper from that folder.
const omitted = [
  "src/examples/integration",
  "src/examples/system/zcl_gg_se16.clas.testclasses.abap",
];

// Not ABAP objects. They stay in the repository but outside abapGit's starting
// folder, so they create no package: the icon notices must travel with the
// icons that zcl_gg_host_icons embeds.
const outsideSrc = [
  {from: "src/framework/assets", to: "assets"},
];

// Puts back the example reports as they are in the repository, before the
// renames. Nothing else refers to what is declared in them.
function restoreReports() {
  const from = path.join(repository, "examples");
  const reports = fs.readdirSync(from).filter(file => /^zgg_ex_.*\.prog\./.test(file));
  for (const file of reports) {
    fs.copyFileSync(path.join(from, file), path.join(output, "src/examples", file));
  }
  return reports.length;
}

const configPath = path.join(output, ".abaplint-sap.json");

function runAbaplint(extraArgs) {
  const result = spawnSync("npx", ["abaplint", path.basename(configPath), ...extraArgs], {
    cwd: output,
    stdio: ["ignore", "pipe", "inherit"],
    shell: true,
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
  });
  const summary = result.stdout.split("\n").filter(line => line.trim() !== "" && !/^(rm|write|update|Renaming|Clone:) /.test(line));
  console.log(summary.join("\n"));
  return {status: result.status ?? 1, stdout: result.stdout};
}

function folders(folder) {
  return [folder, ...fs.readdirSync(folder, {withFileTypes: true})
    .filter(entry => entry.isDirectory())
    .flatMap(entry => folders(path.join(folder, entry.name)))];
}

// abapGit creates a package for every folder; with PREFIX folder logic its name
// is the parent's plus the folder name, so only the description is needed.
function writePackages() {
  for (const folder of folders(path.join(output, "src"))) {
    const relative = path.relative(output, folder).split(path.sep).join("/");
    fs.writeFileSync(path.join(folder, "package.devc.xml"), `\uFEFF<?xml version="1.0" encoding="utf-8"?>
<abapGit version="v1.0.0" serializer="LCL_OBJECT_DEVC" serializer_version="v1.0.0">
 <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
  <asx:values>
   <DEVC>
    <CTEXT>open-abap-gui ${relative}</CTEXT>
   </DEVC>
  </asx:values>
 </asx:abap>
</abapGit>
`, "utf8");
  }
}

// abapGit reads an object's properties from its XML file, which most classes
// and every interface in the repository go without: abaplint needs only the
// source. Each one missing gets the minimal file abapGit itself writes.
function abapGitXml(serializer, body) {
  return `\uFEFF<?xml version="1.0" encoding="utf-8"?>
<abapGit version="v1.0.0" serializer="${serializer}" serializer_version="v1.0.0">
 <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
  <asx:values>
${body}
  </asx:values>
 </asx:abap>
</abapGit>
`;
}

function writeObjectXml() {
  let written = 0;
  for (const folder of folders(path.join(output, "src"))) {
    for (const file of fs.readdirSync(folder)) {
      const match = /^([^.]+)\.(clas|intf)\.abap$/.exec(file);
      if (match === null) {
        continue;
      }
      const [, name, type] = match;
      const xml = path.join(folder, `${name}.${type}.xml`);
      if (fs.existsSync(xml)) {
        continue;
      }
      const upper = name.replaceAll("#", "/").toUpperCase();
      if (type === "intf") {
        fs.writeFileSync(xml, abapGitXml("LCL_OBJECT_INTF", `   <VSEOINTERF>
    <CLSNAME>${upper}</CLSNAME>
    <LANGU>E</LANGU>
    <DESCRIPT>${upper}</DESCRIPT>
    <EXPOSURE>2</EXPOSURE>
    <STATE>1</STATE>
    <UNICODE>X</UNICODE>
   </VSEOINTERF>`), "utf8");
      } else {
        // Every exception class is named CX_ or ZCX_, see the rename patterns.
        const category = /^z?cx_/.test(name) ? "\n    <CATEGORY>40</CATEGORY>" : "";
        const tests = fs.existsSync(path.join(folder, `${name}.clas.testclasses.abap`))
          ? "\n    <WITH_UNIT_TESTS>X</WITH_UNIT_TESTS>" : "";
        fs.writeFileSync(xml, abapGitXml("LCL_OBJECT_CLAS", `   <VSEOCLASS>
    <CLSNAME>${upper}</CLSNAME>
    <LANGU>E</LANGU>
    <DESCRIPT>${upper}</DESCRIPT>${category}
    <STATE>1</STATE>
    <CLSCCINCL>X</CLSCCINCL>
    <FIXPT>X</FIXPT>
    <UNICODE>X</UNICODE>${tests}
   </VSEOCLASS>`), "utf8");
      }
      written += 1;
    }
  }
  return written;
}

// Rename inline inside a copy laid out as the output: the repository stays
// untouched, and framework/ is already in src/framework/. abaplint takes its
// base folder from the config's location. Only the generated folders are
// cleared: .abapgit.xml and abaplint.jsonc are checked in.
for (const folder of ["src", ...outsideSrc.map(f => f.to)]) {
  fs.rmSync(path.join(output, folder), {recursive: true, force: true});
}
for (const folder of layout) {
  fs.cpSync(path.join(repository, folder.from), path.join(output, folder.to), {recursive: true});
}
for (const relative of omitted) {
  fs.rmSync(path.join(output, relative), {recursive: true});
}
config.global.files = ["/src/**/*.*"];
config.rename.output = "";
// allowed_object_naming catches names SAP rejects: too long, or a table with
// an underscore in its second or third character. Each rule keeps its settings
// from abaplint.jsonc, such as the examples it excludes. sicf_consistency
// checks the SICF node's handler class.
config.rules = Object.fromEntries(
  ["parser_error", "check_syntax", "unknown_types", "allowed_object_naming", "sicf_consistency"]
    .map(rule => [rule, config.rules[rule] ?? true]));
fs.writeFileSync(configPath, JSON.stringify(config, null, 2), "utf8");

let status = 1;
try {
  // abaplint applies the renames only when it finds no issues.
  const rename = runAbaplint(["--rename"]);
  if (rename.status !== 0 || !rename.stdout.includes("Renames applied")) {
    console.error("build:sap: abaplint did not apply the renames");
  } else {
    // The renamed copy must still compile, and its new names must be ones SAP
    // accepts.
    console.log("build:sap: checking the renamed copy");
    status = runAbaplint([]).status;
  }
} finally {
  fs.rmSync(configPath, {force: true});
}

if (status === 0) {
  for (const relative of sapOwned) {
    fs.rmSync(path.join(output, relative), {recursive: true});
  }
  for (const folder of outsideSrc) {
    fs.renameSync(path.join(output, folder.from), path.join(output, folder.to));
  }
  console.log(`build:sap: kept SAP's names in ${restoreReports()} example report files`);
  writePackages();
  console.log(`build:sap: wrote ${writeObjectXml()} missing class and interface XML files`);

  console.log(`build:sap: wrote ${path.relative(repository, output)}`);
}

process.exitCode = status;
