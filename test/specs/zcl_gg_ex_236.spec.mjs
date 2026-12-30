import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const heads = (page) => page.locator("th[data-fieldname]").evaluateAll((all) => all.map((h) => h.dataset.fieldname));
const cell = (page, row, field) => page.locator(`tr[data-row-index="${row}"] td[data-fieldname="${field}"]`);

test("ZCL_GG_EX_236 — the order and width of columns", async ({page, host}) => {
  await openExample(page, host, 236);
  expect(await heads(page)).toEqual(["ID", "NAME", "COUNTRY", "ORDERS"]);
  await submit(page, "Country first");
  await expect(state(page)).toHaveText("Country 1, partner 2");
  await submit(page, "Optimize");
  await expect(state(page)).toHaveText("Optimized: X");
  await submit(page, "Settings");
  await expect(state(page)).toHaveText("6 columns, 4 visible, 1 technical");
});

test("ZCL_GG_EX_236 — colors, lights and LEDs of the rows", async ({page, host}) => {
  await openExample(page, host, 236);
  await submit(page, "Colors");
  await expect(state(page)).toHaveText("Colors from COLOR");
  await expect(cell(page, 1, "ORDERS")).toHaveAttribute("data-lvc-color", "500");
  await expect(cell(page, 3, "COUNTRY")).toHaveAttribute("data-lvc-color", "600");
  await submit(page, "Lights");
  await expect(state(page)).toHaveText("Lights from STATUS, condensed: no");
  expect((await heads(page))[0]).toBe("STATUS");
  await expect(cell(page, 1, "STATUS").getByRole("img", {name: "Green traffic light"})).toBeVisible();
  await expect(cell(page, 3, "STATUS")).toHaveAttribute("title", "Blocked");
  await submit(page, "Condensed");
  await expect(state(page)).toHaveText("Lights from STATUS, condensed: yes");
  await expect(cell(page, 3, "STATUS").getByRole("img", {name: "Red LED"})).toBeVisible();
});

test("ZCL_GG_EX_236 — cells of their own type", async ({page, host}) => {
  await openExample(page, host, 236);
  await submit(page, "Cell types");
  await cell(page, 1, "NAME").getByRole("button", {name: "NAME row 1"}).click();
  await expect(state(page)).toHaveText("Link NAME in row 1");
  await cell(page, 2, "NAME").getByText("Contoso").click();
  await expect(state(page)).toHaveText("Link NAME in row 2");
  await expect(cell(page, 3, "NAME").getByRole("button")).toHaveCount(0);
});

test("ZCL_GG_EX_236 — links of the rows", async ({page, host}) => {
  await openExample(page, host, 236);
  await submit(page, "Links");
  await expect(state(page)).toHaveText("2 links from LINKS");
  await expect(cell(page, 1, "NAME").getByRole("link")).toHaveAttribute("href", "https://example.com/northwind");
  await expect(cell(page, 3, "NAME").getByRole("link")).toHaveCount(0);
});

test("ZCL_GG_EX_236 — counts, headings and key columns", async ({page, host}) => {
  await openExample(page, host, 236);
  await submit(page, "Count lines");
  await expect(state(page)).toHaveText("Lines counted in LINES");
  expect(await heads(page)).toContain("LINES");
  await submit(page, "No headings");
  await expect(state(page)).toHaveText("Headings: hidden");
  await expect(page.locator("table.gg-alv-no-headers")).toBeVisible();
  await submit(page, "Key fixation");
  await expect(state(page)).toHaveText("Key columns: fixed");
});
