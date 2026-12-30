# PROG-to-CLAS converter

The converter is a deterministic, offline source-to-source tool for migrating
classic executable reports to the versioned scaffold interfaces in `framework/`.
It is written in TypeScript; `npm run build` compiles `src/` and `bin/` into
`build/`, which is what the package exports and the tests run. The library API
is the primary entry point:

```js
import { convertProgram } from "./build/src/api.js";

const result = await convertProgram({
  source: "REPORT zdemo.\nSTART-OF-SELECTION.\nWRITE 'hello'.\n",
  filename: "zdemo.prog.abap",
  mode: "strict",
});
```

`result` contains `classSource`, optional `helperSources` for hoisted report-local
classes, serializable `reportIR` and `scaffoldIR` values, a stable JSON-ready
`manifest`, source maps, diagnostics, and the `supported`
flag. Strict mode returns no class source when an error diagnostic exists,
also one the generated source raises, as `GGCONV-E202` when it fails the
converter's parser validation; batch conversion then writes no file for it.
Partial mode emits compilable output with explicit `TODO GGCONV-*` comments for
unsupported semantics. When `partialStrategy: "skeleton"` is requested, a
safe-entry failure gets the diagnostic-only shell; optional feature gaps get a
small runnable application containing the recovered selection-screen content
and headings, with the unsupported operations retained in diagnostics.

For broad migration surveys where unsupported source fragments must never be
preserved in the emitted class, set `partialStrategy: "skeleton"`. The default
`"preserve"` strategy keeps supported lowering around the explicit TODOs for
hands-on migration work.

The CLI is driven by the same `abap_transpile.json` the transpiler reads:

```text
node converter/build/bin/convert.js
node converter/build/bin/convert.js --config abap_transpile.json --check --diagnostics json
node converter/build/bin/convert.js --program ZGG_EX_001 --class ZCL_REPORT --output out/report.clas.abap
```

It takes no positional arguments; a single report is selected with `--program`.

As in SAP, a program is its object: `zfoo.prog.abap` is program `ZFOO`, whatever
name its REPORT statement gives (a copied report keeps its original's, and a
program may have its REPORT statement in a TOP include). Executable programs
(`SUBC` 1 in the `.prog.xml`) are converted, and module pools (`M`) when
`converter.module_pools` is `true`; includes (`I`) and subroutine pools (`S`)
never are. A program without a `.prog.xml`
counts as an entry point when it has a REPORT or PROGRAM statement of its own.
Two files for one program name are reported as `GGCONV-E115`.

The keys it reads are:

| key | converter use |
| --- | --- |
| `converter.input_folder` | folders scanned for `*.prog.abap` and `*.tran.xml`; searched first for INCLUDEs. An empty array defaults to the top-level `input_folder` (excluding `converter.output_folder`). |
| `converter.exclude_filter` | optional case-insensitive regular expressions; programs whose path matches are not converted |
| `converter.output_folder` | where the generated classes are written; owned by the converter |
| `converter.language` | optional one-character language key, such as `D`, for the texts to take; see below |
| `converter.module_pools` | optional boolean, default `false`; `true` also converts module pools (`SUBC` M) |
| `input_folder` | searched for INCLUDEs after the converter input; must list `converter.output_folder` |
| `libs` | dependencies searched for INCLUDEs; their programs are never converted |

```json
{
  "input_folder": ["src", "generated"],
  "output_folder": "output",
  "converter": {
    "input_folder": ["reports"],
    "output_folder": "generated"
  },
  "options": {}
}
```

Entries of `input_folder` and `converter.input_folder` may be glob patterns,
such as `Z*/src`, `**/src` or `{app,lib}/src`, mixed with plain folder names:

```json
{
  "input_folder": ["Z*/src", "deps", "generated"],
  "converter": {
    "input_folder": [],
    "output_folder": "generated"
  },
  "output_folder": "output"
}
```

