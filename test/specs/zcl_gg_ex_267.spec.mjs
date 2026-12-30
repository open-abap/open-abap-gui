import {expect, openExample, submit, test} from "../fixtures.mjs";

const menu = (page) => page.locator(".gg-context-popup>.gg-menu");
const heading = (page, name) => page.getByRole("columnheader", {name, exact: true});
const cell = (page, name) => page.getByRole("cell", {name, exact: true});
const choose = async (page, target, name) => {
  await target.click({button: "right"});
  await menu(page).getByRole("menuitem", {name, exact: true}).click();
};
// How far a cell moves when the grid scrolls to the right.
const moves = async (page, name) => {
  const area = page.locator(".gg-alv-grid-area");
  await area.evaluate((element) => { element.scrollLeft = 0; });
  const before = (await cell(page, name).boundingBox()).x;
  await area.evaluate((element) => { element.scrollLeft = 100; });
  const after = (await cell(page, name).boundingBox()).x;
  await area.evaluate((element) => { element.scrollLeft = 0; });
  return Math.round(before - after);
};

test("ZCL_GG_EX_267 — frozen columns stay when the grid scrolls", async ({page, host}) => {
  await openExample(page, host, 267);
  expect(await moves(page, "2000")).toBe(0);
  expect(await moves(page, "Plant 2")).toBe(100);
  await choose(page, cell(page, "Plant 2"), "Freeze to Column");
  expect(await moves(page, "Plant 2")).toBe(0);
  expect(await moves(page, "40")).toBe(100);
  await choose(page, cell(page, "Plant 2"), "Unfreeze Columns");
  expect(await moves(page, "2000")).toBe(100);
  await cell(page, "2000").click({button: "right"});
  await expect(menu(page).getByRole("menuitem", {name: "Unfreeze Columns"})).toBeDisabled();
  await page.keyboard.press("Escape");
  await submit(page, "Keys not fixed");
  expect(await moves(page, "2000")).toBe(100);
});

test("ZCL_GG_EX_267 — a heading offers the functions of its column", async ({page, host}) => {
  await openExample(page, host, 267);
  await choose(page, heading(page, "Name"), "Hide");
  await expect(heading(page, "Name")).toHaveCount(0);
  await heading(page, "Jan").click({button: "right"});
  await expect(heading(page, "Jan")).toHaveAttribute("aria-selected", "true");
  await menu(page).getByRole("menuitem", {name: "Sort in Ascending Order"}).click();
  await expect(page.locator(".gg-grid-row td[data-fieldname=PLANT]")).toHaveText(["5000", "4000", "3000", "2000", "1000"]);
  const width = async () => (await heading(page, "Feb").boundingBox()).width;
  const wide = await width();
  await choose(page, heading(page, "Feb"), "Optimize Width");
  expect(await width()).toBeLessThan(wide);
  await choose(page, heading(page, "Feb"), "Total");
  await expect(page.locator("tfoot td[data-fieldname=M02]")).toHaveText("15");
});

test("ZCL_GG_EX_267 — the menu opens at the mouse, copies and leaves out functions", async ({page, host, context}) => {
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await openExample(page, host, 267);
  const target = await cell(page, "Plant 3").boundingBox();
  await cell(page, "Plant 3").click({button: "right", position: {x: 10, y: 5}});
  const box = await menu(page).boundingBox();
  expect(Math.abs(box.x - target.x - 10)).toBeLessThan(3);
  expect(Math.abs(box.y - target.y - 5)).toBeLessThan(3);
  await menu(page).getByRole("menuitem", {name: "Copy Text"}).click();
  await expect(menu(page)).toHaveCount(0);
  expect(await page.evaluate(() => navigator.clipboard.readText())).toBe("Plant 3");
  await submit(page, "Fewer functions");
  await cell(page, "Plant 3").click({button: "right"});
  await expect(menu(page).getByRole("menuitem")).toHaveText(["Copy Text", "Optimize Width", "Sort in Ascending Order",
    "Sort in Descending Order", "Find...", "Set Filter...", "Spreadsheet..."]);
});
