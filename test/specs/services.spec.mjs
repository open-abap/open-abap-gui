import {test, expect, guiPath} from "../fixtures.mjs";

// The session shell offers the other services of the ICF service tree, here
// examples/integration/zgg_service*.sicf.xml, and opens each in a frame beside
// the GUI sessions (zcl_gg_shell, zcl_gg_icf_services).

const SERVICE = "/sap/zgg_service/";

function onScreen(page) {
  return page.frameLocator("#gg-frames iframe:not([hidden])");
}

function rail(page) {
  return page.locator("#gg-rail .gg-rail-item");
}

function menu(page) {
  return page.getByRole("list", {name: "Services"});
}

async function openShell(page, host) {
  await page.goto(`${host.baseUrl}/`);
  await expect(onScreen(page).locator("#wb-app-panel")).toBeVisible();
}

async function openService(page) {
  await page.getByRole("button", {name: "Services"}).click();
  await menu(page).getByRole("link", {name: SERVICE}).click();
  await expect(onScreen(page).getByRole("heading", {name: "Integration service"})).toBeVisible();
}

async function command(page, value) {
  const field = onScreen(page).getByRole("textbox", {name: "Command"});
  await field.fill(value);
  await field.press("Enter");
}

test("the menu lists the services without the GUI's own", async ({page, host}) => {
  await openShell(page, host);
  await expect(menu(page)).toBeHidden();
  await page.getByRole("button", {name: "Services"}).click();
  await expect(menu(page).getByRole("link", {name: SERVICE})).toContainText("Integration service");
  await expect(menu(page).locator(`a[href="${guiPath(host)}/"]`)).toHaveCount(0);
  await page.keyboard.press("Escape");
  await expect(menu(page)).toBeHidden();
  await page.getByRole("button", {name: "Services"}).click();
  await onScreen(page).getByRole("textbox", {name: "Command"}).click();
  await expect(menu(page)).toBeHidden();
});

test("a service opens beside the sessions, navigates and closes", async ({page, host}) => {
  await openShell(page, host);
  await openService(page);
  await expect(menu(page)).toBeHidden();
  await expect(rail(page)).toHaveCount(2);
  await expect(rail(page).nth(1).locator(".gg-rail-code")).toHaveText("zgg_service");
  await expect(rail(page).nth(1).locator(".gg-rail-title")).toHaveText("Integration service");
  // The only GUI session stays open, the service can be closed.
  await expect(rail(page).nth(0).locator(".gg-rail-end")).toHaveCount(0);

  await onScreen(page).getByRole("link", {name: "Next page"}).click();
  await expect(onScreen(page).locator("#path")).toHaveText("/next");

  await page.getByRole("button", {name: "Close service zgg_service"}).click();
  await expect(rail(page)).toHaveCount(1);
  await expect(onScreen(page).locator("#wb-app-panel")).toBeVisible();
});

test("a new session and a hash route work while a service is on screen", async ({page, host}) => {
  await openShell(page, host);
  await openService(page);
  await page.getByRole("button", {name: "New session"}).click();
  await expect(rail(page)).toHaveCount(3);
  await expect(onScreen(page).locator("#wb-app-panel")).toBeVisible();

  await rail(page).nth(1).locator(".gg-rail-select").click();
  await expect(onScreen(page).getByRole("heading", {name: "Integration service"})).toBeVisible();
  await page.evaluate(() => { location.hash = "#/transaction?tcode=SE16"; });
  await expect(rail(page).nth(2).locator(".gg-rail-code")).toHaveText("SE16");
  await expect(onScreen(page).getByRole("button", {name: "Table Contents", exact: true})).toBeVisible();
});

test("browser Back leaves a service for the GUI session", async ({page, host}) => {
  await openShell(page, host);
  await command(page, "/nSE16");
  await expect(rail(page).first().locator(".gg-rail-code")).toHaveText("SE16");
  await openService(page);
  await page.evaluate(() => history.back());
  await expect(onScreen(page).getByRole("button", {name: "Table Contents", exact: true})).toBeVisible();
  await expect(rail(page)).toHaveCount(2);
});

test("a reload restores the service beside the session", async ({page, host}) => {
  await openShell(page, host);
  await command(page, "/nSE16");
  await expect(rail(page).first().locator(".gg-rail-code")).toHaveText("SE16");
  await openService(page);
  await page.reload();
  await expect(rail(page)).toHaveCount(2);
  await expect(onScreen(page).getByRole("heading", {name: "Integration service"})).toBeVisible();
  await rail(page).first().locator(".gg-rail-select").click();
  await expect(onScreen(page).getByRole("button", {name: "Table Contents", exact: true})).toBeVisible();
});
