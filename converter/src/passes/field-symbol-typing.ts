import { BasicTypes } from "@abaplint/core";
import type { AbstractType } from "@abaplint/core";

// Whether a data object fits the typing of a field symbol, as a static ASSIGN
// without CASTING requires. The rules follow abaplint's check_syntax, whose
// TypeUtils is not part of the public API of @abaplint/core. Every function
// answers false only for a known mismatch, so an incomplete type analysis
// never loses a target.

export interface FieldSymbolTyping {
  type: AbstractType;
  /** TYPE c, n, x or p without a length, which abaplint types with a default length. */
  genericLength: boolean;
}

interface Elementary {
  /** The built-in type, e.g. `c` or `decfloat16`. */
  kind: string;
  /** Length and decimals, or the size of an integer. */
  size: string;
  /** From the dictionary, whose decimal floating point types are read as p and UTCL as c. */
  dictionary: boolean;
}

// The built-in types that fit a generic elementary type.
const ELEMENTARY_GENERICS: [Function & { prototype: AbstractType }, string[]][] = [
  [BasicTypes.CGenericType, ["c"]],
  [BasicTypes.NGenericType, ["n"]],
  [BasicTypes.XGenericType, ["x"]],
  [BasicTypes.PGenericType, ["p"]],
  [BasicTypes.CSequenceType, ["c", "string"]],
  [BasicTypes.XSequenceType, ["x", "xstring"]],
  [BasicTypes.NumericGenericType, ["i", "int8", "p", "f", "decfloat16", "decfloat34"]],
];
const CHARACTER_LIKE = ["c", "n", "d", "t", "string"];

function elementary(type: AbstractType): Elementary | undefined {
  if (type.isGeneric()) return undefined;
  const dictionary = type.getDDICName() !== undefined || type.getDescription() !== undefined || type.getConversionExit() !== undefined;
  const known = (kind: string, size: string | number = ""): Elementary => ({ kind, size: String(size), dictionary });
  if (type instanceof BasicTypes.CharacterType) return known("c", type.getLength());
  if (type instanceof BasicTypes.NumericType) return known("n", type.getLength());
  if (type instanceof BasicTypes.HexType) return known("x", type.getLength());
  if (type instanceof BasicTypes.PackedType) return known("p", `${type.getLength()},${type.getDecimals()}`);
  if (type instanceof BasicTypes.IntegerType) return known("i", type.getBytes());
  if (type instanceof BasicTypes.Integer8Type) return known("int8");
  if (type instanceof BasicTypes.StringType) return known("string");
  if (type instanceof BasicTypes.XStringType) return known("xstring");
  if (type instanceof BasicTypes.DateType) return known("d");
  if (type instanceof BasicTypes.TimeType) return known("t");
  if (type instanceof BasicTypes.FloatType) return known("f");
  if (type instanceof BasicTypes.DecFloat16Type) return known("decfloat16");
  if (type instanceof BasicTypes.DecFloat34Type) return known("decfloat34");
  if (type instanceof BasicTypes.UTCLongType) return known("utclong");
  return undefined;
}

// Undefined for void, unknown, enumerated and generic elementary types.
function category(type: AbstractType): string | undefined {
  if (type instanceof BasicTypes.StructureType) return "structure";
  if (type instanceof BasicTypes.TableType) return "table";
  if (type instanceof BasicTypes.DataReference) return "data reference";
  if (type instanceof BasicTypes.ObjectReferenceType || type instanceof BasicTypes.GenericObjectReferenceType) return "object reference";
  return elementary(type) ? "elementary" : undefined;
}

function sameElementary(source: Elementary, target: Elementary, ignoreSize: boolean): boolean {
  if (source.kind === target.kind) return ignoreSize || source.size === target.size;
  const ambiguous = (one: Elementary, other: Elementary) => one.dictionary
    && ((one.kind === "p" && other.kind.startsWith("decfloat")) || (one.kind === "c" && other.kind === "utclong"));
  return ambiguous(source, target) || ambiguous(target, source);
}

function compatible(source: AbstractType, target: AbstractType, ignoreSize = false): boolean {
  const sourceCategory = category(source);
  const targetCategory = category(target);
  if (!sourceCategory || !targetCategory) return true;
  if (sourceCategory !== targetCategory) return false;
  if (source instanceof BasicTypes.StructureType && target instanceof BasicTypes.StructureType) {
    if ([source, target].some((type) => type.containsVoid() || type.containsUnknown())) return true;
    // The component names do not matter.
    const sources = source.getComponents();
    const targets = target.getComponents();
    if (sources.length !== targets.length) {
      // An included structure may be grouped differently on the two sides.
      return [...sources, ...targets].some((component) => component.type instanceof BasicTypes.StructureType);
    }
    return sources.every((component, index) => compatible(component.type, targets[index].type));
  }
  const sourceElementary = elementary(source);
  const targetElementary = elementary(target);
  return !sourceElementary || !targetElementary || sameElementary(sourceElementary, targetElementary, ignoreSize);
}

// A string component makes a structure deep.
function isFlatCharacterLike(type: AbstractType): boolean {
  if (type instanceof BasicTypes.StructureType) return type.getComponents().every((component) => isFlatCharacterLike(component.type));
  if (type instanceof BasicTypes.EnumType) return false;
  const kind = category(type);
  return !kind || (kind === "elementary" && ["c", "n", "d", "t"].includes(elementary(type)!.kind));
}

function fitsGeneric(source: AbstractType, kinds: string[] | undefined, structures: boolean): boolean {
  if (source instanceof BasicTypes.StructureType) return structures && isFlatCharacterLike(source);
  const kind = category(source);
  if (!kind) return true;
  return kind === "elementary" && (!kinds || kinds.includes(elementary(source)!.kind));
}

/**
 * False when the source is known not to fit a field symbol that is not typed
 * as a table. `genericLengthSource` marks a source that is itself a field
 * symbol without a fixed length.
 */
export function fitsFieldSymbol(source: AbstractType, fieldSymbol: FieldSymbolTyping, genericLengthSource = false): boolean {
  const target = fieldSymbol.type;
  if (fieldSymbol.genericLength) {
    const kind = elementary(target)?.kind;
    return fitsGeneric(source, kind ? [kind] : undefined, false);
  }
  for (const [generic, kinds] of ELEMENTARY_GENERICS) if (target instanceof generic) return fitsGeneric(source, kinds, false);
  if (target instanceof BasicTypes.CLikeType) return fitsGeneric(source, CHARACTER_LIKE, true);
  if (target instanceof BasicTypes.SimpleType) return fitsGeneric(source, undefined, true);
  return compatible(source, target, genericLengthSource);
}
