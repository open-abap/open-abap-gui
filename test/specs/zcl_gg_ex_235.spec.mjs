import {expect, gridMenu, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const toolbar = (page) => page.getByRole("toolbar", {name: "ALV toolbar"});
const labels = (page) => toolbar(page).getByRole("button").evaluateAll((all) => all.map((b) => b.getAttribute("aria-label")));

test("ZCL_GG_EX_235 — all functions and the default set", async ({page, host}) => {
  await openExample(page, host, 235);
  await expect(toolbar(page)).toHaveCount(0);
  await submit(page, "All");
  await expect(state(page)).toHaveText("All functions");
  expect(await labels(page)).toEqual(["Details", "Sort in ascending order", "Sort in descending order", "Find", "Find next", "Filter",
    "Total", "Subtotals", "Print", "Views", "Export", "Change Layout"]);
  // Without a total there is nothing to subtotal, without a search nothing to continue.
  await expect(toolbar(page).getByRole("button", {name: "Subtotals"})).toBeDisabled();
  await expect(toolbar(page).getByRole("button", {name: "Find next"})).toBeDisabled();
  await submit(page, "Default set");
  await expect(state(page)).toHaveText("Default functions");
  expect(await labels(page)).toEqual(["Sort in ascending order", "Sort in descending order", "Find", "Find next", "Filter",
    "Total", "Subtotals", "Print", "Change Layout"]);
  await submit(page, "None");
  await expect(state(page)).toHaveText("No generic functions");
  await expect(toolbar(page)).toHaveCount(0);
});

test("ZCL_GG_EX_235 — single functions and groups", async ({page, host}) => {
  await openExample(page, host, 235);
  await submit(page, "One by one");
  await expect(state(page)).toHaveText("Single functions");
  // A menu that is left with one function is a plain button.
  expect(await labels(page)).toEqual(["Details", "Sort in ascending order", "Find", "Set Filter", "Total", "Print", "Local File", "Change Layout"]);
  await submit(page, "By group");
  await expect(state(page)).toHaveText("Groups of functions");
  expect(await labels(page)).toEqual(["Sort in ascending order", "Sort in descending order", "Filter", "Total", "Subtotals", "Export", "Change Layout"]);
  await page.locator('th[data-fieldname="QUANTITY"]').click();
  await gridMenu(page, "Total", "Maximum");
  await expect(page.locator("tfoot")).toBeVisible();
  await expect(toolbar(page).getByRole("button", {name: "Subtotals"})).toBeEnabled();
});

test("ZCL_GG_EX_235 — the list output and back to the grid", async ({page, host}) => {
  await openExample(page, host, 235);
  await submit(page, "View group");
  expect(await labels(page)).toEqual(["Views"]);
  await toolbar(page).getByRole("button", {name: "Views"}).click();
  await expect(page.getByRole("menuitem", {name: "Grid"})).toBeDisabled();
  await page.getByRole("menuitem", {name: "List Output"}).click();
  await expect(page.locator(".gg-alv-list-output tbody tr")).toHaveCount(3);
  await gridMenu(page, "Views", "Grid");
  await expect(page.locator(".gg-alv-list-output")).toHaveCount(0);
});

test("ZCL_GG_EX_235 — hidden, locked and own functions", async ({page, host}) => {
  await openExample(page, host, 235);
  await submit(page, "Hide one");
  await expect(state(page)).toHaveText("No descending sort to hide");
  await submit(page, "All");
  await submit(page, "Hide one");
  await expect(state(page)).toHaveText("Descending: , still an item: X");
  await expect(toolbar(page).getByRole("button", {name: "Sort in descending order"})).toHaveCount(0);

  await submit(page, "Own");
  const all = await labels(page);
  expect(all[0]).toBe("Home");
  expect(all.at(-1)).toBe("Order");
  await expect(toolbar(page).getByRole("button", {name: "Order", exact: true}).locator("svg")).toBeVisible();
  await toolbar(page).getByRole("button", {name: "Home"}).click();
  await expect(state(page)).toHaveText("ZHOME pressed");
  await submit(page, "Own");
  await expect(state(page)).toHaveText("The functions are there already");

  await submit(page, "Names");
  await expect(state(page)).toHaveText(/^\d+ generic, 2 own; &SORT_ASC generic: X$/);
  await submit(page, "Lock two");
  await expect(state(page)).toHaveText("Find visible: X, enabled: no");
  await expect(toolbar(page).getByRole("button", {name: "Find", exact: true})).toBeDisabled();
  await expect(toolbar(page).getByRole("button", {name: "Order", exact: true})).toBeDisabled();
  await submit(page, "Remove");
  await expect(state(page)).toHaveText("Order (Order more) is gone");
  await expect(toolbar(page).getByRole("button", {name: "Order", exact: true})).toHaveCount(0);
  await submit(page, "Remove");
  await expect(state(page)).toHaveText("Nothing to drop");
});
