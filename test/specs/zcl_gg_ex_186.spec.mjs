import {test, expect, openExample, expectPageKind} from "../fixtures.mjs";

// A NO-DISPLAY parameter alone is no reason to show a selection screen.
test("ZCL_GG_EX_186 — runs without a selection screen", async ({page, host}) => {
  await openExample(page, host, 186);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("X");
});
