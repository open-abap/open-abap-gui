import {expect, gridMenu, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const cells = (page, field) => page.locator(`tr.gg-grid-row td[data-fieldname="${field}"]`);

test("ZCL_GG_EX_248 — sort objects group, close and turn the list", async ({page, host}) => {
  await openExample(page, host, 248);
  await submit(page, "Turn sort");
  await expect(state(page)).toHaveText("No sort");
  await submit(page, "Closed groups");
  await expect(state(page)).toHaveText("PLANT group 2, active X, obligatory X, closed X PLANT");
  await expect(cells(page, "MATERIAL")).toHaveCount(0);
  const subtotals = page.locator('tr.gg-grid-subtotal td[data-fieldname="QUANTITY"]');
  await expect(subtotals).toHaveText(["7", "42", "1,040"]);
  await submit(page, "Turn sort");
  await expect(subtotals).toHaveText(["1,040", "42", "7"]);
  await submit(page, "Remove sort");
  await expect(subtotals).toHaveCount(0);
  await expect(cells(page, "MATERIAL")).toHaveText(["Pump", "Valve", "Hose", "Bolt", "Pump"]);
});

test("ZCL_GG_EX_248 — a filter object is changed in place", async ({page, host}) => {
  await openExample(page, host, 248);
  await submit(page, "Widen filter");
  await expect(state(page)).toHaveText("No filter");
  await submit(page, "Only pumps");
  await expect(state(page)).toHaveText('Boxes allowed: ""');
  await expect(cells(page, "MATERIAL")).toHaveText(["Pump", "Pump"]);
  await submit(page, "Widen filter");
  await expect(state(page)).toHaveText("IBT H Q");
  await expect(cells(page, "MATERIAL")).toHaveText(["Pump", "Hose", "Pump"]);
  await submit(page, "Remove filter");
  await expect(cells(page, "MATERIAL")).toHaveCount(5);
});

test("ZCL_GG_EX_248 — totals of numbers and of digit columns", async ({page, host}) => {
  await openExample(page, host, 248);
  await submit(page, "Remove totals");
  await expect(state(page)).toHaveText("No total");
  await submit(page, "Totals");
  await expect(state(page)).toHaveText("Numerical X, boxes X");
  const total = (field) => page.locator(`tr.gg-grid-total td[data-fieldname="${field}"]`);
  await expect(total("QUANTITY")).toHaveText("1,089");
  await expect(total("BOXES")).toHaveText("28");
  await submit(page, "Remove totals");
  await expect(state(page)).toHaveText("Totals left: 1");
  await expect(total("BOXES")).toHaveText("");
});

test("ZCL_GG_EX_248 — display and print settings are read back", async ({page, host}) => {
  await openExample(page, host, 248);
  await submit(page, "Display settings");
  await expect(state(page)).toHaveText('Stock 1, lines "", size 40-200, XX');
  await submit(page, "Print settings");
  await expect(state(page)).toHaveText('List info X, parameters X, print only ""');
});

test("ZCL_GG_EX_248 — what the user sets is in the objects", async ({page, host}) => {
  await openExample(page, host, 248);
  await submit(page, "Read settings");
  await expect(state(page)).toHaveText("No settings");
  await page.locator('th[data-fieldname="QUANTITY"]').click();
  await gridMenu(page, "Total", "Total");
  await page.locator('th[data-fieldname="PLANT"]').click();
  await page.getByRole("toolbar", {name: "ALV toolbar"}).getByRole("button", {name: "Sort in descending order"}).click();
  await page.waitForLoadState("load");
  await submit(page, "Read settings");
  await expect(state(page)).toHaveText("sort PLANT 2 total QUANTITY");
});
