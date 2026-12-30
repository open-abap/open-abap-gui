import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const visible = (page) => page.locator(".gg-tree-node:visible .gg-tree-label");

test("ZCL_GG_EX_233 — neighbours, counts and objects of the nodes", async ({page, host}) => {
  await openExample(page, host, 233);
  await submit(page, "Siblings");
  await expect(state(page)).toHaveText("Down: HH HB KI, before KI: HB");
  await submit(page, "Count");
  await expect(state(page)).toHaveText("7 nodes, 2 roots from NORTH to SOUTH, North has 3");
  await submit(page, "Stock");
  await expect(state(page)).toHaveText("Stock in the north: 185");
  await submit(page, "Known keys");
  await expect(state(page)).toHaveText("2 known, not CPH, Oslo unknown");
});

test("ZCL_GG_EX_233 — opens and closes nodes", async ({page, host}) => {
  await openExample(page, host, 233);
  await expect(visible(page)).toHaveText(["North", "South"]);
  await submit(page, "Open all");
  await expect(state(page)).toHaveText("All open X: NORTH HH SOUTH");
  await expect(visible(page)).toHaveText(["North", "Hamburg", "Harbour store", "Bremen", "Kiel", "South", "Munich"]);
  await submit(page, "Close north");
  await expect(state(page)).toHaveText("North closed: HH SOUTH");
  await expect(visible(page)).toHaveText(["North", "Hamburg", "Harbour store", "Bremen", "Kiel", "South"]);
});

test("ZCL_GG_EX_233 — selects several nodes", async ({page, host}) => {
  await openExample(page, host, 233);
  await submit(page, "Select");
  await expect(state(page)).toHaveText("2 selected, asking for one: 5");
  await expect(page.locator('.gg-tree-node[aria-selected="true"] .gg-tree-label')).toHaveText(["Bremen", "Munich"]);
});
