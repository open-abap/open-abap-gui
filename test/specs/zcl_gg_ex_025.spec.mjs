import {test, openEndedExample} from "../fixtures.mjs";

// A function key alone is no reason to show a selection screen, and nothing is
// written: the program ends at once.
test("ZCL_GG_EX_025 — a selection screen with only a function key is not shown", async ({page, host}) => {
  await openEndedExample(page, host, 25);
});
