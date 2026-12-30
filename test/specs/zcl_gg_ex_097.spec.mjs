import {test, expect, openExample, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_097 — nested list memory resumes into the caller list", async ({page, host}) => {
  await openExample(page, host, 97);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list")).toContainText("nested submit memory");
});
