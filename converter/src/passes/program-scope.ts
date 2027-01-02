import fs from "node:fs";
import path from "node:path";
import { Config, Expressions, MemoryFile, Registry, Statements, SyntaxLogic } from "@abaplint/core";
import type { ISpaghettiScope, ISpaghettiScopeNode } from "@abaplint/core";
import { lexedAst } from "../abap/ast.js";
import { methodDefinition } from "../abap/statements.js";
import type { SourceUnit } from "../types.js";

export interface ProgramScope {
  registry: Registry;
  scope: ISpaghettiScopeNode;
  spaghetti: ISpaghettiScope;
  /**
   * The first issue of the syntax check, which stops there: the scopes after
   * it are missing, so a name absent from the spaghetti scope may still be
   * declared. Undefined when the check ran through the whole program.
   */
  issue?: { filename: string; line: number; message: string };
}

export type ProgramScopeGetter = () => ProgramScope | undefined;

interface DictionaryEntry {
  filename?: string;
  source?: string | null;
  basename: string;
  outline?: DictionaryOutline;
}

/** What the closure needs of a source, found once per file. */
interface DictionaryOutline {
  /** The names the object refers to, each once. */
  names: string[];
  superclass?: string;
}

interface DictionaryFile {
  name: string;
  basename: string;
  source: string;
  superclass?: string;
}

export type DictionaryIndex = Map<string, DictionaryEntry[]>;

// The abaplint syntax check of the report, run once per conversion and shared
// by the passes that need resolved types. Objects serialized by abapGit are
// added when the report refers to them: dictionary objects (data elements,
// domains, structures, table types), so a data element resolves to its
// built-in type, and type pools, global classes and interfaces, so a variable
// typed by one of them is not void, and a local class inheriting from a global
// one does not stop the check.

const DICTIONARY_FILE = /^(.+)\.(?:(?:dtel|doma|tabl|ttyp)\.xml|(?:type|clas|intf)\.(?:abap|xml))$/i;
// The XML elements through which one dictionary object names another.
const DICTIONARY_REFERENCE = /<(?:ROLLNAME|DOMNAME|ROWTYPE|PRECFIELD|REFNAME)>([^<]+)</g;
const ABAP_WORD = /[A-Z0-9_/]+/g;

const indexes = new WeakMap<object, DictionaryIndex>();

interface SharedRegistry {
  configKey: string;
  registry: Registry;
  /** The files of the program checked last, removed before the next one. */
  programFiles: MemoryFile[];
}

// Parsing the dictionary objects and global classes costs far more than
// checking a report, so the programs of a batch, which share an index, share
// one registry that keeps them. An object an earlier program loaded changes
// nothing for a later one: what a report names is always in its own closure.
const sharedRegistries = new WeakMap<DictionaryIndex, SharedRegistry>();

function includeXML(filename: string): string {
  const name = path.basename(filename).replace(/\.prog\.abap$/i, "").toUpperCase();
  return `<?xml version="1.0" encoding="utf-8"?><abapGit version="v1.0.0" serializer="LCL_OBJECT_PROG" serializer_version="v1.0.0"><asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values><PROGDIR><NAME>${name}</NAME><SUBC>I</SUBC></PROGDIR></asx:values></asx:abap></abapGit>`;
}

// Unknown global types are void instead of errors, as the converter runs
// without most of the repository objects the report uses.
function syntaxConfig(config: Config): Config {
  const raw = config.get();
  return new Config(JSON.stringify({ ...raw, syntax: { ...raw.syntax, errorNamespace: "^$" } }));
}

/**
 * Index dictionary files by object name. Accepts file names or
 * `{ filename, source }` entries; anything that is not a dictionary object is
 * ignored. The index of a given array is built once, and a file is read only
 * when a report refers to it, so a batch shares both across its programs.
 */
