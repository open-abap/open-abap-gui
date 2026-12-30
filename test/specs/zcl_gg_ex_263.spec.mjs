import {clickHelp, expect, openExample, statusMessage, test} from "../fixtures.mjs";

const field = (page, name) => page.locator(`[name="${name}"]`);
const help = (page) => page.getByRole("dialog", {name: "Value help"});
const run = async (page) => {
  await page.keyboard.press("F8");
  await expect(page.locator("tr.gg-grid-row")).toHaveCount(2);
  await page.waitForLoadState("load");
};
const save = async (page, name, text, standard = false) => {
  await page.getByRole("button", {name: "Save Layout"}).click();
  const dialog = page.getByRole("dialog", {name: "Save as..."});
  await dialog.getByLabel("Layout", {exact: true}).fill(name);
  await dialog.getByLabel("Name:").fill(text);
  if (standard) await dialog.getByLabel("Default setting").check();
  await page.keyboard.press("Enter");
  await expect(dialog).toHaveCount(0);
};

// The layouts live as long as the server, so one test goes through all steps.
test("ZCL_GG_EX_263 — a layout is saved, listed, checked and preset", async ({page, host}) => {
  await openExample(page, host, 263);
  await expect(field(page, "P_VARI")).toHaveValue("");
  await field(page, "P_VARI").focus();
  await page.keyboard.press("F4");
  await expect(statusMessage(page)).toHaveText("No layouts saved yet");
  await expect(help(page)).toHaveCount(0);

  await run(page);
  await save(page, "/ALL", "All columns");
  await page.locator('th[data-fieldname="NETWR"]').click();
  await page.getByRole("button", {name: "Sort in ascending order"}).click();
  await expect(page.locator('tr.gg-grid-row td[data-fieldname="NETWR"]')).toHaveText(["100", "300"]);
  await save(page, "/CHEAP", "Cheapest first", true);

  // F4 lists the names with their descriptions, whichever way it is asked for.
  await openExample(page, host, 263);
  await expect(field(page, "P_VARI")).toHaveValue("/CHEAP");
  for (const name of ["P_VARI", "P_VARI2"]) {
    await field(page, name).focus();
    await page.keyboard.press("F4");
    await expect(help(page).getByRole("option")).toHaveText(["/ALL All columns", "/CHEAP Cheapest first"]);
    await help(page).getByRole("option", {name: "/ALL"}).dblclick();
    await expect(field(page, name)).toHaveValue("/ALL");
  }
  await field(page, "P_VARI").fill("/NONE");
  await page.keyboard.press("F8");
  await expect(statusMessage(page)).toHaveText("Layout /NONE does not exist");
  await field(page, "P_VARI").fill("/CHEAP");
  await run(page);
  await expect(page.locator('tr.gg-grid-row td[data-fieldname="NETWR"]')).toHaveText(["100", "300"]);
});
