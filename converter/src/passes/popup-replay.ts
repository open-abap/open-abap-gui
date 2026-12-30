import { Expressions } from "@abaplint/core";
import { statementAst } from "../abap/ast.js";
import { performedForm } from "../abap/statements.js";
import { LOOP_BLOCKS } from "./blocks.js";
import { enclosingBlocks, isPopupStatement, isReplayedStatement, resumeTail } from "./lower-continuations.js";
import type { ReportIR, Routine, Statement } from "../types.js";

function performedForms(statement: Statement): string[] {
  if (statement.kind !== "Perform" || !statementAst(statement.text)?.find(Expressions.FormName)) return [];
  const form = performedForm(statement.text);
  return [...(form ? [form] : []), ...(statement.resolvedPerformNames ?? [])].map((name) => name.toUpperCase());
}

// Whether the block runs on after the statement: with the statements behind it
// or with the next pass of a loop around it.
function goesOn(statements: Statement[], index: number): boolean {
  if (enclosingBlocks(statements, index).some((block) => LOOP_BLOCKS.has(block.kind))) return true;
  const next = resumeTail(statements, index).find((statement) => statement.kind !== "Comment");
  return next !== undefined && next.kind !== "Return";
}

/**
 * Marks the popups no resume point can go on from. It runs the rest of the
 * block with the popup and nothing else, so it knows neither the parameters of
 * a FORM, nor what follows the PERFORM in its caller, nor the next pass of a
 * loop. The host runs the step again for these, see isReplayedStatement.
 */
export function markReplayedPopups(ir: ReportIR): void {
  const routines = new Map((ir.routines ?? []).map((routine): [string, Routine] => [routine.name.toUpperCase(), routine]));
  const blocks = [...(ir.eventBlocks ?? []), ...(ir.modules ?? []), ...routines.values()].map((block) => block.statements ?? []);
  const pending = [...routines.values()].filter((routine) => routine.parameters?.length).map((routine) => routine.name.toUpperCase());
  for (const statement of ir.statements ?? []) {
    if (statement.localClassName) pending.push(...performedForms(statement));
  }
  for (const statements of blocks) {
    statements.forEach((statement, index) => {
      const forms = performedForms(statement);
      if (forms.length && goesOn(statements, index)) pending.push(...forms);
      if (isPopupStatement(statement) && enclosingBlocks(statements, index).some((block) => LOOP_BLOCKS.has(block.kind))) statement.replayed = true;
    });
  }
  // What a FORM performs is left the same way as the FORM itself.
  const seen = new Set<string>();
  while (pending.length) {
    const name = pending.pop()!;
    if (seen.has(name)) continue;
    seen.add(name);
    for (const statement of routines.get(name)?.statements ?? []) {
      if (isPopupStatement(statement)) statement.replayed = true;
      pending.push(...performedForms(statement));
    }
  }
  // One step can show both kinds, and a step that began at a resume point does
  // not run again from its start: then all of them are run again.
  const popups = (ir.statements ?? []).filter((statement) => isPopupStatement(statement));
  if (popups.some((statement) => isReplayedStatement(statement))) popups.forEach((statement) => { statement.replayed = true; });
}
