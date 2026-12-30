import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

const lines = (page) => page.locator(".gg-list-line");

test("ZCL_GG_EX_280 — the list goes on after the screen it called", async ({page, host}) => {
  await openExample(page, host, 280);
  await expect(lines(page)).toHaveCount(3);
  await lines(page).nth(1).dblclick();
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Order 4712, run 1");
  await submit(page, "Release");
  await expect(statusMessage(page)).toHaveText("Order 4712 released");
  await expect(lines(page)).toHaveCount(3);
  await expect(lines(page).nth(1).locator(".gg-color-positive").first()).toBeVisible();
  await lines(page).nth(2).dblclick();
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Order 4713, run 1");
});

test("ZCL_GG_EX_280 — what the event writes after the screen is the next list", async ({page, host}) => {
  await openExample(page, host, 280);
  await lines(page).nth(0).dblclick();
  await submit(page, "Close order");
  await expect(lines(page)).toHaveText(["Order 4711 was only shown"]);
  await submit(page, "Back");
  await expect(lines(page)).toHaveCount(3);
});
