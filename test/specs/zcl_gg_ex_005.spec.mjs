import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_005 — renders FORMAT attributes per fragment`, async ({page, host}) => {
  await openExample(page, host, 5);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-color-key.gg-intensified")).toHaveText("key column");
  await expect(page.locator(".gg-color-background")).toHaveText("plain");
  await expect(page.locator(".gg-list-fragment")).toHaveCount(2);
  // The color is the background, as in SAP GUI; the text stays black.
  const key = page.locator(".gg-list-fragment").first();
  await expect(key).toHaveCSS("background-color", "rgb(162, 195, 234)");
  await expect(key).toHaveCSS("color", "rgb(0, 0, 0)");
  await expect(key).toHaveCSS("text-decoration-line", "none");
});
