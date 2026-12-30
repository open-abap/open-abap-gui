import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

const tree = (page) => page.locator('[data-control-kind="ALV_TREE"]');
const bar = (page) => page.getByRole("toolbar", {name: "ALV toolbar"});
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const node = (page, name) => tree(page).locator("tr", {hasText: name});
const cell = (page, name, field) => node(page, name).locator(`td[data-fieldname="${field}"]`);
const heading = (page, name) => tree(page).getByRole("columnheader", {name, exact: true});
const choose = async (page, button, item) => {
  await bar(page).getByLabel(`${button} menu`).click();
  await bar(page).getByRole("menuitem", {name: item, exact: true}).click();
  await page.waitForLoadState("load");
};

test("ZCL_GG_EX_225 — the toolbar has SAP's functions in SAP's order", async ({page, host}) => {
  await openExample(page, host, 225);
  await expect(bar(page).locator("[data-toolbar-button-type]")).toHaveCount(6);
  const labels = await bar(page).locator("[data-toolbar-button-type]").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")));
  expect(labels).toEqual(["Expand subtree", "Collapse subtree", "Find", "Total", "Print", "Layout"]);
  await bar(page).getByLabel("Total menu").click();
  await expect(bar(page).getByRole("menuitem")).toHaveText(["Total", "Average", "Minimum", "Maximum"]);
});

test("ZCL_GG_EX_225 — totals work on the marked columns", async ({page, host}) => {
  await openExample(page, host, 225);
  await expect(cell(page, "July", "SEATS")).toHaveText("1,220");
  await expect(cell(page, "June", "SEATS")).toHaveText("680");
  await choose(page, "Total", "Total");
  await expect(statusMessage(page)).toHaveText("Select at least one column");

  await heading(page, "Price").click();
  await submit(page, "Read columns");
  await expect(state(page)).toHaveText("Marked: PRICE");
  await expect(heading(page, "Price")).toHaveAttribute("aria-selected", "true");
  await choose(page, "Total", "Total");
  await expect(cell(page, "June", "PRICE")).toHaveText("2,000.50");
  await choose(page, "Total", "Average");
  await expect(cell(page, "June", "PRICE")).toHaveText("1,000.25");

  await heading(page, "Occupied").click({modifiers: ["Control"]});
  await submit(page, "Read columns");
  await expect(state(page)).toHaveText("Marked: PRICE OCCUPIED");
  await choose(page, "Total", "Maximum");
  await expect(cell(page, "June", "PRICE")).toHaveText("1,101.50");
  await expect(cell(page, "June", "OCCUPIED")).toHaveText("350");
  // A click leaves one column marked, also when it was marked before; Ctrl takes a mark away.
  await heading(page, "Price").click();
  await submit(page, "Read columns");
  await expect(state(page)).toHaveText("Marked: PRICE");
  await heading(page, "Price").click();
  await heading(page, "Price").click({modifiers: ["Control"]});
  await submit(page, "Read columns");
  await expect(state(page)).toHaveText("Marked: none");
});

test("ZCL_GG_EX_225 — a layout hides a column, is saved and chosen again", async ({page, host}) => {
  await openExample(page, host, 225);
  await choose(page, "Layout", "Change layout...");
  const change = tree(page).getByRole("dialog", {name: "Change Layout"});
  await change.getByLabel("Price", {exact: true}).check();
  await change.getByRole("button", {name: "Remove from the list"}).click();
  await change.getByRole("button", {name: "Continue"}).click();
  await expect(heading(page, "Price")).toHaveCount(0);

  await choose(page, "Layout", "Save layout...");
  const save = tree(page).getByRole("dialog", {name: "Save as..."});
  await save.getByRole("button", {name: "Continue"}).click();
  await expect(save.getByRole("alert")).toHaveText("Enter a name for the layout");
  await save.getByLabel("Layout", {exact: true}).fill("noprice");
  await save.getByLabel("Name:").fill("Without price");
  await save.getByRole("button", {name: "Continue"}).click();
  await expect(save.getByRole("alert")).toHaveText('The name of a standard layout must begin with "/"');
  await save.getByLabel("User-Specific").check();
  await save.getByRole("button", {name: "Continue"}).click();
  await expect(save).toHaveCount(0);

  await choose(page, "Layout", "Change layout...");
  await change.getByLabel("Price", {exact: true}).check();
  await change.getByRole("button", {name: "Add to the list"}).click();
  await change.getByRole("button", {name: "Continue"}).click();
  await expect(heading(page, "Price")).toBeVisible();
  await choose(page, "Layout", "Select layout...");
  await tree(page).getByRole("button", {name: "NOPRICE"}).click();
  await expect(heading(page, "Price")).toHaveCount(0);

  await choose(page, "Layout", "Manage layouts...");
  await tree(page).getByLabel("Mark NOPRICE").check();
  await tree(page).getByRole("button", {name: "Delete layout"}).click();
  await tree(page).getByRole("button", {name: "Continue"}).click();
  await choose(page, "Layout", "Select layout...");
  await expect(tree(page).getByRole("dialog", {name: "Choose Layout"}).locator("tbody tr")).toHaveCount(0);
});

test("ZCL_GG_EX_225 — printing takes the view or the entire hierarchy", async ({page, host}) => {
  await page.addInitScript(() => {
    window.print = () => {
      window.printed = (window.printed || 0) + 1;
    };
  });
  await openExample(page, host, 225);
  await expect(node(page, "LH 400")).toBeHidden();
  await choose(page, "Print", "Print view");
  expect(await page.evaluate(() => window.printed)).toBe(1);
  await page.emulateMedia({media: "print"});
  await expect(node(page, "LH 400")).toBeHidden();
  await page.emulateMedia({media: "screen"});
  await choose(page, "Print", "Print entire hierarchy");
  expect(await page.evaluate(() => window.printed)).toBe(2);
  await page.emulateMedia({media: "print"});
  await expect(node(page, "LH 400")).toBeVisible();
});

test("ZCL_GG_EX_225 — the program leaves functions out", async ({page, host}) => {
  await openExample(page, host, 225);
  await submit(page, "Fewer functions");
  await expect(bar(page).getByLabel("Total")).toHaveCount(0);
  await bar(page).getByLabel("Print menu").click();
  await expect(bar(page).getByRole("menuitem")).toHaveText(["Print view", "Print preview of view"]);
});
