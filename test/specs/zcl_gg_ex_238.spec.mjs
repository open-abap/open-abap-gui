import {expect, gridMenu, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const grid = (page) => page.locator('[data-control-kind="ALV_GRID"]');
const stock = (page) => grid(page).locator('tbody td[data-fieldname="STOCK"]');

async function sortByStock(page) {
  await grid(page).locator('th[data-fieldname="STOCK"]').click();
  await grid(page).getByRole("button", {name: "Sort in ascending order"}).click();
}

test("ZCL_GG_EX_238 — the user's sort is in the object model and survives a refresh", async ({page, host}) => {
  await openExample(page, host, 238);
  await sortByStock(page);
  await expect(stock(page)).toHaveText(["3", "12", "40"]);
  await submit(page, "Read sorts");
  await expect(state(page)).toHaveText("1 sort(s) STOCK 1");
  await submit(page, "Refresh");
  await expect(stock(page)).toHaveText(["3", "12", "40"]);
});

test("ZCL_GG_EX_238 — layouts are saved, read, used at the start and deleted", async ({page, host}) => {
  await openExample(page, host, 238);
  await submit(page, "Allow layouts");
  await expect(state(page)).toHaveText("Key MAIN, restriction 3");
  await submit(page, "Delete saved");
  await sortByStock(page);
  await gridMenu(page, "Layout", "Save Layout...");
  const save = page.getByRole("dialog", {name: "Save as..."});
  await save.getByLabel("Layout", {exact: true}).fill("/STOCK");
  await save.getByLabel("Name:").fill("By stock");
  await save.getByRole("button", {name: "Continue"}).click();
  await page.waitForLoadState("load");
  await submit(page, "Show saved");
  await expect(state(page)).toHaveText("/STOCK By stock; default:");
  await submit(page, "Current");
  await expect(state(page)).toHaveText("Current layout: /STOCK By stock");
  await submit(page, "Start again");
  await expect(state(page)).toHaveText("Starts with /STOCK, default off");
  await expect(stock(page).filter({visible: true})).toHaveText(["3", "12", "40"]);
  await submit(page, "Delete saved");
  await expect(state(page)).toHaveText("0 layout(s) left");
});

test("ZCL_GG_EX_238 — restrictions and print settings", async ({page, host}) => {
  await openExample(page, host, 238);
  await submit(page, "Allow layouts");
  await submit(page, "Own only");
  await expect(state(page)).toHaveText(/^Restriction 2, /);
  await submit(page, "Print settings");
  await expect(state(page)).toHaveText("Optimized: X, cover: X, selections: X, print only: no");
});
