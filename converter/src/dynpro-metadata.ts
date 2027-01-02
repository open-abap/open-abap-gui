import fs from "node:fs/promises";
import path from "node:path";
import { Comment, Empty } from "@abaplint/core";
import type { Nodes } from "@abaplint/core";
import { lexedAst } from "./abap/ast.js";
import type { Metadata } from "./types.js";

interface XmlNode {
  name: string;
  attributes?: Record<string, string>;
  children: XmlNode[];
  text: string;
}

type XmlRecord = Record<string, string>;

export interface Transaction {
  transactionCode: string;
  program: string;
  description?: string;
}

type ScreenFile = string | { filename: string; source?: string };

export interface DynproMetadataRequest {
  filename?: string;
  metadataFilename?: string;
  screenDirectory?: string;
  screenFiles?: ScreenFile[];
  readFile?: (filename: string, encoding: "utf8") => Promise<string>;
  readDirectory?: (directory: string) => Promise<ScreenFile[]>;
  required?: boolean;
  language?: string;
}

function localName(name: string | undefined): string {
  return String(name ?? "").split(":").at(-1)!.toUpperCase();
}

function decodeXml(value: string): string {
  return String(value ?? "").replace(/&(#x[0-9a-f]+|#\d+|amp|apos|quot|lt|gt);/gi, (match, entity) => {
    const normalized = entity.toLowerCase();
    if (normalized === "amp") return "&";
    if (normalized === "apos") return "'";
    if (normalized === "quot") return '"';
    if (normalized === "lt") return "<";
    if (normalized === "gt") return ">";
    if (normalized.startsWith("#x")) return String.fromCodePoint(Number.parseInt(normalized.slice(2), 16));
    if (normalized.startsWith("#")) return String.fromCodePoint(Number.parseInt(normalized.slice(1), 10));
    return match;
  });
}

