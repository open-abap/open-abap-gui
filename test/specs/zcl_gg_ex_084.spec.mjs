import {test, expect, openExample, submit, dispatch, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_084 — opaque row tokens restore independent hidden values", async ({page, host}) => {
  await openExample(page, host, 84);
  await expect(page.locator("[data-action-token]")).toHaveCount(2);
  await expect(page.locator("[data-action-token]").nth(0)).not.toHaveAttribute("data-action-token", await page.locator("[data-action-token]").nth(1).getAttribute("data-action-token"));
  await page.getByRole("button", {name: "Select line 2"}).dblclick();
  await expect(page.locator(".gg-list-line")).toHaveText(["selected bravo"]);
});
