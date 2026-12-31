import {test, expect, openExample} from "../fixtures.mjs";

test("ZCL_GG_EX_166 — the selection screen shows a number text without leading zeros", async ({page, host}) => {
  await openExample(page, host, 166);
  await expect(page.locator('[name="P_CONN"]')).toHaveValue("400");
});
