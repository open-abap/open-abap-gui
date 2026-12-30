import {expect, openExample, submit, test} from "../fixtures.mjs";

const labels = (page) => page.locator(".gg-tree-node .gg-tree-label");
const node = (page, key) => page.locator(`[data-node-key="${key}"]`);
const label = (page, key) => node(page, key).locator(".gg-tree-label");
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");

test("ZCL_GG_EX_227 — places, moves, changes and deletes nodes", async ({page, host}) => {
  await openExample(page, host, 227);
  await expect(labels(page)).toHaveText(["Europe", "Berlin", "Copenhagen", "Paris", "Rome", "America", "New York"]);
  await submit(page, "Move Rome");
  await expect(state(page)).toHaveText("Rome moved to America, Europe stays");
  await expect(labels(page)).toHaveText(["Europe", "Berlin", "Copenhagen", "Paris", "America", "Rome", "New York"]);
  await submit(page, "Change nodes");
  await expect(node(page, "CPH")).toHaveCount(0);
  await expect(node(page, "PAR")).toHaveAttribute("aria-disabled", "true");
  await expect(node(page, "ROM").locator(".gg-tree-node-icon")).toHaveCount(0);
  await submit(page, "Delete America");
  await expect(state(page)).toHaveText("Top node EU, 2 open, America deleted");
  await expect(labels(page)).toHaveText(["Europe", "Berlin", "Paris"]);
});

test("ZCL_GG_EX_227 — selects several nodes with Ctrl and Shift", async ({page, host}) => {
  await openExample(page, host, 227);
  await label(page, "BER").click();
  await expect(node(page, "BER")).toHaveAttribute("aria-selected", "true");
  await label(page, "ROM").click({modifiers: ["Control"]});
  await expect(node(page, "ROM")).toHaveAttribute("aria-selected", "true");
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Selected: BER ROM (multiple selection)");
  await label(page, "BER").click();
  await expect(node(page, "ROM")).toHaveAttribute("aria-selected", "false");
  await label(page, "PAR").click({modifiers: ["Shift"]});
  await expect(node(page, "CPH")).toHaveAttribute("aria-selected", "true");
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Selected: BER CPH PAR (multiple selection)");
  await submit(page, "Mark two");
  await expect(state(page)).toHaveText("Selected: BER NYC (multiple selection)");
});

test("ZCL_GG_EX_227 — registered keys and context menus reach the program", async ({page, host}) => {
  await openExample(page, host, 227);
  await label(page, "PAR").click();
  await expect(node(page, "PAR")).toHaveAttribute("aria-selected", "true");
  await label(page, "PAR").press("Delete");
  await expect(state(page)).toHaveText("Delete on PAR");
  await label(page, "PAR").press("Control+c");
  await expect(state(page)).toHaveText("Copy on PAR");
  await label(page, "ROM").click({button: "right"});
  await page.getByRole("menuitem", {name: "Show ROM"}).click();
  await expect(state(page)).toHaveText("SHOW for node ROM");
  const tree = page.locator(".gg-tree-control");
  const box = await tree.boundingBox();
  await tree.click({button: "right", position: {x: box.width - 30, y: box.height - 20}});
  await page.getByRole("menuitem", {name: "Refresh tree"}).click();
  await expect(state(page)).toHaveText("REFRESH for the tree");
});

test("ZCL_GG_EX_227 — scrolls to a node and reports the first one in view", async ({page, host}) => {
  await openExample(page, host, 227);
  await submit(page, "Many airports");
  await expect(node(page, "N40")).toBeInViewport();
  await expect(node(page, "EU")).not.toBeInViewport();
  await submit(page, "Delete America");
  await expect(state(page)).not.toContainText("Top node EU");
  await expect(state(page)).toContainText("2 open, America deleted");
});
