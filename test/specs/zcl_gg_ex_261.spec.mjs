import {test, expect, openExample} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro > form > button", {hasText: name}).click();
const grid = (page, index) => page.locator(".gg-alv").nth(index);
const cell = (page, index, row, field) => grid(page, index).locator(`tr[data-row-index="${row}"] td[data-fieldname="${field}"]`);

test("ZCL_GG_EX_261 — the lower grid follows the cursor", async ({page, host}) => {
  await openExample(page, host, 261);
  await expect(grid(page, 1).getByRole("heading")).toHaveText("Flights of American Airlines");
  await cell(page, 0, 2, "NAME").click();
  await expect(state(page)).toHaveText("Cursor in row 2, column NAME");
  await expect(grid(page, 1).getByRole("heading")).toHaveText("Flights of Lufthansa");
  await expect(grid(page, 1).locator("tr[data-row-index]")).toHaveCount(2);
  // The cursor keeps the focus, so the keyboard goes on from there.
  await expect(cell(page, 0, 2, "NAME")).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(state(page)).toHaveText("Cursor in row 3, column NAME");
  await expect(grid(page, 1).getByRole("heading")).toHaveText("Flights of Singapore Airlines");
  await page.keyboard.press("ArrowRight");
  await expect(state(page)).toHaveText("Cursor in row 3, column CITY");
});

test("ZCL_GG_EX_261 — only the last stop of a fast cursor is told", async ({page, host}) => {
  await openExample(page, host, 261);
  let requests = 0;
  page.on("request", (request) => { if (request.method() === "POST") { requests += 1; } });
  await cell(page, 0, 1, "CARRID").click();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("End");
  await expect(cell(page, 0, 3, "CITY")).toHaveClass(/gg-state-current/);
  await expect(state(page)).toHaveText("Cursor in row 3, column CITY");
  expect(requests).toBe(1);
});

test("ZCL_GG_EX_261 — marked rows are told", async ({page, host}) => {
  await openExample(page, host, 261);
  await grid(page, 0).getByRole("button", {name: "Select row 2"}).click();
  await expect(state(page)).toHaveText("1 rows marked");
  await expect(grid(page, 0).locator('tr[data-row-index="2"]')).toHaveAttribute("aria-selected", "true");
});

test("ZCL_GG_EX_261 — an entry is checked when it is left or confirmed", async ({page, host}) => {
  await openExample(page, host, 261);
  const seats = cell(page, 1, 1, "SEATS").locator("input");
  await seats.fill("200");
  await seats.press("Tab");
  await expect(state(page)).toHaveText("SEATS of row 1 is now 200");
  const gate = cell(page, 1, 1, "GATE").locator("input");
  await expect(gate).toBeFocused();
  await gate.fill("D9");
  await gate.press("Enter");
  await expect(state(page)).toHaveText("GATE of row 1 is now D9");
  await expect(cell(page, 1, 1, "SEATS").locator("input")).toHaveValue("200");
});

test("ZCL_GG_EX_261 — title, toolbar and events from the program", async ({page, host}) => {
  await openExample(page, host, 261);
  await expect(grid(page, 0).getByRole("button", {name: "Count"})).toHaveCount(0);
  await press(page, "More functions");
  await grid(page, 0).getByRole("button", {name: "Count"}).click();
  await expect(state(page)).toHaveText("COUNT: 3 airlines");
  await press(page, "New title");
  await expect(grid(page, 0).getByRole("heading")).toHaveText("Members of the alliance");
  await press(page, "Run COUNT");
  await expect(state(page)).toHaveText("COUNT: 3 airlines");
  await press(page, "List events");
  await expect(state(page)).toHaveText("Events: top end");
  await press(page, "Information");
  await expect(state(page)).toHaveText("Offline 0, print settings initial");
});

test("ZCL_GG_EX_261 — a program reads and deletes a saved layout", async ({page, host}) => {
  await openExample(page, host, 261);
  await press(page, "Delete layout");
  await press(page, "Read layout");
  await expect(state(page)).toHaveText("0 sort criteria: CARRID NAME CITY");
  await press(page, "Arrange columns");
  const fields = () => grid(page, 0).locator("th[data-fieldname]").evaluateAll((all) => all.map((th) => th.getAttribute("data-fieldname")));
  await expect.poll(fields).toEqual(["CITY", "CARRID"]);
  await grid(page, 0).getByRole("button", {name: "Layout", exact: true}).click();
  await grid(page, 0).getByRole("menuitem", {name: "Save Layout...", exact: true}).click();
  const save = page.getByRole("dialog", {name: "Save as..."});
  await save.getByLabel("Layout", {exact: true}).fill("/CITY");
  await save.getByRole("button", {name: "Continue"}).click();
  await expect(save).toHaveCount(0);
  await press(page, "Read layout");
  await expect(state(page)).toHaveText("1 sort criteria: CITY CARRID");
  await press(page, "Delete layout");
  await expect(state(page)).toHaveText("Layout deleted");
  await press(page, "Read layout");
  await expect(state(page)).toHaveText("0 sort criteria: CARRID NAME CITY");
});
