import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_010 — renders END-OF-PAGE footers`, async ({page, host}) => {
  await openExample(page, host, 10);
  await expectPageKind(page, "LIST");
  // Ten lines, less two for the page heading and two for the footer.
  await expect(page.locator(".gg-list-page")).toHaveCount(5);
  for (let number = 1; number <= 5; number++) {
    const lines = page.locator(`.gg-list-page[data-page="${number}"] .gg-list-line`);
    await expect(lines.first()).toContainText(String(6 * number - 5));
    await expect(lines.nth(5)).toContainText(String(6 * number));
  }
  await expect(page.locator('.gg-list-page[data-page="1"] .gg-list-line').last()).toHaveText("footer");
});
