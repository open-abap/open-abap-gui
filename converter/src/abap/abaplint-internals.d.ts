// abaplint's bundled typings cover its public API. The converter also runs
// the lexer on its own; this declares the part of it it uses.

declare module "@abaplint/core/build/src/abap/1_lexer/lexer.js" {
  import type { IFile, Token } from "@abaplint/core";

  export class Lexer {
    run(file: IFile): { file: IFile; tokens: Token[] };
  }
}
