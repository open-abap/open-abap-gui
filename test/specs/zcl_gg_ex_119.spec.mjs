import {test, expect, openExample, submit} from "../fixtures.mjs";

test("ZCL_GG_EX_119 — splits an editor and a viewer with an easy splitter", async ({page, host}) => {
  await openExample(page, host, 119);
  await expect(page.locator("textarea")).toHaveValue("Easy splitter content");
  await expect(page.frameLocator('iframe[title="HTML viewer"]').locator("body")).toContainText("Easy splitter viewer");
  await submit(page, "Move sash");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Sash at 70 %");
});

test("ZCL_GG_EX_119 — orientation_horizontal puts the panes side by side", async ({page, host}) => {
  await openExample(page, host, 119);
  const editor = await page.locator("textarea").boundingBox();
  const viewer = await page.locator('iframe[title="HTML viewer"]').boundingBox();
  expect(viewer.x).toBeGreaterThanOrEqual(editor.x + editor.width);
  expect(viewer.y).toBeLessThan(editor.y + editor.height);
});
