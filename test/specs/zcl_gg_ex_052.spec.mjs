import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_052 — resumes after CALL SCREEN`, async ({page, host}) => {
  await openExample(page, host, 52);
  await expectPageKind(page, "DYNPRO");
  await submit(page, "Continue");
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("back");
});
