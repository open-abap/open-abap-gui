import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const states = (page) => page.locator(".gg-grid-row td[data-fieldname=STATE]");
const answer = async (page, question, button) => {
  const dialog = page.getByRole("dialog").filter({hasText: question});
  await expect(dialog).toBeVisible();
  await dialog.getByRole("button", {name: button, exact: true}).click();
};

test("ZCL_GG_EX_273 — a method asks once for each item", async ({page, host}) => {
  await openExample(page, host, 273);
  await submit(page, "Order all");
  await answer(page, "Order Paper?", "Yes");
  await answer(page, "Order Pencils?", "No");
  await answer(page, "Order Ink?", "Yes");
  await expect(page.getByRole("dialog")).toHaveCount(0);
  await expect(state(page)).toHaveText("2 of 3 ordered");
  await expect(states(page)).toHaveText(["Ordered", "Left out", "Ordered"]);
  await submit(page, "Order all");
  await answer(page, "Order Paper?", "No");
  await answer(page, "Order Pencils?", "No");
  await answer(page, "Order Ink?", "No");
  await expect(state(page)).toHaveText("0 of 3 ordered");
});

test("ZCL_GG_EX_273 — the handler of a control event asks", async ({page, host}) => {
  await openExample(page, host, 273);
  await page.getByRole("cell", {name: "Pencils"}).dblclick();
  await answer(page, "Cancel Pencils?", "Yes");
  await expect(state(page)).toHaveText("Pencils: Cancelled");
  await expect(states(page)).toHaveText(["", "Cancelled", ""]);
  await page.getByRole("cell", {name: "Ink"}).dblclick();
  await answer(page, "Cancel Ink?", "No");
  await expect(states(page)).toHaveText(["", "Cancelled", ""]);
});

test("ZCL_GG_EX_273 — a method reads a value", async ({page, host}) => {
  await openExample(page, host, 273);
  await submit(page, "New name");
  const dialog = page.getByRole("dialog", {name: "First item"});
  await dialog.getByLabel("Name").fill("Folders");
  await dialog.getByRole("button", {name: "Continue"}).click();
  await expect(state(page)).toHaveText("The first item is Folders");
  await submit(page, "New name");
  await expect(dialog.getByLabel("Name")).toHaveValue("Folders");
  await dialog.getByRole("button", {name: "Cancel"}).click();
  await expect(state(page)).toHaveText("Name kept");
});
