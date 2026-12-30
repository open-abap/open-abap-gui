import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const column = (page, name) => page.locator(`tr.gg-grid-row td[data-fieldname="${name}"]`);
const row = (page, index) => page.locator(`tr[data-row-index="${index}"]`);

test("ZCL_GG_EX_239 — sorts with subtotals", async ({page, host}) => {
  await openExample(page, host, 239);
  await submit(page, "Sort");
  await expect(state(page)).toHaveText("2 sorts, region 1, product 2");
  await expect(column(page, "PRODUCT")).toHaveText(["Valve", "Pump", "Pump", "Hose"]);
  await submit(page, "Totals");
  await expect(state(page)).toHaveText("2 totals");
  await submit(page, "Subtotals");
  await expect(state(page)).toHaveText("Subtotals: X");
  await expect(page.locator('tr.gg-grid-subtotal td[data-fieldname="QUANTITY"]')).toHaveText(["12", "10"]);
  await submit(page, "Swap sorts");
  await expect(state(page)).toHaveText("Product before region");
  await expect(column(page, "PRODUCT")).toHaveText(["Valve", "Pump", "Pump", "Hose"]);
  await expect(column(page, "REGION")).toHaveText(["North", "North", "South", "South"]);
  await submit(page, "Clear");
  await expect(state(page)).toHaveText("Filters: no, sorts: no, totals: no");
  await expect(column(page, "PRODUCT")).toHaveText(["Pump", "Valve", "Hose", "Pump"]);
});

test("ZCL_GG_EX_239 — a filter with several conditions", async ({page, host}) => {
  await openExample(page, host, 239);
  await submit(page, "Filter");
  await expect(state(page)).toHaveText("2 filters, quantity E LT 4");
  await expect(column(page, "PRODUCT")).toHaveText(["Pump", "Hose"]);
  await expect(column(page, "QUANTITY")).toHaveText(["4", "6"]);
});

test("ZCL_GG_EX_239 — totals, average and their place", async ({page, host}) => {
  await openExample(page, host, 239);
  const total = page.locator('tr.gg-grid-total td[data-fieldname="QUANTITY"]');
  await submit(page, "Totals");
  await expect(total).toHaveText("22");
  await submit(page, "Average");
  await expect(state(page)).toHaveText("Aggregation 4");
  await expect(total).toHaveText("6");
  await submit(page, "Totals first");
  await expect(page.locator("tbody tr").first()).toHaveClass(/gg-grid-total/);
  await submit(page, "Lock quantity");
  await expect(state(page)).toHaveText("No total of the quantity is allowed");
  await expect(total).toHaveText("");
});

test("ZCL_GG_EX_239 — the look of the list", async ({page, host}) => {
  await openExample(page, host, 239);
  await expect(page.getByRole("heading", {name: "Sales"})).toHaveCSS("font-size", "20px");
  await submit(page, "No lines");
  await expect(state(page)).toHaveText("Merged: no, striped: X");
  await expect(page.locator("table.gg-alv-no-hlines.gg-alv-no-vlines")).toBeVisible();
  await expect(page.getByRole("heading", {name: "Sales"})).toHaveCSS("font-size", "13px");
  const before = (await page.locator("table.gg-alv-no-hlines").boundingBox()).width;
  await submit(page, "Full width");
  expect((await page.locator("table.gg-alv-no-hlines").boundingBox()).width).toBeGreaterThan(before);
});

test("ZCL_GG_EX_239 — a click marks rows as the selection mode says", async ({page, host}) => {
  await openExample(page, host, 239);
  const product = (index) => row(page, index).locator('td[data-fieldname="PRODUCT"]');
  await product(1).click();
  await product(3).click({modifiers: ["Control"]});
  await submit(page, "Read marks");
  await expect(state(page)).toHaveText("Rows: 3; columns:; cell: 3 PRODUCT Hose");
  await submit(page, "Next mode");
  await expect(state(page)).toHaveText("Mode 2");
  await product(1).click();
  await product(4).click({modifiers: ["Control"]});
  await submit(page, "Read marks");
  await expect(state(page)).toHaveText("Rows: 1 4; columns:; cell: 4 PRODUCT Pump");
  await expect(page.getByLabel("Select row 1")).toHaveCount(0);
  await submit(page, "Next mode");
  await expect(page.getByLabel("Select row 1")).toBeVisible();
  await submit(page, "Next mode");
  await page.getByLabel("Select all rows").click();
  await submit(page, "Read marks");
  await expect(state(page)).toHaveText(/^Rows: 1 2 3 4;/);
  await submit(page, "Next mode");
  await expect(state(page)).toHaveText("Mode 0");
  await product(2).click();
  await expect(row(page, 2)).toHaveAttribute("aria-selected", "false");
});

test("ZCL_GG_EX_239 — the program marks rows, columns and a cell", async ({page, host}) => {
  await openExample(page, host, 239);
  await submit(page, "Mark");
  await expect(row(page, 1)).toHaveAttribute("aria-selected", "true");
  await expect(page.locator('th[data-fieldname="AMOUNT"]')).toHaveAttribute("aria-selected", "true");
  await submit(page, "Read marks");
  await expect(state(page)).toHaveText("Rows: 1 3; columns: AMOUNT; cell: 2 PRODUCT Valve");
});
