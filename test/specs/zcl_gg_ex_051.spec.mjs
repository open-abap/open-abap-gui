import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_051 — exposes CALL SELECTION-SCREEN`, async ({page, host}) => {
  await openExample(page, host, 51);
  await expectPageKind(page, "SELECTION");
  await expect(page.locator("[data-navigation-kind]")).toHaveAttribute("data-navigation-kind", "CALL_SELECTION_SCREEN");
  await expect(page.getByText("Transition target: 0500")).toBeVisible();
  await page.getByRole("button", {name: "Screen 0500"}).click();
  await page.waitForLoadState("load");
  await expectPageKind(page, "SELECTION");
  await expect(page.locator('[name="P_B"]')).toBeVisible();
  await page.locator('[name="P_B"]').fill("X");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("X");
});

test(`ZCL_GG_EX_051 — Cancel returns from the called selection screen with sy-subrc 4`, async ({page, host}) => {
  await openExample(page, host, 51);
  await page.getByRole("button", {name: "Screen 0500"}).click();
  await page.waitForLoadState("load");
  await expectPageKind(page, "SELECTION");
  await page.locator('[name="P_B"]').fill("X");
  // The dialog covers the toolbar; Escape is its Cancel.
  await page.keyboard.press("Escape");
  // The dialog is gone and IF sy-subrc = 0 skipped the WRITE.
  await expect(page.getByRole("dialog", {name: "Selection screen 0500"})).toHaveCount(0);
  await expect(page.locator("[data-page-kind]")).not.toHaveAttribute("data-page-kind", "SELECTION");
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});
