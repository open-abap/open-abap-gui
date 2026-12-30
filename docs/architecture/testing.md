# Testing

`npm test` runs every layer:

| layer | command | checks |
| --- | --- | --- |
| lint | `npm run lint`, `npm run lint:framework` | abaplint; the framework without the examples |
| ABAP Unit | `npm run unit` | transpiled `*.testclasses.abap` |
| browser | `npm run test:html-browser` | Playwright specs in `test/specs/` against the express server |
| examples | `npm run test:examples` | committed example classes equal the converter's output |
| converter | `npm run test:converter` | the converter's own suites, see [converter/README.md](../../converter/README.md) |

The preview build (`npm run web:build`) also takes a screenshot of every screen
and diffs it against `main`.

## On a real SAP system

`npm run build:sap` writes `sap-build/`, a copy of `src/`, `framework/` and
`examples/` that installs next to SAP's own controls. The `rename` patterns in `abaplint.jsonc`
give the SAP-named objects customer names, together with every reference:

| in the repository | in the copy |
| --- | --- |
| `cl_gui_alv_grid`, `cx_salv_not_found`, `if_salv_c_bool_sap` | `zcl_gg_gui_alv_grid`, `zcx_gg_salv_not_found`, `zif_gg_salv_c_bool_sap` |
| DDIC such as `lvc_s_fcat` | `zgg_lvc_s_fcat` |

DDIC gets `zgg_` rather than `z_gg_`: SAP allows no underscore in the second or
third character of a table or structure name. Some class and interface names
would pass SAP's 30 characters with the `_gg_` prefix; the patterns give them
shortened names of their own, such as `zcl_gg_gui_easy_splitter_cont`.
The type pools, the function group and the tables `sscrfields`, `varid` and
`varit` are left out; the copy uses SAP's own. The tables keep their names
because examples declare `TABLES` work areas for them, which are named after the
table. `examples/integration/` and the SE16 unit test, which uses
`zcl_gg_db_helper` from it, are left out as well. The example reports
(`zgg_ex_*`) keep SAP's names and run on SAP's own controls; the classes
converted from them (`zcl_gg_ex_*`) use the copied controls, so the two can be
compared on the same system. The build fails if the renamed copy does not compile, or if a name
breaks SAP's naming rules (`allowed_object_naming`). CI runs it on every pull request, and on `main` it
also pushes the result to the builds repository.

`sap-build/` is an abapGit repository with everything under `src/`: `src/`
becomes `src/standard/`, `framework/` becomes `src/framework/`, `examples/`
becomes `src/examples/`, and every folder has a `package.devc.xml`. The
examples' screen flow logic (`*.prog.screen_NNNN.abap`) is copied as it is;
abapGit does not know that format. Folder
logic is `PREFIX`, so the subpackages are named after the root package and
never collide with SAP's own. Push it to a branch, pull it into a local package
such as `$GG_TEST`, and run ABAP Unit on the package. The SICF node
`/sap/zgg_gui/` sits in `framework/http/` next to its handler
`zcl_gg_http_handler`, so the build copies it to `src/framework/http/` with the
rest of the framework. The icon notices sit in
`assets/`, outside abapGit's starting folder.

`sap-build/abaplint.jsonc` holds the syntax checks from abaplint's on-premise
getting started configuration, against open-abap-core and this repository, and with only the
customer namespace as errors: run `npx abaplint` in `sap-build/` to check the
copy before installing it. This repository's `src/`, from `main`, is a dependency there and
stands in for SAP's own controls, DDIC and type pools, which the example
reports use.

Code: [test/build-sap.mjs](../../test/build-sap.mjs)
