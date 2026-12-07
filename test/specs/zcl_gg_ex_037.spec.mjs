import {test, openExample, dispatch, expectPageKind, expectWorkbench} from "../fixtures.mjs";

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
