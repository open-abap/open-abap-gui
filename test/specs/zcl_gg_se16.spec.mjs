import {test, expect, clickHelp} from "../fixtures.mjs";

test("a direct SE16 results page reloads and browser Back returns to criteria", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE16`);
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await page.locator('[name="P_T1_LOW1"]').fill("LH");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toBeVisible();
  const pageId = await page.locator("[data-page-id]").getAttribute("data-page-id");
  await page.reload();
  await expect(page.locator("[data-page-id]")).toHaveAttribute("data-page-id", pageId);
  await page.goBack();
  await expect(page.locator('[name="P_T1_LOW1"]')).toHaveValue("LH");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toBeVisible();
});

test("SE16 generates a typed selection screen and executes a bounded query", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE16`);
  expect(response?.status()).toBe(200);
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await expect(page.locator('[data-screen="0150"]')).toHaveCount(1);
  await expect(page.getByText("CARRID - Airline carrier ID", {exact: true})).toBeVisible();
  await expect(page.getByText("PRICE - Airfare", {exact: true})).toBeVisible();
  await expect(page.locator('select[name="P_T1_OP1"]')).toHaveValue("EQ");
  await expect(page.locator('input[name="P_T1_OUT1"]')).not.toBeChecked();
  await page.locator('input[name="P_T1_MAX"]').fill("2");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toHaveCount(1);
  await expect(page.getByText("2 of 5 rows returned; hard maximum reached.", {exact: true})).toBeVisible();
  await expect(page.getByRole("columnheader", {name: "Airline carrier ID", exact: true})).toBeVisible();
  await expect(page.getByText("2026-01-01", {exact: true})).toBeVisible();
  await expect(page.getByText("New York", {exact: true})).toBeVisible();
});

test("SE16 answers F4 on a criterion from the field's domain", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE16`);
  expect(response?.status()).toBe(200);
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await clickHelp(page, "P_T1_LOW1", "Value help for P_T1_LOW1");
  const help = page.getByRole("region", {name: "Value help"});
  await expect(help.locator("li")).toHaveText(["AA", "LH", "SQ"]);
});

test("SE16 keeps criteria after a typed validation error", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE16`);
  expect(response?.status()).toBe(200);
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await page.locator('input[name="P_T1_LOW2"]').fill("AB");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.locator('[data-screen="0150"]')).toHaveCount(1);
  await expect(page.getByRole("alert")).toContainText("CONNID is a NUMC field and only accepts digits.");
  await expect(page.locator('input[name="P_T1_LOW2"]')).toHaveValue("AB");
  await expect(page.locator('input[name="P_T1_LOW2"]')).toHaveAttribute("aria-invalid", "true");
  await expect(page.locator('input[name="P_T1_MAX"]')).not.toHaveAttribute("aria-invalid");
});

test("SE16 compares price ranges numerically and accepts formatted dates", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE16`);
  await page.getByRole("button", {name: "Table Contents", exact: true}).click();
  await page.locator('[name="P_T1_OP4"]').selectOption("BT");
  await page.locator('[name="P_T1_LOW4"]').fill("42.50");
  await page.locator('[name="P_T1_HIGH4"]').fill("123.45");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.getByText("Chicago", {exact: true})).toBeVisible();
  await expect(page.getByText("Munich", {exact: true})).toBeVisible();
  await expect(page.getByText("Singapore", {exact: true})).toHaveCount(0);
  await page.keyboard.press("F3");
  const date = page.locator('[name="P_T1_LOW3"]');
  await date.fill("2026-02-30");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.getByRole("alert")).toContainText("Enter a valid date for FLDATE");
  await expect(date).toHaveAttribute("aria-invalid", "true");
  await expect(page.locator('[name="P_T1_LOW4"]')).toBeEditable();
  await date.fill("2026-01-15");
  await page.getByRole("button", {name: "Execute", exact: true}).click();
  await expect(page.getByText("Chicago", {exact: true})).toBeVisible();
  await expect(page.getByText("Munich", {exact: true})).toHaveCount(0);
});
