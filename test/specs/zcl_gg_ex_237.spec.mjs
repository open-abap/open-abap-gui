import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const head = (page, field) => page.locator(`th[data-fieldname="${field}"]`);
const cell = (page, row, field) => page.locator(`tr[data-row-index="${row}"] td[data-fieldname="${field}"]`);

test("ZCL_GG_EX_237 — a key column with a color of its own", async ({page, host}) => {
  await openExample(page, host, 237);
  await submit(page, "Key");
  await expect(state(page)).toHaveText("Key: X, must stay: X");
  await expect(cell(page, 1, "CARRIER")).toHaveClass(/gg-grid-key/);
  await submit(page, "Color");
  await expect(state(page)).toHaveText("Color 3");
  await expect(cell(page, 1, "SEATS")).toHaveAttribute("data-lvc-color", "C310");
});

test("ZCL_GG_EX_237 — icons and symbols", async ({page, host}) => {
  await openExample(page, host, 237);
  await expect(cell(page, 1, "STATE")).toHaveText("@08@");
  await submit(page, "Icons");
  await expect(state(page)).toHaveText("Icon: X, symbol: X");
  await expect(cell(page, 1, "STATE").getByRole("img").first()).toBeVisible();
  await expect(cell(page, 1, "STATE")).not.toContainText("@");
  await expect(cell(page, 1, "SIGN")).not.toHaveText("+");
});

test("ZCL_GG_EX_237 — check boxes, push buttons and hotspots", async ({page, host}) => {
  await openExample(page, host, 237);
  await submit(page, "Checkbox");
  await expect(state(page)).toHaveText("Cell type 6");
  await expect(cell(page, 1, "BOOKED").getByRole("checkbox")).toBeChecked();
  await expect(cell(page, 2, "BOOKED").getByRole("checkbox")).not.toBeChecked();
  await cell(page, 2, "BOOKED").getByRole("checkbox").click();
  await expect(state(page)).toHaveText("Link BOOKED in row 2");
  await submit(page, "Push buttons");
  await expect(state(page)).toHaveText("Cell type 2");
  await cell(page, 1, "CITY").getByRole("button").click();
  await expect(state(page)).toHaveText("Link CITY in row 1");
  await submit(page, "Hotspot");
  await expect(state(page)).toHaveText("Cell type 5");
  await cell(page, 2, "CARRIER").getByText("AA").click();
  await expect(state(page)).toHaveText("Link CARRIER in row 2");
});

test("ZCL_GG_EX_237 — headings, alignment and hidden columns", async ({page, host}) => {
  await openExample(page, host, 237);
  await submit(page, "Headings");
  await expect(state(page)).toHaveText("Seats, Free seats, Free seats in all classes");
  await expect(head(page, "SEATS")).toHaveText("Seats");
  await expect(head(page, "SEATS")).toHaveAttribute("title", "Seats that can be booked");
  await submit(page, "Center");
  await expect(state(page)).toHaveText("Alignment 3, length 30");
  await expect(cell(page, 1, "CITY")).toHaveCSS("text-align", "center");
  await submit(page, "Hide city");
  await expect(state(page)).toHaveText("City visible: no, sign technical: X");
  await expect(head(page, "CITY")).toHaveCount(0);
  await expect(head(page, "SIGN")).toHaveCount(0);
});

test("ZCL_GG_EX_237 — numbers, masks and texts", async ({page, host}) => {
  await openExample(page, host, 237);
  await expect(cell(page, 2, "SEATS")).toHaveText("0");
  await expect(cell(page, 2, "PRICE")).toHaveText("20.25-");
  await expect(cell(page, 1, "NUMBER")).toHaveText("400");
  await submit(page, "Numbers");
  await expect(state(page)).toHaveText("Zero: no, sign: no, leading zeros: yes");
  await expect(cell(page, 2, "SEATS")).toHaveText("");
  await expect(cell(page, 1, "PRICE")).toHaveText("430.5");
  await expect(cell(page, 2, "PRICE")).toHaveText("20.3");
  await expect(cell(page, 1, "NUMBER")).toHaveText("000400");
  await submit(page, "Edit mask");
  await expect(cell(page, 1, "CODE")).toHaveText("FRA-JFK");
  await submit(page, "Text column");
  await expect(state(page)).toHaveText("Text of the carrier in AIRLINE");
  await submit(page, "Attributes");
  await expect(state(page)).toHaveText("Price: DEC P 2; number: NUMC 6");
});