function parseAttributes(source: string): Record<string, string> {
  const attributes: Record<string, string> = {};
  const pattern = /(?<name>[A-Za-z_][A-Za-z0-9_.:-]*)\s*=\s*(?<quote>["'])(?<value>[\s\S]*?)\k<quote>/g;
  for (const match of source.matchAll(pattern)) attributes[match.groups!.name] = decodeXml(match.groups!.value);
  return attributes;
}

function parseXml(source: string): XmlNode {
  const root: XmlNode = { name: "#document", children: [], text: "" };
  const stack = [root];
  const tokens = /<!--[\s\S]*?-->|<!\[CDATA\[[\s\S]*?\]\]>|<\?[\s\S]*?\?>|<!DOCTYPE[\s\S]*?>|<[^>]+>|[^<]+/gi;
  for (const match of String(source ?? "").matchAll(tokens)) {
    const token = match[0];
    if (token.startsWith("<!--") || token.startsWith("<?") || /^<!DOCTYPE/i.test(token)) continue;
    if (token.startsWith("<![CDATA[")) {
      stack.at(-1)!.text += token.slice(9, -3);
      continue;
    }
    if (!token.startsWith("<")) {
      stack.at(-1)!.text += decodeXml(token);
      continue;
    }
    if (/^<\//.test(token)) {
      const name = token.slice(2, -1).trim();
      if (stack.length === 1 || localName(stack.at(-1)!.name) !== localName(name)) {
        throw new Error(`malformed XML: unexpected closing tag ${name}`);
      }
      stack.pop();
      continue;
    }
    const selfClosing = /\/\s*>$/.test(token);
    const body = token.slice(1, selfClosing ? -2 : -1).trim();
    const nameMatch = /^(?<name>[A-Za-z_][A-Za-z0-9_.:-]*)/.exec(body);
    if (!nameMatch) throw new Error(`malformed XML: invalid tag ${token}`);
    const node: XmlNode = {
      name: nameMatch.groups!.name,
      attributes: parseAttributes(body.slice(nameMatch[0].length)),
      children: [],
      text: "",
    };
    stack.at(-1)!.children.push(node);
    if (!selfClosing) stack.push(node);
  }
  if (stack.length !== 1) throw new Error(`malformed XML: unclosed tag ${stack.at(-1)!.name}`);
  return root;
}

function children(node: XmlNode | undefined, name?: string): XmlNode[] {
  return (node?.children ?? []).filter((item) => name === undefined || localName(item.name) === name.toUpperCase());
}

function child(node: XmlNode | undefined, name: string): XmlNode | undefined {
  return children(node, name)[0];
}

function firstDescendant(node: XmlNode | undefined, name: string): XmlNode | undefined {
  if (localName(node?.name) === String(name).toUpperCase()) return node;
  for (const item of node?.children ?? []) {
    const found = firstDescendant(item, name);
    if (found) return found;
  }
  return undefined;
}

function text(node: XmlNode | undefined): string {
  return String(node?.text ?? "").trim();
}

function leafRecord(node: XmlNode | undefined): XmlRecord {
  const record: XmlRecord = {};
  for (const item of children(node)) {
    const nested = children(item);
    if (nested.length === 0) {
      const value = text(item);
      if (value !== "") record[localName(item.name)] = value;
    }
  }
  return record;
}

function recordValue(record: XmlRecord, key: string): string | undefined {
  const value = record[String(key).toUpperCase()];
  return value === undefined || value === "" ? undefined : value;
}

function integer(value: unknown): number | undefined {
  if (value === undefined || value === null || value === "") return undefined;
  const parsed = Number.parseInt(String(value), 10);
  return Number.isFinite(parsed) ? parsed : undefined;
}

function flag(value: unknown): boolean {
  return ["X", "1", "Y", "TRUE"].includes(String(value ?? "").trim().toUpperCase());
}

function paddedScreen(value: unknown): string | undefined {
  if (value === undefined || value === null || value === "") return undefined;
  return String(value).trim().padStart(4, "0");
}

function camelCase(name: string): string {
  return String(name).toLowerCase().replace(/_([a-z0-9])/g, (_, letter) => letter.toUpperCase());
}

function publicRecord(record: XmlRecord): Record<string, string> {
  return Object.fromEntries(Object.entries(record).map(([key, value]) => [camelCase(key), value]));
}

function positionAndGeometry(record: XmlRecord): Metadata {
  const line = integer(record.LINE);
  const column = integer(record.COLUMN);
  const width = integer(record.LENGTH);
  const height = integer(record.HEIGHT);
  const visibleWidth = integer(record.VISLENGTH);
  return {
    ...(line === undefined ? {} : { line }),
    ...(column === undefined ? {} : { column }),
    ...(width === undefined ? {} : { width }),
    ...(height === undefined ? {} : { height }),
    ...(visibleWidth === undefined ? {} : { visibleWidth }),
  };
}

function elementKind(record: XmlRecord): string {
  const type = String(record.TYPE ?? "").toUpperCase();
  if (type === "TEXT") return "text";
  if (type === "FRAME") return "frame";
  if (type === "PUSH") return "pushbutton";
  if (type === "CHECK") return "checkbox";
  if (type === "RADIO" || type === "RADIOBUTTON" || type === "RADIOGROUP") return "radio";
  if (type === "LISTBOX" || type === "DROPDOWN" || type === "COMBO") return "dropdown";
  // The screen painter stores a listbox as an input field with DROPDOWN L
  // (or K, a listbox with key).
  if (/^[LK]$/i.test(String(record.DROPDOWN ?? ""))) return "dropdown";
  if (type === "SUBSCREEN") return "subscreen";
  if (type === "OKCODE") return "okcode";
  if (flag(record.INPUT_FLD) && flag(record.OUTPUT_FLD)) return "input-output";
  if (flag(record.INPUT_FLD)) return "input";
  if (flag(record.OUTPUT_FLD)) return "output";
  return type ? type.toLowerCase() : "element";
}

const SCREEN_PAINTER_TEXT_TYPES = new Set([
  "TEXT", "FRAME", "PUSH", "CHECK", "RADIO", "RADIOBUTTON", "RADIOGROUP",
  "LISTBOX", "DROPDOWN", "COMBO",
]);

function decodeScreenPainterText(value: string, record: XmlRecord): string {
  const raw = String(value ?? "");
  const limit = integer(record.VISLENGTH) ?? integer(record.LENGTH);
  const bounded = limit === undefined ? raw : raw.slice(0, limit);
  const withoutPadding = bounded.replace(/_+$/, "");
  return withoutPadding.replace(/_/g, " ");
}

function parseElement(node: XmlNode): Metadata {
  const attributes = leafRecord(node);
  const position = positionAndGeometry(attributes);
  const kind = elementKind(attributes);
  const type = recordValue(attributes, "TYPE");
  const sourceText = recordValue(attributes, "TEXT");
  const screenPainterText = type && SCREEN_PAINTER_TEXT_TYPES.has(type.toUpperCase()) && sourceText !== undefined
    ? decodeScreenPainterText(sourceText, attributes)
    : sourceText;
  return {
    kind,
    type,
    name: recordValue(attributes, "NAME"),
    text: screenPainterText,
    line: position.line,
    column: position.column,
    length: position.width,
    height: position.height,
    visibleLength: position.visibleWidth,
    position,
    geometry: position,
    input: flag(attributes.INPUT_FLD),
    output: flag(attributes.OUTPUT_FLD),
    // O is obligatory; R only recommends an entry, so the screen accepts the
    // field empty.
    required: String(attributes.REQU_ENTRY ?? "").toUpperCase() === "O",
    invisible: flag(attributes.INVISIBLE),
    bright: flag(attributes.BRIGHT),
    rolling: flag(attributes.ROLLING),
    ucomm: recordValue(attributes, "PUSH_FCODE"),
    iconName: recordValue(attributes, "ICON_NAME"),
    pushType: recordValue(attributes, "PUSH_FTYPE"),
    attributes: publicRecord(attributes),
  };
}

/**
 * The name of the screen's OK-code field, the TYPE OKCODE element the Screen
 * Painter lists last. The runtime writes the function code there before PAI;
 * undefined when the screen declares none.
 */
export function screenOkCode(elements: Metadata[] | undefined): string | undefined {
  const name = (elements ?? []).find((element) => element?.kind === "okcode" && element.name)?.name;
  return name === undefined ? undefined : String(name).trim().toUpperCase();
}

function parseContainer(node: XmlNode): Metadata {
  const attributes = leafRecord(node);
  const position = positionAndGeometry(attributes);
  return {
    kind: String(attributes.TYPE ?? "container").toLowerCase(),
    type: recordValue(attributes, "TYPE"),
    name: recordValue(attributes, "NAME"),
    elementOf: recordValue(attributes, "ELEMENT_OF"),
    line: position.line,
    column: position.column,
    length: position.width,
    height: position.height,
    position,
    geometry: position,
    resizable: {
      horizontal: flag(attributes.C_RESIZE_H),
      vertical: flag(attributes.C_RESIZE_V),
      minLines: integer(attributes.C_LINE_MIN),
      minColumns: integer(attributes.C_COLN_MIN),
    },
    attributes: publicRecord(attributes),
  };
}

function moduleEntry(name: string, extras: Metadata = {}): Metadata {
  return {
    name: String(name ?? "").trim().toUpperCase(),
    ...extras,
  };
}

interface FlowStatement {
  line: number;
  text: string;
  /** The words as written, without the terminator: a literal or a path such as gs_row-field is one. */
  words: string[];
}

function statementWords(statement: Nodes.StatementNode): string[] {
  const tokens = [...statement.getTokens()];
  if (/^[.,]$/.test(tokens.at(-1)?.getStr() ?? "")) tokens.pop();
  const words: string[] = [];
  for (const [index, token] of tokens.entries()) {
    if (index > 0 && tokens[index - 1].getEnd().equals(token.getStart())) words[words.length - 1] += token.getStr();
    else words.push(token.getStr());
  }
  return words;
}

// The statements of the flow logic as abaplint splits them: several on a line,
// one over several lines, and each element of a chain. They are read by their
// words, which also works for one abaplint does not know, such as MODULE m AT
// CURSOR-SELECTION. Each keeps the line it starts on.
function flowStatements(source: string): FlowStatement[] {
  return (lexedAst(source.replace(/\r\n?/g, "\n"))?.statements ?? [])
    .filter((statement) => !(statement.get() instanceof Comment) && !(statement.get() instanceof Empty))
    .map((statement) => ({
      line: statement.getStart().getRow(),
      text: statement.concatTokens().replace(/,$/, "."),
      words: statementWords(statement),
    }));
}

const PROCESS_PHASES = new Map([
  ["PROCESS BEFORE OUTPUT", "pbo"],
  ["PROCESS AFTER INPUT", "pai"],
  ["PROCESS ON VALUE-REQUEST", "pov"],
  ["PROCESS ON HELP-REQUEST", "poh"],
]);

function parseFlowLogic(source: string, filename: string, number: string): Metadata {
  const flow: Metadata = {
    screen: number,
    filename,
    source: String(source ?? ""),
    pbo: [],
    pai: [],
    pov: { field: undefined, modules: [] },
    poh: { field: undefined, modules: [] },
    steps: [],
  };
  let phase: string | undefined;
  let chainDepth = 0;
  for (const { line, text, words } of flowStatements(flow.source)) {
    const upper = words.map((word) => word.toUpperCase());
    const phrase = upper.join(" ");
    const has = (addition: string) => ` ${phrase} `.includes(` ${addition} `);
    // The word after a keyword.
    const after = (keyword: string) => upper.includes(keyword) ? upper[upper.indexOf(keyword) + 1] : undefined;
    const at = { line, source: text };
    const process = PROCESS_PHASES.get(phrase);
    if (process) {
      phase = process;
      flow.steps.push({ kind: "process", phase, ...at });
      continue;
    }
    if (phrase === "CHAIN") {
      chainDepth += 1;
      flow.steps.push({ kind: "chain-begin", phase, depth: chainDepth, ...at });
      continue;
    }
    if (phrase === "ENDCHAIN") {
      flow.steps.push({ kind: "chain-end", phase, depth: chainDepth, ...at });
      chainDepth = Math.max(0, chainDepth - 1);
      continue;
    }
    if (phase && phrase.startsWith("CALL SUBSCREEN ")) {
      // INCLUDING program screen, the screen a number or a field.
      const screen = upper.includes("INCLUDING") ? upper[upper.indexOf("INCLUDING") + 2] : undefined;
      const literal = /^'?(\d{1,4})'?$/.exec(screen ?? "")?.[1];
      flow.steps.push({
        kind: "subscreen",
        phase,
        area: upper[2],
        screen: paddedScreen(literal),
        screenField: literal ? undefined : screen,
        ...at,
      });
      continue;
    }
    if ((phase === "pbo" || phase === "pai") && upper[0] === "LOOP") {
      flow.steps.push({
        kind: "table-loop-begin",
        phase,
        table: after("AT")?.replace(/\[\]$/, ""),
        tableControl: has("WITH CONTROL") ? after("CONTROL") : undefined,
        ...at,
      });
      continue;
    }
    if ((phase === "pbo" || phase === "pai") && phrase === "ENDLOOP") {
      flow.steps.push({ kind: "table-loop-end", phase, ...at });
      continue;
    }
    const input = {
      onInput: has("ON INPUT"),
      onRequest: has("ON REQUEST") || has("ON CHAIN-REQUEST"),
      chainDepth,
    };
    if (phase && upper[0] === "FIELD" && upper[1]) {
      const name = after("MODULE");
      if (!name) {
        // FIELD f names a field a following MODULE, or the modules of its
        // CHAIN, checks; an error message keeps it open.
        flow.steps.push({ kind: "field", phase, field: upper[1], chainDepth, ...at });
        continue;
      }
      const entry = moduleEntry(name, { field: upper[1], ...input, ...at });
      if (phase === "pov" || phase === "poh") {
        flow[phase].field ??= entry.field;
        flow[phase].modules.push(entry);
      } else {
        flow[phase].push(entry);
      }
      flow.steps.push({ kind: "field-module", phase, ...entry });
      continue;
    }
    if (phase && upper[0] === "MODULE" && upper[1]) {
      const entry = moduleEntry(upper[1], { atExitCommand: has("AT EXIT-COMMAND"), ...input, ...at });
      if (phase === "pov" || phase === "poh") flow[phase].modules.push(entry);
      else flow[phase].push(entry);
      flow.steps.push({ kind: "module", phase, ...entry });
      continue;
    }
    flow.steps.push({ kind: "source", phase, chainDepth, ...at });
  }
  if (flow.pov.modules.length === 0) delete flow.pov;
  if (flow.poh.modules.length === 0) delete flow.poh;
  return flow;
}

// The item in the requested language, else the English one, else the first.
function pickLanguage<T>(items: T[], languageOf: (item: T) => string | undefined, language: string | undefined): T | undefined {
  const find = (wanted: string) => items.find((item) => String(languageOf(item) ?? "").toUpperCase() === wanted);
  return (language ? find(language.toUpperCase()) : undefined) ?? find("E") ?? items[0];
}

function textPoolItems(node: XmlNode | undefined): Metadata[] {
  return children(node, "item").map((item) => {
    const attributes = leafRecord(item);
    return {
      id: recordValue(attributes, "ID"),
      key: recordValue(attributes, "KEY"),
      entry: recordValue(attributes, "ENTRY"),
      length: integer(attributes.LENGTH),
      attributes: publicRecord(attributes),
    };
  });
}

// abapGit writes the texts in the main language to TPOOL and each translation
// to I18N_TPOOL. A requested language is taken from the translations when it
// is there; otherwise TPOOL is used, and when TPOOL is missing or empty, one
// translation is picked. TPOOL still supplies what the translation lacks.
function parseTextPool(values: XmlNode, { language }: { language?: string } = {}): { entries: Metadata[]; textPool: Record<string, string>; reportTitle: string | undefined } {
  const main = textPoolItems(child(values, "TPOOL"));
  const translations = children(child(values, "I18N_TPOOL"), "item").map((item) => ({
    language: recordValue(leafRecord(item), "LANGUAGE"),
    entries: textPoolItems(child(item, "TEXTPOOL")),
  })).filter((item) => item.entries.length > 0);
  const requested = language
    ? translations.find((item) => String(item.language ?? "").toUpperCase() === language.toUpperCase())
    : undefined;
  const translation = requested ?? (main.length === 0 ? pickLanguage(translations, (item) => item.language, language) : undefined);
  const entries = [...(translation?.entries ?? []), ...main];
  const textPool: Record<string, string> = {};
  for (const entry of entries) {
    if (entry.key && entry.entry && !(entry.key in textPool)) textPool[entry.key] = entry.entry;
  }
  return {
    entries,
    textPool,
    reportTitle: entries.find((entry) => entry.id?.toUpperCase() === "R" && entry.entry)?.entry,
  };
}

function parseGuiStatus(values: XmlNode): Metadata {
  const cua = child(values, "CUA");
  if (!cua) return { guiStatus: undefined, guiStatuses: {}, titlebars: {} };
  const records = (section: string, item: string) => children(child(cua, section), item).map(leafRecord);
  const statuses = records("STA", "RSMPE_STAT").map((record) => ({
    name: recordValue(record, "CODE"),
    modal: recordValue(record, "MODAL"),
    activeCode: recordValue(record, "ACTCODE"),
    pfKeyCode: recordValue(record, "PFKCODE"),
    buttonCode: recordValue(record, "BUTCODE"),
    note: recordValue(record, "INT_NOTE"),
    attributes: publicRecord(record),
  }));
  const functions = records("FUN", "RSMPE_FUNT").map((record) => ({
    code: recordValue(record, "CODE"),
    text: recordValue(record, "FUN_TEXT"),
    type: recordValue(record, "TYPE"),
    textType: recordValue(record, "TEXT_TYPE"),
    // GUI status exports use TEXT_NAME for catalog names in some
    // systems, but classic list statuses commonly carry the equivalent
    // icon identifier in ICON_ID. Keep the raw identifier so the host can
    // resolve both forms through its shared icon catalog.
    textName: recordValue(record, "TEXT_NAME") || recordValue(record, "ICON_ID"),
    iconId: recordValue(record, "ICON_ID"),
    iconText: recordValue(record, "ICON_TEXT"),
    infoText: recordValue(record, "INFO_TEXT"),
    attributes: publicRecord(record),
  }));
  const menus = records("MEN", "RSMPE_MEN").map((record) => ({
    code: recordValue(record, "CODE"),
    number: integer(record.NO),
    referenceType: recordValue(record, "REF_TYPE"),
    referenceCode: recordValue(record, "REF_CODE"),
    referenceNumber: integer(record.REF_NO),
    attributes: publicRecord(record),
  }));
  const menuTexts = records("MTX", "RSMPE_MNLT").map((record) => ({
    code: recordValue(record, "CODE"),
    text: recordValue(record, "TEXT"),
    path: recordValue(record, "PATH"),
    note: recordValue(record, "INT_NOTE"),
    attributes: publicRecord(record),
  }));
  const menuBars = records("ACT", "RSMPE_ACT").map((record) => ({
    code: recordValue(record, "CODE"),
    number: integer(record.NO),
    menuCode: recordValue(record, "MENUCODE"),
  }));
  const buttons = records("BUT", "RSMPE_BUT").map((record) => ({
    functionKeyCode: recordValue(record, "PFK_CODE"),
    code: recordValue(record, "CODE"),
    number: integer(record.NO),
    functionKey: integer(record.PFNO),
    // A separator of the application toolbar has the function key S.
    separator: recordValue(record, "PFNO")?.toUpperCase() === "S",
    attributes: publicRecord(record),
  }));
  const pfKeys = records("PFK", "RSMPE_PFK").map((record) => ({
    code: recordValue(record, "CODE"),
    functionKey: integer(record.PFNO),
    functionCode: recordValue(record, "FUNCODE"),
    functionNumber: integer(record.FUNNO),
    attributes: publicRecord(record),
  }));
  const assignments = records("SET", "RSMPE_STAF").map((record) => ({
    status: recordValue(record, "STATUS"),
    function: recordValue(record, "FUNCTION"),
    attributes: publicRecord(record),
  }));
  const titlebars = Object.fromEntries(records("TIT", "RSMPE_TITT").map((record) => [recordValue(record, "CODE"), {
    code: recordValue(record, "CODE"),
    text: recordValue(record, "TEXT"),
    attributes: publicRecord(record),
  }]));
  const guiStatuses: Record<string, Metadata> = Object.fromEntries(statuses.filter((item) => item.name).map((status) => [status.name, {
    ...status,
    functions: functions.filter((item) => assignments.some((assignment) => assignment.status === status.name && assignment.function === item.code)),
    menu: menus.filter((item) => item.code === status.activeCode),
    buttons: buttons.filter((item) => item.functionKeyCode === status.pfKeyCode),
    pfKeys: pfKeys.filter((item) => item.code === status.pfKeyCode),
    exitUcomm: functions
      .filter((item) => String(item.type ?? "").toUpperCase() === "E"
        && assignments.some((assignment) => assignment.status === status.name && assignment.function === item.code))
      .map((item) => item.code),
    activePFKeys: pfKeys.filter((item) => item.code === status.pfKeyCode).map((item) => item.functionKey).filter((item) => item !== undefined),
    pfActions: pfKeys.filter((item) => item.code === status.pfKeyCode && item.functionCode).map((item) => ({
      number: item.functionKey,
      ucomm: item.functionCode,
    })),
    iconBar: applicationToolbar(status, buttons, pfKeys, functions),
    menus: statusMenus(status, menuBars, menus, menuTexts, functions),
    activeUcomm: assignments.filter((item) => item.status === status.name).map((item) => item.function),
  }]));
  return {
    guiStatus: { statuses: guiStatuses, functions, menus, menuTexts, buttons, pfKeys, assignments, titlebars },
    guiStatuses,
    titlebars,
  };
}

// The menus of a status: those its menu bar names, in that order. A context
// menu has no bar, only the menu with the status's own code, and a program
// without any menu bars shows all its menus.
function statusMenus(status: Metadata, menuBars: Metadata[], menus: Metadata[], menuTexts: Metadata[], functions: Metadata[]): Metadata[] {
  const textOf = (code: unknown) => menuTexts.find((item) => item.code === code);
  const itemsOf = (code: unknown, submenu?: string): Metadata[] => menus
    .filter((item) => item.code === code)
    .sort((left, right) => (left.number ?? 0) - (right.number ?? 0))
    .flatMap((item): Metadata[] => {
      if (item.referenceType === "S") return submenu === undefined ? [{ separator: true }] : [];
      if (item.referenceType === "M") {
        // The page shows one level of submenus.
        return itemsOf(item.referenceCode, submenu ?? String(textOf(item.referenceCode)?.text ?? item.referenceCode));
      }
      const func = functions.find((candidate) => candidate.code === item.referenceCode);
      return [{ ucomm: item.referenceCode, text: func?.text ?? item.referenceCode, ...(submenu === undefined ? {} : { submenu }) }];
    });
  const bar = menuBars
    .filter((item) => item.code === status.activeCode)
    .sort((left, right) => (left.number ?? 0) - (right.number ?? 0))
    .map((item) => item.menuCode);
  const isContextMenu = String(status.modal ?? "").toUpperCase() === "C";
  const codes = bar.length ? bar
    : isContextMenu ? [status.activeCode]
      : menuBars.length ? []
        : menuTexts.map((item) => item.code);
  return codes.map((code) => {
    const menuText = textOf(code);
    return { code, text: menuText?.text, path: menuText?.path, items: itemsOf(code) };
  }).filter((item) => item.items.length);
}

// The application toolbar in the order of its buttons. A button shows its
// function's icon and icon text, or only its text; a separator goes before
// the button after it.
function applicationToolbar(status: Metadata, buttons: Metadata[], pfKeys: Metadata[], functions: Metadata[]): Metadata[] {
  const entries: Metadata[] = [];
  let separator = false;
  const ordered = buttons
    .filter((item) => item.functionKeyCode === status.pfKeyCode)
    .sort((left, right) => (left.number ?? 0) - (right.number ?? 0));
  for (const button of ordered) {
    if (button.separator) {
      separator = entries.length > 0;
      continue;
    }
    const pfKey = pfKeys.find((item) => item.code === status.pfKeyCode && item.functionKey === button.functionKey);
    const func = functions.find((item) => item.code === pfKey?.functionCode);
    if (!func?.code) continue;
    entries.push({
      ucomm: func.code,
      label: func.textName ? func.iconText ?? func.text ?? func.code : func.text ?? func.code,
      icon: func.textName ?? "",
      ...(separator ? { separator: true } : {}),
    });
    separator = false;
  }
  return entries;
}

function parseXmlMetadata(xml: string, { metadataFilename, language }: { metadataFilename?: string; language?: string } = {}): Metadata {
  const document = parseXml(xml);
  const values = firstDescendant(document, "values");
  if (!values) throw new Error("dynpro metadata XML does not contain asx:values");
  const programRecord = leafRecord(child(values, "PROGDIR"));
  const dynpros: Metadata[] = children(child(values, "DYNPROS"), "item").map((item) => {
    const header = leafRecord(child(item, "HEADER"));
    const number = paddedScreen(header.SCREEN);
    const geometry = {
      width: integer(header.COLUMNS),
      height: integer(header.LINES),
      columns: integer(header.COLUMNS),
      lines: integer(header.LINES),
    };
    const elements = children(child(item, "FIELDS"), "RPY_DYFATC").map(parseElement);
    return {
      number,
      okCode: screenOkCode(elements),
      title: recordValue(header, "DESCRIPT"),
      description: recordValue(header, "DESCRIPT"),
      type: recordValue(header, "TYPE"),
      modal: String(header.TYPE ?? "").toUpperCase() === "M" || flag(header.MODAL),
      nextScreen: paddedScreen(header.NEXTSCREEN),
      cursor: recordValue(header, "CURSOR_POS"),
      width: geometry.width,
      height: geometry.height,
      geometry,
      attributes: publicRecord(header),
      containers: children(child(item, "CONTAINERS"), "RPY_DYCATT").map(parseContainer),
      elements,
    };
  });
  const textPool = parseTextPool(values, { language });
  const guiStatus = parseGuiStatus(values);
  const statusNames = Object.keys(guiStatus.guiStatuses);
  const statuses = statusNames.length === 1
    ? Object.fromEntries(dynpros.map((screen) => [screen.number, { status: statusNames[0] }]))
    : {};
  const titlebars = guiStatus.titlebars;
  for (const screen of dynpros) {
    screen.titlebar = titlebars[`TITLE_${screen.number}`];
  }
  return {
    programName: recordValue(programRecord, "NAME"),
    initialScreen: dynpros[0]?.number,
    screens: dynpros,
    flowLogic: [],
    statuses,
    guiStatuses: guiStatus.guiStatuses,
    guiStatus: guiStatus.guiStatus,
    titlebars,
    textPool: textPool.textPool,
    textPoolEntries: textPool.entries,
    reportTitle: textPool.reportTitle,
    metadataFilename,
  };
}

function replaceProgramExtension(filename: string, extension: string): string {
  if (/\.prog\.abap$/i.test(filename)) return filename.replace(/\.prog\.abap$/i, extension);
  return `${filename}${extension}`;
}

function screenFilesForReport(reportFilename: string, names: ScreenFile[]): { filename: string; number: string }[] {
  const stem = path.basename(reportFilename).replace(/\.prog\.abap$/i, "");
  const expected = new RegExp(`^${stem.replace(/[.*+?^${}()|[\\]\\]/g, "\\$&")}\\.prog\\.screen_(\\d{1,4})\\.abap$`, "i");
  return names.map((name) => {
    const filename = typeof name === "string" ? name : name?.filename;
    const match = expected.exec(path.basename(filename ?? ""));
    return match ? { filename: filename!, number: paddedScreen(match[1])! } : undefined;
  }).filter((item) => item !== undefined).sort((left, right) => left.number.localeCompare(right.number) || left.filename.localeCompare(right.filename));
}

/**
 * Load the abapGit-owned dynpro representation for one executable program.
 * Missing metadata is treated as an absent optional input unless `required`
 * is true. Screen files are discovered beside the `.prog.xml` and are never
 * loaded from another program's prefix.
 */
export async function loadDynproMetadata({
  filename = "program.prog.abap",
  metadataFilename,
  screenDirectory,
  screenFiles,
  readFile = fs.readFile,
  readDirectory = fs.readdir,
  required = false,
  language,
}: DynproMetadataRequest = {}): Promise<Metadata | undefined> {
  const reportFilename = path.normalize(filename);
  const xmlFilename = path.normalize(metadataFilename ?? replaceProgramExtension(reportFilename, ".prog.xml"));
  let xml: string;
  try {
    xml = await readFile(xmlFilename, "utf8");
  } catch (error) {
    const code = (error as NodeJS.ErrnoException)?.code;
    if (!required && (code === "ENOENT" || code === "ENOTDIR")) return undefined;
    throw new Error(`unable to read dynpro metadata ${xmlFilename}: ${(error as Error).message}`);
  }
  const directory = path.normalize(screenDirectory ?? path.dirname(xmlFilename));
  const candidates = screenFiles ?? await readDirectory(directory);
  const matching = screenFilesForReport(reportFilename, candidates);
  const metadata = parseXmlMetadata(xml, { metadataFilename: xmlFilename, language });
  const flowByNumber = new Map<string, Metadata>();
  const loadedFiles: { filename: string; number: string; source: string }[] = [];
  for (const item of matching) {
    const supplied = screenFiles?.find((entry) => (typeof entry === "string" ? entry : entry?.filename) === item.filename);
    const source = typeof supplied === "object" && typeof supplied.source === "string"
      ? supplied.source
      : await readFile(path.isAbsolute(item.filename) ? item.filename : path.join(directory, item.filename), "utf8");
    const flow = parseFlowLogic(source, path.isAbsolute(item.filename) ? item.filename : path.join(directory, item.filename), item.number);
    flowByNumber.set(item.number, flow);
    loadedFiles.push({ filename: flow.filename, number: item.number, source });
  }
  // abapGit refuses to import a program whose dynpro has no flow logic file,
  // so a missing one is an error here too rather than an empty PBO/PAI.
  const missing = metadata.screens
    .filter((screen: Metadata) => !flowByNumber.has(screen.number))
    .map((screen: Metadata) => `${path.basename(reportFilename).replace(/\.prog\.abap$/i, "")}.prog.screen_${screen.number}.abap`);
  if (missing.length) throw new Error(`flow logic file not found: ${missing.join(", ")}`);
  metadata.flowLogic = metadata.screens.map((screen: Metadata) => {
    const flow = flowByNumber.get(screen.number)!;
    screen.flowLogic = flow;
    screen.flowFilename = flow.filename;
    return flow;
  });
  for (const flow of flowByNumber.values()) {
    if (!metadata.screens.some((screen: Metadata) => screen.number === flow.screen)) metadata.flowLogic.push(flow);
  }
  metadata.files = {
    metadata: xmlFilename,
    screens: loadedFiles.map(({ filename, number }) => ({ filename, number })),
  };
  metadata.screenFiles = loadedFiles;
  return metadata;
}

/**
 * Read an abapGit TRAN object (`<tcode>.tran.xml`): the transaction code, the
 * program it starts, and its short text. Returns undefined for a transaction
 * that starts no program, such as a parameter transaction. The short text is
 * taken in `language` when given, else in English, else the first one; the
 * translations abapGit writes to I18N_TPOOL count as well.
 */
export function parseTransactionXml(xml: string, { language }: { language?: string } = {}): Transaction | undefined {
  const values = firstDescendant(parseXml(xml), "values");
  const tstc = leafRecord(child(values, "TSTC"));
  const transactionCode = recordValue(tstc, "TCODE");
  const program = recordValue(tstc, "PGMNA");
  if (!transactionCode || !program) return undefined;
  const texts = [...children(values, "TSTCT"), ...children(child(values, "I18N_TPOOL"))].map(leafRecord);
  const text = pickLanguage(texts.filter((item) => recordValue(item, "TTEXT")), (item) => item.SPRSL, language);
  return {
    transactionCode: transactionCode.toUpperCase(),
    program: program.toUpperCase(),
    ...(recordValue(text ?? {}, "TTEXT") ? { description: recordValue(text!, "TTEXT") } : {}),
  };
}
