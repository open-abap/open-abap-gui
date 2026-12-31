import {test, expect, openExample, submit} from "../fixtures.mjs";

const out = (page, name) => page.locator(`#gg-dynpro-control-n-${name}`);

test("ZCL_GG_EX_110 — CALL SCREEN STARTING AT opens a modal dialog box", async ({page, host}) => {
  await openExample(page, host, 110);
  await submit(page, "Change name");
  const dialog = page.locator('[data-screen="0200"]');
  await expect(dialog).toHaveAttribute("data-modal", "true");
  await expect(page.getByRole("heading", {name: "Change name"})).toBeVisible();
  await page.locator('[name="GV_NEW_NAME"]').fill("Grace Hopper");
  await page.getByRole("button", {name: "Continue"}).click();
  await page.waitForLoadState("load");
  await expect(page.locator('[data-screen="0100"]')).toHaveCount(1);
  await expect(out(page, "GV_NAME")).toHaveText("GRACE HOPPER");
});

test("ZCL_GG_EX_110 — Cancel leaves the dialog without changes", async ({page, host}) => {
  await openExample(page, host, 110);
  await submit(page, "Change name");
  await page.locator('[name="GV_NEW_NAME"]').fill("Grace Hopper");
  await page.locator('[data-screen="0200"]').page().getByRole("button", {name: "Cancel"}).last().click();
  await page.waitForLoadState("load");
  await expect(out(page, "GV_NAME")).toHaveText("Ada Lovelace");
});

test("ZCL_GG_EX_110 — the dialog stands at column 10, line 5 and leaves the caller its title", async ({page, host}) => {
  await openExample(page, host, 110);
  const title = await page.locator(".wb-app-title").textContent();
  await submit(page, "Change name");
  const window = page.getByRole("dialog", {name: "Change name"});
  await expect(window).toHaveCSS("margin-left", "100px");
  await expect(window).toHaveCSS("margin-top", "130px");
  await expect(window.locator(".gg-dynpro")).toHaveCSS("width", "510px");
  await expect(window.locator(".gg-dynpro")).toHaveCSS("height", "104px");
  await page.getByRole("button", {name: "Continue"}).click();
  await page.waitForLoadState("load");
  await expect(page.locator(".gg-dynpro-window")).toHaveCount(0);
  await expect(page.locator(".wb-app-title")).toHaveText(title);
});
