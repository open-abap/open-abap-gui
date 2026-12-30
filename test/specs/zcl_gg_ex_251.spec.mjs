import {expect, openExample, test} from "../fixtures.mjs";

const grid = (page) => page.locator(".gg-alv");
const heading = (page) => grid(page).locator("thead th[data-fieldname]");
const column = (page, name) => grid(page).locator(`tr.gg-grid-row td[data-fieldname="${name}"]`);
const start = async (page, host, kind, excluding = false) => {
  await openExample(page, host, 251);
  await page.getByLabel(kind, {exact: true}).check();
  if (excluding) await page.getByLabel("Without sorting and file").check();
  await page.keyboard.press("F8");
  await expect(grid(page)).toBeVisible();
  await page.waitForLoadState("load");
};

test("ZCL_GG_EX_251 — field catalog, layout and sorting of the type pool", async ({page, host}) => {
  await start(page, host, "Types of the pool SLIS");
  await expect(grid(page)).toContainText("Stock by plant");
  await expect(heading(page)).toHaveText(["Plant", "Material", "Quantity", "Price"]);
  await expect(column(page, "MATERIAL")).toHaveText(["Pump", "Valve", "Hose"]);
  await expect(column(page, "PRICE").first()).toHaveCSS("text-align", "center");
  await expect(grid(page).locator('tr.gg-grid-row[data-lvc-color="C610"]')).toContainText("Hose");
  // Subtotals per plant and the total of all.
  await expect(grid(page).locator(".gg-grid-subtotal td[data-fieldname=QUANTITY]")).toHaveText(["152", "30"]);
  await expect(grid(page).locator("tfoot td[data-fieldname=QUANTITY]")).toHaveText("182");
  // The list is live: its functions are in the toolbar and the menus.
  await heading(page).filter({hasText: "Price"}).click();
  await page.getByRole("button", {name: "Sort in descending order"}).click();
  await expect(column(page, "MATERIAL")).toHaveText(["Pump", "Hose", "Valve"]);
  await expect(page.getByRole("menuitem", {name: "Settings"})).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.getByLabel("Types of the pool SLIS", {exact: true})).toBeVisible();
});

test("ZCL_GG_EX_251 — excluded functions, the grid types and the table's own type", async ({page, host}) => {
  await start(page, host, "Types of the pool SLIS", true);
  await expect(page.getByRole("button", {name: "Set Filter"}).first()).toBeVisible();
  await expect(page.getByRole("button", {name: /Sort in/})).toHaveCount(0);
  await expect(page.getByRole("button", {name: /Local File/})).toHaveCount(0);
  await start(page, host, "Types of the grid control");
  await expect(grid(page)).toContainText("Stock to correct");
  await expect(heading(page)).toHaveText(["Material", "Quantity"]);
  await expect(column(page, "QUANTITY").locator("input:not([type=hidden])")).toHaveCount(3);
  await start(page, host, "Type of the output table");
  await expect(heading(page)).toHaveText(["PLANT", "MATERIAL", "QUANTITY", "PRICE", "COLOR", "INTERNAL"]);
});

test("ZCL_GG_EX_251 — mail, layout and information functions of the list", async ({page, host}) => {
  await start(page, host, "Types of the pool SLIS");
  await expect(page.getByRole("button", {name: "Choose Layout"})).toBeVisible();
  await expect(page.getByRole("button", {name: "Save Layout"})).toBeVisible();
  await expect(page.getByRole("button", {name: "Spreadsheet"}).first()).toBeVisible();

  await page.getByRole("button", {name: "Information", exact: true}).first().click();
  const information = page.getByRole("dialog", {name: "Information"});
  await expect(information.getByRole("row", {name: /Number of data records/})).toContainText("3");
  await expect(information.getByRole("row", {name: /Sorted in ascending order by/})).toContainText("Plant");
  await information.getByRole("button", {name: "Close"}).last().click();
  await expect(information).toHaveCount(0);

  const draft = page.waitForEvent("download");
  await page.getByRole("button", {name: "Mail Recipient"}).first().click();
  expect((await draft).suggestedFilename()).toBe("list.eml");
});
