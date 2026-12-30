import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const day = (page, date) => page.locator(`.gg-calendar-date[data-date="${date}"]`);
const pick = (page, date, options) => day(page, date).getByRole("button").click(options);
const selected = (page) => page.locator('.gg-calendar-date[aria-selected="true"]');

test("ZCL_GG_EX_270 — day, week and interval", async ({page, host}) => {
  await openExample(page, host, 270);
  await expect(day(page, "20260615")).toBeInViewport();
  await pick(page, "20260616");
  await expect(state(page)).toHaveText("1 selected: 20260616 - 20260616");
  await submit(page, "Select weeks");
  await pick(page, "20260616");
  await expect(state(page)).toHaveText("7 selected: 20260615 - 20260621");
  await submit(page, "Select interval");
  await pick(page, "20260616");
  await pick(page, "20260625", {modifiers: ["Shift"]});
  await expect(state(page)).toHaveText("10 selected: 20260616 - 20260625");
  await expect(selected(page)).toHaveCount(10);
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("10 days from 20260616 to 20260625");
  await submit(page, "Reset selection");
  await submit(page, "Read selection");
  await expect(state(page)).toHaveText("Nothing selected");
});

test("ZCL_GG_EX_270 — colours, texts and today", async ({page, host}) => {
  await openExample(page, host, 270);
  await expect(day(page, "20260630")).toHaveClass(/gg-calendar-color-5/);
  await expect(day(page, "20260630")).toHaveAttribute("title", "Pay day 2026-06-30");
  await expect(page.locator(".gg-calendar-today")).toHaveAttribute("data-date", "20260617");
  await submit(page, "No day info");
  await expect(day(page, "20260630")).not.toHaveClass(/gg-calendar-color-5/);
  await submit(page, "Set today");
  await expect(page.locator(".gg-calendar-today")).toHaveAttribute("data-date", "20260618");
  await expect(state(page)).toHaveText("Focus 20260615");
});

test("ZCL_GG_EX_270 — scrolling and the context menu ask for more days", async ({page, host}) => {
  await openExample(page, host, 270);
  await expect(day(page, "20270531")).toHaveCount(0);
  await page.locator(".gg-calendar-week-scroll").hover();
  await expect(async () => {
    await page.mouse.wheel(0, 600);
    await expect(state(page)).toHaveText("Info for 20260701 - 20270430", {timeout: 500});
  }).toPass();
  await expect(day(page, "20270331")).toHaveClass(/gg-calendar-color-5/);
  await day(page, "20261110").click({button: "right"});
  await page.getByRole("menuitem", {name: "Go to next year"}).click();
  await expect(state(page)).toHaveText("Info for 20270201 - 20271130");
  await expect(day(page, "20270615")).toBeInViewport();
});
