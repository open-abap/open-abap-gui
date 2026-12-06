import {test, expect} from "../fixtures.mjs";

// ZCL_GG_INTEGRATION_WIDE_GRID paints its screen 255 columns wide, 2550 pixels,
// with a custom control across all of it that resizes in both directions down
// to 20 columns, and an ALV grid in the control. The screen and the control
// take the width of the window; only the grid scrolls, and only when its
// columns need more room than that.
const URL_PATH = "/ZCL_GG_INTEGRATION_WIDE_GRID";

function geometry(root) {
  return root.evaluate(() => {
    const dynpro = document.querySelector(".gg-dynpro");
    const control = document.querySelector("[data-custom-control]");
    const grid = control.querySelector(".gg-alv-grid-area");
    // The width the columns need, which depends on the fonts of the system:
    // the table without the min-width that stretches it across the grid.
    const table = grid.querySelector("table");
    table.style.minWidth = "0";
    const columns = table.offsetWidth;
    table.style.minWidth = "";
    const main = dynpro.closest("main");
    const bounds = control.getBoundingClientRect();
    const frame = dynpro.getBoundingClientRect();
    return {
      page: {client: document.documentElement.clientWidth, scroll: document.documentElement.scrollWidth},
      main: {client: main.clientWidth, scroll: main.scrollWidth},
      dynpro: dynpro.clientWidth,
      control: {width: Math.round(bounds.width), height: Math.round(bounds.height),
        left: Math.round(bounds.left - frame.left), right: Math.round(frame.right - bounds.right),
        below: Math.round(main.getBoundingClientRect().bottom - bounds.bottom)},
      grid: {client: grid.clientWidth, scroll: grid.scrollWidth, columns},
    };
  });
}

// The grid scrolls sideways exactly when its columns need more room than the
// control gives it.
function expectGridScrollsOnlyWhenNeeded(grid) {
  expect(grid.scroll > grid.client).toBe(grid.columns > grid.client);
}

// The page does not scroll sideways, and the control keeps the 5 pixel margins
// it was painted with to both edges of the screen. Down, it takes the whole
// height of the window to the 8 pixel margin below the lowest control, not
// the 24 lines the screen was painted with, which end well below it. Only the
// layout script does that; without it the control keeps its painted height.
function expectFitted(actual, {fillsHeight = true} = {}) {
  expect(actual.page.scroll).toBeLessThanOrEqual(actual.page.client);
  expect(actual.main.scroll).toBeLessThanOrEqual(actual.main.client);
  expect(actual.control.left).toBe(5);
  expect(actual.control.right).toBe(5);
  expect(actual.control.width).toBe(actual.dynpro - 10);
  if (fillsHeight) expect(actual.control.below).toBe(8);
}

test("ZCL_GG_INTEGRATION_WIDE_GRID — a 255 column screen fits the window when it opens", async ({page, host}) => {
  await page.setViewportSize({width: 1128, height: 800});
  await page.goto(`${host.baseUrl}${URL_PATH}`);
  const actual = await geometry(page);
  expectFitted(actual);
  expect(actual.dynpro).toBeLessThan(1128);
  expectGridScrollsOnlyWhenNeeded(actual.grid);
});

test("ZCL_GG_INTEGRATION_WIDE_GRID — the rendered styles fit without the layout script", async ({browser, host}) => {
  const context = await browser.newContext({javaScriptEnabled: false, viewport: {width: 1128, height: 800}});
  try {
    const page = await context.newPage();
    await page.goto(`${host.baseUrl}${URL_PATH}`);
    const control = page.locator("[data-custom-control]");
    await expect(control).toHaveAttribute("data-design-width", "2550");
    expect(await control.getAttribute("style")).not.toContain("width:2550px");
    expectFitted(await geometry(page), {fillsHeight: false});
  } finally {
    await context.close();
  }
});

test("ZCL_GG_INTEGRATION_WIDE_GRID — the screen follows the window as it is resized", async ({page, host}) => {
  await page.setViewportSize({width: 1128, height: 800});
  await page.goto(`${host.baseUrl}${URL_PATH}`);
  let narrow;
  for (const width of [1600, 900, 760, 1128]) {
    await page.setViewportSize({width, height: 800});
    await expect.poll(async () => (await geometry(page)).control.right).toBe(5);
    const actual = await geometry(page);
    expectFitted(actual);
    expectGridScrollsOnlyWhenNeeded(actual.grid);
    if (width === 760) narrow = actual;
  }
  // In a window too narrow for its ten columns the grid scrolls inside the
  // control, still above its minimum width of 20 columns; the page does not.
  // Narrower than 720 pixels every dynpro keeps a minimum width of 640 and the
  // main region scrolls instead, so the test stays above that.
  expect(narrow.control.width).toBeGreaterThanOrEqual(200);
  expect(narrow.grid.scroll).toBeGreaterThan(narrow.grid.client);
});

test("ZCL_GG_INTEGRATION_WIDE_GRID — a screen opened in a hidden session frame fits once shown", async ({page, host}) => {
  await page.setViewportSize({width: 1128, height: 800});
  await page.goto(`${host.baseUrl}/`);
  const field = page.frameLocator("#gg-frames iframe:not([hidden])").getByRole("textbox", {name: "Command"});
  await expect(field).toBeVisible({timeout: 30000});
  // /o starts the transaction in a new session, whose frame the shell writes
  // the page into before it shows it.
  await field.fill("/oZGG_INT_WIDE");
  await field.press("Enter");
  await expect(page.locator("#gg-rail .gg-rail-item")).toHaveCount(2);
  const session = page.frameLocator("#gg-frames iframe:not([hidden])");
  await expect(session.locator("[data-custom-control]")).toBeVisible();
  const root = session.locator("html");
  await expect.poll(async () => (await geometry(root)).control.height).toBeGreaterThan(130);
  expectFitted(await geometry(root));
});
