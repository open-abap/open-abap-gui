import {test, expect} from "../fixtures.mjs";

for (const route of [
  "/ZCL_GG_INTEGRATION_HTML_REPORT",
  "/ZCL_GG_INTEGRATION_DYNPRO",
]) {
  test(`HTTP handler renders shared shell for ${route}`, async ({page, host}) => {
    const response = await page.goto(`${host.baseUrl}${route}`);

    expect(response?.status()).toBe(200);
    await expect(page.getByRole("menubar", {name: "Main menu"})).toBeVisible();
    await expect(page.locator(".wb-commandbar")).toBeVisible();
    await expect(page.locator(".wb-appbar")).toBeVisible();
    // A selection screen's icon bar holds only Execute; the dynpro declares none.
    const iconBar = page.locator(".wb-toolbar");
    if (route === "/ZCL_GG_INTEGRATION_HTML_REPORT") {
      await expect(iconBar.getByRole("button")).toHaveCount(1);
      await expect(iconBar.getByRole("button", {name: "Execute"})).toHaveAttribute("aria-keyshortcuts", "F8");
    } else {
      await expect(iconBar).toHaveCount(0);
    }
    await expect(page.locator(".wb-statusbar")).toBeVisible();
    const expectedTitle = {
      "/ZCL_GG_INTEGRATION_HTML_REPORT": "Selection",
      "/ZCL_GG_INTEGRATION_DYNPRO": "Flight input",
    }[route];
    await expect(page.locator(".wb-app-title")).toHaveText(expectedTitle);
  });

  test(`Standard toolbar is disabled apart from the exits for ${route}`, async ({page, host}) => {
    await page.goto(`${host.baseUrl}${route}`);

    // A selection screen always offers Save, Back, Exit and Cancel; the dynpro's
    // missing status leaves only Back, which returns to the workbench. Create
    // Session is always active.
    const selection = route === "/ZCL_GG_INTEGRATION_HTML_REPORT";
    const enabled = selection ? [0, 1, 2, 3, 11] : [1, 11];
    const commandButtons = page.locator(".wb-commandbar").getByRole("button");
    await expect(commandButtons).toHaveCount(12);
    for (let index = 0; index < 12; index++) {
      if (enabled.includes(index)) {
        await expect(commandButtons.nth(index)).toBeEnabled();
      } else {
        await expect(commandButtons.nth(index)).toBeDisabled();
      }
    }
    // The tooltips name the keys.
    await expect(commandButtons.nth(0)).toHaveAttribute("title", "Save (Ctrl+S, F11)");
    await expect(commandButtons.nth(0)).toHaveAttribute("aria-keyshortcuts", "Control+S F11");
    await expect(commandButtons.nth(1)).toHaveAttribute("title", "Back (F3)");
    await expect(commandButtons.nth(2)).toHaveAttribute("title", "Exit (Shift+F3)");
    await expect(commandButtons.nth(3)).toHaveAttribute("title", "Cancel (F12, Esc)");
    await expect(commandButtons.nth(11)).toHaveAttribute("title", "Create Session (/o)");
    await expect(commandButtons.nth(1)).toHaveAttribute("aria-keyshortcuts", "F3");
    await expect(commandButtons.nth(2)).toHaveAttribute("aria-keyshortcuts", "Shift+F3");
    await expect(commandButtons.nth(3)).toHaveAttribute("aria-keyshortcuts", "F12 Escape");
    const back = page.locator(".wb-commandbar").getByRole("button", {name: selection ? "Back" : "Return to workbench", exact: true});
    await expect(back).toBeEnabled();

    await back.click();
    await page.waitForLoadState("load");
    await expect(page.getByRole("navigation", {name: "Transactions"})).toBeVisible();
    await expect(page.locator("[data-page-kind]")).toHaveCount(0);
  });
}

test("direct compatibility routes reject classes outside the allow-list", async ({request, host}) => {
  const response = await request.get(`${host.baseUrl}/ZCL_GG_TRANSACTION_REGISTRY`);

  expect(response.status()).toBe(404);
  expect(await response.json()).toEqual({valid: false, error: "Not found"});
});

for (const tcode of ["SE01", "SE09", "SE11", "SE16", "SE38"]) {
  test(`${tcode} uses the shared transaction chrome`, async ({page, host}) => {
    const response = await page.goto(`${host.baseUrl}/transaction?tcode=${tcode}`);

    expect(response?.status()).toBe(200);
    await expect(page.locator(".wb-brand")).toHaveText("open-abap");
    await expect(page.getByRole("menuitem", {name: "System"})).toBeVisible();
    await expect(page.locator(".wb-appbar")).toBeVisible();
    await expect(page.locator(".wb-appbar--dynpro")).toHaveCount(0);
    await expect(page.locator(".wb-app-title")).toHaveAttribute("class", "wb-app-title");
    await expect(page.locator(".wb-app-title")).not.toHaveAttribute("style", /.+/);
  });
}
