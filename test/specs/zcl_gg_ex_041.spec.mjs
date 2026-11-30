import {test, expect, statusMessage} from "../fixtures.mjs";

// MESSAGE ... TYPE 'A' ends the program: back to the workbench with the
// message, no selection screen to repeat it on (decision 15).
test(`ZCL_GG_EX_041 — an abort message ends the program`, async ({page, host}) => {
  // not openExample: that waits for a page of the program, and there is none
  const response = await page.goto(`${host.baseUrl}/ZCL_GG_EX_041`);
  expect(response?.status()).toBe(200);
  await expect(page.locator(".wb-workspace")).toBeVisible();
  await expect(page.locator("[data-page-kind]")).toHaveCount(0);
  await expect(statusMessage(page)).toHaveText("giving up");
  await expect(statusMessage(page)).toHaveClass(/wb-status-error/);
  await expect(statusMessage(page)).toHaveAttribute("role", "alert");
});
