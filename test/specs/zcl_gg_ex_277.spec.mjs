import {expect, openExample, statusMessage, submit, test} from "../fixtures.mjs";

async function show(page, host, choice) {
  await openExample(page, host, 277);
  if (choice) await page.getByLabel(choice).check();
  await submit(page, "Execute");
}

test("ZCL_GG_EX_277 — the list has the status and the text of the program", async ({page, host}) => {
  await show(page, host);
  const top = page.locator(".gg-salv-top-of-list");
  await expect(top).toContainText("Orders of the week");
  await expect(top.locator("tr").nth(1)).toHaveText("Orders3");
  await expect(page.getByRole("button", {name: "Release"})).toBeVisible();
  await expect(page.getByRole("button", {name: "Finish"})).toBeVisible();
});

test("ZCL_GG_EX_277 — a double click and a hotspot call the routine with the field", async ({page, host}) => {
  await show(page, host);
  await page.getByRole("cell", {name: "City Hotel"}).dblclick();
  await expect(statusMessage(page)).toHaveText("1-NAME of row 2: City Hotel");
  await page.getByRole("button", {name: "4713"}).click();
  await expect(statusMessage(page)).toHaveText("1-VBELN of row 3: 4713");
});

test("ZCL_GG_EX_277 — a function changes the order and refreshes the list", async ({page, host}) => {
  await show(page, host);
  await page.getByRole("cell", {name: "City Hotel"}).dblclick();
  await submit(page, "Release");
  await expect(page.getByRole("row", {name: /City Hotel/})).toContainText("Released");
  await expect(page.getByRole("row", {name: /Bakery North/})).toContainText("Open");
});

test("ZCL_GG_EX_277 — a popup in the routine is answered", async ({page, host}) => {
  await show(page, host);
  await submit(page, "Delete all");
  await submit(page, "No");
  await expect(statusMessage(page)).toHaveText("Nothing deleted");
  await expect(page.getByRole("cell", {name: "City Hotel"})).toBeVisible();
  await submit(page, "Delete all");
  await submit(page, "Yes");
  await expect(statusMessage(page)).toHaveText("Deleted");
  await expect(page.getByRole("cell", {name: "City Hotel"})).toHaveCount(0);
});

test("ZCL_GG_EX_277 — the routine leaves the list", async ({page, host}) => {
  await show(page, host);
  await submit(page, "Finish");
  await expect(page.getByLabel("Table of events")).toBeVisible();
});

test("ZCL_GG_EX_277 — the routines come from the table of events", async ({page, host}) => {
  await show(page, host, "Table of events");
  await expect(page.locator(".gg-salv-top-of-list")).toContainText("Orders of the week");
  await expect(page.locator(".gg-salv-end-of-list")).toContainText("of the orders");
});

test("ZCL_GG_EX_277 — a document stands above the list", async ({page, host}) => {
  await show(page, host, "Document above the list");
  await expect(page.locator(".gg-salv-top-of-list")).toContainText("Orders as a document");
});
