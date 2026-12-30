import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

const answer = (page, title, button) =>
  page.getByRole("dialog", {name: title}).getByRole("button", {name: button}).click();

test("ZCL_GG_EX_278 — the program goes on behind the popup of START-OF-SELECTION", async ({page, host}) => {
  await openExample(page, host, 278);
  await submit(page, "Execute");
  const popup = page.getByRole("dialog", {name: "Prices"});
  await expect(popup.getByRole("button")).toHaveText(["Yes", "No", "Cancel"]);
  await expect(popup.getByRole("button", {name: "No"})).toBeFocused();
  await expect(page.getByLabel("Number of rows")).toBeVisible();
  await popup.getByRole("button", {name: "Yes"}).click();
  await expect(page.getByText("Rows of the store")).toHaveCount(1);
  await expect(page.getByText("10.00 EUR")).toHaveCount(3);
});

test("ZCL_GG_EX_278 — Cancel in the popup returns to the selection screen", async ({page, host}) => {
  await openExample(page, host, 278);
  await page.getByLabel("Number of rows").fill("5");
  await submit(page, "Execute");
  await answer(page, "Prices", "Cancel");
  await expect(page.getByLabel("Number of rows")).toHaveValue("5");
  await expect(statusMessage(page)).toHaveText("Cancelled");
});

test("ZCL_GG_EX_278 — a popup of the selection screen comes before the one of the list", async ({page, host}) => {
  await openExample(page, host, 278);
  await page.getByLabel("Number of rows").fill("12");
  await submit(page, "Execute");
  await expect(page.getByRole("dialog", {name: "Many rows"}).getByRole("button")).toHaveText(["Yes", "No"]);
  await answer(page, "Many rows", "No");
  await expect(statusMessage(page)).toHaveText("Enter fewer rows");
  await submit(page, "Execute");
  await answer(page, "Many rows", "Yes");
  await answer(page, "Prices", "No");
  await expect(page.getByText("ROW 12")).toBeVisible();
  await expect(page.getByText("10.00 EUR")).toHaveCount(0);
});

test("ZCL_GG_EX_278 — an event of the list asks and keeps the list", async ({page, host}) => {
  await openExample(page, host, 278);
  await page.getByLabel("Ask for the prices").uncheck();
  await submit(page, "Execute");
  await page.getByText("ROW 2").click();
  await expect(page.getByRole("dialog", {name: "Details"})).toContainText("Show ROW 2?");
  await answer(page, "Details", "No");
  await expect(statusMessage(page)).toHaveText("ROW 2 stays closed");
  await page.getByText("ROW 3").click();
  await answer(page, "Details", "Yes");
  await expect(page.getByText("Details of ROW 3")).toBeVisible();
  await expect(page.getByText("ROW 1")).toHaveCount(0);
  await submit(page, "Back");
  await expect(page.getByText("ROW 1")).toBeVisible();
  await submit(page, "Back");
  await expect(page.getByLabel("Ask for the prices")).not.toBeChecked();
});
