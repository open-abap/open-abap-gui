import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const viewer = (page) => page.frameLocator('iframe[title="HTML viewer"]');
const heading = (page) => viewer(page).getByRole("heading");

test("ZCL_GG_EX_254 — a page uses the style sheet and the image loaded with it", async ({page, host}) => {
  await openExample(page, host, 254);
  // The lines are 80 wide, so a blank separates the words of two lines.
  await expect(heading(page)).toHaveText("Start page");
  await expect(heading(page)).toHaveCSS("color", "rgb(0, 100, 0)");
  await expect(viewer(page).locator("p")).toHaveCSS("background-image", /^url\("data:image\/gif;base64,/);
  await expect.poll(() => viewer(page).getByRole("img", {name: "Dot"}).evaluate((image) => image.naturalWidth)).toBe(1);
});

test("ZCL_GG_EX_254 — links between the pages can be gone back and forward", async ({page, host}) => {
  await openExample(page, host, 254);
  await viewer(page).getByText("Flights", {exact: true}).click();
  await expect(heading(page)).toHaveText("Flights");
  await press(page, "Current page");
  await expect(state(page)).toHaveText('At "flights.html"');
  await press(page, "Go back");
  await expect(heading(page)).toHaveText("Start page");
  await press(page, "Go back");
  await expect(heading(page)).toHaveText("Start page");
  await press(page, "Go forward");
  await expect(heading(page)).toHaveText("Flights");
  await viewer(page).getByText("Start", {exact: true}).click();
  await expect(heading(page)).toHaveText("Start page");
  await viewer(page).getByText("Book", {exact: true}).click();
  await expect(state(page)).toHaveText("BOOK id=17 17");
});

test("ZCL_GG_EX_254 — a page loaded again shows after a refresh", async ({page, host}) => {
  await openExample(page, host, 254);
  await press(page, "New version");
  await expect(state(page)).toHaveText("New version loaded");
  await expect(heading(page)).toHaveText("Start page");
  await press(page, "Refresh page");
  await expect(heading(page)).toHaveText("Second version");
});

test("ZCL_GG_EX_254 — an image, a closed page and a window of its own", async ({page, host}) => {
  await page.context().route("https://example.com/**", (route) => route.fulfill({contentType: "text/html", body: "<p>Web</p>"}));
  await openExample(page, host, 254);
  await press(page, "Show image");
  await expect(viewer(page).locator("img")).toHaveAttribute("src", /^data:image\/gif/);
  await expect(heading(page)).toHaveCount(0);
  await press(page, "Close page");
  await expect(viewer(page).locator("img")).toHaveCount(0);
  await press(page, "Current page");
  await expect(state(page)).toHaveText('At ""');
  await press(page, "Start page");
  await expect(heading(page)).toHaveText("Start page");
  const popup = page.waitForEvent("popup");
  await press(page, "Own window");
  const tab = await popup;
  await tab.waitForURL("https://example.com/flights");
  await tab.close();
});
