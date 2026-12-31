import {test, expect, openExample, submit} from "../fixtures.mjs";

test("ZCL_GG_EX_212 — input reaches PAI in upper case and buttons have no icon of their own", async ({page, host}) => {
  await openExample(page, host, 212);
  await expect(page.getByRole("button", {name: "Apply", exact: true}).locator(".wb-icon")).toHaveCount(0);
  await page.locator('[name="GV_INPUT"]').fill("input");
  await submit(page, "Apply");
  await expect(page.locator('[name="GV_INPUT"]')).toHaveValue("INPUT");
});
