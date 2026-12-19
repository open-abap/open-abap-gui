import type { Metadata, ReportIR } from "../types.js";

/** A MODULE call in a screen's flow logic that the program does not define. */
export interface UndefinedFlowModule {
  screen: string;
  phase: "pbo" | "pai" | "pov" | "poh";
  name: string;
  direction: "OUTPUT" | "INPUT";
  /** Whether the program can show the screen at all, see reachableScreens. */
  reachable: boolean;
}

const SCREEN_STATEMENTS = new Set(["CallScreen", "SetScreen", "LeaveToScreen"]);

function screenNumber(value: unknown): string {
  return String(value ?? "").padStart(4, "0");
}

/** The screen metadata of a report or module pool. */
export function screenMetadataOf(ir: ReportIR): Metadata | undefined {
  return ir.programKind === "module-pool" ? ir.dynproMetadata : ir.screenMetadata;
}

/**
 * The screens the program can show: those a CALL SCREEN, SET SCREEN or LEAVE
 * TO SCREEN names, the subscreens their flow logic calls, and their static
 * next screens, in turn. Every screen, where that cannot be decided: a screen
 * number computed at runtime, or a module pool, which any dialog transaction
 * may start at any of its screens.
 */
export function reachableScreens(ir: ReportIR, metadata: Metadata): Set<string> {
  const flows: Metadata[] = metadata.flowLogic ?? [];
  const all = new Set([
    ...flows.map((flow) => screenNumber(flow.screen)),
    ...(metadata.screens ?? []).map((screen: Metadata) => screenNumber(screen.number)),
  ]);
  if (ir.programKind === "module-pool") return all;
  const reached = new Set<string>();
  for (const statement of ir.statements ?? []) {
    if (!SCREEN_STATEMENTS.has(statement.kind)) continue;
    const literal = /\bSCREEN\s+('?)(\d{1,4})\1(?=[\s.]|$)/i.exec(statement.text);
    if (!literal) return all;
    reached.add(screenNumber(literal[2]));
  }
  const next = new Map<string, string>((metadata.screens ?? [])
    .filter((screen: Metadata) => screen.nextScreen !== undefined && screen.nextScreen !== "")
    .map((screen: Metadata) => [screenNumber(screen.number), screenNumber(screen.nextScreen)]));
  const flowOf = new Map(flows.map((flow) => [screenNumber(flow.screen), flow]));
  const pending = [...reached];
  while (pending.length) {
    const screen = pending.pop()!;
    const targets = [next.get(screen)];
    for (const step of flowOf.get(screen)?.steps ?? []) {
      if (step.kind !== "subscreen") continue;
      if (step.screenField) return all;
      targets.push(step.screen === undefined ? undefined : screenNumber(step.screen));
    }
    for (const target of targets) {
      if (target === undefined || target === "0000" || reached.has(target)) continue;
      reached.add(target);
      pending.push(target);
    }
  }
  return reached;
}

/**
 * The MODULE calls in the flow logic that name no module the program defines
 * for their direction: OUTPUT in PROCESS BEFORE OUTPUT, INPUT elsewhere.
 * SAP cannot process such a screen either; one the program never shows is
 * dead, and the converter drops the call.
 */
export function undefinedFlowModules(ir: ReportIR): UndefinedFlowModule[] {
  const metadata = screenMetadataOf(ir);
  if (!metadata) return [];
  const defined = (direction: string) => new Set((ir.modules ?? [])
    .filter((module) => module.direction === direction)
    .map((module) => module.name.toUpperCase()));
  const output = defined("OUTPUT");
  const input = defined("INPUT");
  let reachable: Set<string> | undefined;
  const found: UndefinedFlowModule[] = [];
  for (const flow of metadata.flowLogic ?? []) {
    const screen = screenNumber(flow.screen);
    const calls: [UndefinedFlowModule["phase"], Metadata[]][] = [
      ["pbo", flow.pbo ?? []],
      ["pai", flow.pai ?? []],
      ["pov", flow.pov?.modules ?? []],
      ["poh", flow.poh?.modules ?? []],
    ];
    for (const [phase, entries] of calls) {
      const direction = phase === "pbo" ? "OUTPUT" : "INPUT";
      for (const entry of entries) {
        const name = String(entry?.name ?? entry).toUpperCase();
        if ((direction === "OUTPUT" ? output : input).has(name)) continue;
        if (found.some((item) => item.screen === screen && item.phase === phase && item.name === name)) continue;
        reachable ??= reachableScreens(ir, metadata);
        found.push({ screen, phase, name, direction, reachable: reachable.has(screen) });
      }
    }
  }
  return found;
}

/** Whether the converter drops this flow-logic MODULE call, see undefinedFlowModules. */
export function dropsFlowModule(dropped: UndefinedFlowModule[], screen: unknown, phase: string | undefined, name: unknown): boolean {
  const number = screenNumber(screen);
  const upper = String(name ?? "").toUpperCase();
  return dropped.some((item) => !item.reachable && item.screen === number && item.phase === phase && item.name === upper);
}
