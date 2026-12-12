import {test, expect} from "../fixtures.mjs";

test("SE09 displays the server-owned transport hierarchy", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE09`);
  expect(response?.status()).toBe(200);
  await expect(page.locator("[data-page-kind]")).toHaveAttribute("data-page-kind", "DYNPRO");
  await expect(page.locator("[data-screen=\"0100\"]")).toHaveCount(1);
  await page.locator('input[name="P_REQUEST"]').fill("DEVK900001");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toHaveCount(1);
  await expect(page.getByText("Dictionary inspection task", {exact: true})).toBeVisible();
  await expect(page.getByRole("button", {name: "Create", exact: true})).toBeDisabled();
  await page.getByRole("button", {name: "Properties", exact: true}).click();
  await expect(page.locator('[data-screen="0210"]')).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.locator('[data-screen="0200"]')).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.locator('[name="P_REQUEST"]')).toHaveValue("DEVK900001");
});

test("SE09 applies transport filters to F4 and Display", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE09`);
  const request = page.locator('[name="P_REQUEST"]');
  await page.locator('[name="P_TYPE"]').selectOption("WORKBENCH");
  await request.press("F4");
  const help = page.getByRole("dialog", {name: "Value help", exact: true});
  await expect(help.getByRole("option")).toHaveText(["DEVK900001"]);
  await help.getByRole("option").press("Enter");
  await page.locator('[name="P_OWNER"]').fill("NO_MATCH");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.getByRole("alert")).toContainText("does not match the selected filters");
  await expect(request).toHaveValue("DEVK900001");
  await page.locator('[name="P_OWNER"]').fill("DEVELOPER");
  await page.locator('[name="P_STATUS"]').selectOption("RELEASED");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0100"]')).toBeVisible();
  await expect(page.getByRole("alert")).toContainText("does not match the selected filters");
});

test("SE09 displays a request of another owner without editing the filters", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE09`);
  await expect(page.locator('[name="P_OWNER"]')).toHaveValue("");
  await page.locator('[name="P_REQUEST"]').press("F4");
  const help = page.getByRole("dialog", {name: "Value help", exact: true});
  await help.getByRole("option", {name: "DEVKD00001"}).press("Enter");
  await expect(page.locator('[name="P_REQUEST"]')).toHaveValue("DEVKD00001");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toHaveCount(1);
});
