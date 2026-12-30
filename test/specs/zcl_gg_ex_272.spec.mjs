import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const tree = (page) => page.locator('[data-control-kind="ALV_TREE"]');

test("ZCL_GG_EX_272 — folders open and close together", async ({page, host}) => {
  await openExample(page, host, 272);
  await expect(page.getByText("Paris", {exact: true})).toBeHidden();
  await submit(page, "Open both");
  await expect(page.getByText("Paris", {exact: true})).toBeVisible();
  await expect(page.getByText("New York", {exact: true})).toBeVisible();
  await submit(page, "Open folder icon");
  await expect(state(page)).toHaveText("Only a folder opens");
  await submit(page, "Close both");
  await expect(state(page)).toHaveText("Both folders are closed; Asia is unknown");
  await expect(page.getByText("New York", {exact: true})).toBeHidden();
});

test("ZCL_GG_EX_272 — the checkboxes and an own button of an ALV tree", async ({page, host}) => {
  await openExample(page, host, 272);
  await submit(page, "Read checkboxes");
  await expect(state(page)).toHaveText("Ready: Pump");
  await tree(page).getByRole("treeitem").filter({hasText: "Valve"}).getByRole("checkbox").click();
  await submit(page, "Read checkboxes");
  await expect(state(page)).toHaveText("Ready: Pump Valve");
  await submit(page, "Add tool");
  await page.getByRole("button", {name: "Stock"}).click();
  await expect(state(page)).toHaveText("STOCK pressed");
});
