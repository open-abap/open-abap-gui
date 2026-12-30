import {expect, openExample, submit, test} from "../fixtures.mjs";

test("ZCL_GG_EX_276 — a grid of the program's own class", async ({page, host}) => {
  await openExample(page, host, 276);
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  await submit(page, "Load orders");
  await expect(state).toHaveText("3 orders");
  await expect(page.getByRole("cell", {name: "4712"})).toBeVisible();
  await submit(page, "Mark the largest");
  await expect(state).toHaveText("The largest is 300");
  await page.getByRole("cell", {name: "4713"}).dblclick();
  await expect(state).toHaveText("Order 4713");
});

test("ZCL_GG_EX_276 — a class hierarchy", async ({page, host}) => {
  await openExample(page, host, 276);
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  await submit(page, "Price rules");
  await expect(state).toHaveText("List: 200; Discount: 180 (10 off);");
  await submit(page, "Count rules");
  await expect(state).toHaveText("2 rules");
});
