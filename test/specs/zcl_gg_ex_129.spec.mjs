import {test, expect, openExample} from "../fixtures.mjs";

test("ZCL_GG_EX_129 — renders a dynamic document with escaped text", async ({page, host}) => {
  await openExample(page, host, 129);
  const doc = page.frameLocator('iframe[title="HTML viewer"]');
  await expect(doc.locator("body")).toContainText("Dynamic & safe document");
  await expect(doc.locator("body")).toContainText("Text with <markup> & attributes stays text.");
  await expect(doc.getByRole("link", {name: "Open document"})).toBeVisible();
  await expect(doc.getByRole("columnheader", {name: "Field", exact: true})).toBeVisible();
  await expect(doc.getByRole("columnheader", {name: "Value", exact: true})).toBeVisible();
  await expect(doc.getByRole("cell", {name: "Status", exact: true})).toBeVisible();
  await expect(doc.getByRole("cell", {name: "Draft", exact: true})).toBeVisible();
});
