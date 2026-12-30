import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const headings = (page) => page.locator(".gg-column-tree thead th");

test("ZCL_GG_EX_232 — inserts, updates, orders and deletes columns", async ({page, host}) => {
  await openExample(page, host, 232);
  await expect(headings(page)).toHaveText(["Order", "Customer", "Value"]);
  await submit(page, "Insert columns");
  await expect(state(page)).toHaveText("3 columns, 2 in the hierarchy");
  await expect(headings(page)).toHaveText(["Order", "Customer", "Status", "Value"]);
  await expect(page.getByText("(rush)")).toBeVisible();
  await submit(page, "Insert columns");
  await expect(state(page)).toHaveText("The column is there");
  await submit(page, "Update headings");
  await expect(state(page)).toHaveText('Net value: 16 wide, tooltip ""');
  await expect(headings(page)).toHaveText(["Sales order", "Customer", "Status", "Net value"]);
  await submit(page, "Delete customer");
  await expect(state(page)).toHaveText("2 nodes and 6 items left");
  await expect(headings(page)).toHaveText(["Sales order", "Status", "Net value"]);
});

test("ZCL_GG_EX_232 — the order and the widths follow the program", async ({page, host}) => {
  await openExample(page, host, 232);
  const customer = page.locator('th[data-column-name="CUSTOMER"]');
  const before = (await customer.boundingBox()).width;
  await submit(page, "Value first");
  await expect(state(page)).toHaveText("Order: VALUE CUSTOMER, last CUSTOMER");
  await expect(headings(page)).toHaveText(["Order", "Value", "Customer"]);
  await submit(page, "Fit widths");
  await expect(state(page)).toHaveText("VALUE has 10 characters");
  expect((await customer.boundingBox()).width).toBeGreaterThan(before);
  await submit(page, "Wrong calls");
  await expect(state(page)).toHaveText("Hierarchy: 2, order with a column missing: 7");
});

test("ZCL_GG_EX_232 — the item menu knows the long key of the node", async ({page, host}) => {
  await openExample(page, host, 232);
  await page.getByText("Becker Berlin").click({button: "right"});
  await page.getByRole("menuitem", {name: "CUSTOMER of sales-order-0000004711"}).click();
  await expect(state(page)).toHaveText("SHOW: sales-order-0000004711 CUSTOMER");
});
