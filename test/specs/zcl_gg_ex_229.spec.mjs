import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const node = (page, key) => page.locator(`[data-node-key="${key}"]`);

test("ZCL_GG_EX_229 — items are split between the hierarchy and the list", async ({page, host}) => {
  await openExample(page, host, 229);
  const headers = page.locator(".gg-tree-header-cell");
  await expect(headers).toHaveText(["Object", "Details"]);
  await expect(node(page, "MAIN").locator(".gg-tree-cell")).toContainText("active");
  await expect(node(page, "MAIN").locator(".gg-tree-list")).toHaveText(/Main program\s*WRITE/);
  await expect(node(page, "MAIN").getByText("WRITE")).toHaveCSS("font-family", /Consolas/);
  const lists = [await node(page, "MAIN").locator(".gg-tree-list").boundingBox(), await node(page, "TEST").locator(".gg-tree-list").boundingBox()];
  expect(Math.abs(lists[0].x - lists[1].x)).toBeLessThan(1);
  expect(Math.abs(lists[0].x - (await headers.nth(1).boundingBox()).x)).toBeLessThan(2);
});

test("ZCL_GG_EX_229 — headings, items and nodes change", async ({page, host}) => {
  await openExample(page, host, 229);
  await submit(page, "New headings");
  await expect(state(page)).toHaveText("Hierarchy: 240 pixels");
  const headers = page.locator(".gg-tree-header-cell");
  await expect(headers).toHaveText(["Program", "Description"]);
  await expect(headers.first()).toHaveAttribute("title", "Programs of the package");
  expect(Math.round((await headers.first().boundingBox()).width)).toBe(240);
  await submit(page, "Set items");
  await expect(state(page)).toHaveText("Items changed, item 9: 1");
  await expect(node(page, "MAIN").locator(".gg-tree-list")).toHaveText(/active\s*Main program/);
  await expect(node(page, "TEST").getByText("Unit test")).toHaveClass(/gg-tree-align-right/);
  await submit(page, "Delete some");
  await expect(node(page, "MAIN")).toHaveCount(0);
  await expect(node(page, "TEST")).not.toContainText("ZTEST");
});

test("ZCL_GG_EX_229 — double click and keys name the item", async ({page, host}) => {
  await openExample(page, host, 229);
  await node(page, "MAIN").getByText("Main program").dblclick();
  await expect(state(page)).toHaveText("Double click on MAIN item 3");
  await node(page, "TEST").getByText("Test program").click();
  await expect(node(page, "TEST").getByText("Test program")).toHaveClass(/gg-state-selected/);
  await node(page, "TEST").getByText("Test program").press("F4");
  await expect(state(page)).toHaveText("Key 4 on TEST item 3");
});
