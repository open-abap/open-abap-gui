import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const log = (page) => page.getByRole("dialog", {name: "Error Log"});
const booked = (page) => page.getByLabel("BOOKED row 1");

test("ZCL_GG_EX_257 — an error shows in the log and marks the cell", async ({page, host}) => {
  await openExample(page, host, 257);
  await booked(page).fill("300");
  await press(page, "Check entries");
  await expect(state(page)).toHaveText("valid:");
  await expect(log(page).getByRole("columnheader")).toHaveText(["Type", "Name of the column", "Message Text"]);
  await expect(log(page).getByRole("cell", {name: "Booked seats"})).toBeVisible();
  await expect(log(page).getByRole("cell", {name: "Only 280 seats"})).toBeVisible();
  await expect(booked(page)).toHaveValue("300");
  await expect(booked(page)).toHaveCSS("font-weight", "700");
  await press(page, "Show table");
  await expect(state(page)).toHaveText("180/100/");
});

test("ZCL_GG_EX_257 — a right value closes the log and fills the cells that depend on it", async ({page, host}) => {
  await openExample(page, host, 257);
  await booked(page).fill("300");
  await press(page, "Check entries");
  await expect(log(page)).toBeVisible();
  await booked(page).fill("200");
  await press(page, "Check entries");
  await expect(log(page)).toHaveCount(0);
  await expect(state(page)).toHaveText("LH 400: 200 booked, 80 free valid: X");
  await press(page, "Show table");
  await expect(state(page)).toHaveText("200/80/");
});

test("ZCL_GG_EX_257 — a warning shows in the log, but the values are taken over", async ({page, host}) => {
  await openExample(page, host, 257);
  await booked(page).fill("280");
  await press(page, "Check entries");
  await expect(state(page)).toHaveText("LH 400: 280 booked, 0 free valid: X");
  await expect(log(page).getByRole("cell", {name: "The flight is full"})).toBeVisible();
  await expect(page.getByLabel("NOTE row 1")).toHaveValue("Full");
  await expect(page.getByLabel("NOTE row 1")).toBeDisabled();
  await expect(page.getByLabel("NOTE row 2")).toBeEnabled();
  await press(page, "Show table");
  await expect(state(page)).toHaveText("280/0/Full");
  await press(page, "Refresh grid");
  await expect(page.getByLabel("NOTE row 1")).toBeEnabled();
});

test("ZCL_GG_EX_257 — the log can be closed, shown again, emptied and left out", async ({page, host}) => {
  await openExample(page, host, 257);
  await booked(page).fill("300");
  await press(page, "Check entries");
  await log(page).getByRole("button", {name: "Close"}).click();
  await expect(log(page)).toHaveCount(0);
  await press(page, "Show log");
  await expect(log(page).getByRole("cell", {name: "Only 280 seats"})).toBeVisible();
  await press(page, "Empty log");
  await expect(state(page)).toHaveText("0 messages");
  await expect(log(page).getByRole("cell", {name: "Only 280 seats"})).toHaveCount(0);
  await press(page, "No window");
  await booked(page).fill("301");
  await press(page, "Check entries");
  await expect(state(page)).toHaveText("valid:");
  await expect(log(page)).toHaveCount(0);
});
