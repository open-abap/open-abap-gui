import {expect, openExample, submit, test} from "../fixtures.mjs";

test("ZCL_GG_EX_226 — the user drags the bars and the program reads the sizes", async ({page, host}) => {
  await openExample(page, host, 226);
  const state = page.locator("#gg-dynpro-control-n-GV_STATE");
  const layout = page.locator(".gg-splitter-layout");
  const cells = page.locator(".gg-splitter-cell");
  await expect(cells).toHaveCount(4);
  await submit(page, "Read sizes");
  await expect(state).toHaveText("Column 1: 30, row 1: 60");

  const bar = page.getByRole("separator", {name: "Column splitter bar 1"});
  await expect(bar).toHaveAttribute("aria-orientation", "vertical");
  const box = await bar.boundingBox();
  const width = (await layout.boundingBox()).width - 6;
  await page.mouse.move(box.x + 3, box.y + 20);
  await page.mouse.down();
  await page.mouse.move(box.x + 3 + width * 0.2, box.y + 20, {steps: 4});
  await page.mouse.up();
  await submit(page, "Read sizes");
  await expect(state).toHaveText("Column 1: 50, row 1: 60");
  const [left, right] = [await cells.nth(0).boundingBox(), await cells.nth(1).boundingBox()];
  expect(Math.abs(left.width - right.width)).toBeLessThan(6);

  await page.getByRole("separator", {name: "Row splitter bar 1"}).focus();
  await page.keyboard.press("ArrowUp");
  await submit(page, "Read sizes");
  await expect(state).not.toHaveText("Column 1: 50, row 1: 60");
  await expect(state).toContainText("Column 1: 50, row 1: 5");
});

test("ZCL_GG_EX_226 — bars are locked and hidden, widths are absolute", async ({page, host}) => {
  await openExample(page, host, 226);
  await submit(page, "Lock bars");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Column bar movable: 0, row bar visible: 0");
  await expect(page.locator(".gg-splitter-sash")).toHaveCount(1);
  await expect(page.locator(".gg-splitter-layout").getByRole("separator")).toHaveCount(0);
  await submit(page, "Width in pixels");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Column mode 0, row mode 1");
  expect((await page.locator(".gg-splitter-cell").first().boundingBox()).width).toBe(200);
});

test("ZCL_GG_EX_226 — panes are cleared and the grid is built anew", async ({page, host}) => {
  await openExample(page, host, 226);
  const cells = page.locator(".gg-splitter-cell");
  await submit(page, "Clear pane");
  await expect(page.locator("textarea")).toHaveCount(3);
  await expect(cells.first().locator("textarea")).toHaveCount(0);
  await submit(page, "New grid");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("1 row, 3 columns");
  await expect(cells).toHaveCount(3);
  await expect(cells.first().locator("textarea")).toHaveValue("Third column");
  await expect(page.locator("textarea")).toHaveCount(1);
});
