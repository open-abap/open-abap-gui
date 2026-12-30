import {test, expect, openExample} from "../fixtures.mjs";

test("ZCL_GG_EX_211 — fields locked in OUTPUT look locked", async ({page, host}) => {
  await openExample(page, host, 211);
  const name = page.locator('[name="P_NAME"]');
  await expect(name).toHaveAttribute("readonly", "");
  await expect(name).toHaveCSS("background-color", "rgb(223, 235, 245)");
  await Promise.all([
    page.waitForNavigation({waitUntil: "load"}),
    page.locator('input[type="checkbox"][name="P_LOCK"]').uncheck(),
  ]);
  await expect(name).toBeEditable();
  // The first field has the focus, the second one shows the plain colour.
  await expect(page.locator('[name="P_CITY"]')).not.toHaveCSS("background-color", "rgb(223, 235, 245)");
});
