import {test, expect, openExample, dispatch, expectPageKind, expectWorkbench, statusMessage} from "../fixtures.mjs";

test(`ZCL_GG_EX_037 — executes selection exit handling`, async ({page, host}) => {
  await openExample(page, host, 37);
  await expectPageKind(page, "SELECTION");
  // The exit handler runs LEAVE PROGRAM, which ends the transaction the
  // workbench started.
  await dispatch(page, {action: "EXIT", ucomm: "ECAN"});
  await expectWorkbench(page);
});

// Back, Exit and Cancel each leave the selection screen through ON EXIT-COMMAND,
// by button or by key.
for (const [name, key] of [["Back", "F3"], ["Exit", "Shift+F3"], ["Cancel", "F12"], ["Cancel", "Escape"]]) {
  test(`ZCL_GG_EX_037 — ${name} leaves the selection screen (${key})`, async ({page, host}) => {
    await openExample(page, host, 37);
    await page.locator(".wb-commandbar").getByRole("button", {name, exact: true}).click();
    await expectWorkbench(page);
  });

  test(`ZCL_GG_EX_037 — ${key} leaves the selection screen`, async ({page, host}) => {
    await openExample(page, host, 37);
    await page.locator('[name="P_A"]').focus();
    await page.keyboard.press(key);
    await expectWorkbench(page);
  });
}

// Saving a variant is not there yet: Save says so and the screen stays as it
// was, the entries included, without running the exit handler.
for (const key of ["button", "Control+S", "F11"]) {
  test(`ZCL_GG_EX_037 — Save (${key}) warns that saving a variant is to do`, async ({page, host}) => {
    await openExample(page, host, 37);
    await page.locator('[name="P_A"]').fill("Q");
    if (key === "button") {
      await page.locator(".wb-commandbar").getByRole("button", {name: "Save", exact: true}).click();
    } else {
      await page.keyboard.press(key);
    }
    await expect(statusMessage(page)).toHaveText("Todo: Save variant");
    await expect(statusMessage(page)).toHaveClass(/wb-status-warning/);
    await expectPageKind(page, "SELECTION");
    await expect(page.locator('[name="P_A"]')).toHaveValue("Q");
  });
}
