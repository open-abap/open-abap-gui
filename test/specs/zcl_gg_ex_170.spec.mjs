import {test, expect, openExample, submit} from "../fixtures.mjs";

test("ZCL_GG_EX_170 — the submitted report shows its list at once, Back returns to the caller", async ({page, host}) => {
  await openExample(page, host, 170);
  await expect(page.locator(".gg-list-line").first()).toBeVisible();
  await expect(page.locator(".gg-list-line").filter({hasText: /^back$/})).toHaveCount(0);
  await submit(page, "Back");
  await expect(page.locator(".gg-list-line")).toHaveText(["back"]);
});
