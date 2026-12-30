import {test, expect, openExample, submit, expectPageKind, clickHelp} from "../fixtures.mjs";

test("ZCL_GG_EX_074 - a value picked from the list goes into the range", async ({page, host}) => {
  await openExample(page, host, 74);
  await clickHelp(page, "S_MUL-LOW", "Value help for Multiple carriers");
  await page.waitForLoadState("load");
  const help = page.getByRole("dialog", {name: "Value help"});
  await expect(help.getByRole("option")).toHaveText(["AA", "LH", "SQ"]);
  await expect(help).toContainText("3 entries found");
  await help.getByRole("option", {name: "LH"}).dblclick();
  await expect(help).toBeHidden();
  await page.locator('[name="P_REQ"]').fill("ok");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText([/I\s+EQ\s+LH/]);
});
