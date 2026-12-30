import {test, expect, openExample, submit} from "../fixtures.mjs";

const press = (page, name) => submit(page, new RegExp(`^${name}$`));

test("ZCL_GG_EX_218 — changes, adds and deletes nodes of an ALV tree", async ({page, host}) => {
  await openExample(page, host, 218);
  const tree = page.locator('[data-control-kind="ALV_TREE"]');
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  const row = (name) => tree.getByRole("treeitem", {name});
  const visibleLabels = () => tree.locator(".gg-tree-node-label:visible").allTextContents();

  // Nodes start collapsed, and a node with children shows its totals.
  expect(await visibleLabels()).toEqual(["North", "South"]);
  await expect(row("North")).toContainText("275.50");

  await press(page, "Expand");
  await expect(state).toHaveText("1 node expanded");
  expect(await visibleLabels()).toEqual(["North", "Order 10", "Order 20", "South"]);

  await press(page, "Add before");
  expect(await visibleLabels()).toEqual(["North", "Order 5", "Order 10", "Order 20", "South"]);

  await press(page, "Change node");
  await expect(state).toHaveText("Order 10 has 3 pieces");
  await expect(row("Order 10 (changed)")).toContainText("Pump");
  await press(page, "Change item");
  await expect(state).toHaveText("Item changed below North");
  await expect(row("Order 10 (changed)")).toContainText("Big pump");

  // Totals follow the nodes only when the program asks for them.
  await expect(row("North")).toContainText("275.50");
  await press(page, "Totals");
  await expect(state).toHaveText("Totals of 3 orders in North");
  await expect(row("North")).toContainText("287.50");

  await press(page, "Collapse");
  expect(await visibleLabels()).toEqual(["North", "South"]);
  await press(page, "Delete");
  expect(await visibleLabels()).toEqual(["South"]);
  await press(page, "Add below deleted");
  await expect(state).toHaveText("Order 99: the related node does not exist");
  await press(page, "Delete all");
  expect(await visibleLabels()).toEqual([]);
});

test("ZCL_GG_EX_218 — expands and collapses with the tree's own toolbar", async ({page, host}) => {
  await openExample(page, host, 218);
  const tree = page.locator('[data-control-kind="ALV_TREE"]');
  const pieces = tree.locator('td[data-fieldname="PIECES"]').first();
  await expect(pieces).toHaveCSS("text-align", "right");
  await submit(page, /Expand (Subtree|All)/i);
  await expect(tree.getByRole("treeitem", {name: "Order 30"})).toBeVisible();
  await submit(page, /Collapse (Subtree|All)/i);
  await expect(tree.getByRole("treeitem", {name: "Order 30"})).toBeHidden();
});
