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
const tab = async (page, scope, name) => {
  await scope.getByRole("tab", {name, exact: true}).click();
  await page.waitForLoadState("load");
  await expect(scope.getByRole("tab", {name, exact: true})).toHaveAttribute("aria-selected", "true");
};
const headings = (page) => page.locator("th.gg-grid-column");
const cells = (page, field) => page.locator(`tr.gg-grid-row td[data-fieldname="${field}"]`);
const change = (page) => page.getByRole("dialog", {name: "Change Layout"});
const list = (page, name) => change(page).getByRole("group", {name, exact: true});
const order = (page, name) => list(page, name).getByRole("listitem").locator("label");

test("ZCL_GG_EX_249 — columns are shown, hidden and moved", async ({page, host}) => {
  await openExample(page, host, 249);
  await gridMenu(page, "Layout", "Change Layout...");
  await expect(change(page).getByRole("tab")).toHaveText(["Displayed Columns", "Sort Order", "Filter", "Display"]);
  await expect(order(page, "Displayed Columns")).toHaveText(["Carrier", "City", "Seats", "Booked"]);
  await expect(order(page, "Column Set")).toHaveText(["Plane"]);
  // A double click takes a column over at once.
  await order(page, "Column Set").getByText("Plane").dblclick();
  await expect(order(page, "Displayed Columns")).toHaveText(["Carrier", "City", "Seats", "Booked", "Plane"]);
  await list(page, "Displayed Columns").getByLabel("Plane", {exact: true}).check();
  await press(page, change(page), "Move up");
  await expect(order(page, "Displayed Columns")).toHaveText(["Carrier", "City", "Seats", "Plane", "Booked"]);
  await press(page, change(page), "Move to the top");
  await press(page, change(page), "Move down");
  await expect(order(page, "Displayed Columns")).toHaveText(["Carrier", "Plane", "City", "Seats", "Booked"]);
  await list(page, "Displayed Columns").getByLabel("Plane", {exact: true}).uncheck();
  await list(page, "Displayed Columns").getByLabel("Carrier", {exact: true}).check();
  await press(page, change(page), "Move to the bottom");
  await press(page, change(page), "Remove from the list");
  await press(page, change(page), "Continue");
  await expect(change(page)).toHaveCount(0);
  await expect(headings(page)).toHaveText(["Plane", "City", "Seats", "Booked"]);
});

test("ZCL_GG_EX_249 — nothing changes when the window is cancelled", async ({page, host}) => {
  await openExample(page, host, 249);
  await gridMenu(page, "Layout", "Change Layout...");
  await order(page, "Displayed Columns").getByText("City").dblclick();
  await expect(order(page, "Displayed Columns")).toHaveCount(3);
  await page.keyboard.press("Escape");
  await expect(change(page)).toHaveCount(0);
  await expect(headings(page)).toHaveText(["Carrier", "City", "Seats", "Booked"]);
});

test("ZCL_GG_EX_249 — totals, sort order, filter and display are saved in a layout", async ({page, host}) => {
  await openExample(page, host, 249);
  await gridMenu(page, "Layout", "Change Layout...");
  await expect(change(page).getByLabel("Aggregation City")).toHaveCount(0);
  await change(page).getByLabel("Aggregation Seats").selectOption("Total");
  await change(page).getByLabel("Aggregation Booked").selectOption("Maximum");
  await tab(page, change(page), "Sort Order");
  await order(page, "Column Set").getByText("Carrier").dblclick();
  await expect(order(page, "Sort criteria")).toHaveText(["Carrier"]);
  await change(page).getByLabel("Sort Direction Carrier").selectOption("D");
  await change(page).getByLabel("Subtotal Carrier").check();
  await tab(page, change(page), "Filter");
  await list(page, "Column Set").getByLabel("Seats", {exact: true}).check();
  await press(page, change(page), "Add filter criterion");
  await press(page, change(page), "Define Values");
  const values = page.getByRole("dialog", {name: "Determine Values for Filter Criteria"});
  await values.getByLabel("Seats", {exact: true}).fill("100");
  await values.getByLabel("Seats to", {exact: true}).fill("200");
  await press(page, values, "Continue");
  await expect(change(page).getByRole("tab", {name: "Filter"})).toHaveAttribute("aria-selected", "true");
  await tab(page, change(page), "Display");
  await change(page).getByLabel("With striped patt.").check();
  await press(page, change(page), "Save As...");

  const save = page.getByRole("dialog", {name: "Change Layout"});
  await expect(save.getByLabel("Layout", {exact: true})).toHaveValue("/");
  await tab(page, save, "Save with");
  await expect(save.getByLabel("Sorting")).toBeChecked();
  await expect(save.getByLabel("Filter")).toBeChecked();
  await tab(page, save, "Save as...");
  await save.getByLabel("Layout", {exact: true}).fill("/full");
  await save.getByLabel("Name:").fill("Totals by carrier");
  await press(page, save, "Continue");
  await expect(cells(page, "CITY")).toHaveText(["Oslo", "Berlin", "Berlin"]);
  await expect(page.locator('tr.gg-grid-subtotal td[data-fieldname="SEATS"]')).toHaveText(["240", "180"]);
  await expect(page.locator('tr.gg-grid-total td[data-fieldname="BOOKED"]')).toHaveText("100");
  await submit(page, "Read layout");
  await expect(state(page)).toHaveText('Layout /FULL: CARRIER CITY SEATSX BOOKEDB, stripes "X"');

  // Another run chooses the layout from the list.
  await openExample(page, host, 249);
  await expect(cells(page, "CITY")).toHaveCount(4);
  await gridMenu(page, "Layout", "Choose Layout...");
  const choose = page.getByRole("dialog", {name: "Choose Layout"});
  await choose.getByLabel("Layout Setting").selectOption("User-Specific");
  await expect(choose.getByRole("button", {name: "/FULL"})).toHaveCount(0);
  await choose.getByLabel("Layout Setting").selectOption("Standard");
  await choose.getByLabel("Mark /FULL").check();
  await press(page, choose, "Continue");
  await expect(cells(page, "CITY")).toHaveText(["Oslo", "Berlin", "Berlin"]);
  await submit(page, "Read layout");
  await expect(state(page)).toHaveText('Layout /FULL: CARRIER CITY SEATSX BOOKEDB, stripes "X"');

  await gridMenu(page, "Layout", "Manage Layouts...");
  const manage = page.getByRole("dialog", {name: "Layout: Management"});
  await manage.getByLabel("Mark /FULL").check();
  await press(page, manage, "Define default setting");
  await expect(manage.getByRole("img", {name: "Default"})).toHaveCount(1);
  await openExample(page, host, 249);
  await expect(cells(page, "CITY")).toHaveCount(3);
  await gridMenu(page, "Layout", "Manage Layouts...");
  await manage.getByLabel("Mark /FULL").check();
  await press(page, manage, "Delete layout");
  await expect(manage.locator("tbody tr")).toHaveCount(0);
});
