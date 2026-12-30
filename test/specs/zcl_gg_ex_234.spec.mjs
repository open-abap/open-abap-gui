import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const node = (page, key) => page.locator(`[data-node-key="${key}"]`);
const icon = (page, key) => node(page, key).locator(".gg-tree-node-icon");

test("ZCL_GG_EX_234 — a folder has one image open and one closed", async ({page, host}) => {
  await openExample(page, host, 234);
  await submit(page, "Images");
  await expect(state(page)).toHaveText("Images set, Sent items");
  await expect(icon(page, "MAIL")).toHaveAttribute("data-gg-image", "@02@");
  await node(page, "MAIL").locator(".gg-tree-toggle").click();
  await expect(icon(page, "MAIL")).toHaveAttribute("data-gg-image", "@01@");
  await expect(node(page, "OUT")).toBeHidden();
});

test("ZCL_GG_EX_234 — a leaf becomes a folder that is loaded later", async ({page, host}) => {
  await openExample(page, host, 234);
  await expect(node(page, "IN").locator("button.gg-tree-toggle")).toHaveCount(0);
  await submit(page, "Folders");
  await expect(state(page)).toHaveText("A node with children stays a folder: 2");
  await node(page, "IN").locator(".gg-tree-toggle").click();
  await expect(node(page, "NEW")).toBeVisible();
});

test("ZCL_GG_EX_234 — keys, frame and hidden selection", async ({page, host}) => {
  await openExample(page, host, 234);
  await node(page, "OUT").locator(".gg-tree-label").press("Insert");
  await expect(state(page)).toHaveText("Key 3 on OUT");
  await submit(page, "Images");
  await submit(page, "Frame");
  await expect(state(page)).toHaveText("Hidden selection: X, mode 0");
  await submit(page, "Keys");
  await expect(state(page)).toHaveText("Wrong key: 1, 1 key removed");
  await node(page, "OUT").locator(".gg-tree-label").press("Insert");
  await expect(state(page)).toHaveText("Wrong key: 1, 1 key removed");
});

test("ZCL_GG_EX_234 — images and widths of a column tree", async ({page, host}) => {
  await openExample(page, host, 234);
  await submit(page, "Second tree");
  await expect(state(page)).toHaveText("SIZE: 80 pixels");
  await expect(page.getByText("(draft)")).toBeVisible();
  await expect(page.locator('th[data-column-name="SIZE"]')).toHaveAttribute("title", "Size on disk");
  await expect(page.locator('th[data-column-name="SIZE"] [data-gg-image="@02@"]')).toBeVisible();
  await expect(page.locator('tr[data-node-key="F1"] [data-gg-image="@15@"]')).toBeVisible();
});
