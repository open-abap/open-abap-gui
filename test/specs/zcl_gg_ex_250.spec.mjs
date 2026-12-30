import {expect, openExample, statusMessage, test} from "../fixtures.mjs";

const top = (page) => page.locator(".gg-salv-top-of-list").filter({visible: true});
const end = (page) => page.locator(".gg-salv-end-of-list").filter({visible: true});
const start = async (page, host, kind) => {
  await openExample(page, host, 250);
  await page.getByLabel(kind, {exact: true}).check();
  await page.keyboard.press("F8");
  await expect(top(page)).toBeVisible();
  await page.waitForLoadState("load");
};

test("ZCL_GG_EX_250 — a form above the table and another on paper", async ({page, host}) => {
  await start(page, host, "Table");
  await expect(top(page).locator(".gg-salv-form-header")).toHaveText("Stock as table");
  await expect(top(page).getByRole("group", {name: "Lines:"})).toHaveText("3");
  await expect(top(page).locator(".gg-salv-form-flow").first()).toContainText("plants and materials");
  await expect(top(page).getByText("Units", {exact: true})).toHaveAttribute("title", "Pieces");
  await expect(top(page).getByText("Units: Pieces")).toBeVisible();
  // The form stands between the functions and the list, and stays there.
  const toolbar = await page.getByRole("toolbar", {name: "ALV toolbar"}).boundingBox();
  const form = await top(page).boundingBox();
  const list = await page.locator(".gg-alv-grid-area").boundingBox();
  expect(form.y).toBeGreaterThan(toolbar.y);
  expect(list.y).toBeGreaterThan(form.y);
  await page.locator('th[data-fieldname="QUANTITY"]').click();
  await page.getByRole("button", {name: "Sort in descending order"}).click();
  await expect(page.locator('tr.gg-grid-row td[data-fieldname="QUANTITY"]')).toHaveText(["140", "30", "12"]);
  await expect(top(page)).toContainText("Stock as table");
  await expect(end(page)).toHaveText("End of table");
  await page.emulateMedia({media: "print"});
  await expect(top(page)).toHaveText("Printed table");
  await expect(end(page)).toHaveText("End of table");
});

const names = (page) => page.getByRole("toolbar", {name: "ALV toolbar"}).getByRole("button").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")));
const menu = async (page, name) => {
  const open = page.locator("details.wb-menu-dropdown").filter({has: page.locator("summary", {hasText: name})});
  await open.locator("summary").click();
  return open;
};
const entries = async (page, name) => {
  const open = await menu(page, name);
  const texts = await open.locator(".wb-menu-action").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label") || b.textContent));
  await open.locator("summary").click();
  return texts;
};
const quantities = (page) => page.locator('tr.gg-grid-row td[data-fieldname="QUANTITY"]');

test("ZCL_GG_EX_250 — the functions of the full screen are its GUI status", async ({page, host}) => {
  await start(page, host, "Table");
  expect(await names(page)).toEqual(["Details", "Select all", "Deselect all", "Sort in ascending order", "Sort in descending order", "Set Filter", "Total",
    "Print Preview", "Spreadsheet", "Local File", "Mail Recipient", "Change Layout", "Information"]);
  expect(await entries(page, "List")).toEqual(["Print Preview", "Print", "Export", "Spreadsheet...", "Local File...", "HTML Download", "Send", "Mail Recipient", "Exit"]);
  expect(await entries(page, "Edit")).toEqual(["Select All", "Deselect All", "Set Filter", "Delete Filter", "Sort in Ascending Order", "Sort in Descending Order",
    "Calculate", "Total", "Mean Value", "Minimum", "Maximum", "Subtotals...", "Find", "Find Next", "Cancel"]);
  expect(await entries(page, "Goto")).toEqual(["Back"]);
  expect(await entries(page, "Settings")).toEqual(["Layout", "Change...", "Define Totals Drilldown...", "Information"]);

  // An entry works on the column the user marked, as its button does.
  await page.locator('th[data-fieldname="QUANTITY"]').click();
  await (await menu(page, "Edit")).getByRole("button", {name: "Sort in Ascending Order"}).click();
  await expect(quantities(page)).toHaveText(["12", "30", "140"]);
  await page.locator('th[data-fieldname="QUANTITY"]').click();
  const edit = await menu(page, "Edit");
  await expect(edit.getByRole("button", {name: "Subtotals..."})).toBeDisabled();
  await expect(edit.getByRole("button", {name: "Maximum"})).toBeHidden();
  await edit.getByRole("menuitem", {name: "Calculate"}).hover();
  await edit.getByRole("button", {name: "Maximum"}).click();
  await expect(page.locator('tfoot td[data-fieldname="QUANTITY"]')).toHaveText("140");
  expect(await names(page)).toContain("Subtotals");
});

test("ZCL_GG_EX_250 — the keys of the menus", async ({page, host}) => {
  await start(page, host, "Table");
  await page.keyboard.press("F5");
  await expect(page.locator('tr.gg-grid-row[aria-selected="true"]')).toHaveCount(3);
  await page.keyboard.press("F6");
  await expect(page.locator('tr.gg-grid-row[aria-selected="true"]')).toHaveCount(0);
  await page.keyboard.press("Control+f");
  const find = page.getByRole("dialog", {name: "Find"});
  await find.getByRole("textbox").first().fill("Hose");
  await page.keyboard.press("Enter");
  await expect(page.locator("td.gg-state-current")).toHaveText("Hose");
  await page.keyboard.press("Escape");
  await expect(find).toHaveCount(0);
  await expect(top(page)).toContainText("Stock as table");
  // The standard toolbar finds in the grid too.
  await page.locator(".wb-commandbar").getByRole("button", {name: "Find", exact: true}).click();
  await expect(find).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(find).toHaveCount(0);
  const download = page.waitForEvent("download");
  await page.keyboard.press("Control+Shift+F9");
  expect((await download).suggestedFilename()).toBe("table.csv");
  await page.keyboard.press("F3");
  await expect(page.getByLabel("Table", {exact: true})).toBeVisible();
});

test("ZCL_GG_EX_250 — the hierarchical list and the tree have one too", async ({page, host}) => {
  await start(page, host, "Hierarchical list");
  await expect(statusMessage(page)).toHaveText("1 field, expanded X by OPEN");
  await expect(top(page)).toContainText("Stock as hierarchy");
  await expect(end(page)).toHaveText("End of hierarchy");
  await start(page, host, "Tree");
  await expect(top(page)).toContainText("Stock as tree");
  await expect(end(page)).toHaveText("End of tree");
  await expect(page.getByRole("tree")).toContainText("Oslo");
});
