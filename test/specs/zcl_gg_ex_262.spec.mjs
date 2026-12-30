import {expect, openExample, statusMessage, test} from "../fixtures.mjs";

const start = async (page, host, short = false) => {
  await openExample(page, host, 262);
  if (short) await page.getByLabel("Short status").check();
  await page.keyboard.press("F8");
  await expect(page.locator("tr.gg-grid-row")).toHaveCount(3);
  await page.waitForLoadState("load");
};
const toolbar = (page) => page.getByRole("toolbar", {name: "Application GUI status"});
const button = (page, name) => toolbar(page).getByRole("button", {name, exact: true});
const cells = (page, field) => page.locator(`tr.gg-grid-row td[data-fieldname="${field}"]`);
const pick = (page, row) => page.locator("tr.gg-grid-row").nth(row).locator(".gg-alv-row-selector").click();
const menu = async (page, name) => {
  const open = page.locator("details.wb-menu-dropdown").filter({has: page.locator("summary", {hasText: name})});
  await open.locator("summary").click();
  return open;
};

test("ZCL_GG_EX_262 — the program's status replaces the ALV toolbar", async ({page, host}) => {
  await start(page, host);
  await expect(page.getByRole("toolbar", {name: "ALV toolbar"})).toHaveCount(0);
  // Graphic is not a function of this list, so the status shows no button for it.
  expect(await toolbar(page).getByRole("button").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")))).toEqual(
    ["Details", "Sort Ascending", "Sort Descending", "Set Filter", "Total", "Local File", "Release", "Block"]);
  await expect(page.locator("details.wb-menu-dropdown summary").filter({hasText: /Order|Edit|Goto/})).toHaveCount(3);
  const edit = await menu(page, "Edit");
  await expect(edit.getByRole("button", {name: "Delete Filter"})).toBeDisabled();
});

test("ZCL_GG_EX_262 — functions of the ALV run in the list", async ({page, host}) => {
  await start(page, host);
  await page.locator('th[data-fieldname="NETWR"]').click();
  await button(page, "Sort Ascending").click();
  await expect(cells(page, "NETWR")).toHaveText(["100", "200", "300"]);
  await page.locator('th[data-fieldname="NETWR"]').click();
  await (await menu(page, "Edit")).getByRole("button", {name: "Sort Descending"}).click();
  await expect(cells(page, "NETWR")).toHaveText(["300", "200", "100"]);
  await page.locator('th[data-fieldname="NETWR"]').click();
  await button(page, "Total").click();
  await expect(page.locator('tfoot td[data-fieldname="NETWR"]')).toHaveText("600");
  const download = page.waitForEvent("download");
  await button(page, "Local File").click();
  expect((await download).suggestedFilename()).toBe("table.csv");
});

test("ZCL_GG_EX_262 — functions of the program are events", async ({page, host}) => {
  await start(page, host);
  await button(page, "Release").click();
  await expect(statusMessage(page)).toHaveText("Select an order first");
  await pick(page, 1);
  await button(page, "Release").click();
  await expect(statusMessage(page)).toHaveText("Released: 1");
  await expect(cells(page, "STATUS")).toHaveText(["Open", "Released", "Open"]);
  // The keys of the status run them as well.
  await page.keyboard.press("F6");
  await expect(statusMessage(page)).toHaveText("Blocked: 1");
  await expect(cells(page, "STATUS")).toHaveText(["Open", "Blocked", "Open"]);
  await (await menu(page, "Order")).getByRole("button", {name: "Status Info"}).click();
  await expect(statusMessage(page)).toHaveText("Status ORDERS, own program: yes");
  await page.keyboard.press("F3");
  await expect(page.getByLabel("Short status")).toBeVisible();
});

test("ZCL_GG_EX_262 — without functions of the ALV only the program's are left", async ({page, host}) => {
  await start(page, host, true);
  await expect(toolbar(page).getByRole("button")).toHaveCount(1);
  // The menu bar of this status has one of the menus only.
  await expect(page.locator("details.wb-menu-dropdown summary").filter({hasText: /Order|Edit|Goto/})).toHaveText(["Order"]);
  await page.keyboard.press("F5");
  await expect(statusMessage(page)).toHaveText("Select an order first");
});
