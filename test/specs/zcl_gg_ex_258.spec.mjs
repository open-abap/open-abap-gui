import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const header = (page, name) => page.getByRole("columnheader", {name, exact: true});
const headers = (page) => page.locator(".gg-alv thead th[data-fieldname]");

async function drag(page, from, to) {
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move((from.x + to.x) / 2, to.y, {steps: 4});
  await page.mouse.move(to.x, to.y, {steps: 4});
  await page.mouse.up();
}

const at = async (locator, share) => {
  const box = await locator.boundingBox();
  return {x: box.x + box.width * share, y: box.y + box.height / 2};
};

const edge = async (locator) => {
  const box = await locator.boundingBox();
  return {x: box.x + box.width - 2, y: box.y + box.height / 2};
};

test("ZCL_GG_EX_258 — a header is dragged to another place", async ({page, host}) => {
  await openExample(page, host, 258);
  await expect(headers(page)).toHaveText(["Airline", "Flight", "City", "Seats"]);
  await drag(page, await at(header(page, "Seats"), 0.5), await at(header(page, "City"), 0.2));
  await expect(headers(page)).toHaveText(["Airline", "Flight", "Seats", "City"]);
  await expect(page.locator(".gg-alv tbody tr").first().getByRole("cell").nth(2)).toHaveText("280");
  // Moving a column does not mark it.
  await expect(header(page, "Seats")).toHaveAttribute("aria-selected", "false");
  await press(page, "Columns");
  await expect(state(page)).toHaveText("AIRLINE8 FLIGHT8 SEATS10 NOTE10 CITY25");
  await expect(headers(page)).toHaveText(["Airline", "Flight", "Seats", "City"]);
  await press(page, "Refresh");
  await expect(headers(page)).toHaveText(["Airline", "Flight", "Seats", "City"]);
});

test("ZCL_GG_EX_258 — key columns stay in front", async ({page, host}) => {
  await openExample(page, host, 258);
  await drag(page, await at(header(page, "City"), 0.5), await at(header(page, "Airline"), 0.2));
  await expect(headers(page)).toHaveText(["Airline", "Flight", "City", "Seats"]);
  await drag(page, await at(header(page, "Airline"), 0.5), await at(header(page, "Flight"), 0.8));
  await expect(headers(page)).toHaveText(["Flight", "Airline", "City", "Seats"]);
});

test("ZCL_GG_EX_258 — an edge is dragged to another width, a double click fits it", async ({page, host}) => {
  await openExample(page, host, 258);
  const city = header(page, "City");
  const from = await edge(city);
  const before = (await city.boundingBox()).width;
  await drag(page, from, {x: from.x - before + 80, y: from.y});
  await expect.poll(async () => Math.round((await city.boundingBox()).width)).toBe(80);
  await press(page, "Columns");
  await expect(state(page)).toHaveText("AIRLINE8 FLIGHT8 CITY10 NOTE10 SEATS10");
  await expect.poll(async () => Math.round((await city.boundingBox()).width)).toBe(80);
  const box = await edge(city);
  await page.mouse.dblclick(box.x, box.y);
  await expect.poll(async () => (await city.boundingBox()).width).toBeGreaterThan(100);
  await press(page, "Columns");
  await expect(state(page)).toHaveText("AIRLINE8 FLIGHT8 CITY* NOTE10 SEATS10");
  await expect.poll(async () => (await city.boundingBox()).width).toBeGreaterThan(100);
});

test("ZCL_GG_EX_258 — a click still marks the column", async ({page, host}) => {
  await openExample(page, host, 258);
  await header(page, "City").click();
  await expect(header(page, "City")).toHaveAttribute("aria-selected", "true");
});
