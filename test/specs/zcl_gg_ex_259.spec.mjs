import {test, expect, openExample} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
// The startup scripts size the containers and make their bars work, so wait for them.
const press = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const dock = (page, side) => page.getByRole("region", {name: `Docking container ${side}`});
const bar = (page, side) => page.getByRole("separator", {name: `Docking bar ${side}`});
const box = async (locator) => locator.boundingBox();

test("ZCL_GG_EX_259 — the container takes its side and the screen the rest", async ({page, host}) => {
  await openExample(page, host, 259);
  const work = await box(page.locator(".gg-page"));
  const left = await box(dock(page, "left"));
  expect(Math.round(left.width)).toBe(220);
  expect(Math.round(left.x)).toBe(Math.round(work.x));
  expect(left.height).toBeGreaterThan(work.height - 4);
  await expect(dock(page, "left").locator("textarea")).toHaveValue("Docked notes");
  await expect(dock(page, "left").locator("textarea")).toBeInViewport();
  // The caption is for the floating window.
  await expect(page.getByText("Notes", {exact: true})).toHaveCount(0);
  expect((await box(page.getByRole("button", {name: "Dock right"}))).x).toBeGreaterThan(left.x + left.width);

  await press(page, "Dock right");
  await expect(state(page)).toHaveText("Side 8, 220 pixels");
  const right = await box(dock(page, "right"));
  expect(Math.round(right.x + right.width)).toBe(Math.round(work.x + work.width));
  expect((await box(page.getByRole("button", {name: "Dock right"}))).x).toBeLessThan(work.x + 20);

  await press(page, "Dock top");
  await expect(state(page)).toHaveText("Side 2, 220 pixels");
  const top = await box(dock(page, "top"));
  expect(Math.round(top.height)).toBe(220);
  expect(top.width).toBeGreaterThan(work.width - 4);
  expect((await box(state(page))).y).toBeGreaterThan(top.y + top.height);

  await press(page, "Dock bottom");
  await expect(state(page)).toHaveText("Side 4, 220 pixels");
  const bottom = await box(dock(page, "bottom"));
  expect(bottom.y).toBeGreaterThan(top.y + 100);

  await press(page, "Dock left");
  await press(page, "300 pixels");
  await expect(state(page)).toHaveText("Side 1, 300 pixels");
  await expect.poll(async () => Math.round((await box(dock(page, "left"))).width)).toBe(300);
});

test("ZCL_GG_EX_259 — the bar changes the extension", async ({page, host}) => {
  await openExample(page, host, 259);
  const from = await box(bar(page, "left"));
  await page.mouse.move(from.x + 4, from.y + 60);
  await page.mouse.down();
  await page.mouse.move(from.x + 44, from.y + 60, {steps: 4});
  await page.mouse.up();
  expect(Math.round((await box(dock(page, "left"))).width)).toBe(260);
  await press(page, "Ask");
  await expect(state(page)).toHaveText("Side 1, 260 pixels");
  expect(Math.round((await box(dock(page, "left"))).width)).toBe(260);
  await bar(page, "left").focus();
  await page.keyboard.press("ArrowLeft");
  await press(page, "Ask");
  await expect(state(page)).toHaveText("Side 1, 244 pixels");
});

test("ZCL_GG_EX_259 — a floating container is a window with a caption", async ({page, host}) => {
  await openExample(page, host, 259);
  await dock(page, "left").locator("textarea").fill("Changed notes");
  await press(page, "Float");
  await expect(state(page)).toHaveText("Not docked, 220 pixels");
  const window = page.getByRole("dialog", {name: "Notes"});
  await expect(window.locator("textarea")).toHaveValue("Changed notes");
  await expect(window.getByRole("button", {name: "Close"})).toHaveCount(0);
  await expect(dock(page, "left")).toHaveCount(0);
  const before = await box(window);
  await page.mouse.move(before.x + 60, before.y + 10);
  await page.mouse.down();
  await page.mouse.move(before.x + 160, before.y + 130, {steps: 4});
  await page.mouse.up();
  await press(page, "Ask");
  await expect(state(page)).toHaveText("Not docked, 220 pixels");
  const after = await box(window);
  expect(Math.round(after.x - before.x)).toBe(100);
  expect(Math.round(after.y - before.y)).toBe(120);
  await press(page, "Caption");
  await expect(page.getByRole("dialog", {name: "Renamed notes"})).toBeVisible();
  await press(page, "Stop floating");
  await expect(state(page)).toHaveText("Side 1, 220 pixels");
  await expect(page.getByRole("dialog")).toHaveCount(0);
  await expect(dock(page, "left").locator("textarea")).toHaveValue("Changed notes");
});

test("ZCL_GG_EX_259 — a second container shares the window", async ({page, host}) => {
  await openExample(page, host, 259);
  await press(page, "Second dock");
  const work = await box(page.locator(".gg-page"));
  const left = await box(dock(page, "left"));
  const bottom = await box(dock(page, "bottom"));
  expect(bottom.x).toBeGreaterThan(left.x + left.width);
  expect(Math.abs(bottom.height - work.height / 4)).toBeLessThan(2);
  expect(left.height).toBeGreaterThan(work.height - 4);
  await press(page, "Ask");
  await expect(state(page)).toHaveText(`Side 1, 220 pixels, second ${Math.round(bottom.height)}`);
  await press(page, "Hide or show");
  await expect(state(page)).toHaveText("Hidden");
  await expect(dock(page, "left")).toHaveCount(0);
  expect((await box(dock(page, "bottom"))).width).toBeGreaterThan(work.width - 4);
  await press(page, "Hide or show");
  await expect(dock(page, "left")).toBeVisible();
  await press(page, "50 millimetres");
  await expect(state(page)).toHaveText("50 millimetres are 189 pixels");
  await expect.poll(async () => Math.round((await box(dock(page, "right"))).width)).toBe(189);
});
