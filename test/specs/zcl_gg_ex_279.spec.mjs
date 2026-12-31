import {expect, expectWorkbench, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");

test("ZCL_GG_EX_279 — the caller of a FORM goes on behind its popup", async ({page, host}) => {
  await openExample(page, host, 279);
  await submit(page, "Remove orders");
  await page.getByRole("dialog").getByRole("button", {name: "No"}).click();
  await expect(state(page)).toHaveText("Orders kept");
  await submit(page, "Remove orders");
  await page.getByRole("dialog").getByRole("button", {name: "Yes"}).click();
  await expect(state(page)).toHaveText("Orders deleted");
});

test("ZCL_GG_EX_279 — a line of the list shows its details, Back returns level by level", async ({page, host}) => {
  await openExample(page, host, 279);
  await submit(page, "Show list");
  await expect(page.locator(".gg-list-line")).toHaveText(["Orders of the week", "4711", "4712", "4713"]);
  await page.getByText("4712").dblclick();
  await expect(page.locator(".gg-list-line")).toHaveText(["Items of order 4712"]);
  await submit(page, "Back");
  await expect(page.locator(".gg-list-line")).toHaveText(["Orders of the week", "4711", "4712", "4713"]);
  await submit(page, "Back");
  await expect(page.getByRole("button", {name: "Show list"})).toBeVisible();
});

test("ZCL_GG_EX_279 — a function of the list leaves it for the screen", async ({page, host}) => {
  await openExample(page, host, 279);
  await submit(page, "Show list");
  await submit(page, "Leave list");
  await expect(state(page)).toHaveText("Left on level 1");
  await submit(page, "Show list");
  await page.getByText("4711").dblclick();
  await submit(page, "Start again");
  await expect(state(page)).toHaveText("The screen was started again");
  await submit(page, "Back");
  await expectWorkbench(page);
});
