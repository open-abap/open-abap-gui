import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_028 — executes selection-screen output mutation`, async ({page, host}) => {
  await openExample(page, host, 28);
  await expectPageKind(page, "SELECTION");
  // The invisible field takes hidden input, and its label goes with it.
  await expect(page.locator('[name="P_B"]')).toHaveAttribute("type", "password");
  await expect(page.locator("label", {hasText: /^B$/})).toBeHidden();
  await expect(page.locator("label", {hasText: /^A$/})).toBeVisible();
  await submit(page);
  // Without output the report returns to its selection screen.
  await expectPageKind(page, "SELECTION");
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});
