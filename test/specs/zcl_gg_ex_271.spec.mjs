import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const editor = (page) => page.locator(".gg-dynpro textarea").first();

test("ZCL_GG_EX_271 — the marked text goes to the clipboard and comes back", async ({page, host, context}) => {
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await openExample(page, host, 271);
  await submit(page, "Upper case");
  await expect(editor(page)).toHaveValue("first line\nSECOND LINE\nthird line");
  await editor(page).evaluate((area) => area.setSelectionRange(0, 5));
  await submit(page, "Copy selection");
  await expect(state(page)).toHaveText("1 marked, copy returned 0");
  await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toBe("first");
  await editor(page).evaluate((area) => area.setSelectionRange(23, 28));
  await submit(page, "Paste");
  const dialog = page.getByRole("dialog", {name: "Paste from clipboard"});
  await dialog.locator('[name="gg-popup-CONTENT"]').fill("first");
  await dialog.getByRole("button", {name: "Paste", exact: true}).last().click();
  await expect(state(page)).toHaveText("1 line pasted");
  await expect(editor(page)).toHaveValue("first line\nSECOND LINE\nfirst line");
});

test("ZCL_GG_EX_271 — a browser that refuses to copy asks for a click", async ({page, host}) => {
  await page.addInitScript(() => {
    let refused = false;
    navigator.clipboard.writeText = async (text) => {
      if (!refused) {
        refused = true;
        throw new Error("no user activation");
      }
      window.copied = text;
    };
  });
  await openExample(page, host, 271);
  await submit(page, "Copy selection");
  const dialog = page.getByRole("dialog", {name: "Copy to clipboard"});
  await dialog.getByRole("button", {name: "Copy to clipboard"}).click();
  expect(await page.evaluate(() => window.copied)).toContain("second line");
  await dialog.getByRole("button", {name: "Close"}).click();
  await expect(dialog).toHaveCount(0);
});

test("ZCL_GG_EX_271 — the browser says little about the computer", async ({page, host}) => {
  await openExample(page, host, 271);
  await submit(page, "Frontend");
  await expect(state(page)).toHaveText("Platform -1, nothing else is known");
  await submit(page, "Progress");
  await expect(state(page)).toHaveText("Three steps done");
});
