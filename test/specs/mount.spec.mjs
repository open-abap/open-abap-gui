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

test("reloading the session shell restores both screens and a draft", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/`);
  const active = onScreen(page);
  const command = active.getByRole("textbox", {name: "Command"});
  await command.fill("/nSE38");
  await command.press("Enter");
  await active.locator('[name="P_PROGRAM"]').fill("ZGG_EX_001");
  await command.fill("/oSE16");
  await command.press("Enter");
  await active.getByRole("button", {name: "Table Contents", exact: true}).click();
  await active.locator('[name="P_T1_LOW1"]').fill("LH");
  await page.reload();
  await expect(active.locator('[name="P_T1_LOW1"]')).toHaveValue("LH");
  await page.locator(".gg-rail-select").filter({hasText: "SE38"}).click();
  await expect(active.locator('[name="P_PROGRAM"]')).toHaveValue("ZGG_EX_001");
  await active.getByRole("button", {name: "Display", exact: true}).click();
  await expect(active.getByRole("textbox", {name: "Text editor"})).toHaveValue(/REPORT zgg_ex_001\./);
});

test("browser Back in the shell returns from results to the live criteria", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/`);
  const active = onScreen(page);
  await active.getByRole("navigation", {name: "Transactions"}).getByRole("link", {name: /SE16/}).click();
  await active.getByRole("button", {name: "Table Contents", exact: true}).click();
  await active.locator('[name="P_T1_LOW1"]').fill("LH");
  await active.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(active.locator('[data-screen="0200"]')).toBeVisible();
  await page.goBack();
  await expect(active.locator('[name="P_T1_LOW1"]')).toHaveValue("LH");
  await active.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(active.locator('[data-screen="0200"]')).toBeVisible();
});
