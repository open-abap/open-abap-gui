import {test, expect, openExample, submit, dispatch, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_088 — renders semantic icons, symbols, checkbox, and quickinfo", async ({page, host}) => {
  await openExample(page, host, 88);
  await expect(page.locator(".gg-list-fragment")).toHaveCount(3);
  await expect(page.locator(".gg-list-fragment use")).toHaveCount(1);
  await expect(page.getByRole("img", {name: "Symbol", exact: true})).toHaveText("\u229e");
  await expect(page.getByRole("checkbox")).toBeChecked();
  await expect(page.locator('[title="Icon & <safe>"]')).toHaveCount(1);
  await expect(page.locator('[title="Active"]')).toHaveCount(1);
});
