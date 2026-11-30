import {test, openEndedExample} from "../fixtures.mjs";

// The selection screen is a named one and is never called, and nothing is
// written: the program ends at once (decision 15).
test(`ZCL_GG_EX_027 — a named selection screen nobody calls, the program has ended`, async ({page, host}) => {
  await openEndedExample(page, host, 27);
});
