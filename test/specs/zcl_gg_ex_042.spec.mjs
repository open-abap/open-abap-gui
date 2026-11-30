import {test, expect, openEndedExample, statusMessage} from "../fixtures.mjs";

test(`ZCL_GG_EX_042 — preserves DISPLAY LIKE message text`, async ({page, host}) => {
  await openEndedExample(page, host, 42);
  await expect(statusMessage(page)).toHaveText("looks like an error");
  await expect(statusMessage(page)).toHaveClass(/wb-status-error/);
});
