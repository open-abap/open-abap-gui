import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const row = (page, text) => page.locator(".gg-dynpro tr").filter({hasText: text});

test("ZCL_GG_EX_256 — the model knows its columns, header and items", async ({page, host}) => {
  await openExample(page, host, 256);
  await press(page, "Columns");
  await expect(state(page)).toHaveText("SEATS: SEATS < PRICE < NOTE, hierarchy 2");
  await press(page, "Header");
  await expect(state(page)).toHaveText("Flight/All flights/30");
  await press(page, "Item");
  await expect(state(page)).toHaveText("Seats 12, price 2");
});

test("ZCL_GG_EX_256 — a search stops at a node to load and goes on after it", async ({page, host}) => {
  await openExample(page, host, 256);
  await press(page, "Find flights");
  await expect(state(page)).toHaveText("3 hits, ASIA is not loaded");
  await press(page, "Load and go on");
  await expect(state(page)).toHaveText("1 hits, all loaded");
  await press(page, "Load and go on");
  await expect(state(page)).toHaveText("No hit");
});

test("ZCL_GG_EX_256 — an image, the tips of styles and an opened branch show", async ({page, host}) => {
  await openExample(page, host, 256);
  await expect(row(page, "LH 400")).toBeHidden();
  await press(page, "Open all");
  await expect(state(page)).toHaveText("2 roots, all open: X");
  const flight = row(page, "LH 400");
  await expect(flight).toBeVisible();
  const before = await flight.locator("svg").count();
  await press(page, "Image");
  await expect(flight.locator("svg")).toHaveCount(before + 1);
  await expect(flight.locator('[aria-description="Nearly full"]')).toHaveCount(2);
  await press(page, "Clear tips");
  await expect(flight.locator("[aria-description]")).toHaveCount(0);
});

test("ZCL_GG_EX_256 — settings are kept and make a node draggable", async ({page, host}) => {
  await openExample(page, host, 256);
  await press(page, "Open all");
  await press(page, "Settings");
  await expect(state(page)).toHaveText("XXXX 1");
  await expect(row(page, "LH 400")).toHaveAttribute("draggable", "true");
});

test("ZCL_GG_EX_256 — list trees and simple trees answer as well", async ({page, host}) => {
  await openExample(page, host, 256);
  await press(page, "List parts");
  await expect(state(page)).toHaveText("17 pieces in Hamburg: 9, headers X, Part");
  await expect(page.locator(".gg-tree-item").getByText("17 pieces in Hamburg")).toBeVisible();
  await press(page, "Simple tree");
  await expect(state(page)).toHaveText("2 wings, then 1, 1 event");
  await expect(page.getByText("Wing right")).toBeVisible();
});
