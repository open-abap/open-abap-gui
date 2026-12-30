import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const column = (page, name) => page.locator(`.gg-grid-row td[data-fieldname=${name}]`);

test("ZCL_GG_EX_268 — the columns follow the field catalog", async ({page, host}) => {
  await openExample(page, host, 268);
  await expect(page.getByRole("columnheader").filter({hasText: "Quarter"})).toHaveText(["Quarter 1", "Quarter 2"]);
  await expect(column(page, "NUMBER")).toHaveText(["00001", "00002", "00003"]);
  await expect(column(page, "PLANT")).toHaveText(["1000", "2000", "3000"]);
  await expect(column(page, "Q1")).toHaveText(["104.00", "204.00", "304.00"]);
  await expect(page.locator("tfoot td[data-fieldname=Q2]")).toHaveText("615.00");
  await submit(page, "Four quarters");
  await expect(page.getByRole("columnheader").filter({hasText: "Quarter"})).toHaveCount(4);
  await expect(state(page)).toHaveText("7 columns");
  await submit(page, "No columns");
  await expect(state(page)).toHaveText("No table without columns");
});

test("ZCL_GG_EX_268 — a style column locks a cell", async ({page, host}) => {
  await openExample(page, host, 268);
  await submit(page, "With locked cells");
  await expect(column(page, "Q1").nth(0).locator("input:enabled")).toHaveCount(0);
  await column(page, "Q1").nth(1).locator("input").fill("10");
  await submit(page, "Read input");
  await expect(state(page)).toHaveText("Quarter 1: 418.00");
});