export function dictionaryIndex(files: (string | { filename: string; source?: string })[] | undefined): DictionaryIndex {
  if (!files || typeof files !== "object") return new Map();
  if (indexes.has(files)) return indexes.get(files)!;
  const index: DictionaryIndex = new Map();
  for (const file of files) {
    const entry = typeof file === "string" ? { filename: file } : { ...file };
    const basename = path.basename(String(entry.filename ?? ""));
    const match = DICTIONARY_FILE.exec(basename);
    if (!match) continue;
    // abapGit writes a namespace /ABC/ as #abc#.
    const name = match[1].replaceAll("#", "/").toUpperCase();
    if (!index.has(name)) index.set(name, []);
    // The first file of a kind wins, as the converter input comes first; a
    // lib folder that holds includes is also listed file by file.
    const entries = index.get(name)!;
    if (entries.some((item) => item.basename === basename.toLowerCase())) continue;
    entries.push({ ...entry, basename: basename.toLowerCase() });
  }
  indexes.set(files, index);
  return index;
}

function entrySource(entry: DictionaryEntry): string | undefined {
  if (entry.source === undefined) {
    try {
      entry.source = fs.readFileSync(entry.filename!, "utf8");
    } catch {
      entry.source = null;
    }
  }
  return typeof entry.source === "string" ? entry.source.replace(/^\uFEFF/, "") : undefined;
}

/**
 * The METHODS definition of the constructor that a class inheriting from the
 * global class gets: that class's own, or the one of its nearest superclass
 * with one. Undefined when there is none, or a class of the chain is unknown.
 */
export function inheritedConstructor(index: DictionaryIndex, className: string): string | undefined {
  const visited = new Set<string>();
  for (let name: string | undefined = className.toUpperCase(); name && !visited.has(name);) {
    visited.add(name);
    const entry: DictionaryEntry | undefined = index.get(name)?.find((item) => /\.clas\.abap$/i.test(item.basename));
    const source: string | undefined = entry && entrySource(entry);
    if (!source) return undefined;
    const definition = classDefinition(source);
    const ast = lexedAst(definition);
    const constructor = ast?.statements.map((statement) => ast.source(statement))
      .find((text) => {
        const method = methodDefinition(text);
        return method && !method.isStatic && method.name.toUpperCase() === "CONSTRUCTOR";
      });
    if (constructor) return constructor;
    name = superclassOf(definition);
  }
  return undefined;
}

function classDefinition(source: string): string {
  return source.split(/^\s*CLASS\s+\S+\s+IMPLEMENTATION\b/im)[0];
}

// The superclass the CLASS statement names; the words INHERITING FROM can also
// stand in a comment.
function superclassOf(definition: string): string | undefined {
  return lexedAst(definition)?.statements
    .find((statement) => statement.get() instanceof Statements.ClassDefinition)
    ?.findFirstExpression(Expressions.SuperClassName)?.concatTokens().toUpperCase();
}

function entryOutline(entry: DictionaryEntry, source: string): DictionaryOutline {
  if (entry.outline) return entry.outline;
  const names = [...source.matchAll(DICTIONARY_REFERENCE)].map((match) => match[1].trim().toUpperCase());
  let superclass: string | undefined;
  if (/\.abap$/i.test(entry.basename)) {
    const definition = classDefinition(source);
    for (const word of definition.toUpperCase().match(ABAP_WORD) ?? []) names.push(word);
    if (/\.clas\.abap$/i.test(entry.basename)) superclass = superclassOf(definition);
  }
  return entry.outline = { names: [...new Set(names)], superclass };
}

// The objects named in the sources, and the objects those name in turn: a
// data element brings its domain, a structure its components' types, a class
// or interface what its definition names (superclass, interfaces, the types
// of its attributes). Only the definition is followed, so the closure stays
// small.
function dictionaryClosure(index: DictionaryIndex, sources: string[]): DictionaryFile[] {
  if (!index.size) return [];
  const words = sources.flatMap((source) => source.toUpperCase().match(ABAP_WORD) ?? []);
  // A type pool's types are found without TYPE-POOLS: SLIS_T_FIELDCAT_ALV
  // loads the type pool SLIS.
  const pending = [...new Set([...words, ...words.map((word) => word.split("_")[0])])];
  const seen = new Set<string>();
  const files: DictionaryFile[] = [];
  while (pending.length) {
    const name = pending.pop()!;
    if (seen.has(name)) continue;
    seen.add(name);
    for (const entry of index.get(name) ?? []) {
      const source = entrySource(entry);
      if (source === undefined) continue;
      const { names, superclass } = entryOutline(entry, source);
      files.push({ name, basename: entry.basename, source, superclass });
      for (const word of names) if (!seen.has(word)) pending.push(word);
    }
  }
  return withoutBrokenClasses(files);
}

