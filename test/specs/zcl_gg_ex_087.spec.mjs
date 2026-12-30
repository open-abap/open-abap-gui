import {test, expect, openExample, submit, dispatch, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_087 — formats individual fragments", async ({page, host}) => {
  await openExample(page, host, 87);
  await expect(page.locator(".gg-color-heading.gg-intensified")).toHaveCount(1);
  await expect(page.locator(".gg-color-positive.gg-hotspot")).toHaveCount(1);
  await expect(page.locator(".gg-list-fragment.gg-color-negative.gg-inverse")).toHaveCount(1);
  await expect(page.locator(".gg-color-heading")).toHaveCSS("background-color", "rgb(166, 229, 244)");
  await expect(page.locator(".gg-color-positive.gg-hotspot")).toHaveCSS("background-color", "rgb(198, 249, 193)");
  // INVERSE colors the text and leaves the background.
  await expect(page.locator(".gg-list-fragment.gg-color-negative")).toHaveCSS("color", "rgb(181, 0, 4)");
  await expect(page.locator(".gg-list-fragment.gg-color-negative")).toHaveCSS("background-color", "rgba(0, 0, 0, 0)");
  await expect(page.locator('[title="Heading & <safe>"]')).toHaveCount(1);
});
