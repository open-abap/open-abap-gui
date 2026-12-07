import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

// A frame without a title has no legend, so its top border runs unbroken; an
// empty legend would still cut a gap into it.
test("ZCL_GG_EX_217 — draws a frame without a title as a plain box", async ({page, host}) => {
  await openExample(page, host, 217);
  await expectPageKind(page, "SELECTION");
  const frames = page.locator("fieldset");
  await expect(frames).toHaveCount(2);
  await expect(frames.nth(0)).toBeVisible();
  await expect(frames.nth(0).locator("legend")).toHaveCount(0);
  await expect(frames.nth(0).locator('[name="P_PLANT"]')).toHaveValue("1000");
  await expect(frames.nth(1).locator("legend")).toHaveText("Storage");
  await expect(frames.nth(1).locator('[name="P_STORE"]')).toHaveValue("0001");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText(["1000", "0001"]);
});
