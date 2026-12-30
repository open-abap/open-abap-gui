import {expect, gridMenu, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const toolbar = (page) => page.getByRole("toolbar", {name: "ALV toolbar"});
const labels = (page) => toolbar(page).getByRole("button").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")));
const menu = async (page, name) => {
  await toolbar(page).getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
  return toolbar(page).getByRole("menuitem").allTextContents();
};

test("ZCL_GG_EX_242 — functions offered one by one", async ({page, host}) => {
  await openExample(page, host, 242);
  await submit(page, "Total functions");
  await expect(state(page)).toHaveText("Totals: 7");
  expect(await labels(page)).toEqual(["Total", "Subtotals"]);
  expect(await menu(page, "Total")).toEqual(["Total", "Mean Value", "Minimum", "Maximum"]);
  await submit(page, "Export functions");
  await expect(state(page)).toHaveText("Exports: 7");
  expect(await menu(page, "Export")).toEqual(["Spreadsheet", "HTML download"]);
  await submit(page, "Layout functions");
  await expect(state(page)).toHaveText("Layouts: 3");
  expect(await menu(page, "Layout")).toEqual(["Choose Layout...", "Save Layout...", "Manage Layouts..."]);
  await submit(page, "View functions");
  await expect(state(page)).toHaveText("Views: 5");
  expect(await menu(page, "Views")).toEqual(["List Output", "Grid"]);
  await submit(page, "Search functions");
  await expect(state(page)).toHaveText("Searches: 5");
  expect(await labels(page)).toEqual(["Sort in descending order", "Find", "Find next", "Filter"]);
  await submit(page, "Analysis functions");
  await expect(state(page)).toHaveText("Analysis: 3");
  expect(await labels(page)).toEqual(["Details"]);
});

test("ZCL_GG_EX_242 — the user chooses the level of the totals", async ({page, host}) => {
  await openExample(page, host, 242);
  const rows = page.locator("tr.gg-grid-row");
  const levels = page.locator("tr.gg-grid-subtotal");
  const dialog = page.getByRole("dialog", {name: "Determine drilldown totals level"});
  await submit(page, "Two levels");
  await expect(rows).toHaveCount(5);
  await expect(levels).toHaveCount(6);
  await gridMenu(page, "Subtotals", "Drilldown Total Level");
  await expect(dialog.locator("tbody tr")).toHaveText([/0\s*Non-total lines/, /1\s*Store/, /2\s*Plant/]);
  await dialog.getByRole("radio", {name: "Store"}).check();
  await dialog.getByRole("button", {name: "Apply"}).click();
  await expect(dialog).toHaveCount(0);
  await expect(rows).toHaveCount(0);
  await expect(levels).toHaveCount(6);
  await gridMenu(page, "Subtotals", "Drilldown Total Level");
  await dialog.getByRole("radio", {name: "Plant"}).check();
  await dialog.getByRole("button", {name: "Apply"}).click();
  await expect(levels).toHaveCount(2);
  await expect(levels.locator('td[data-fieldname="QUANTITY"]')).toHaveText(["182", "907"]);
  await gridMenu(page, "Subtotals", "Drilldown Total Level");
  await dialog.getByRole("button", {name: "Apply"}).click();
  await expect(rows).toHaveCount(5);
});

test("ZCL_GG_EX_242 — an own function is an object", async ({page, host}) => {
  await openExample(page, host, 242);
  await submit(page, "Own object");
  await expect(state(page)).toHaveText(/^Functions: 2; ZORDER ICON_ORDER at \d, visible X, enabled X$/);
  await expect(toolbar(page).getByRole("button").first()).toHaveText("Reorder");
  await submit(page, "Own object");
  await expect(state(page)).toHaveText("The function is there already");
});
