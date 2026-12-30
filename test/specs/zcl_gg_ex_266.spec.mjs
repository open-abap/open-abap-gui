import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const menu = (page) => page.locator(".gg-context-popup>.gg-menu");
const rightClick = (page, name) => page.getByRole("cell", {name, exact: true}).click({button: "right"});

test("ZCL_GG_EX_266 — the program adds to the standard menu", async ({page, host}) => {
  await openExample(page, host, 266);
  await rightClick(page, "Contoso");
  await expect(menu(page).getByRole("menuitem")).toHaveText(["Copy Text", "Hide", "Show...", "Optimize Width", "Freeze to Column", "Unfreeze Columns",
    "Sort in Ascending Order", "Sort in Descending Order", "Find...", "Set Filter...", "Spreadsheet...", "Open order"]);
  await menu(page).getByRole("menuitem", {name: "Open order"}).click();
  await expect(state(page)).toHaveText("OPEN for Contoso");
  await expect(menu(page)).toHaveCount(0);
});

test("ZCL_GG_EX_266 — the menu of a GUI status", async ({page, host}) => {
  await openExample(page, host, 266);
  await submit(page, "Menu of status");
  await rightClick(page, "Fabrikam");
  await expect(menu(page).locator(">li")).toHaveCount(5);
  await expect(menu(page).locator(">li[role=separator]")).toHaveCount(1);
  await expect(menu(page).getByRole("menuitem", {name: "Cancel order"})).toBeDisabled();
  await menu(page).getByRole("menuitem", {name: "Send"}).click();
  await menu(page).getByRole("menuitem", {name: "By fax"}).click();
  await expect(state(page)).toHaveText("FAX for Fabrikam");
});

test("ZCL_GG_EX_266 — a menu merged from another one, and none", async ({page, host}) => {
  await openExample(page, host, 266);
  await submit(page, "Merged menu");
  await rightClick(page, "Contoso");
  await expect(menu(page).getByRole("menuitem")).toHaveText(["Open order", "Write note", "Print label"]);
  await menu(page).getByRole("menuitem", {name: "Print label"}).click();
  await expect(state(page)).toHaveText("LABEL for Contoso");
  await submit(page, "No status");
  await rightClick(page, "Contoso");
  await expect(statusMessage(page)).toHaveText("Status UNKNOWN does not exist");
  await expect(menu(page)).toHaveCount(0);
  await submit(page, "No menu");
  await rightClick(page, "Contoso");
  await expect(menu(page)).toHaveCount(0);
});
