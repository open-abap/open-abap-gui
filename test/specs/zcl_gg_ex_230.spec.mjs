import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const node = (page, text) => page.locator(".gg-tree-node", {has: page.getByText(text, {exact: true})});
const search = (page) => page.locator("#gg-dynpro-control-n-GV_FIND");

test("ZCL_GG_EX_230 — opening a folder loads its nodes", async ({page, host}) => {
  await openExample(page, host, 230);
  await expect(page.locator(".gg-tree-node:visible .gg-tree-label")).toHaveText(["Plant Hamburg", "Raw materials", "Finished goods"]);
  await node(page, "Raw materials").locator(".gg-tree-toggle").click();
  await expect(state(page)).toHaveText("Loaded plant/1000/raw-materials");
  await expect(node(page, "Copper wire")).toBeVisible();
  await node(page, "Copper wire").locator(".gg-tree-label").dblclick();
  await expect(state(page)).toHaveText("Double click: plant/1000/raw-materials/copper-wire");
});

test("ZCL_GG_EX_230 — searches node texts and continues behind the last hit", async ({page, host}) => {
  await openExample(page, host, 230);
  await search(page).fill("steel");
  await submit(page, "Search");
  await expect(state(page)).toHaveText("Not loaded: plant/1000/raw-materials");
  await submit(page, "Continue");
  await expect(state(page)).toHaveText("Found plant/1000/finished-goods/pump-x7");
  await expect(node(page, "Steel pump")).toBeVisible();
  await expect(node(page, "Steel pump")).toHaveAttribute("aria-selected", "true");
  await submit(page, "Properties");
  await expect(state(page)).toHaveText("Steel pump is below plant/1000/finished-goods");
  await submit(page, "Continue");
  await expect(state(page)).toHaveText("Nothing found");
  await search(page).fill("*goods");
  await submit(page, "Count pattern");
  await expect(state(page)).toHaveText("1 of 4 nodes fit");
});

test("ZCL_GG_EX_230 — the model outlives its control", async ({page, host}) => {
  await openExample(page, host, 230);
  await node(page, "Raw materials").locator(".gg-tree-toggle").click();
  await expect(node(page, "Sheet steel")).toBeVisible();
  await submit(page, "Rename pump");
  await expect(state(page)).toHaveText("Renamed; adding the plant again: 1");
  await submit(page, "New control");
  await expect(state(page)).toHaveText("Control gone: 2, shown again");
  await expect(node(page, "Sheet steel")).toBeVisible();
  await node(page, "Finished goods").locator(".gg-tree-toggle").click();
  await expect(node(page, "Steel pump X7")).toBeVisible();
  await expect(node(page, "Steel pump X7").locator(".gg-tree-node-icon")).toHaveCount(0);
});
