import {test, expect, openExample, submit, expectPageKind, expectWorkbench} from "../fixtures.mjs";

test(`ZCL_GG_EX_033 — reports a block validation error and retries`, async ({page, host}) => {
  await openExample(page, host, 33);
  // The block check belongs to PAI, so it only runs once Execute is pressed.
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("alert")).toHaveCount(0);
  await submit(page);
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("alert")).toContainText("fill one of the two");
  await page.locator('[name="P_A"]').fill("A");
  await submit(page);
  // Without output the report returns to its selection screen.
  await expectPageKind(page, "SELECTION");
  await expect(page.locator('[name="P_A"]')).toHaveValue("A");
  await expect(page.getByRole("alert")).toHaveCount(0);
  await submit(page, "Back");
  await expectWorkbench(page);
});
