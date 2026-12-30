import {test, expect, openExample, submit} from "../fixtures.mjs";

test("ZCL_GG_EX_192 — two popups before the first list", async ({page, host}) => {
  await openExample(page, host, 192);
  await expect(page.getByRole("dialog").filter({hasText: "First?"})).toBeVisible();
  await submit(page, "Yes");
  await expect(page.getByRole("dialog").filter({hasText: "Second?"})).toBeVisible();
  await submit(page, "Yes");
  await expect(page.locator(".gg-list-line")).toHaveText(["First: 1", /^\s*1$/]);
});
