import {test, expect, openExample, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_055 — exposes list-to-memory submission`, async ({page, host}) => {
  await openExample(page, host, 55);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("hello world");
});
