import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_045 — keeps the program title, as the program has no title MAIN`, async ({page, host}) => {
  await openExample(page, host, 45);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".wb-app-title")).toHaveText("SET TITLEBAR");
  await expect(page.locator("main h1")).toHaveCount(0);
  await expect(page.locator(".gg-list-line")).toHaveText("body");
});
