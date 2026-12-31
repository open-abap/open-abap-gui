import {test, expect, openExample, submit, dispatch, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_090 — preserves Unicode wide-list text and columns", async ({page, host}) => {
  await openExample(page, host, 90);
  await expect(page.locator(".gg-list")).toContainText("航空");
  await expect(page.locator(".gg-list")).toContainText("مرحبا");
  await expect(page.locator(".gg-list")).toContainText("logical column");
  // The East Asian characters take two columns each, so the end is cut off.
  await expect(page.locator(".gg-list")).toContainText("<wid ");
});
