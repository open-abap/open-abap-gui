import {expect, openExample, submit, test} from "../fixtures.mjs";

const tree = (page) => page.locator('[data-control-kind="ALV_TREE"]');
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const row = (page, name) => tree(page).getByRole("row", {name: new RegExp(name)});

test("ZCL_GG_EX_224 — the program fills the context menu of a node", async ({page, host}) => {
  await openExample(page, host, 224);
  await tree(page).getByText("Engine", {exact: true}).click({button: "right"});
  await expect(tree(page).getByRole("menuitem")).toHaveText(["Open Engine", "List children"]);
  await tree(page).getByRole("menuitem", {name: "List children"}).click();
  await expect(state(page)).toHaveText("Engine has Pump, Valve");
  await tree(page).getByText("Valve", {exact: true}).click({button: "right"});
  await expect(tree(page).getByRole("menuitem", {name: "List children"})).toBeDisabled();
  await tree(page).getByRole("menuitem", {name: "Open Valve"}).click();
  await expect(state(page)).toHaveText("OPEN Valve");
});

test("ZCL_GG_EX_224 — an item has a menu of its own", async ({page, host}) => {
  await openExample(page, host, 224);
  await tree(page).getByText("P-100", {exact: true}).click({button: "right"});
  await expect(tree(page).getByRole("menuitem")).toHaveText(["Copy PART"]);
  await tree(page).getByText("1,250", {exact: true}).click({button: "right"});
  await expect(tree(page).getByRole("menuitem")).toHaveText(["Copy STOCK", "Reorder Pump"]);
  await tree(page).getByRole("menuitem", {name: "Reorder Pump"}).click();
  await expect(state(page)).toHaveText("REORDER STOCK of Pump");
});

test("ZCL_GG_EX_224 — the program sets and reads the selection", async ({page, host}) => {
  await openExample(page, host, 224);
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Selected: none");
  await submit(page, "Select two");
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Selected: Pump, Valve");
  await submit(page, "Unselect pump");
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Selected: Valve");
  await submit(page, "List engine");
  await expect(state(page)).toHaveText("Subtree: Engine, Pump, Seal, Valve");
  await submit(page, "Pump to top");
  await expect(state(page)).toHaveText("Pump is at the top");
});
