import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_023 — executes a positioned selection-line report`, async ({page, host}) => {
  await openExample(page, host, 23);
  await expectPageKind(page, "SELECTION");
  await submit(page);
  // Without output the report returns to its selection screen.
  await expectPageKind(page, "SELECTION");
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});
