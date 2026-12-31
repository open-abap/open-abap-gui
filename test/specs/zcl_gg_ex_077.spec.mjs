import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_077 - executes distinct selection function keys", async ({page, host}) => {
  await openExample(page, host, 77);
  await page.locator('[name="P_REQ"]').fill("ok");
  // Function keys are in the application toolbar, not on the screen.
  await page.getByRole("toolbar", {name: "Application GUI status"}).getByRole("button", {name: "Beta action"}).click();
  await page.waitForLoadState("load");
  await expect(page.locator('[name="P_ACT"]')).toHaveValue("beta");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("BETA");
});
