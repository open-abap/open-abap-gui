import {test, expect, openExample, submit} from "../fixtures.mjs";

const press = (page, name) => submit(page, new RegExp(`^${name}$`));

test("ZCL_GG_EX_219 — item types of a SALV tree raise its events", async ({page, host}) => {
  await openExample(page, host, 219);
  const tree = page.locator('[data-control-kind="ALV_TREE"]');
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  const row = (name) => tree.getByRole("treeitem", {name});

  await expect(state).toHaveText("4 nodes, the last is Build");
  await expect(tree.getByRole("heading", {name: "Project plan"})).toBeVisible();
  await expect(tree.getByRole("columnheader", {name: "Phase / task"})).toBeVisible();
  await expect(row("Design")).toContainText("42");

  await row("Sketch").getByText("Smith").click();
  await expect(state).toHaveText("Link OWNER of Sketch");
  await row("Sketch").getByRole("button", {name: "Details"}).click();
  await expect(state).toHaveText("Link INFO of Sketch");
  await row("Sketch").getByRole("checkbox").click();
  await expect(state).toHaveText("Sketch checked: X");
  await press(page, "Checked");
  await expect(state).toHaveText("1 checked");
  await row("Prototype").getByText("Jones").dblclick();
  await expect(state).toHaveText("Double click OWNER of Prototype");
});

test("ZCL_GG_EX_219 — nodes are selected, renamed and added on request", async ({page, host}) => {
  await openExample(page, host, 219);
  const tree = page.locator('[data-control-kind="ALV_TREE"]');
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  const row = (name) => tree.getByRole("treeitem", {name});

  await row("Prototype").locator(".gg-tree-node-label").click();
  await press(page, "Selected");
  await expect(state).toHaveText("1 selected: Prototype");

  await row("Build").getByRole("button", {name: "Expand Build"}).click();
  await expect(state).toHaveText("Assembly added on request");
  await expect(row("Assembly")).toContainText("Miller");
  await press(page, "Rename");
  await expect(state).toHaveText("2 tasks in Design phase");
  await expect(row("Design phase")).toBeVisible();

  await press(page, "Collapse nodes");
  await expect(row("Prototype")).toBeHidden();
  await press(page, "Expand nodes");
  await expect(row("Assembly")).toBeVisible();
  await press(page, "Refill");
  await expect(state).toHaveText("4 nodes, the last is Build");
  await expect(tree.getByRole("treeitem", {name: "Assembly"})).toHaveCount(0);
});
