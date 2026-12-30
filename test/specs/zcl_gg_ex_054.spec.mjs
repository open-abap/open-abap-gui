import {test, expect, openEndedExample} from "../fixtures.mjs";

// ZGG_EX_020 has no variant STANDARD, so the SUBMIT ends the program.
test(`ZCL_GG_EX_054 — SUBMIT with a variant that does not exist ends the program`, async ({page, host}) => {
  await openEndedExample(page, host, 54);
  await expect(page.getByRole("alertdialog", {name: "Cancel"})).toContainText("Variant STANDARD of report ZGG_EX_020 does not exist");
});
