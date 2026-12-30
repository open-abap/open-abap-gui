import {expect, gridMenu, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const press = async (page, scope, name) => {
  await scope.getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const tools = (page) => page.getByRole("toolbar", {name: "ALV toolbar"});
const window = (page, name) => page.getByRole("dialog", {name, exact: true});
const current = (page) => page.locator("td.gg-state-current");
const names = (page) => page.locator('tr.gg-grid-row td[data-fieldname="NAME"]');
const VALUES = "Determine Values for Filter Criteria";

test("ZCL_GG_EX_247 — finding steps from hit to hit", async ({page, host}) => {
  await openExample(page, host, 247);
  await expect(tools(page).getByRole("button", {name: "Find next"})).toBeDisabled();
  await press(page, tools(page), "Find");
  const find = window(page, "Find");
  await expect(find.getByLabel("Search Direction").locator("option")).toHaveText(["", "From Start of Table Downwards", "From End of Table Upwards",
    "From Cursor Position Downwards", "From Cursor Position Upwards"]);
  await press(page, find, "Continue");
  await expect(find.getByRole("status")).toHaveText("No hits");
  await find.getByLabel("Search Term:").fill("an");
  await find.getByLabel("Display Number of Hits").check();
  await find.getByLabel("Search Term:").press("Enter");
  await expect(find.getByRole("status")).toHaveText("Hits Displayed : 1 From 4");
  await expect(current(page)).toHaveText("Korean");
  await press(page, find, "Continue");
  await expect(find.getByRole("status")).toHaveText("Hits Displayed : 2 From 4");
  await expect(current(page)).toHaveText("Japanese");
  await page.keyboard.press("Escape");
  await expect(find).toHaveCount(0);
  await press(page, tools(page), "Find next");
  await expect(current(page)).toHaveText("German");
  await press(page, tools(page), "Find next");
  await expect(current(page)).toHaveText("Danish");
  await press(page, tools(page), "Find next");
  await expect(current(page)).toHaveText("Danish");
  await expect(page.locator(".wb-statusbar")).toContainText("No further hits found");
});

test("ZCL_GG_EX_247 — direction and whole words", async ({page, host}) => {
  await openExample(page, host, 247);
  await press(page, tools(page), "Find");
  const find = window(page, "Find");
  await find.getByLabel("Search Term:").fill("chinese");
  await find.getByLabel("Search Direction").selectOption("From End of Table Upwards");
  await find.getByLabel("Find only entire word or value").check();
  await press(page, find, "Continue");
  await expect(find.getByRole("status")).toHaveText("Hit displayed : 1");
  await expect(current(page)).toHaveText("Chinese trad.");
  await press(page, find, "Continue");
  await expect(current(page)).toHaveText("Chinese");
  await press(page, find, "Continue");
  await expect(find.getByRole("status")).toHaveText("No further hits found");
  await find.getByLabel("Search Term:").fill("chin");
  await press(page, find, "Continue");
  await expect(find.getByRole("status")).toHaveText("No hits");
});

test("ZCL_GG_EX_247 — values and ranges for a marked column", async ({page, host}) => {
  await openExample(page, host, 247);
  await page.getByRole("columnheader", {name: "Speakers"}).click();
  await gridMenu(page, "Filter", "Set Filter...");
  const values = window(page, VALUES);
  await expect(values.getByRole("rowheader")).toHaveText(["Speakers in Millions"]);
  await values.getByLabel("Speakers in Millions", {exact: true}).fill("90");
  await values.getByLabel("Speakers in Millions to", {exact: true}).fill("400");
  await press(page, values, "Multiple selection Speakers in Millions");
  await values.getByLabel("Speakers in Millions", {exact: true}).nth(1).fill("6");
  await press(page, values, "Continue");
  await expect(names(page)).toHaveText(["Japanese", "German", "English", "Danish"]);
  await submit(page, "Read filter");
  await expect(state(page)).toHaveText("SPEAKERS IBT 90 400; SPEAKERS IEQ 6 ;");
  await gridMenu(page, "Filter", "Delete Filter");
  await expect(names(page)).toHaveCount(7);
});

test("ZCL_GG_EX_247 — the columns of the filter are chosen first", async ({page, host}) => {
  await openExample(page, host, 247);
  await gridMenu(page, "Filter", "Set Filter...");
  const chooser = window(page, "Filter");
  const chosen = chooser.getByRole("group", {name: "Filter criteria"}).getByRole("listitem");
  await expect(chosen).toHaveCount(0);
  await chooser.getByLabel("Name of Language").check();
  await chooser.getByLabel("Rank").check();
  await press(page, chooser, "Add filter criterion");
  await expect(chosen).toHaveText(["Name of Language", "Rank"]);
  await chooser.getByLabel("Rank").check();
  await press(page, chooser, "Remove filter criterion");
  await expect(chosen).toHaveText(["Name of Language"]);
  await press(page, chooser, "Define Values");
  await window(page, VALUES).getByLabel("Name of Language", {exact: true}).fill("*ese*");
  await press(page, window(page, VALUES), "Continue");
  await expect(names(page)).toHaveText(["Chinese", "Chinese trad.", "Japanese"]);
  await gridMenu(page, "Filter", "Set Filter...");
  await expect(chosen).toHaveText(["Name of Language"]);
  await press(page, chooser, "Define Values");
  await press(page, window(page, VALUES), "Delete All Selections");
  await press(page, window(page, VALUES), "Selection Options");
  await window(page, VALUES).getByLabel("Option Name of Language").selectOption({label: "Greater than"});
  await window(page, VALUES).getByLabel("Name of Language", {exact: true}).fill("German");
  await press(page, window(page, VALUES), "Continue");
  await expect(names(page)).toHaveText(["Korean", "Japanese"]);
  await submit(page, "Preset filter");
  await expect(names(page)).toHaveText(["Chinese", "Japanese", "German", "English"]);
  await page.getByRole("columnheader", {name: "Speakers"}).click();
  await gridMenu(page, "Filter", "Set Filter...");
  await expect(window(page, VALUES).getByLabel("Option Speakers in Millions")).toHaveValue("ELT");
  await window(page, VALUES).getByRole("button", {name: "Close window"}).click();
  await expect(window(page, VALUES)).toHaveCount(0);
  await expect(names(page)).toHaveCount(4);
});

test("ZCL_GG_EX_247 — obligatory sorts and columns without totals", async ({page, host}) => {
  await openExample(page, host, 247);
  await page.getByRole("columnheader", {name: "Speakers"}).click();
  await press(page, tools(page), "Sort in descending order");
  await expect(names(page)).toHaveText(["Chinese", "Japanese", "Korean", "Chinese trad.", "English", "German", "Danish"]);
  await submit(page, "Read sorts");
  await expect(state(page)).toHaveText("1 CLASS up 2 SPEAKERS down");
  for (const column of ["Rank", "Number"]) {
    await page.getByRole("columnheader", {name: column}).click();
    await gridMenu(page, "Total", "Total");
    await expect(page.locator("tr.gg-grid-total")).toHaveCount(0);
  }
  await page.getByRole("columnheader", {name: "Speakers"}).click();
  await gridMenu(page, "Total", "Total");
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="SPEAKERS"]')).toHaveText("1,811");
});
