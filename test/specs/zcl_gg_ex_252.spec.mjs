import {readFile} from "node:fs/promises";
import {inflateRawSync} from "node:zlib";
import {expect, gridMenu, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const button = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true});
const cells = (page, field) => page.locator(`tr.gg-grid-row td[data-fieldname="${field}"]`);
const change = (page) => page.getByRole("dialog", {name: "Change Layout"});
const columnSet = (page) => change(page).getByRole("group", {name: "Column Set", exact: true});

async function download(page, name) {
  const started = page.waitForEvent("download");
  await button(page, name).click();
  const file = await started;
  return {name: file.suggestedFilename(), content: await readFile(await file.path())};
}

// Reads the parts of a workbook by the central directory of the ZIP file.
function unzip(content) {
  const parts = {};
  let at = content.readUInt32LE(content.lastIndexOf("PK\x05\x06", undefined, "latin1") + 16);
  while (content.readUInt32LE(at) === 0x02014b50) {
    const size = content.readUInt32LE(at + 20);
    const nameLength = content.readUInt16LE(at + 28);
    const local = content.readUInt32LE(at + 42);
    const start = local + 30 + content.readUInt16LE(local + 26) + content.readUInt16LE(local + 28);
    const data = content.subarray(start, start + size);
    const name = content.toString("utf8", at + 46, at + 46 + nameLength);
    parts[name] = (content.readUInt16LE(at + 10) === 8 ? inflateRawSync(data) : data).toString("utf8");
    at += 46 + nameLength + content.readUInt16LE(at + 30) + content.readUInt16LE(at + 32);
  }
  return parts;
}

test("ZCL_GG_EX_252 — special groups narrow the column set", async ({page, host}) => {
  await openExample(page, host, 252);
  await gridMenu(page, "Layout", "Change Layout...");
  const group = change(page).getByLabel("Column group");
  await expect(group.locator("option")).toHaveText(["All Columns", "Aircraft", "Airport"]);
  await expect(columnSet(page).getByRole("listitem")).toHaveText(["Plane", "Gate"]);
  await group.selectOption("Airport");
  await expect(columnSet(page).getByRole("listitem")).toHaveText(["Gate"]);
  await expect(group).toHaveValue("AIRP");
  await columnSet(page).getByText("Gate").dblclick();
  await expect(columnSet(page).getByRole("listitem")).toHaveCount(0);
  await group.selectOption("Aircraft");
  await expect(columnSet(page).getByRole("listitem")).toHaveText(["Plane"]);
  await change(page).getByRole("button", {name: "Continue", exact: true}).click();
  await expect(change(page)).toHaveCount(0);
  await expect(page.locator("th.gg-grid-column")).toHaveText(["Carrier", "City", "Seats", "Price", "Gate"]);
  await button(page, "Read columns").click();
  await expect(state(page)).toHaveText("Shown: CARRIER/ CITY/AIRP SEATS/PLAN PRICE/ GATE/AIRP");
});

test("ZCL_GG_EX_252 — a workbook holds what the user sees", async ({page, host}) => {
  await openExample(page, host, 252);
  await page.locator("th.gg-grid-column", {hasText: "City"}).click();
  await page.getByRole("button", {name: "Sort in ascending order", exact: true}).click();
  await expect(cells(page, "CITY")).toHaveText(["Berlin", "Oslo & Moss"]);
  const file = await download(page, "Save as workbook");
  await expect(state(page)).toHaveText("flights.xlsx written");
  expect(file.name).toBe("flights.xlsx");
  const parts = unzip(file.content);
  expect(Object.keys(parts)).toContain("[Content_Types].xml");
  const sheet = parts["xl/worksheets/sheet1.xml"];
  // What is not well-formed gives a document with a parser error.
  const rows = await page.evaluate((source) => {
    const parsed = new DOMParser().parseFromString(source, "application/xml");
    return [...parsed.getElementsByTagName("row")].map((row) => [...row.children].map((cell) => [cell.textContent, cell.getAttribute("t")]));
  }, sheet);
  expect(rows).toEqual([
    [["Carrier", "inlineStr"], ["City", "inlineStr"], ["Seats", "inlineStr"], ["Price", "inlineStr"]],
    [["LH", "inlineStr"], ["Berlin", "inlineStr"], ["180", null], ["150.00", null]],
    [["SK", "inlineStr"], ["Oslo & Moss", "inlineStr"], ["120", null], ["99.50", null]],
  ]);
});

test("ZCL_GG_EX_252 — the older XML spreadsheet has the same lines", async ({page, host}) => {
  await openExample(page, host, 252);
  const file = await download(page, "Save as Excel XML");
  expect(file.name).toBe("flights.xml");
  const text = file.content.toString("utf8");
  expect(text).toContain("<Data ss:Type=\"String\">Oslo &amp; Moss</Data>");
  expect(text).toContain("<Data ss:Type=\"Number\">99.50</Data>");
});

test("ZCL_GG_EX_252 — links and marked cells follow the program", async ({page, host}) => {
  await openExample(page, host, 252);
  await expect(cells(page, "CARRIER").first().getByRole("link")).toHaveAttribute("href", "https://example.com/carriers");
  await button(page, "Mark cells").click();
  await expect(state(page)).toHaveText("2 cells marked");
  await expect(page.locator("td.gg-state-selected")).toHaveText(["120", "Berlin"]);
  await button(page, "Remove link").click();
  await expect(state(page)).toHaveText("Link removed");
  await expect(cells(page, "CARRIER").locator("a[href]")).toHaveCount(0);
  await button(page, "Remove link").click();
  await expect(state(page)).toHaveText("No such link");
});
