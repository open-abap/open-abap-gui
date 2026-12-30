import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const tree = (page) => page.locator('[data-control-kind="ALV_TREE"]');
const bar = (page) => page.getByRole("toolbar", {name: "ALV toolbar"});
const labels = (page) => bar(page).locator(".gg-alv-tool-button").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")));
const items = (page, button) => bar(page).locator("details", {has: page.getByLabel(`${button} menu`)}).locator('[role="menuitem"]');
const choose = async (page, button, item) => {
  await bar(page).getByLabel(`${button} menu`).click();
  await bar(page).getByRole("menuitem", {name: item, exact: true}).click();
  await page.waitForLoadState("load");
};
const cell = (page, name, field) => tree(page).locator("tr", {hasText: name}).locator(`td[data-fieldname="${field}"]`);
const heading = (page, name) => tree(page).getByRole("columnheader", {name, exact: true});

test("ZCL_GG_EX_243 — the toolbar has SAP's functions and menus", async ({page, host}) => {
  await openExample(page, host, 243);
  expect(await labels(page)).toEqual(["Expand subtree", "Collapse subtree", "Find", "Total", "Print", "Layout"]);
  await expect(items(page, "Total")).toHaveText(["Total", "Average", "Minimum", "Maximum"]);
  await expect(items(page, "Print")).toHaveText(["Print view", "Print entire hierarchy", "Print preview of view", "Print preview of entire hierarchy"]);
  await expect(items(page, "Layout")).toHaveText(["Select layout...", "Change layout...", "Save layout...", "Manage layout..."]);

  await submit(page, "One by one");
  await expect(state(page)).toHaveText("Average is offered, but not possible");
  expect(await labels(page)).toEqual(["Expand subtree", "Collapse subtree", "Total", "Print", "Layout"]);
  await expect(items(page, "Total")).toHaveText(["Total", "Average", "Minimum"]);
  await expect(items(page, "Total").nth(1)).toBeDisabled();
  await expect(items(page, "Print")).toHaveText(["Print view", "Print preview of entire hierarchy"]);
  await expect(items(page, "Layout")).toHaveText(["Select layout..."]);

  await submit(page, "Groups");
  expect(await labels(page)).toEqual(["Print", "Layout"]);
  await expect(items(page, "Print")).toHaveText(["Print view", "Print preview of entire hierarchy"]);
  await expect(items(page, "Layout")).toHaveText(["Save layout...", "Manage layout..."]);
  await submit(page, "All");
  expect(await labels(page)).toHaveLength(6);
});

test("ZCL_GG_EX_243 — the model knows what the user totals and hides", async ({page, host}) => {
  await openExample(page, host, 243);
  await heading(page, "Trips").click();
  await choose(page, "Total", "Total");
  await expect(cell(page, "North", "TRIPS")).toHaveText("6");
  await submit(page, "Read model");
  await expect(state(page)).toHaveText(/^Columns CARRIER TRIPS WEIGHT, totals TRIPS=\d, layout$/);

  await choose(page, "Layout", "Change layout...");
  const change = tree(page).getByRole("dialog", {name: "Change Layout"});
  await change.getByLabel("Weight", {exact: true}).check();
  await change.getByRole("button", {name: "Remove from the list"}).click();
  await change.getByRole("button", {name: "Continue"}).click();
  await expect(heading(page, "Weight")).toHaveCount(0);
  await choose(page, "Layout", "Save layout...");
  const save = tree(page).getByRole("dialog", {name: "Save as..."});
  await save.getByLabel("Layout", {exact: true}).fill("light");
  await save.getByLabel("User-Specific").check();
  await save.getByRole("button", {name: "Continue"}).click();
  await submit(page, "Read model");
  await expect(state(page)).toHaveText(/^Columns CARRIER TRIPS, totals TRIPS=\d, layout LIGHT$/);

  await choose(page, "Layout", "Change layout...");
  await change.getByLabel("Weight", {exact: true}).check();
  await change.getByRole("button", {name: "Add to the list"}).click();
  await change.getByRole("button", {name: "Continue"}).click();
  await expect(heading(page, "Weight")).toBeVisible();
  await choose(page, "Layout", "Select layout...");
  await tree(page).getByRole("button", {name: "LIGHT"}).click();
  await expect(heading(page, "Weight")).toHaveCount(0);
  await choose(page, "Layout", "Manage layout...");
  await tree(page).getByLabel("Mark LIGHT").check();
  await tree(page).getByRole("button", {name: "Delete layout"}).click();
  await expect(tree(page).getByLabel("Mark LIGHT")).toHaveCount(0);
});

test("ZCL_GG_EX_243 — items, nodes and settings", async ({page, host}) => {
  await openExample(page, host, 243);
  await submit(page, "Items");
  await expect(state(page)).toHaveText(/^Rail\+Road type \d style \d+ editable X checked X$/);
  await expect(cell(page, "Oslo", "CARRIER")).toContainText("Rail+Road");
  await expect(cell(page, "Oslo", "CARRIER").getByRole("checkbox")).toBeChecked();

  await submit(page, "Nodes");
  await expect(state(page)).toHaveText("Tromso by Plane, 9 trips, folder no");
  await expect(cell(page, "Tromso", "TRIPS")).toHaveText("9");
  await expect(tree(page).locator("tr", {hasText: "Tromso"}).locator(".wb-icon use").first()).toHaveAttribute("href", /truck/);

  await submit(page, "Settings");
  await expect(state(page)).toHaveText("Routes: Region, Region and city, 240 pixels X");
  await expect(tree(page).getByRole("heading", {name: "Routes"})).toBeVisible();
  await expect(heading(page, "Region")).toHaveCSS("width", "240px");
});

test("ZCL_GG_EX_243 — a link and a double click reach the program", async ({page, host}) => {
  await openExample(page, host, 243);
  await cell(page, "Oslo", "WEIGHT").getByText("800").click();
  await expect(state(page)).toHaveText("Link WEIGHT of Oslo");
  await cell(page, "Oslo", "TRIPS").getByText("4").dblclick();
  await expect(state(page)).toHaveText("Link WEIGHT of Oslo, double click TRIPS of Oslo");
});
