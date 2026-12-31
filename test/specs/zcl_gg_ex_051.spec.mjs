import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_051 — exposes CALL SELECTION-SCREEN`, async ({page, host}) => {
  await openExample(page, host, 51);
  await expectPageKind(page, "SELECTION");
  await expect(page.locator("[data-navigation-kind]")).toHaveAttribute("data-navigation-kind", "CALL_SELECTION_SCREEN");
  const dialog = page.getByRole("dialog", {name: "CALL SELECTION-SCREEN"});
  await expect(dialog).toBeVisible();
  await expect(page.getByText("Transition target")).toHaveCount(0);
  await expect(dialog.locator("footer").getByRole("button")).toHaveCount(4);
  await expect(dialog.getByRole("button", {name: "Save as Variant"})).toBeVisible();
  await expect(dialog.getByRole("button", {name: "Cancel"})).toBeVisible();
  await expect(page.locator('[name="P_B"]')).toBeVisible();
  await page.locator('[name="P_B"]').fill("X");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("X");
});

test(`ZCL_GG_EX_051 — Cancel returns from the called selection screen with sy-subrc 4`, async ({page, host}) => {
  await openExample(page, host, 51);
  await expectPageKind(page, "SELECTION");
  await page.locator('[name="P_B"]').fill("X");
  // The dialog covers the toolbar; Escape is its Cancel.
  await page.keyboard.press("Escape");
  // The dialog is gone and IF sy-subrc = 0 skipped the WRITE.
  await expect(page.getByRole("dialog", {name: "CALL SELECTION-SCREEN"})).toHaveCount(0);
  await expect(page.locator("[data-page-kind]")).not.toHaveAttribute("data-page-kind", "SELECTION");
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});

test(`ZCL_GG_EX_051 — Check stays on the called selection screen`, async ({page, host}) => {
  await openExample(page, host, 51);
  const dialog = page.getByRole("dialog", {name: "CALL SELECTION-SCREEN"});
  await page.locator('[name="P_B"]').fill("X");
  await dialog.getByRole("button", {name: "Check"}).click();
  await page.waitForLoadState("load");
  await expect(dialog).toBeVisible();
  await expect(page.locator('[name="P_B"]')).toHaveValue("X");
  await dialog.getByRole("button", {name: "Cancel"}).click();
  await page.waitForLoadState("load");
  await expect(dialog).toHaveCount(0);
  await expect(page.locator(".gg-list-line")).toHaveCount(0);
});
