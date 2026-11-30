import {test, openEndedExample} from "../fixtures.mjs";

// Without a basic list there is no line to select, and the program ends at
// once (decision 15).
test(`ZCL_GG_EX_047 — no basic list, the program has ended`, async ({page, host}) => {
  await openEndedExample(page, host, 47);
});
