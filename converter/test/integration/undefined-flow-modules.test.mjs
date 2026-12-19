import assert from "node:assert/strict";
import test from "node:test";
import { execFileSync } from "node:child_process";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

// GGCONV-REG-057: a screen's flow logic naming a module the program does not
// define was reported as GGCONV-E517, a lowering defect, even for a screen
// the program never shows; and only for PAI. Each case is a report with
// screen 0100 left over from a template (MODULE pbo. / MODULE pai.), converted
// by the CLI from abapGit files on disk.

const CLI = fileURLToPath(new URL("../../build/bin/convert.js", import.meta.url));
const FLOW_LOGIC = "PROCESS BEFORE OUTPUT.\n  MODULE pbo.\n\nPROCESS AFTER INPUT.\n  MODULE pai.\n";
const PBO = "MODULE pbo OUTPUT.\n  SET PF-STATUS 'MAIN'.\nENDMODULE.\n";

function programXml(name) {
  const upper = name.toUpperCase();
  return `<?xml version="1.0" encoding="utf-8"?>
<abapGit version="v1.0.0" serializer="LCL_OBJECT_PROG" serializer_version="v1.0.0">
 <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
  <asx:values>
   <PROGDIR>
    <NAME>${upper}</NAME>
    <SUBC>1</SUBC>
    <RLOAD>E</RLOAD>
    <FIXPT>X</FIXPT>
    <UCCHECK>X</UCCHECK>
   </PROGDIR>
   <DYNPROS>
    <item>
     <HEADER>
      <PROGRAM>${upper}</PROGRAM>
      <SCREEN>0100</SCREEN>
      <LANGUAGE>E</LANGUAGE>
      <DESCRIPT>Template screen</DESCRIPT>
      <TYPE>N</TYPE>
      <NEXTSCREEN>0100</NEXTSCREEN>
      <LINES>027</LINES>
      <COLUMNS>139</COLUMNS>
     </HEADER>
     <CONTAINERS>
      <RPY_DYCATT>
       <TYPE>SCREEN</TYPE>
       <NAME>SCREEN</NAME>
      </RPY_DYCATT>
     </CONTAINERS>
     <FIELDS>
      <RPY_DYFATC>
       <CONT_TYPE>SCREEN</CONT_TYPE>
       <CONT_NAME>SCREEN</CONT_NAME>
       <TYPE>OKCODE</TYPE>
       <NAME>OK_CODE</NAME>
       <TEXT>____________________</TEXT>
       <LENGTH>020</LENGTH>
       <VISLENGTH>020</VISLENGTH>
       <HEIGHT>001</HEIGHT>
       <FORMAT>CHAR</FORMAT>
       <INPUT_FLD>X</INPUT_FLD>
      </RPY_DYFATC>
     </FIELDS>
    </item>
   </DYNPROS>
  </asx:values>
 </asx:abap>
</abapGit>
`;
}

async function convert(name, body) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), "ggconv-flow-modules-"));
  const files = {
    "abap_transpile.json": JSON.stringify({
      input_folder: ["src", "out"],
      output_folder: "output",
      converter: { input_folder: ["src"], output_folder: "out" },
      libs: [],
      options: {},
    }),
    [`src/${name}.prog.abap`]: `REPORT ${name}.\n\nDATA ok_code TYPE sy-ucomm.\n\n${body}`,
    [`src/${name}.prog.screen_0100.abap`]: FLOW_LOGIC,
    [`src/${name}.prog.xml`]: programXml(name),
  };
  for (const [file, contents] of Object.entries(files)) {
    await fs.mkdir(path.dirname(path.join(root, file)), { recursive: true });
    await fs.writeFile(path.join(root, file), contents, "utf8");
  }
  // The CLI exits with 1 when a program is not supported; its output stands.
  const cli = (...args) => {
    try {
      return execFileSync(process.execPath, [CLI, "--config", "abap_transpile.json", ...args], { cwd: root, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] });
    } catch (error) {
      return error.stdout;
    }
  };
  const [program] = JSON.parse(cli("--check")).programs;
  cli();
  const classSource = await fs.readFile(path.join(root, "out", `zcl_${name.slice(1)}.clas.abap`), "utf8").catch(() => undefined);
  return { program, classSource, codes: program.diagnostics.map((item) => item.code).filter((code) => code !== "GGCONV-W108").sort() };
}

test("a screen nothing shows converts with a warning for each module its flow logic names and the program lacks", async () => {
  const { program, classSource, codes } = await convert("zgg_r7", "START-OF-SELECTION.\n  WRITE / 'list output only'.\n");
  assert.equal(program.supported, true);
  assert.deepEqual(codes, ["GGCONV-W112", "GGCONV-W112"]);
  const pai = program.diagnostics.find((item) => item.code === "GGCONV-W112" && /PAI/.test(item.message));
  assert.match(pai.message, /screen 0100 calls PAI MODULE pai, but the program has no MODULE pai INPUT; the program never shows the screen/);
  // The dropped calls are not in the generated flow logic.
  assert.match(classSource, /METHOD zif_gg_screen_provider_v1~build_flow_logic\.\s*io_builder->begin_screen\( '0100' \)\.\s*io_builder->begin_pbo\( \)\.\s*io_builder->end_processing\( \)\.\s*io_builder->begin_pai\( \)\.\s*io_builder->end_processing\( \)\.\s*io_builder->end_screen\( \)\.\s*ENDMETHOD\./);
});

test("a screen nothing shows warns only for the module the program lacks", async () => {
  const { program, classSource, codes } = await convert("zgg_r7e", `START-OF-SELECTION.\n  WRITE / 'list output only'.\n\n${PBO}`);
  assert.equal(program.supported, true);
  assert.deepEqual(codes, ["GGCONV-W112"]);
  assert.match(program.diagnostics.find((item) => item.code === "GGCONV-W112").construct, /^screen 0100 MODULE pai$/);
  assert.match(classSource, /add_module\( VALUE #\( name = 'PBO' \) \)/);
  assert.doesNotMatch(classSource, /name = 'PAI'/);
});

test("a screen the program calls is an error for each module its flow logic names and the program lacks", async () => {
  const { program, codes } = await convert("zgg_r7d", "START-OF-SELECTION.\n  CALL SCREEN 100.\n");
  assert.equal(program.supported, false);
  assert.deepEqual(codes, ["GGCONV-E518", "GGCONV-E518"]);
  assert.deepEqual(program.diagnostics.filter((item) => item.code === "GGCONV-E518").map((item) => item.construct).sort(),
    ["screen 0100 MODULE pai", "screen 0100 MODULE pbo"]);
});

test("a screen with the modules its flow logic names converts with no diagnostic about them", async () => {
  const modules = `${PBO}\nMODULE pai INPUT.\n  IF ok_code = 'BACK'.\n    LEAVE TO SCREEN 0.\n  ENDIF.\nENDMODULE.\n`;
  for (const [name, start] of [["zgg_r7b", "WRITE / 'list output only'."], ["zgg_r7c", "CALL SCREEN 100."]]) {
    const { program, codes } = await convert(name, `START-OF-SELECTION.\n  ${start}\n\n${modules}`);
    assert.equal(program.supported, true, name);
    assert.deepEqual(codes, [], name);
  }
});
