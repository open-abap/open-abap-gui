import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
// The screen has no title of its own, so its popup shows SAP as well.
const popup = (page) => page.getByRole("dialog", {name: "SAP", exact: true});

test("ZCL_GG_EX_246 — a double click chooses and closes the popup", async ({page, host}) => {
  await openExample(page, host, 246);
  await expect(popup(page)).toHaveCount(0);
  await submit(page, "Choose airline");
  await expect(popup(page)).toHaveAttribute("aria-modal", "true");
  await expect(popup(page).getByRole("heading")).toHaveText("Choose with a double click");
  const box = await popup(page).boundingBox();
  expect([Math.round(box.width), Math.round(box.height)]).toEqual([610, 338]);
  await popup(page).getByRole("cell", {name: "Singapore Airlines"}).dblclick();
  await expect(state(page)).toHaveText("Singapore Airlines was chosen");
  await expect(popup(page)).toHaveCount(0);
});

test("ZCL_GG_EX_246 — the functions are at the bottom of the popup", async ({page, host}) => {
  await openExample(page, host, 246);
  await submit(page, "With functions");
  const toolbar = popup(page).getByRole("toolbar");
  const names = await toolbar.getByRole("button").evaluateAll((all) => all.map((b) => b.title));
  expect(names).toEqual(["Continue", "Details", "Select all", "Deselect all", "Sort in ascending order", "Sort in descending order", "Find",
    "Set Filter", "Total", "Print", "Change Layout"]);
  expect((await toolbar.boundingBox()).y).toBeGreaterThan((await popup(page).getByRole("table").boundingBox()).y);
  await expect(page.getByRole("button", {name: "Plain popup"}).click({timeout: 500})).rejects.toThrow();
  await popup(page).getByRole("columnheader", {name: "Flights"}).click();
  await toolbar.getByRole("button", {name: "Sort in descending order"}).click();
  await expect(popup(page).locator("tbody tr").first()).toContainText("Lufthansa");
  await toolbar.getByRole("button", {name: "Select all", exact: true}).click();
  await page.waitForLoadState("load");
  await popup(page).getByRole("button", {name: "Continue"}).click();
  await expect(popup(page)).toHaveCount(0);
  await submit(page, "What is marked?");
  await expect(state(page)).toHaveText("4 rows are marked");
});

test("ZCL_GG_EX_246 — keys and the close button", async ({page, host}) => {
  await openExample(page, host, 246);
  await submit(page, "Plain popup");
  await expect(popup(page).getByRole("toolbar").getByRole("button")).toHaveCount(1);
  await page.keyboard.press("Escape");
  await expect(popup(page)).toHaveCount(0);
  await expect(state(page)).toHaveText("No functions");
  await submit(page, "Plain popup");
  await page.keyboard.press("Enter");
  await expect(popup(page)).toHaveCount(0);
  await submit(page, "Plain popup");
  await popup(page).getByRole("button", {name: "Close"}).click();
  await expect(popup(page)).toHaveCount(0);
});

test("ZCL_GG_EX_246 — a hierarchical-sequential list in a popup", async ({page, host}) => {
  await openExample(page, host, 246);
  await submit(page, "Bookings");
  await expect(state(page)).toHaveText("Binding of 1 field");
  await expect(popup(page).locator("tbody tr")).toHaveCount(7);
  await popup(page).getByRole("button", {name: "Continue"}).click();
  await expect(popup(page)).toHaveCount(0);
});
