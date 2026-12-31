import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_080 - runs field, radio and block validation before AT SELECTION-SCREEN", async ({page, host}) => {
  await openExample(page, host, 80);
  await page.locator('[name="P_FLD"]').fill("bad");
  await page.locator('[name="P_REQ"]').fill("ok");
  await submit(page);
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("alert")).toContainText("Field validation failed");
  await page.locator('[name="P_FLD"]').fill("good");
  await submit(page);
  await expectPageKind(page, "LIST");
  // The rejected round keeps the order it recorded: an error sends the screen
  // again without AT SELECTION-SCREEN OUTPUT. ON END OF needs the dialog for
  // multiple selections.
  await expect(page.locator(".gg-list-line")).toHaveText("FIELD>FIELD>RADIO>BLOCK>SCREEN");
});
