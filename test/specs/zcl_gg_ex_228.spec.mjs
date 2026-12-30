import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const cell = (page, key, column) => page.locator(`tr[data-node-key="${key}"] td[data-column-name="${column}"]`);

test("ZCL_GG_EX_228 — check boxes, buttons, links and headings raise their events", async ({page, host}) => {
  await openExample(page, host, 228);
  await expect(page.locator(".gg-column-tree thead th")).toHaveText(["Airline / flight", "Booked", "Action", "Price"]);
  await cell(page, "LH400", "BOOKED").getByText("Confirmed").click();
  await expect(state(page)).toHaveText("LH400 BOOKED is set");
  await cell(page, "LH400", "BOOKED").getByText("Confirmed").click();
  await expect(state(page)).toHaveText("LH400 BOOKED is not set");
  await cell(page, "LH400", "ACTION").getByText("Cancel").click();
  await expect(state(page)).toHaveText("Button ACTION of LH400");
  await page.locator('tr[data-node-key="LH400"]').getByText("New York").click();
  await expect(state(page)).toHaveText("Link CITY of LH400");
  await page.locator("thead th").first().click();
  await expect(state(page)).toHaveText("Heading HierarchyHeader");
  await page.locator('thead th[data-column-name="PRICE"]').click();
  await expect(state(page)).toHaveText("Heading PRICE");
  await cell(page, "LH402", "PRICE").getByText("1,099.00").click({button: "right"});
  await page.getByRole("menuitem", {name: "About LH402 PRICE"}).click();
  await expect(state(page)).toHaveText("INFO: LH402 PRICE");
});

test("ZCL_GG_EX_228 — a check box that is not editable keeps its state", async ({page, host}) => {
  await openExample(page, host, 228);
  await cell(page, "LH402", "BOOKED").getByText("Fixed").click({force: true});
  await expect(cell(page, "LH402", "BOOKED").locator("[aria-checked]")).toHaveAttribute("aria-checked", "true");
  await expect(state(page)).toHaveText("");
});

test("ZCL_GG_EX_228 — columns are ordered, resized and hidden", async ({page, host}) => {
  await openExample(page, host, 228);
  const price = page.locator('thead th[data-column-name="PRICE"]');
  await expect(price).toHaveAttribute("title", "Price per seat");
  await submit(page, "Price first");
  await expect(state(page)).toHaveText("Order: PRICE BOOKED ACTION");
  await expect(page.locator(".gg-column-tree thead th")).toHaveText(["Airline / flight", "Price", "Booked", "Action"]);
  await submit(page, "Change columns");
  await expect(state(page)).toHaveText("Fare is 160 pixels wide");
  await expect(page.locator(".gg-column-tree thead th")).toHaveText(["Flight", "Fare", "Booked"]);
  expect(Math.round((await price.boundingBox()).width)).toBe(160);
  expect(Math.round((await page.locator("thead th").first().boundingBox()).width)).toBe(300);
});

test("ZCL_GG_EX_228 — the program changes items and gets exceptions for wrong names", async ({page, host}) => {
  await openExample(page, host, 228);
  await submit(page, "Set items");
  await expect(state(page)).toHaveText("Selected item: LH402 PRICE");
  await expect(cell(page, "LH402", "PRICE").locator(".gg-tree-item")).toHaveClass(/gg-state-selected/);
  await expect(cell(page, "LH402", "PRICE")).toHaveText("1,199.00");
  await expect(cell(page, "LH400", "BOOKED").locator("[aria-checked]")).toHaveAttribute("aria-checked", "true");
  await submit(page, "Wrong names");
  await expect(state(page)).toHaveText("Twice: 1, unknown predecessor: 3, unknown column: 5");
});
