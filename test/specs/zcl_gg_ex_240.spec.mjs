import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const cell = (page, index, name) => page.locator(`tr[data-row-index="${index}"] td[data-fieldname="${name}"]`);
const subtotals = (page, level, name) => page.locator(`tr[data-subtotal-level="${level}"] td[data-fieldname="${name}"]`);

test("ZCL_GG_EX_240 — subtotals on two levels", async ({page, host}) => {
  await openExample(page, host, 240);
  await submit(page, "Two levels");
  await expect(state(page)).toHaveText("Sort levels: 2");
  await expect(subtotals(page, 1, "REGION")).toHaveText(["North", "", "South"]);
  await expect(subtotals(page, 1, "QUANTITY")).toHaveText(["272", "", "256"]);
  await expect(subtotals(page, 2, "CITY")).toHaveText(["Aarhus", "Oslo", "Nice", "Rome"]);
  await expect(subtotals(page, 2, "QUANTITY")).toHaveText(["128", "144", "136", "120"]);
  // The inner subtotal has one mark, the outer two and the total three.
  await expect(subtotals(page, 2, "QUANTITY").first()).toHaveAttribute("data-gg-marks", "\u25aa");
  await expect(subtotals(page, 1, "QUANTITY").first()).toHaveAttribute("data-gg-marks", "\u25aa\u25aa");
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="QUANTITY"]').first()).toHaveAttribute("data-gg-marks", "\u25aa\u25aa\u25aa");
  await expect(page.locator('th[data-fieldname="REGION"]')).toHaveAttribute("aria-sort", "ascending");
  await expect(page.locator('th[data-fieldname="QUANTITY"]')).toHaveAttribute("data-gg-total", "sum");
});

test("ZCL_GG_EX_240 — a total has a line per currency", async ({page, host}) => {
  await openExample(page, host, 240);
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="AMOUNT"]')).toHaveText(["12,800.00", "25,600.00", "14,400.00"]);
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="CURRENCY"]')).toHaveText(["DKK", "EUR", "NOK"]);
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="QUANTITY"]')).toHaveText(["528", "", ""]);
  await submit(page, "Two levels");
  await expect(subtotals(page, 1, "AMOUNT")).toHaveText(["12,800.00", "14,400.00", "25,600.00"]);
});

test("ZCL_GG_EX_240 — a group closes and opens", async ({page, host}) => {
  await openExample(page, host, 240);
  await submit(page, "Two levels");
  const rows = page.locator("tr.gg-grid-row");
  await expect(rows).toHaveCount(32);
  await page.getByRole("button", {name: "Collapse Oslo"}).click();
  await expect(rows).toHaveCount(24);
  await page.getByRole("button", {name: "Collapse Aarhus"}).click();
  await page.getByRole("button", {name: "Expand Oslo"}).click();
  // The region shows in the first row that is left of its group.
  await expect(cell(page, 4, "REGION")).toHaveCSS("color", "rgb(17, 17, 17)");
  await expect(cell(page, 8, "REGION")).toHaveClass(/gg-alv-merged/);
  await page.getByRole("button", {name: "Expand Aarhus"}).click();
  await page.getByRole("button", {name: "Collapse Oslo"}).click();
  await expect(subtotals(page, 2, "QUANTITY")).toHaveText(["128", "144", "136", "120"]);
  await page.getByRole("button", {name: "Collapse South"}).click();
  await expect(rows).toHaveCount(8);
  await expect(subtotals(page, 2, "CITY")).toHaveText(["Aarhus", "Oslo"]);
  await page.getByRole("button", {name: "Expand Oslo"}).click();
  await expect(rows).toHaveCount(16);
  await submit(page, "Closed groups");
  await expect(rows).toHaveCount(0);
  await expect(subtotals(page, 1, "REGION").first()).toHaveText("South");
  await page.getByRole("button", {name: "Expand Rome"}).click();
  await expect(rows).toHaveCount(8);
});

test("ZCL_GG_EX_240 — the program reads the totals and words them", async ({page, host}) => {
  await openExample(page, host, 240);
  await submit(page, "Read totals");
  await expect(state(page)).toHaveText("All 528, groups 0");
  await submit(page, "Two levels");
  await submit(page, "Read totals");
  await expect(state(page)).toHaveText("All 528, North 272, South 256, cities 4, groups 6");
  await submit(page, "Own text");
  await expect(subtotals(page, 1, "REGION")).toHaveText(["Region North: 272", "", "Region South: 256"]);
  await expect(subtotals(page, 2, "CITY").first()).toHaveText("Aarhus");
});

test("ZCL_GG_EX_240 — list function codes and layouts", async ({page, host}) => {
  await openExample(page, host, 240);
  await submit(page, "List codes");
  await expect(state(page)).toHaveText("Not a grid function: ZORDER, sorted");
  await expect(page.locator('tr.gg-grid-row td[data-fieldname="ORDER"]').first()).toHaveText("32");
  await submit(page, "Save layout");
  await expect(state(page)).toHaveText("/START saved with 1 sorts, mode A, cancelled: ''");
  await submit(page, "Ask for layout");
  await expect(page.getByRole("dialog", {name: "Save as..."})).toBeVisible();
});

test("ZCL_GG_EX_240 — single cells", async ({page, host}) => {
  await openExample(page, host, 240);
  await submit(page, "Change cells");
  await expect(state(page)).toHaveText("Table: 1000, 2, 3");
  await expect(cell(page, 1, "QUANTITY")).toHaveText("1,000");
  await expect(cell(page, 2, "QUANTITY")).toHaveText("2,000");
  await expect(cell(page, 3, "QUANTITY")).toHaveText("3,000");
  await submit(page, "Check input");
  await expect(state(page)).toHaveText("Changed: row 3 QUANTITY 3000, valid: X, table: 2, 3000");
  await expect(cell(page, 2, "QUANTITY")).toHaveText("2");
  await submit(page, "Mark cells");
  await expect(state(page)).toHaveText("CITY and AMOUNT, columns 2 and 5");
  await expect(cell(page, 1, "CITY")).toHaveClass(/gg-state-selected/);
  await expect(cell(page, 2, "AMOUNT")).toHaveClass(/gg-state-selected/);
  await submit(page, "External value");
  await expect(state(page)).toHaveText("1,234.6- of type P");
});

test("ZCL_GG_EX_240 — scroll position, marked text and frame", async ({page, host}) => {
  await openExample(page, host, 240);
  const area = page.locator(".gg-alv-grid-area");
  await submit(page, "Scroll");
  await expect.poll(() => area.evaluate((node) => node.scrollTop)).toBeGreaterThan(200);
  await submit(page, "Where am I");
  await expect(state(page)).toHaveText("First row 20, column ''");
  await expect.poll(() => area.evaluate((node) => node.scrollTop)).toBeGreaterThan(200);
  await area.evaluate((node) => { node.scrollTop = 0; });
  await submit(page, "Mark text");
  await expect.poll(() => page.evaluate(() => window.getSelection().toString().trim())).toBe("Aarhus");
  await submit(page, "Frame");
  expect(await page.evaluate(() => window.getSelection().toString())).toBe("");
  await expect(page.locator(".gg-alv")).toHaveCSS("border-top-style", "inset");
});