// abaplint stops the whole check at a class whose superclass it cannot find,
// when the report inherits from it or looks up a component through it. A class
// left out is void instead, as it was before classes were loaded, so loading
// one never breaks a program that checked without it.
function withoutBrokenClasses(files: DictionaryFile[]): DictionaryFile[] {
  const isClass = (file: { basename: string }) => /\.clas\.abap$/i.test(file.basename);
  const superclass = new Map(files.filter(isClass).map((file) => [file.name, file.superclass]));
  const broken = new Set<string>();
  for (let changed = true; changed;) {
    changed = false;
    for (const [name, parent] of superclass) {
      if (broken.has(name) || parent === undefined || (superclass.has(parent) && !broken.has(parent))) continue;
      broken.add(name);
      changed = true;
    }
  }
  return files.filter((file) => !broken.has(file.name) || !/\.clas\.(?:abap|xml)$/i.test(file.basename));
}

function registryFor(config: Config, dictionary: DictionaryIndex): SharedRegistry {
  const configKey = JSON.stringify(config.get());
  let shared = sharedRegistries.get(dictionary);
  if (shared?.configKey !== configKey) {
    shared = { configKey, registry: new Registry(syntaxConfig(config)), programFiles: [] };
    sharedRegistries.set(dictionary, shared);
  }
  for (const file of shared.programFiles.splice(0)) {
    // A file the configuration excludes was never added.
    if (shared.registry.getFileByName(file.getFilename())) shared.registry.removeFile(file);
  }
  return shared;
}

function buildProgramScope(units: SourceUnit[], config: Config, dictionary: DictionaryIndex): ProgramScope | undefined {
  const root = units[0];
  if (!root || !/\.prog\.abap$/i.test(root.filename)) return undefined;
  const { registry, programFiles } = registryFor(config, dictionary);
  for (const [index, unit] of units.entries()) {
    programFiles.push(new MemoryFile(unit.filename, unit.source));
    if (index > 0) programFiles.push(new MemoryFile(unit.filename.replace(/\.abap$/i, ".xml"), includeXML(unit.filename)));
  }
  registry.addFiles(programFiles);
  for (const file of dictionaryClosure(dictionary, units.map((unit) => unit.source))) {
    // abaplint skips the method bodies of a dependency; the check of the
    // report needs only the definitions.
    if (!registry.getFileByName(file.basename)) registry.addDependency(new MemoryFile(file.basename, file.source));
  }
  registry.parse();
  const program = registry.getObject("PROG", path.basename(root.filename).replace(/\.prog\.abap$/i, "").toUpperCase()) as ConstructorParameters<typeof SyntaxLogic>[1] | undefined;
  if (!program) return undefined;
  const { issues, spaghetti } = new SyntaxLogic(registry, program).run();
  const scope = spaghetti.getTop().getFirstChild()?.getFirstChild();
  if (scope?.getIdentifier().stype !== "_program") return undefined;
  const first = issues[0];
  const issue = first && {
    filename: first.getFilename(),
    line: first.getStart().getRow(),
    message: first.getMessage(),
  };
  return { registry, scope, spaghetti, ...(issue ? { issue } : {}) };
}

/**
 * A getter for the report's program scope, `{ registry, scope }`, computed on
 * first use. It returns undefined when the input is not a program or the
 * syntax check cannot run, and callers then keep their unresolved defaults.
 * The registry is shared by the programs of a batch: use the result before the
 * scope of the next program is computed.
 */
export function lazyProgramScope(units: SourceUnit[], config: Config, dictionary: DictionaryIndex = new Map()): ProgramScopeGetter {
  let computed = false;
  let result: ProgramScope | undefined;
  return () => {
    if (!computed) {
      computed = true;
      try {
        result = buildProgramScope(units, config, dictionary);
      } catch {
        // The shared registry may be left half updated.
        sharedRegistries.delete(dictionary);
        result = undefined;
      }
    }
    return result;
  };
}
