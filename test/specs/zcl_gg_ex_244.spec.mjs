import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const text = (page) => page.getByRole("textbox", {name: "Text editor"});
const lines = async (page, count) => (await text(page).inputValue()).split("\n").slice(0, count);
const position = (page) => page.getByRole("status", {name: "Text editor status"}).locator("span").nth(1);

test("ZCL_GG_EX_244 — the program reads what the user changed and marked", async ({page, host}) => {
  await openExample(page, host, 244);
  await expect(page.getByRole("status", {name: "Text editor status"})).toContainText("Stock list");
  await submit(page, "Read");
  await expect(state(page)).toHaveText("0 of 50 lines, modified 0, line 2 is Pump: 12");
  await text(page).evaluate((t) => t.setSelectionRange(26, 28));
  await text(page).press("End");
  await text(page).pressSequentially("5");
  await submit(page, "Read");
  await expect(state(page)).toHaveText("50 of 50 lines, modified 1, line 2 is Pump: 125");
  await text(page).focus();
  await text(page).evaluate((t) => t.setSelectionRange(20, 31));
  await expect(position(page)).toHaveText("Li 2, Co 1 - Li 3, Co 2");
  await submit(page, "Selected text");
  await expect(state(page)).toHaveText("2/1 to 3/2: 2 lines, 11 characters, Pump: 125");
  await submit(page, "Select line 2");
  await expect(state(page)).toHaveText("Selected 2/1 to 3/1");
  await expect(position(page)).toHaveText("Li 2, Co 1 - Li 3, Co 1");
  await submit(page, "Stream");
  await expect(state(page)).toHaveText("2 rows carry 2 lines, modified 0");
  await expect(text(page)).toHaveValue("Hose\nValve and bolt");
});

test("ZCL_GG_EX_244 — finding and replacing from the program", async ({page, host}) => {
  await openExample(page, host, 244);
  await submit(page, "Find pump");
  await expect(state(page)).toHaveText("Found 1: 2/1 to 2/5");
  await submit(page, "Find pump");
  await expect(state(page)).toHaveText("Found 1: 3/1 to 3/5");
  await submit(page, "Replace pump");
  await expect(state(page)).toHaveText("Replaced 1, cursor 3/4 to 3/4");
  await submit(page, "Replace all");
  await expect(state(page)).toHaveText("46 replaced");
  expect(await lines(page, 5)).toEqual(["Stock of plant 1000", "Pump: 12", "Fan station: 3", "The PUMP is old", "Part 1"]);
  await submit(page, "New text");
  await submit(page, "Overwrite");
  await expect(state(page)).toHaveText("Cursor at 2/3 to 2/3");
  expect(await lines(page, 3)).toEqual(["Header", "* Stock of store 1000", "Pump: 12"]);
});

test("ZCL_GG_EX_244 — comments, indents and protected lines", async ({page, host}) => {
  await openExample(page, host, 244);
  const layer = page.locator(".gg-textedit-layer > div");
  await submit(page, "Comment");
  expect(await lines(page, 4)).toEqual(["#Stock of plant 1000", "#Pump: 12", "#Pump station: 3", "The PUMP is old"]);
  await expect(layer.first()).toHaveCSS("color", "rgb(11, 112, 184)");
  await submit(page, "Uncomment");
  await submit(page, "Indent");
  expect(await lines(page, 3)).toEqual(["        Stock of plant 1000", "    Pump: 12", "Pump station: 3"]);
  await submit(page, "Unindent");
  expect(await lines(page, 2)).toEqual(["Stock of plant 1000", "Pump: 12"]);

  await submit(page, "Protect line 1");
  await expect(state(page)).toHaveText("Line 1 stays as it is");
  await text(page).focus();
  await text(page).press("Control+Home");
  await text(page).pressSequentially("X");
  expect(await lines(page, 1)).toEqual(["Stock of plant 1000"]);
  await text(page).press("ArrowDown");
  await text(page).press("Backspace");
  await text(page).pressSequentially("New ");
  expect(await lines(page, 2)).toEqual(["Stock of plant 1000", "New Pump: 12"]);
  await submit(page, "Highlight");
  await expect(state(page)).toHaveText("Breakpoints were off: 1");
  await expect(layer.nth(1)).toHaveClass(/breakpoint/);
  await expect(layer.nth(2)).toHaveClass("gg-textedit-highlight");
  // A line inserted above moves the marks along.
  await text(page).focus();
  await text(page).evaluate((t) => t.setSelectionRange(20, 20));
  await text(page).press("Enter");
  await expect(layer.nth(3)).toHaveClass("gg-textedit-highlight");
  await submit(page, "Go to line 40");
  await expect(state(page)).toHaveText("From line 1 to 40/1 to 40/1");
  await expect(layer.nth(3)).toHaveClass("gg-textedit-highlight");
  expect(await text(page).evaluate((t) => t.scrollTop)).toBeGreaterThan(300);
});
