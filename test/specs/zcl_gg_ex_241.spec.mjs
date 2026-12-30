import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const column = (page, name) => page.locator(`tr.gg-grid-row td[data-fieldname="${name}"]`);

test("ZCL_GG_EX_241 — the decimals of a currency", async ({page, host}) => {
  await openExample(page, host, 241);
  await expect(column(page, "AMOUNT")).toHaveText(["12,345.67", "9,876.54", "1,234.56-"]);
  await submit(page, "Fixed currency");
  await expect(state(page)).toHaveText("All amounts in JPY");
  await expect(column(page, "AMOUNT")).toHaveText(["1,234,567", "987,654", "123,456-"]);
  await submit(page, "Currency per row");
  await expect(state(page)).toHaveText("Currency from CURRENCY");
  await expect(column(page, "AMOUNT")).toHaveText(["12,345.67", "987,654", "123.456-"]);
  await submit(page, "Total");
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="AMOUNT"]')).toHaveText(["12,345.67", "987,654", "123.456-"]);
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="CURRENCY"]')).toHaveText(["EUR", "JPY", "KWD"]);
  await submit(page, "Plain");
  await expect(column(page, "AMOUNT")).toHaveText(["12,345.67", "9,876.54", "1,234.56-"]);
});

test("ZCL_GG_EX_241 — decimals and rounding", async ({page, host}) => {
  await openExample(page, host, 241);
  await submit(page, "One decimal");
  await expect(state(page)).toHaveText("Decimals 1");
  await expect(column(page, "AMOUNT")).toHaveText(["12,345.7", "9,876.5", "1,234.6-"]);
  await submit(page, "In thousands");
  await expect(column(page, "AMOUNT")).toHaveText(["12.3", "9.9", "1.2-"]);
  await submit(page, "Decimals per row");
  await expect(state(page)).toHaveText("Decimals from PLACES");
  await expect(column(page, "WEIGHT")).toHaveText(["1,500.25", "81", "0.125"]);
  await submit(page, "Rounding per row");
  await expect(state(page)).toHaveText("Rounded by POWER");
  await expect(column(page, "WEIGHT")).toHaveText(["1.50", "81", "0.013"]);
  await submit(page, "Quantity");
  await expect(state(page)).toHaveText("Unit from UNIT, amount in KG");
});

test("ZCL_GG_EX_241 — texts and dictionary", async ({page, host}) => {
  await openExample(page, host, 241);
  await submit(page, "Leading blanks");
  await expect(state(page)).toHaveText("Leading blanks: yes");
  expect(await column(page, "TEXT").nth(2).evaluate((node) => node.textContent)).toBe("\u00a0\u00a0\u00a0\u00a0Bolt");
  await submit(page, "Leading blanks");
  expect(await column(page, "TEXT").nth(2).evaluate((node) => node.textContent.trim())).toBe("Bolt");
  await submit(page, "Dictionary");
  await expect(state(page)).toHaveText(/^DISVARIANT-REPORT: CHAR \d+,/);
  await submit(page, "Other settings");
  await expect(state(page)).toHaveText("TEXT: row 1, help SYUCOMM, lower case X, style 01");
});
