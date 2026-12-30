import {test, expect, openExample, submit, gridMenu} from "../fixtures.mjs";

const grid = (page) => page.locator('[data-control-kind="ALV_GRID"]');
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const column = (page, name) => grid(page).locator(`tbody td[data-fieldname="${name}"]`);

test("ZCL_GG_EX_221 — the field catalog formats the cells", async ({page, host}) => {
  await openExample(page, host, 221);
  await expect(column(page, "DOCUMENT")).toHaveText(["1800000012", "4711", "90"]);
  await expect(column(page, "ITEM")).toHaveText(["001", "002", "010"]);
  await expect(column(page, "POSTED")).toHaveText(["30.08.2026", "15.01.2026", ""]);
  await expect(column(page, "TIME")).toHaveText(["08:15:00", "17:00:00", "00:00:00"]);
  await expect(column(page, "AMOUNT")).toHaveText(["1,250,000.50", "980.00-", "75.25"]);
  await expect(column(page, "TAX")).toHaveText(["", "186.20-", "14.30"]);
  await expect(column(page, "RATE")).toHaveText(["1.1", "0.9", "1.0"]);
  await expect(column(page, "BUDGET")).toHaveText(["4,500", "12", "0"]);
  await expect(column(page, "COST")).toHaveText(["AB-1234", "AB-9876", "XY-0001"]);
  await expect(column(page, "TEXT").first()).toHaveCSS("text-align", "center");
  await expect(column(page, "AMOUNT").first()).toHaveCSS("text-align", "right");
  await expect(grid(page).locator('thead th[data-fieldname="AMOUNT"]')).toHaveCSS("text-align", "right");
  await expect(column(page, "COMPANY").first()).toHaveClass(/gg-grid-key/);
});

test("ZCL_GG_EX_221 — sorting and totals use the marked column", async ({page, host}) => {
  await openExample(page, host, 221);
  await grid(page).locator('thead th[data-fieldname="AMOUNT"]').click();
  await grid(page).getByRole("button", {name: "Sort in ascending order"}).click();
  await expect(column(page, "AMOUNT")).toHaveText(["980.00-", "75.25", "1,250,000.50"]);
  await grid(page).getByRole("button", {name: "Sort in descending order"}).click();
  await expect(column(page, "AMOUNT")).toHaveText(["1,250,000.50", "75.25", "980.00-"]);

  await gridMenu(page, "Total", "Total");
  const total = grid(page).locator('tfoot td[data-fieldname="AMOUNT"]');
  await expect(total).toHaveText("1,249,095.75");
  await gridMenu(page, "Total", "Minimum");
  await expect(total).toHaveText("980.00-");
  await gridMenu(page, "Total", "Mean Value");
  await expect(total).toHaveText("416,365.25");
  await submit(page, "Marked columns");
  await expect(state(page)).toHaveText("1 column(s) marked AMOUNT");
});

test("ZCL_GG_EX_221 — the program reads the cursor and the marked columns", async ({page, host}) => {
  await openExample(page, host, 221);
  await column(page, "AMOUNT").nth(1).click();
  await submit(page, "Cursor");
  await expect(state(page)).toHaveText("Row 2, column 6 AMOUNT: 980.00-");
  await expect(column(page, "AMOUNT").nth(1)).toHaveClass(/gg-state-current/);

  await grid(page).locator('thead th[data-fieldname="TAX"]').click();
  await grid(page).locator('thead th[data-fieldname="RATE"]').click({modifiers: ["Control"]});
  await submit(page, "Marked columns");
  await expect(state(page)).toHaveText("2 column(s) marked TAX RATE");

  await submit(page, "Mark amount");
  await expect(state(page)).toHaveText("1 column(s) marked AMOUNT");
  await expect(grid(page).locator('thead th[data-fieldname="AMOUNT"]')).toHaveAttribute("aria-selected", "true");
  await submit(page, "Go to tax");
  await expect(state(page)).toHaveText("Row 2, column 7 TAX: 186.20-");
});

test("ZCL_GG_EX_221 — the details and the filter show the output format", async ({page, host}) => {
  await openExample(page, host, 221);
  await column(page, "AMOUNT").nth(1).click();
  await grid(page).getByRole("button", {name: "Details", exact: true}).click();
  const details = page.getByRole("dialog", {name: "Details"});
  await expect(details.locator("tbody tr").nth(5)).toHaveText("Amount980.00-");
  await details.getByRole("button", {name: "Close", exact: true}).click();

  await gridMenu(page, "Filter", "Set Filter...");
  await page.getByRole("dialog", {name: "Filter"}).getByLabel("Posted on").check();
  await page.getByRole("dialog", {name: "Filter"}).getByRole("button", {name: "Add filter criterion"}).click();
  await page.getByRole("dialog", {name: "Filter"}).getByRole("button", {name: "Define Values"}).click();
  const filter = page.getByRole("dialog", {name: "Determine Values for Filter Criteria"});
  await filter.getByLabel("Posted on", {exact: true}).fill("15.01.2026");
  await filter.getByRole("button", {name: "Continue"}).click();
  await expect(column(page, "DOCUMENT")).toHaveText(["4711"]);
  await gridMenu(page, "Filter", "Delete Filter");
  await expect(column(page, "DOCUMENT")).toHaveCount(3);
});
