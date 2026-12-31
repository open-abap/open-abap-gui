import {test, openEndedExample} from "../fixtures.mjs";

// LEAVE LIST-PROCESSING ends the list before it is shown.
test(`ZCL_GG_EX_050 — leaves list processing without a list`, async ({page, host}) => {
  await openEndedExample(page, host, 50);
});
