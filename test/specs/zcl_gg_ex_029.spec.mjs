import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_029 — executes selection-screen value mutation`, async ({page, host}) => {
  await openExample(page, host, 29);
  await expectPageKind(page, "SELECTION");
  // The OUTPUT event runs once for every time the screen is sent.
  await expect(page.locator('[name="P_CNT"]')).toHaveValue("1");
  await submit(page);
  // Without output the report returns to its selection screen.
  await expectPageKind(page, "SELECTION");
  await expect(page.locator('[name="P_CNT"]')).toHaveValue("2");
  await submit(page);
  await expect(page.locator('[name="P_CNT"]')).toHaveValue("3");
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});
