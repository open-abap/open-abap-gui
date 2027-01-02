import {test, expect, openExample, statusMessage} from "../fixtures.mjs";

const dock = (page, side) => page.getByRole("region", {name: `Docking container ${side}`});
const execute = (page) => page.keyboard.press("F8");
const box = async (locator) => locator.boundingBox();

test("ZCL_GG_EX_260 — the container stays next to the selection screen", async ({page, host}) => {
  await openExample(page, host, 260);
  const work = await box(page.locator(".gg-page"));
  const right = await box(dock(page, "right"));
  expect(Math.round(right.width)).toBe(320);
  expect(Math.round(right.x + right.width)).toBe(Math.round(work.x + work.width));
  expect(right.height).toBeGreaterThan(work.height - 4);
  const city = page.getByRole("textbox", {name: "City"});
  await expect(city).toHaveValue("Berlin");
  const notes = dock(page, "right").locator("textarea");
  await expect(notes).toHaveValue("Notes on the selection");
  // The toolbar's event reaches its handler; the entries and texts stay.
  await city.fill("Paris");
  await dock(page, "right").getByRole("button", {name: "Count"}).click();
  await expect(statusMessage(page)).toHaveText("Function COUNT number 1");
  await expect(notes).toHaveValue("COUNT 1");
  await expect(city).toHaveValue("PARIS");
  await dock(page, "right").getByRole("button", {name: "Count"}).click();
  await expect(notes).toHaveValue("COUNT 2");
});

test("ZCL_GG_EX_260 — notes outlive a rejected entry", async ({page, host}) => {
  await openExample(page, host, 260);
  await page.getByRole("textbox", {name: "City"}).fill("Nowhere");
  await dock(page, "right").locator("textarea").fill("My own notes");
  await execute(page);
  await expect(statusMessage(page)).toHaveText("Enter another city");
  await expect(dock(page, "right")).toHaveCount(1);
  await expect(dock(page, "right").locator("textarea")).toHaveValue("My own notes");
});

test("ZCL_GG_EX_260 — the list has a container of its own", async ({page, host}) => {
  await openExample(page, host, 260);
  await execute(page);
  await expect(page.locator(".gg-list")).toContainText("BERLIN");
  await expect(dock(page, "right")).toHaveCount(0);
  const work = await box(page.locator(".gg-page"));
  const bottom = await box(dock(page, "bottom"));
  expect(Math.abs(bottom.height - work.height * 0.3)).toBeLessThan(2);
  await expect(dock(page, "bottom").locator("textarea")).toHaveValue("Summary of BERLIN");
  // The list scrolls above it.
  const list = await box(page.locator(".gg-work-area"));
  expect(list.y + list.height).toBeLessThan(bottom.y + 1);
  await page.locator(".gg-work-area").evaluate((area) => { area.scrollTop = area.scrollHeight; });
  await expect(page.locator(".gg-list-line").last()).toBeInViewport();
  // The page handles F3 once its scripts have run.
  await page.waitForLoadState("load");
  await page.keyboard.press("F3");
  await expect(page.getByRole("textbox", {name: "City"})).toBeVisible();
  await expect(dock(page, "bottom")).toHaveCount(0);
  await expect(dock(page, "right").locator("textarea")).toHaveValue("Notes on the selection");
  await dock(page, "right").getByRole("button", {name: "Count"}).click();
  await expect(dock(page, "right").locator("textarea")).toHaveValue("COUNT 1");
});
