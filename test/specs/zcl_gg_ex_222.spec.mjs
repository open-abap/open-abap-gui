import {test, expect, openExample, submit} from "../fixtures.mjs";

const grid = (page) => page.locator('[data-control-kind="ALV_GRID"]');
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");

test("ZCL_GG_EX_222 — lists, checkbox and typed values reach the program's table", async ({page, host}) => {
  await openExample(page, host, 222);
  const status = page.getByLabel("STATUS row 1");
  await expect(status.locator("option")).toHaveText(["New", "In process", "Completed"]);
  await expect(status).toHaveValue("P");
  await page.getByLabel("PRIORITY row 1").selectOption("Medium");
  await status.selectOption({label: "Completed"});
  await page.getByLabel("DONE row 1").check();
  await page.getByLabel("HOURS row 1").fill("24.0");
  await page.getByLabel("DUE row 1").fill("24.12.2026");
  await submit(page, "Check and show");
  await expect(state(page)).toHaveText("Medium/C/X/SMITH/24.0/20261224");
  await expect(status).toHaveValue("C");
  await expect(page.getByLabel("DONE row 1")).toBeChecked();
  await expect(page.getByLabel("DUE row 1")).toHaveValue("24.12.2026");
});

test("ZCL_GG_EX_222 — the program's value help fills the cell", async ({page, host}) => {
  await openExample(page, host, 222);
  await expect(page.getByLabel("OWNER row 2", {exact: true})).toBeDisabled();
  // The button shows while the cursor is in the cell.
  await expect(grid(page).getByRole("button", {name: "Value help OWNER"})).toHaveCount(0);
  await page.getByLabel("OWNER row 1", {exact: true}).focus();
  await grid(page).getByRole("button", {name: "Value help OWNER"}).click();
  await expect(page.getByLabel("OWNER row 1", {exact: true})).toHaveValue("MILLER");
  await submit(page, "Check and show");
  await expect(state(page)).toHaveText("High/P//MILLER/12.5/20260901");
});

test("ZCL_GG_EX_222 — the grid rejects a wrong type, the program a wrong value", async ({page, host}) => {
  await openExample(page, host, 222);
  await page.getByLabel("HOURS row 1").fill("many");
  await submit(page, "Check and show");
  await expect(page.getByRole("dialog", {name: "Error Log"})).toContainText("Enter a numeric value");
  await expect(state(page)).toHaveText("Correct the marked cells first");
  await expect(page.getByLabel("HOURS row 1")).toHaveValue("many");

  await page.getByLabel("HOURS row 1").fill("250");
  await submit(page, "Check and show");
  await expect(page.getByRole("dialog", {name: "Error Log"})).toContainText("A task takes 100 hours at most");

  await page.getByLabel("HOURS row 1").fill("99.5");
  await submit(page, "Check and show");
  await expect(page.getByRole("dialog", {name: "Error Log"})).toHaveCount(0);
  await expect(state(page)).toHaveText("High/P//SMITH/99.5/20260901");
});

test("ZCL_GG_EX_222 — display mode locks the cells, buttons stay", async ({page, host}) => {
  await openExample(page, host, 222);
  await submit(page, "Display/Change");
  await expect(state(page)).toHaveText("Display");
  await expect(grid(page).locator("tbody input[type=text], tbody select")).toHaveCount(0);
  await expect(grid(page).locator('tbody td[data-fieldname="STATUS"]')).toHaveText(["In process", "New"]);
  await expect(page.getByLabel("DONE row 1")).toBeDisabled();
  await grid(page).getByRole("button", {name: "INFO row 2"}).click();
  await expect(state(page)).toHaveText("INFO of Review");
  await submit(page, "Display/Change");
  await expect(page.getByLabel("PRIORITY row 1")).toBeEnabled();
});
