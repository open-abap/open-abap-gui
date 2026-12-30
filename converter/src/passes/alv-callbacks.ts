import { Expressions } from "@abaplint/core";
import { statementAst } from "../abap/ast.js";
import { functionModule, performedForm, parameterValue } from "../abap/statements.js";
import { isGenericParameterType, methodParameterType } from "./collect-routines.js";
import { isPopupStatement } from "./lower-continuations.js";
import type { AlvCallbacks, ReportIR, Routine, RoutineParameter } from "../types.js";

const LISTS = new Set(["REUSE_ALV_GRID_DISPLAY", "REUSE_ALV_GRID_DISPLAY_LVC", "REUSE_ALV_LIST_DISPLAY"]);
const CALLBACK_PARAMETERS = ["i_callback_user_command", "i_callback_pf_status_set", "i_callback_top_of_page",
  "i_callback_html_top_of_page", "i_callback_html_end_of_list", "it_events"];
// What REUSE_ALV_EVENTS_GET returns; a program commonly names its routines
// after the events, FORM = NAME.
const EVENTS = ["USER_COMMAND", "PF_STATUS_SET", "TOP_OF_PAGE", "TOP_OF_LIST", "END_OF_LIST"];

// The names a program writes as text: 'TOP_OF_PAGE', or the constant of the
// type pool for it, SLIS_EV_TOP_OF_PAGE.
function namesInText(text: string): string[] {
  return [...text.matchAll(/['`]([A-Z][A-Z0-9_]*)\s*['`]|\bSLIS_EV_([A-Z0-9_]+)\b/gi)].map((match) => (match[1] ?? match[2]).toUpperCase());
}

// Whether a parameter has the type, or none that rules it out.
function isTyped(parameter: RoutineParameter, type: RegExp): boolean {
  return type.test(parameter.typing) || isGenericParameterType(methodParameterType(parameter));
}

/**
 * The FORM routines the function modules REUSE_ALV_* call by name for the
 * events of a list. The name is a parameter of the call or an entry of the
 * event table, so every FORM the program names in a text is one, when its
 * parameters are those of an event.
 */
export function collectAlvCallbacks(ir: ReportIR): AlvCallbacks | undefined {
  const statements = ir.statements ?? [];
  const calls = statements.filter((statement) => statement.kind === "CallFunction" && LISTS.has(functionModule(statement.text) ?? "")
    && CALLBACK_PARAMETERS.some((name) => parameterValue(statement.text, name) !== undefined));
  if (!calls.length) return undefined;
  const named = new Set(statements.flatMap((statement) => statement.kind === "Comment" ? [] : namesInText(statement.text)));
  if (statements.some((statement) => functionModule(statement.text) === "REUSE_ALV_EVENTS_GET")) EVENTS.forEach((name) => named.add(name));
  const result: AlvCallbacks = { userCommand: [], pfStatus: [], text: [], document: [] };
  for (const routine of ir.routines ?? []) {
    if (!named.has(routine.name.toUpperCase())) continue;
    const parameters = routine.parameters ?? [];
    if (parameters.some((parameter) => parameter.section === "TABLES")) continue;
    if (parameters.length === 0) result.text.push(routine.name);
    else if (parameters.length === 2 && isTyped(parameters[1], /SELFIELD/i)) result.userCommand.push(routine.name);
    else if (parameters.length === 1 && /CL_DD_DOCUMENT/i.test(parameters[0].typing)) result.document.push(routine.name);
    else if (parameters.length === 1 && isTyped(parameters[0], /EXTAB|TABLE/i)) result.pfStatus.push(routine.name);
  }
  if (!Object.values(result).some((names) => names.length)) return undefined;
  replayPopups(ir, [...result.userCommand]);
  return result;
}

// The list calls USER_COMMAND, so there is no place in the program to go on
// from when a popup in it, or in a FORM it performs, is answered: the host runs
// the step again and the popup returns the answer.
function replayPopups(ir: ReportIR, names: string[]): void {
  const routines = new Map((ir.routines ?? []).map((routine): [string, Routine] => [routine.name.toUpperCase(), routine]));
  const seen = new Set<string>();
  const pending = names.map((name) => name.toUpperCase());
  while (pending.length) {
    const name = pending.pop()!;
    if (seen.has(name)) continue;
    seen.add(name);
    for (const statement of routines.get(name)?.statements ?? []) {
      if (isPopupStatement(statement)) statement.replayed = true;
      if (statement.kind === "Perform" && statementAst(statement.text)?.find(Expressions.FormName)) {
        const form = performedForm(statement.text);
        if (form) pending.push(form.toUpperCase());
      }
    }
  }
}
