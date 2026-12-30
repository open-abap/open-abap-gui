import {test, expect, openExample, submit, gridMenu} from "../fixtures.mjs";
import {readFile} from "node:fs/promises";

test("ALV standard export and print functions operate on the visible grid", async ({page, host}) => {
  await openExample(page, host, 135);
  const grid = page.locator('[data-control-kind="ALV_GRID"]');
  let download = page.waitForEvent("download");
  await gridMenu(page, "Export", "Local File");
  const csv = await download;
  expect(csv.suggestedFilename()).toBe("table.csv");
  const text = await readFile(await csv.path(), "utf8");
  expect(text).toContain('"Lufthansa"');
  expect(text).toContain('"Occupied"');
  expect(text).not.toContain("Row selection");

  download = page.waitForEvent("download");
  await gridMenu(page, "Export", "Spreadsheet");
  const sheet = await download;
  expect(sheet.suggestedFilename()).toBe("export.xml");
  const workbook = await readFile(await sheet.path(), "utf8");
  expect(workbook).toContain('<?mso-application progid="Excel.Sheet"?>');
  expect(workbook).toContain('<Data ss:Type="String">Lufthansa</Data>');

  download = page.waitForEvent("download");
  await gridMenu(page, "Export", "HTML download");
  const html = await download;
  expect(html.suggestedFilename()).toBe("export.htm");
  expect(await readFile(await html.path(), "utf8")).toContain("<td>Lufthansa</td>");

  await page.evaluate(() => {
    window.printCalls = 0;
    window.print = () => { window.printCalls++; };
  });
  await grid.getByRole("button", {name: "Print", exact: true}).click();
  expect(await page.evaluate(() => window.printCalls)).toBe(1);
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("3 flights, 5 columns");
});

test("ZCL_GG_EX_135 — shows a grid from its field catalog", async ({page, host}) => {
  await openExample(page, host, 135);
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("thead th")).toHaveText(["Airline", "Name", "Flight", "Capacity", "Occupied"]);
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("h2")).toHaveText("Flight capacity");
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("tbody tr")).toHaveCount(3);
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator('tbody td[data-fieldname="CARRNAME"]').first()).toHaveAttribute("data-emphasize", "C300");
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("tfoot")).toContainText("550");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("3 flights, 5 columns");
  await submit(page, "Capacity column");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Capacity column hidden");
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("thead th")).toHaveCount(4);
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("tbody tr").first().locator("td")).toHaveCount(4);
  await submit(page, "Striped rows");
  await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText("Plain rows");
  await expect(page.locator('[data-control-kind="ALV_GRID"]').locator("table")).toHaveAttribute("data-zebra", "false");
});
