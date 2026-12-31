import {test, expect, openEndedExample, statusMessage} from "../fixtures.mjs";

// No selection screen and no list: after the information message the program
// has ended, and the message stays in the workbench's status bar.
test(`ZCL_GG_EX_039 — a free-text message, then the program has ended`, async ({page, host}) => {
  await openEndedExample(page, host, 39);
  await expect(statusMessage(page)).toHaveText("free text");
  await expect(statusMessage(page)).toHaveClass(/wb-status-info/);
  const info = page.getByRole("alertdialog", {name: "Information"});
  await expect(info).toContainText("free text");
  // The dialog lies over the workbench, not below it.
  await expect(info).toHaveCSS("position", "fixed");
  await expect(info.getByRole("button", {name: "OK", exact: true})).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(info).toHaveCount(0);
});
