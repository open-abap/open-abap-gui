import {test, expect, openExample, submit, dispatch, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_086 — MODIFY LINE keeps both fragments and hidden row identity", async ({page, host}) => {
  await openExample(page, host, 86);
  await expect(page.locator(".gg-list-gap").first()).toHaveCSS("background-color", "rgb(204, 227, 227)");
  // Choose without a cursor in the list does nothing, with one it is F2.
  await page.getByRole("button", {name: "Choose", exact: true}).click();
  await expect(page.locator(".gg-state-selected")).toHaveCount(0);
  await page.locator(".gg-list-fragment").nth(2).click();
  await page.getByRole("button", {name: "Choose", exact: true}).click();
  await expect(page.locator(".gg-list-line").nth(1)).toHaveClass(/gg-state-selected/);
  await page.getByRole("button", {name: "Select line 1"}).dblclick();
  await expect(page.locator(".gg-list-line")).toHaveCount(2);
  await expect(page.locator(".gg-list-line").nth(0).locator(".gg-list-fragment")).toHaveCount(2);
  await expect(page.locator(".gg-list-line").nth(0)).toHaveClass(/gg-list-line/);
  await expect(page.locator("[data-action-token]")).toHaveCount(2);
});

test("ZCL_GG_EX_086 — MODIFY LINE writes the chosen line over the page heading", async ({page, host}) => {
  await openExample(page, host, 86);
  await page.getByRole("button", {name: "Select line 2"}).dblclick();
  await expect(page.locator(".gg-list-heading-line")).toHaveText([/Row two +fragment B/, /Row two +fragment B/]);
  await expect(page.locator(".gg-list-line")).toHaveText([/Row one +fragment A/, /Row two +fragment B/]);
});
