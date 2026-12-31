import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_052 — resumes after CALL SCREEN`, async ({page, host}) => {
  await openExample(page, host, 52);
  await expectPageKind(page, "DYNPRO");
  const window = page.locator(".gg-dynpro-window");
  await expect(window).toHaveAttribute("role", "dialog");
  await expect(window.locator(".gg-dynpro")).toHaveCSS("width", "560px");
  await submit(page, "Continue");
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("back");
});
