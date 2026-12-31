import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

const line = (page, text) => page.locator(".gg-list-line", {hasText: text});

test("ZCL_GG_EX_281 — the ticked lines are read, changed and closed", async ({page, host}) => {
  await openExample(page, host, 281);
  await expect(page.getByRole("checkbox")).toHaveCount(4);
  await line(page, "4712").getByRole("checkbox").check();
  await line(page, "4712").getByRole("textbox").fill("by Kim");
  await line(page, "4714").getByRole("checkbox").check();
  await submit(page, "Release");
  await expect(statusMessage(page)).toHaveText("2 orders released, the last is 4714");
  await expect(line(page, "4712")).toContainText("by Kim");
  await expect(line(page, "4714")).toContainText("released");
  await expect(line(page, "4712").getByRole("checkbox")).toBeDisabled();
  await expect(line(page, "4712").getByRole("checkbox")).not.toBeChecked();
  await expect(line(page, "4712").getByRole("textbox")).toHaveCount(0);
  await expect(line(page, "4711").getByRole("checkbox")).toBeEnabled();
});

test("ZCL_GG_EX_281 — a function ticks all lines", async ({page, host}) => {
  await openExample(page, host, 281);
  await submit(page, "Mark all");
  await expect(page.getByRole("checkbox", {checked: true})).toHaveCount(4);
  await line(page, "4711").getByRole("checkbox").uncheck();
  await submit(page, "Release");
  await expect(statusMessage(page)).toHaveText("3 orders released, the last is 4714");
});

test("ZCL_GG_EX_281 — GET CURSOR returns the field that was chosen", async ({page, host}) => {
  await openExample(page, host, 281);
  await page.getByText("Customer 3").click();
  await expect(page.locator(".gg-list-line")).toHaveCount(5);
  await page.getByText("Customer 3").dblclick();
  await expect(statusMessage(page)).toHaveText("GV_NAME = Customer 3 in line 6");
  await page.getByText("4711").dblclick();
  await expect(statusMessage(page)).toHaveText("GV_VBELN = 4711 in line 4");
  await page.getByText("Tick the orders").dblclick();
  await expect(statusMessage(page)).toHaveText("No field: Tick the orders to release");
});
