import {test, expect, guiPath} from "../fixtures.mjs";

// The host serves the GUI at its SICF node, /sap/zgg_gui/, as a system does:
// the shim finds the node's handler in the ICF service tree. The shell, its
// pages and every request they send stay below that path.

function onScreen(page) {
  return page.frameLocator("#gg-frames iframe:not([hidden])");
}

test("the root lists the SICF node of the GUI", async ({page, host}) => {
  const origin = new URL(host.baseUrl).origin;
  await page.goto(`${origin}/`, {waitUntil: "load"});
  await expect(page.locator(`a[href="${guiPath(host)}/"]`)).toHaveCount(1);
  await expect(page.getByText("ZCL_GG_HTTP_HANDLER")).toBeVisible();
});

test("the shell runs a transaction below the path it is served at", async ({page, host}) => {
  const origin = new URL(host.baseUrl).origin;
  const base = guiPath(host);
  expect(base).toBe("/sap/zgg_gui");
  const paths = [];
  page.on("request", (request) => {
    const url = new URL(request.url());
    if (url.origin === origin) paths.push(url.pathname);
  });

  await page.goto(`${host.baseUrl}/`, {waitUntil: "load"});
  await expect(onScreen(page).locator("#wb-app-panel")).toBeVisible({timeout: 30000});

  const field = onScreen(page).getByRole("textbox", {name: "Command"});
  await field.fill("/nSE16");
  await field.press("Enter");
  await expect(page.locator("#gg-rail .gg-rail-item").first().locator(".gg-rail-code")).toHaveText("SE16");
  await onScreen(page).getByRole("button", {name: "Table Contents", exact: true}).click();
  await expect(onScreen(page).locator('[data-screen="0150"]')).toHaveCount(1);

  expect(paths.length).toBeGreaterThan(2);
  expect(paths.filter((path) => !path.startsWith(`${base}/`))).toEqual([]);
});
