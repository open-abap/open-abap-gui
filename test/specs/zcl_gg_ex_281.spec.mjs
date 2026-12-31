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
  // Each MODIFY LINE starts from the line as READ LINE found it, so of the four
  // in a row only the formats add up; the text and the tick come back.
  await expect(line(page, "4714")).not.toContainText("released");
  await expect(line(page, "4712").getByRole("checkbox")).toBeDisabled();
  await expect(line(page, "4712").getByRole("checkbox")).toBeChecked();
  await expect(line(page, "4712").getByRole("textbox")).toHaveCount(0);
  await expect(line(page, "4711").getByRole("checkbox")).toBeEnabled();
});

// Without READ LINE before it, MODIFY LINE writes the line of the cursor over
// every line, those of the page heading included.
for (const {name, choose, order} of [
  {name: "the first input field", choose: undefined, order: "4711 Customer 1"},
  {name: "the chosen line", choose: "Customer 3", order: "4713 Customer 3"},
]) {
  test(`ZCL_GG_EX_281 — Mark all copies the line of the cursor, ${name}`, async ({page, host}) => {
    await openExample(page, host, 281);
    if (choose) await page.getByText(choose).click();
    await submit(page, "Mark all");
    await expect(page.getByRole("checkbox", {checked: true})).toHaveCount(4);
    await expect(page.locator(".gg-list-line")).toHaveCount(5);
    for (const item of await page.locator(".gg-list-line").all()) await expect(item).toContainText(order);
    await expect(page.locator(".gg-list-page-header")).toHaveCount(0);
    await expect(page.locator(".gg-list-heading-line")).toContainText([order, order]);
  });
}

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
