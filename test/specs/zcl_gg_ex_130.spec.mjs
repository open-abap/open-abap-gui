import {test, expect, openExample} from "../fixtures.mjs";

test("ZCL_GG_EX_130 — renders a document with an event link", async ({page, host}) => {
  await openExample(page, host, 130);
  const doc = page.frameLocator('iframe[title="HTML viewer"]');
  await expect(doc.locator("body")).toContainText("Document events");
  await expect(doc.getByRole("link", {name: "Open document"})).toBeVisible();
  await doc.getByRole("link", {name: "Open document"}).click();
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Link OPEN_DOC clicked");
});
