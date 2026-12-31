import {test, expect, openExample, dispatch, submit, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_079 - writes no help text", async ({page, host}) => {
  await openExample(page, host, 79);
  await dispatch(page, {action: "HELP", target: "P_HELP"});
  // What ON HELP-REQUEST writes is shown nowhere, as on SAP.
  await expectPageKind(page, "SELECTION");
  await expect(page.locator("#gg-help-text")).toHaveCount(0);
  await expect(page.locator("body")).not.toContainText("business key");
  await page.locator('[name="P_HELP"]').fill("entered");
  await page.locator('[name="P_REQ"]').fill("ok");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("ENTERED");
});
