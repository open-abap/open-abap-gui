import { ABAPFile, ABAPObject, Config, MemoryFile, Registry, Unknown } from "@abaplint/core";
import type { Token } from "@abaplint/core";
import { Lexer } from "@abaplint/core/build/src/abap/1_lexer/lexer.js";

// Building the default config is costly, so all parsed sources share one.
let config: Config | undefined;

/**
 * A generated class that is parsed again after each edit of its source.
 *
 * Nearly all edits only move code: they break, indent and align lines.
 * Matching the statements is most of the cost of a parse, and its result
 * depends on the tokens but not on where they are. So the new source is only
 * lexed, and when that gives the same tokens, the syntax tree is kept and its
 * tokens get their new positions. Any other edit is parsed in full.
 */
export class ParsedSource {
  public readonly registry = new Registry(config ??= Config.getDefault());
  private parsed!: ABAPFile;
  private movable!: boolean;

  public constructor(private readonly filename: string, source: string) {
    this.registry.addFile(new MemoryFile(filename, source));
    this.parse();
  }

  /** For its name and definitions; its files have the positions of the last full parse. */
  public get object(): ABAPObject {
    return this.registry.getFirstObject() as ABAPObject;
  }

  public get file(): ABAPFile {
    return this.parsed;
  }

  public get source(): string {
    return this.parsed.getRaw();
  }

  public update(source: string): void {
    if (source === this.source || this.move(source)) return;
    this.registry.updateFile(new MemoryFile(this.filename, source));
    this.parse();
  }

  private parse(): void {
    this.registry.parse();
    this.parsed = this.object.getABAPFiles()[0];
    // The parser splits an unknown statement at its line breaks, and a macro
    // or a chain can hold tokens the lexer did not return.
    const tokens = new Set<Token>(this.parsed.getTokens());
    this.movable = this.parsed.getStatements().every((statement) => !(statement.get() instanceof Unknown)
      && [...statement.getTokens(), ...statement.getPragmas(), statement.getColon()]
        .every((token) => token === undefined || tokens.has(token)));
  }

  private move(source: string): boolean {
    if (!this.movable) return false;
    const file = new MemoryFile(this.filename, source);
    const from = this.parsed.getTokens();
    const to = new Lexer().run(file).tokens;
    // The class of a token tells whether it has whitespace around it.
    if (from.length !== to.length
      || from.some((token, index) => token.constructor !== to[index].constructor || token.getStr() !== to[index].getStr())) return false;
    for (const [index, token] of from.entries()) {
      // abaplint declares them read-only; a token is its own start position.
      const position = token as unknown as { row: number; col: number };
      position.row = to[index].getRow();
      position.col = to[index].getCol();
    }
    this.parsed = new ABAPFile(file, from, this.parsed.getStatements(), this.parsed.getStructure(), this.parsed.getInfo());
    return true;
  }
}
