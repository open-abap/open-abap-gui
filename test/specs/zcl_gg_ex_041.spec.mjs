import {test, expect, openEndedExample, statusMessage} from "../fixtures.mjs";

// MESSAGE ... TYPE 'A' ends the program: back to the workbench with the
// message, no selection screen to repeat it on (decision 15).
test(`ZCL_GG_EX_041 — an abort message ends the program`, async ({page, host}) => {
  await openEndedExample(page, host, 41);
  await expect(statusMessage(page)).toHaveText("giving up");
  await expect(statusMessage(page)).toHaveClass(/wb-status-error/);
  await expect(statusMessage(page)).toHaveAttribute("role", "alert");
  const cancel = page.getByRole("alertdialog", {name: "Cancel"});
  await expect(cancel).toContainText("giving up");
  await cancel.getByRole("button", {name: "Exit"}).click();
  await expect(cancel).toHaveCount(0);
});
