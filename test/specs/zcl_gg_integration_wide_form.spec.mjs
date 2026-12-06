import {test, expect, openExample} from "../fixtures.mjs";

// ZCL_GG_INTEGRATION_WIDE_FORM paints its screen 153 columns wide, three framed
// groups side by side out to 1525 pixels, and nothing on it resizes. In a
// window narrower than that the main region scrolls sideways, the layout as
// painted; the shell around it, with its toolbar and title, stays put.
const URL_PATH = "/ZCL_GG_INTEGRATION_WIDE_FORM";

function geometry(page) {
  return page.evaluate(() => {
    const dynpro = document.querySelector(".gg-dynpro");
    const main = dynpro.closest("main");
    const frame = dynpro.getBoundingClientRect();
    const box = (selector) => {
      const bounds = document.querySelector(selector).getBoundingClientRect();
      return {left: Math.round(bounds.left - frame.left), width: Math.round(bounds.width)};
    };
    return {
      page: {client: document.documentElement.clientWidth, scroll: document.documentElement.scrollWidth},
      main: {clientWidth: main.clientWidth, scrollWidth: main.scrollWidth,
        clientHeight: main.clientHeight, scrollHeight: main.scrollHeight},
      dynpro: dynpro.clientWidth,
      capacity: box('[name="P_MAX"]'),
    };
  });
}

// The controls keep the place and size they were painted with.
function expectPainted(actual) {
  expect(actual.capacity).toEqual({left: 1185, width: 150});
}

test("ZCL_GG_INTEGRATION_WIDE_FORM — a narrow window scrolls the screen, not the shell", async ({page, host}) => {
  await page.setViewportSize({width: 1128, height: 500});
  await page.goto(`${host.baseUrl}${URL_PATH}`);
  const actual = await geometry(page);
  expect(actual.page.scroll).toBeLessThanOrEqual(actual.page.client);
  expect(actual.dynpro).toBe(1525);
  expect(actual.main.scrollWidth).toBe(1525);
  expect(actual.main.clientWidth).toBeLessThan(1525);
  // The screen still scrolls up and down in a window shorter than it.
  expect(actual.main.scrollHeight).toBeGreaterThan(actual.main.clientHeight);
  expectPainted(actual);
});

test("ZCL_GG_INTEGRATION_WIDE_FORM — scrolled to the far right, the last control is there to use", async ({page, host}) => {
  await page.setViewportSize({width: 1128, height: 800});
  await page.goto(`${host.baseUrl}${URL_PATH}`);
  const main = page.locator("main:has(.gg-dynpro)");
  const title = await page.locator("#wb-page-title").boundingBox();
  await main.evaluate((element) => { element.scrollLeft = element.scrollWidth; });
  expect(await main.evaluate((element) => element.scrollLeft + element.clientWidth)).toBe(1525);

  const button = page.getByRole("button", {name: "Far right", exact: true});
  const area = await main.boundingBox();
  const bounds = await button.boundingBox();
  expect(bounds.x).toBeGreaterThanOrEqual(area.x);
  expect(bounds.x + bounds.width).toBeLessThanOrEqual(area.x + area.width);
  // The title of the shell does not move with the screen.
  expect(await page.locator("#wb-page-title").boundingBox()).toEqual(title);
  expectPainted(await geometry(page));

  await button.click();
  await page.waitForLoadState("load");
  await expect(page.locator('[name="P_MAX"]')).toHaveValue("PRESSED");
});

test("ZCL_GG_INTEGRATION_WIDE_FORM — a window wider than the screen does not scroll", async ({page, host}) => {
  await page.setViewportSize({width: 1800, height: 800});
  await page.goto(`${host.baseUrl}${URL_PATH}`);
  const actual = await geometry(page);
  expect(actual.main.scrollWidth).toBeLessThanOrEqual(actual.main.clientWidth);
  expect(actual.dynpro).toBe(actual.main.clientWidth);
  expectPainted(actual);
});

// Screens that fit, and screens whose controls resize with the window, keep
// taking the width of the window and do not scroll.
for (const [id, width] of [[99, 1128], [117, 900], [135, 900]]) {
  test(`ZCL_GG_EX_${id} — fits a window of ${width} pixels without scrolling sideways`, async ({page, host}) => {
    await page.setViewportSize({width, height: 800});
    await openExample(page, host, id);
    const actual = await page.evaluate(() => {
      const dynpro = document.querySelector(".gg-dynpro");
      const main = dynpro.closest("main");
      return {dynpro: dynpro.clientWidth, client: main.clientWidth, scroll: main.scrollWidth};
    });
    expect(actual.scroll).toBeLessThanOrEqual(actual.client);
    expect(actual.dynpro).toBe(actual.client);
  });
}
