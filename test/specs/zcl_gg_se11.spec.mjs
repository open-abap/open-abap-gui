import {test, expect, dispatch} from "../fixtures.mjs";

test("SE11 starts on the initial screen with Database table selected", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  expect(response?.status()).toBe(200);
  await expect(page.getByText("ABAP Dictionary: Initial Screen")).toBeVisible();
  await expect(page.locator('[name="gg-radio-OBJ"][value="R_TABLE"]')).toBeChecked();
  await expect(page.locator('[name="gg-radio-OBJ"][value="R_DTYPE"]')).not.toBeChecked();
  await expect(page.locator('input[name="P_TABLE"]')).toBeEnabled();
  await expect(page.locator('input[name="P_DTYPE"]')).toBeEnabled();
  for (const kind of ["VIEW", "TGROUP", "DOMAIN", "SHLP", "ENQU"]) {
    await expect(page.locator(`[name="gg-radio-OBJ"][value="R_${kind}"]`)).toBeDisabled();
    await expect(page.locator(`input[name="P_${kind}"]`)).toBeDisabled();
  }
  for (const label of ["View", "Type Group", "Domain", "Search help", "Lock object"]) {
    await expect(page.getByText(label, {exact: true})).toBeVisible();
  }
  await expect(page.getByRole("button", {name: "Change", exact: true})).toBeDisabled();
  await expect(page.getByRole("button", {name: "Create", exact: true})).toBeDisabled();
});

test("SE11 displays Dictionary metadata and links table contents", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  expect(response?.status()).toBe(200);
  await page.locator('input[name="P_TABLE"]').fill("ZSFLIGHT");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toHaveCount(1);
  await expect(page.getByText("Airline carrier ID", {exact: true})).toBeVisible();
  await expect(page.getByText("ZGG_CARRID", {exact: true})).toBeVisible();
  await expect(page.getByRole("button", {name: "Table Contents", exact: true})).toBeVisible();
  await expect(page.getByRole("button", {name: "Change", exact: true})).toBeDisabled();
});

test("SE11 opens SE16 criteria and Back restores the same Dictionary detail", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  await page.locator('input[name="P_TABLE"]').fill("ZSFLIGHT");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await expect(page.locator('[data-screen="0150"]')).toBeVisible();
  await expect(page.getByText("CARRID - Airline carrier ID", {exact: true})).toBeVisible();
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.getByText("New York", {exact: true})).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.locator('[data-screen="0150"]')).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.getByText("Airline carrier ID", {exact: true})).toBeVisible();
  await expect(page.getByRole("button", {name: "Table Contents", exact: true})).toBeVisible();
  await page.keyboard.press("F3");
  await expect(page.locator('input[name="P_TABLE"]')).toHaveValue("ZSFLIGHT");
});

test("SE11 resolves a data type to a data element or a table type", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  expect(response?.status()).toBe(200);
  await page.locator('input[name="P_DTYPE"]').fill("ZGG_CARRID");
  await expect(page.locator('[name="gg-radio-OBJ"][value="R_DTYPE"]')).toBeChecked();
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0220"]')).toHaveCount(1);
  await expect(page.getByText("Lufthansa", {exact: true})).toBeVisible();
  await expect(page.getByRole("button", {name: "Table Contents", exact: true})).toHaveCount(0);

  await dispatch(page, {action: "SUBMIT", ucomm: "BACK"});
  await expect(page.locator('[data-screen="0100"]')).toHaveCount(1);
  await page.locator('[name="gg-radio-OBJ"][value="R_DTYPE"]').check();
  await page.locator('input[name="P_DTYPE"]').fill("FILETABLE");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0270"]')).toHaveCount(1);
  await expect(page.getByText("FILE_TABLE", {exact: true})).toBeVisible();
});

test("SE11 selects the corresponding object type after F4", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  await page.locator('[name="P_DTYPE"]').fill("ZGG_CARR");
  await page.locator('[name="gg-radio-OBJ"][value="R_TABLE"]').check();
  await page.locator('[name="P_DTYPE"]').press("F4");
  const help = page.getByRole("dialog", {name: "Value help", exact: true});
  await help.getByRole("option", {name: "ZGG_CARRID", exact: true}).press("Enter");
  await expect(page.locator('[name="gg-radio-OBJ"][value="R_DTYPE"]')).toBeChecked();
  await expect(page.locator('[name="P_DTYPE"]')).toHaveValue("ZGG_CARRID");
});

test("SE11 rejects an unknown name without leaking metadata", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE11`);
  expect(response?.status()).toBe(200);
  await page.locator('input[name="P_TABLE"]').fill("ZGG_CARRID");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0100"]')).toHaveCount(1);
  await expect(page.getByRole("alert")).toContainText("Dictionary object is unknown or not permitted.");
  await expect(page.locator('[name="gg-radio-OBJ"][value="R_TABLE"]')).toBeChecked();
});