They match as in abap_transpile, which uses the same `glob` package: from the
working directory, with `/` as separator (`\` also works on Windows), and `*`
does not match a name that starts with a dot. Only directories count. An entry
that names an existing folder is that folder, even with a character such as
`[` in its name. The folders a pattern matches are read in sorted order, in the
place of the entry, and a folder that several entries name is read once. A
pattern that matches no directory is `GGCONV-E112`.

Each lib is read the way abap_transpile reads it: from `folder` (relative to
the working directory) when that exists, otherwise shallow-cloned from `url`
with `git clone --depth 1`. `files` selects its sources (default `/src/**`) and
`exclude_filter` drops some. The CLI clones into a temporary folder named after
the url — a fixed name, so the include paths and the source hash they feed stay
the same from run to run — and deletes it when the run ends. Library callers
do the same with `loadLibraries(config)`: set `config.libraryFolders` to the
returned `folders` and `config.libraryFiles` to the returned `files`, convert,
then call `cleanup()`. The folders are searched for INCLUDEs; the files supply
the dictionary objects, type pools, classes and interfaces that type a report's
data, so a dynamic `ASSIGN` can be resolved against them.

Everything else in the file belongs to the transpiler and is ignored, including
`output_folder`, `input_filter` and `exclude_filter` and keys a newer
transpiler adds: the converter reads that file, it never writes it and never
validates it beyond the keys above. The filters select what abap_transpile
compiles; they do not narrow the converter input. The converter reads
`converter.input_folder`, or all top-level `input_folder` entries when the
converter array is empty.
To leave programs in `converter.input_folder` unconverted, list them in
`converter.exclude_filter`. Like the transpiler's filter, each pattern is
matched against the path relative to the working directory
(`reports/zdraft.prog.abap`), so `"zdraft"` or `"^reports/legacy/"` both work.
An excluded program is still searched for INCLUDEs, and a full run removes the
class it produced before.

`abap_transpile.json` is the only configuration file; the `converter` object is
part of the transpiler's schema. Folder names resolve against the working
directory, exactly as abap_transpile resolves them, so the same file names the
same folders for both tools.

A report's transaction code comes from `--tcode` when given, otherwise from an
abapGit transaction object (`<tcode>.tran.xml`) in the converter input folders whose
program is the report. The transaction's short text becomes the default
description, else the report's title (text pool entry `R`), else the program
name, reported as `GGCONV-W108`. When several transactions start the same report, the
alphabetically first transaction code is used. A report with neither gets no
transaction code: its class implements `zif_gg_program_v1` instead of
`zif_gg_transaction_v1`, and the workbench lists it under Reports rather than
Transactions. A module pool can only be started through a transaction, so
without either it takes its program name as the transaction code.

Add `converter.output_folder` to `input_folder` or abap_transpile will not
compile what the converter just wrote — `GGCONV-W110` says so, and names the
entry to add. Because a full run clears that folder, it must not be, contain or
sit inside a converter input folder or any other `input_folder` entry, whether
named or matched by a pattern;
`GGCONV-E119` rejects such a configuration before anything is converted. The
`converter` object is required even for a `--check` run that writes nothing.

Writes always overwrite, and a full run clears the generated folder first so a
class that no current program produces cannot survive as a stale transpiler
input. The converter owns that folder entirely. Two runs do not clear it: a
`--program` run, because the classes it does not produce are still current, and
an `--output-folder` run, because that folder may be shared. A run in which two
programs map to the same class writes nothing at all and reports
`GGCONV-E115`, rather than keeping one class and losing the other.

A report's class is named from the report (`ZFOO` becomes `ZCL_FOO`, and
`Z_FOO` becomes `ZCL_FOO` as well, since underscores right after the `Z`/`Y` are
dropped) unless `--class` names it; a customer module pool drops SAP's `SAPM` prefix
(`SAPMZFOO` becomes `ZCL_FOO` too). A program name may have 40 characters but a class name only
30, so a longer default name is cut to 25 characters and given a four-character
hash of the program name (`ZRLX_SDFDDDDD_DATE_COND_PROMO` becomes
`ZCL_RLX_SDFDDDDD_DATE_CON_3539`), reported as `GGCONV-W107`; the hash keeps
reports that differ only in the cut-off tail apart. When that default name is already taken by a class or
interface in `input_folder`, `converter.input_folder` or the libs, the report
is generated as the next free name (`ZCL_FOO_1`, `ZCL_FOO_2`, …) and
`GGCONV-W106` names the file that holds the original. A class handed to a
program converted earlier in the same run is taken as well, so two programs
that fall back from one name get different ones. The generated
transaction or program metadata records the report's program name, so
`SUBMIT zfoo` finds the renamed class through the transaction or program
registry. A name given with `--class`
is never replaced: if it is taken, `GGCONV-E106` reports it and nothing is
written for that report.

No network or model call is used during conversion; the only network access is
the CLI cloning a lib `url` before it starts. Includes are resolved from
`converter.input_folder`, `input_folder` and the libs, by the optional `resolveInclude(name, parentFilename)` callback,
or by deterministic filesystem candidates. The kernel's own includes have no
source: `INCLUDE <icon>` and `INCLUDE <color>` need none, as open-abap-core's
type pool ICON and the built-in list colors declare the same constants.
`<symbol>`, `<line>` and `<list>` are skipped with `GGCONV-W109` when the
generated class uses none of their constants, and are `GGCONV-E102` when it
does; any other `INCLUDE <name>` is `GGCONV-E102`.

Selection texts can be supplied as a `Map`, object, or simple text-pool string
through `textPool`; unresolved `TEXT-*` keys remain deterministic and produce a
`GGCONV-W101` warning. A parameter or select-option whose selection text is
`.`, the dictionary reference, gets its label at runtime from
`io_builder->get_ddic_text( )`: the field label of the data element its member
is typed with. Include content participates in the source hash.

Texts are read from the `.prog.xml` and `.tran.xml` abapGit writes. Those hold
the main language in `TPOOL` and `TSTCT` and each translation in `I18N_TPOOL`.
With `converter.language` set, the texts in that language are used where a
translation has them, and the main language fills in the rest. Without it, the
main language is used. When a program has no `TPOOL`, one translation is
picked: the configured language, then English, then the first one. A
transaction's short text is picked the same way, configured language first,
then English.

Every message class a `MESSAGE` statement names is assumed to exist in the
target system; the message is raised through the session at runtime and the
converter reports nothing about it.

Every type a declaration references is assumed to exist in the target system.
`TYPES` declarations are emitted exactly as written, and `TABLES <name>` becomes
`DATA <name> TYPE <name>`; the converter neither translates type names nor
reports unknown ones. `ddicTypes` is optional field metadata that types
selection-screen elements declared `FOR <table>-<field>`:

```js
ddicTypes: {
  ZSFLIGHT: {
    fields: { CARRID: { type: "c", length: 3 } },
  },
}
```

The selection screen needs the built-in type behind a dictionary type to
render a field, for example an integer data element as a number field. For a
`PARAMETERS` or `SELECT-OPTIONS` typed with a dictionary type, directly or
through `LIKE`/`FOR`, the converter runs the abaplint syntax check with the
abapGit dictionary objects (`.dtel.xml`, `.doma.xml`, `.tabl.xml`,
`.ttyp.xml`) found in the converter input, `input_folder` and the libs, and
uses the resolved type; the class state keeps the dictionary type as written.
Only the objects the report refers to are read, together with the objects
they refer to, such as a data element's domain. When the objects are not
there, the type stays as written. `convertProgram` takes them as
`dictionaryFiles`, a list of file names or `{ filename, source }` entries. See
`test/examples/ddic_parameter_types`.

Generated selection callbacks hydrate private `mv_*` state from scaffold
values and flush changes back to `ct_values` for mutable callbacks.

Report-local classes are emitted as separate, collision-free global helper class
sources. Their class-definition visibility sections, inheritance, method/event
declarations, and private attributes are retained. The generated report grants
only those helpers friendship, so helper methods can use report state without
promoting that state to public visibility.

Classic function modules are lowered only through the explicit compatibility
adapter registry in `src/function-modules.ts`. Popup/dialog, classic ALV,
dynamic-selection, F4, variant, list-memory, conversion, and frontend URL or
binary families each have a named session operation. Unknown or custom
function modules remain diagnostics, and the manifest records the exact
adapter names used by a conversion.

The converter reads ABAP through abaplint: the source is split into
statements by abaplint's parser, and each pass recognizes a statement, and the
operands it rewrites, from the statement's syntax tree (`src/abap/ast.ts`,
`src/abap/statements.ts`) rather than from its text. Keywords, names and
literals are told apart there, so a keyword inside a literal or a comment, or
a name that is a component, is never mistaken for what it spells. A rewrite
replaces the exact span a node covers and leaves the rest of the statement as
written.

Lowering is a fixed set of rules for the statements that need rewriting
(`LOWERING_RULES` in `src/passes/lower-statements.ts`). Every other statement
is carried over as written, with the usual renames, and produces no diagnostic.
Every carried-over statement also gets the same value rewrites: system fields
the session holds (`sy-lsind`, `sy-repid`, …), the `SCREEN` work area inside
`LOOP AT SCREEN`, and the list color constants. A system field that becomes a
method call is kept as written when the statement only takes data objects, as
`CONCATENATE` does. Comments are not rewritten, and declarations only where a
class reads them differently: `LIKE` names a data object in a class, so `LIKE`
a dictionary type or a `TABLES` work area (`LIKE mara-matnr`, `LIKE TABLE OF
bapiret2`) becomes `TYPE`, and `LIKE` a parameter names its member; a start
value read from a system field (`DATA lv_prog TYPE progname VALUE sy-repid`)
is assigned after the declaration, in `load_of_program` for the program's own
data. `TABLES *dbtab` declares a second work area `star_dbtab`, which
`SELECT ... FROM *dbtab` reads `dbtab` into.
Renames apply to references only: a component (`ls-value`, `get( )-value`),
an attribute or method (`->value`, `=>value`), a field symbol, a table key or
constructor component (`itab[ name = ... ]`, `VALUE #( name = ... )`), a formal
parameter, a column, and a keyword spelled like the name keep their spelling.
This includes function modules without a compatibility adapter, `FREE`,
dynamic `CREATE DATA`, dynamic Open SQL, `PERFORM ... IN PROGRAM` (the short
form `PERFORM form(prog)`, which a class does not allow, is written so), and
`WRITE ... TO` with any formatting addition, `UNIT` and `CURRENCY` included,
which are all valid inside a method. A list `WRITE ... UNIT` hands the unit to
the writer in `write_format-unit`.
A table with a header line (`DATA ... WITH HEADER LINE`, `DATA BEGIN OF ...
OCCURS`, `RANGES`, a FORM's `TABLES p STRUCTURE s`) becomes a table of the same
name plus a work area `<name>_header`. Every statement that used the header
line, by naming the table where a work area goes or implicitly as in
`LOOP AT itab.`, `APPEND itab.`, `READ TABLE itab INDEX 1.` or `MODIFY itab.`,
uses the work area instead, so `LOOP AT itab.` becomes
`LOOP AT itab INTO itab_header.`; `itab[]` and the table operands of table
statements stay the table. Diagnostics are reserved for a statement a rule
exists for but cannot handle in that form (a `LOOP AT` without a target over a
table that has no header line or an untyped `TABLES` parameter, a dynamic
`PERFORM (name)`, an unproven field-symbol `ASSIGN`, unrepresented `WRITE`
formatting, `WRITE ... TO itab INDEX`) and for a statement abaplint cannot parse
(`GGCONV-E201`). They use operation-family codes instead of the broad
`GGCONV-E501` bucket, such as `E515` for unsafe field-symbol operations and
`E516` for other unsupported forms.

`CREATE OBJECT`, method-call statements, `CALL METHOD` (including dynamic
forms), and `SET HANDLER` are carried over as written. The only rewrite is for
report-local classes, which become generated helper classes: their names are
replaced by the helper's, creating one adds the `io_owner`/`io_session`
constructor arguments, and a static call to one is routed to the helper with
the same arguments.

When a sibling `.prog.xml` is available, its `TPOOL` is applied automatically:
selection text symbols resolve `TEXT-*` labels, while report-title entries
provide the default transaction heading. Explicit `textPool` input still
takes precedence. The same lookup is applied to
metadata-backed dynpro titles, headings, and pushbuttons.

Selection-screen field types and GUI status definitions can be supplied as
metadata when the classic repository does not carry those definitions in the
program source. Listbox entries are not copied into the generated class: as in
SAP, the host reads the fixed values of the field's domain at runtime from its
data element, so a `rollname` is all a listbox needs:

```js
selectionMetadata: {
  P_MODE: { dataType: { rollname: "ZMODE" } },
},
guiStatusMetadata: {
  LIST: { activeUcomm: ["PRI"], activePFKeys: [5] },
},
```

Reports containing supported `CALL SCREEN`, `CALL SELECTION-SCREEN`, `SUBMIT
... AND RETURN`, or `CALL TRANSACTION` forms expose
`zif_gg_resumable_v1`; the generated class contains deterministic continuation
cases. A suspension inside `IF`, `CASE` or `TRY` keeps every other branch in
the event; its continuation runs the rest of the suspending path only, with a
resumed `TRY` body still guarded by its handlers. A suspension inside a loop
resumes after the loop and is diagnosed with `GGCONV-W402`. `CALL TRANSACTION
... USING` is diagnosed, since the host does not replay batch input. Complex or
metadata-dependent transfers remain explicitly diagnosed in partial mode.

Module pools are accepted with explicit `dynproMetadata`, an
`resolveDynpro(metadataRequest)` callback, or report-owned abapGit metadata.
The exported `loadDynproMetadata({ filename })` helper reads the sibling
`.prog.xml` and every matching `.prog.screen_NNNN.abap` file. It supplies
screen geometry and attributes, field elements, flow logic, GUI statuses,
titlebars, subscreens, next-screen relationships, and text-pool entries;
source code is never used to invent dynpro controls. For REPORT sources the
same automatic load is retained as `reportIR.screenMetadata` for the screen
provider layer.

A flow-logic `MODULE` call needs a module of the program with that name and
direction: `OUTPUT` in `PROCESS BEFORE OUTPUT`, `INPUT` in the other phases.
SAP cannot process a screen whose flow logic calls a module the program lacks,
so for a screen the program shows that is `GGCONV-E518`. A report shows the
screens a `CALL SCREEN`, `SET SCREEN` or `LEAVE TO SCREEN` names, the
subscreens their flow logic calls and their next screens, in turn; a screen
number computed at runtime makes that every screen, as does a module pool,
which any dialog transaction may start at any screen. A screen the report
never shows, typically left over from a template, is dead: `GGCONV-W112`
names the missing module, and the call is left out of the generated flow
logic. `GGCONV-E517` is reserved for a module the program does define whose
generated method came out empty.

Development commands:

```text
cd converter
npm run build
npm run test:unit
npm run examples
npm run warnings
npm run transpile
npm run behavior
npm run test:gg-gui
npm test
```

Every command builds first. Full verification runs the unit tests, then the
example snapshots and the warning gate sequentially in one Node process. Unit tests
keep the Node test runner's process isolation. Generated-class and behavioral
validation share one lint/transpile build, then run their runtime probes in
separate processes. The standalone `transpile` and `behavior` commands still
build and check their respective fixtures. A failed generated validation keeps
its artifacts under `transpile-validation/` for inspection.

For local iteration, `npm test -- --skip transpile` or `--skip behavior` leaves
the other generated suite enabled. CI runs all suites without skips.

`test:gg-gui` clones `https://github.com/larshp/gg-gui` into the gitignored
`gg-gui-validation/` workspace (or reads `GG_GUI_REPOSITORY`), writes
`gg-gui-validation/abap_transpile.json` naming that checkout as the converter input folder,
converts every report that configuration selects with the safe partial
strategy, transpiles the same configuration and serves the
generated report classes, verifies every generated target/helper class has clean
transpiler output before marking it as an application-parity candidate, and
writes one browser screenshot per report plus an HTML index under
`gg-gui-validation/screenshots/`. It is intentionally separate
from the offline verification gate because it resolves an external repository.

The repository's `npm run web:build` also compiles the checked-in output of
the `test/examples` folders into the web preview, see
`test/web-converter-examples.mjs`, so each converted screen gets a screenshot
and appears in the preview deployment's visual diffs. Examples whose output
does not compile there are listed in that script with the reason.

`transpile` converts purpose-built programs and the regression fixtures under
`test/fixtures`, then lints and transpiles the generated classes. `behavior`
converts small programs, each written for one construct, and runs them through
`zcl_gg_host`, asserting the lines, messages and values they produce. The
repository's own example classes are covered outside the converter:
`node test/examples-drift.mjs` checks each `zcl_gg_ex_NNN` is the converter's
output, and the repository's lint and unit runs build them.
The converter also enforces configurable source byte/line and conversion-time
limits (`maxSourceBytes`, `maxSourceLines`, and `maxDurationMs`).
Known open boundaries remain explicit: parser-representable unsupported dynamic
WRITE operands are evaluated once before a guarded field-symbol fallback,
while parser-unrepresentable dynamic calls and unsafe field-symbol variants
retain diagnostics; supported lowered expressions remain inside their source
exception scope.
Top-level executable statements are assigned to their source event: an
explicit `LOAD-OF-PROGRAM` block is emitted to `load_of_program`, while
pre-event statements remain in `start_of_selection` as required by report
semantics.
Method-safe ordinary ABAP statements are preserved only through explicit
lowering rules. Field symbols with static bindings and
dynamic `WRITE` variable/offset name expressions are supported in their proven
subsets; dynamic function calls, unsafe field-symbol operations, and dynamic
database targets remain explicit diagnostics. Static Open SQL and ordinary internal-table loops
are also preserved when their targets are statically named (`itab[]` is the
table body, and the `INTO` work area may be a field symbol), and an
implicit-header-table loop gets the table's header-line work area as its target.
A field symbol declared in a FORM is emitted with the FORM's method when the
FORM binds it statically: `ASSIGN`, or `ASSIGNING` in `LOOP AT`, `READ TABLE`,
`APPEND`, `INSERT` or `COLLECT`. A report's global field symbol, of any type a
method accepts (generic ones such as `TYPE any`, `TYPE data` or `TYPE STANDARD
TABLE` included), is declared in each generated method that uses it. Where a
method uses it before binding it, so relies on a binding another FORM, event or
local-class method made, the class keeps that binding in a `REF TO data`
attribute: each binding statement stores it, `UNASSIGN` clears it, and the
method takes it over at its start and after a call that may have changed it,
keeping `sy-subrc`. Every binding must be static for that; a field symbol also
bound through a dynamic `ASSIGN` keeps `GGCONV-E515`.
The generated class is parsed with the project's `abaplint.jsonc`, but at
release 7.40 SP08 at least, the release the scaffold's own sources need; the
report itself is still parsed with the configured release. `GGCONV-E202` names
the generated file, line, method and the rejected statement.
Composite fixtures under
`converter/test/fixtures/` cover nested includes, reusable FORM routines,
selection state, and seeded SQLite database behavior.

Output compatibility follows the converter version in generated headers:
patch releases keep the manifest and scaffold operation contract stable while
fixing diagnostics or incorrect lowering; minor releases may add supported
constructs and fields; a major release is required for incompatible manifest,
diagnostic, or scaffold-interface changes.
