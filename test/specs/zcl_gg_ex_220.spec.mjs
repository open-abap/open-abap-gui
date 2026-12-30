import {test, expect, openExample, submit, expectWorkbench} from "../fixtures.mjs";

test("ZCL_GG_EX_220 — a SALV tree without a container fills the screen", async ({page, host}) => {
  await openExample(page, host, 220);
  const row = (name) => page.getByRole("treeitem", {name});
  await expect(page.getByRole("columnheader", {name: "Hierarchy"})).toBeVisible();
  await expect(page.getByRole("columnheader", {name: "CARRID"})).toHaveCount(0);

  // The nodes start collapsed; a carrier shows the total of its flights.
  await expect(row("LH 0402")).toBeHidden();
  await expect(row("LH")).toContainText("420");
  await page.getByRole("button", {name: "Expand LH"}).click();
  await expect(row("LH 0402")).toContainText("669.50");

  await submit(page, /Expand Subtree/i);
  await expect(row("UA 0941")).toBeVisible();
  await submit(page, /Collapse Subtree/i);
  await expect(row("LH 0400")).toBeHidden();

  await submit(page, "Back");
  await expectWorkbench(page);
});
