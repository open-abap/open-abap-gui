import {expect, openExample, submit, test} from "../fixtures.mjs";

const bar = (page) => page.getByRole("toolbar", {name: "Control toolbar"});
const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const button = (page, name) => bar(page).getByRole("button", {name, exact: true});

test("ZCL_GG_EX_223 — every button is on the toolbar, in the order added", async ({page, host}) => {
  await openExample(page, host, 223);
  await expect(bar(page).getByRole("separator").first()).toBeVisible();
  for (const name of ["Save", "Print", "Recent", "Lines", "Day", "Week", "Month"]) {
    await expect(button(page, name)).toBeVisible();
  }
  await button(page, "Save").click();
  await expect(state(page)).toHaveText("SAVE chosen");
});

test("ZCL_GG_EX_223 — check and group buttons keep their state", async ({page, host}) => {
  await openExample(page, host, 223);
  await expect(button(page, "Lines")).toHaveAttribute("aria-pressed", "true");
  await button(page, "Lines").click();
  await expect(state(page)).toHaveText("GRIDLINES is off");
  await expect(button(page, "Lines")).toHaveAttribute("aria-pressed", "false");
  await button(page, "Month").click();
  await expect(button(page, "Month")).toHaveAttribute("aria-pressed", "true");
  await expect(button(page, "Day")).toHaveAttribute("aria-pressed", "false");
});

test("ZCL_GG_EX_223 — a fixed menu shows its default, submenu and locked functions", async ({page, host}) => {
  await openExample(page, host, 223);
  await bar(page).getByLabel("Print menu").click();
  const print = bar(page).getByRole("menu", {name: "Print"});
  await expect(print.getByRole("menuitem")).toHaveText(["Print immediately", "Print preview", "Local printer"]);
  await expect(print.getByRole("menuitem", {name: "Print immediately"})).toHaveCSS("font-weight", "700");
  await print.getByRole("menuitem", {name: "Print preview"}).click();
  await expect(state(page)).toHaveText("PREVIEW chosen");

  await bar(page).locator("summary", {hasText: "Extras"}).click();
  const extras = bar(page).getByRole("menu", {name: "Extras"});
  await expect(extras.getByRole("menuitemcheckbox", {name: "Pinned"})).toHaveAttribute("aria-checked", "true");
  await expect(extras.getByText("Trace")).toHaveCount(0);
  await extras.locator("summary", {hasText: "Send"}).click();
  await expect(extras.getByRole("menuitem", {name: "By fax"})).toBeDisabled();
  await extras.getByRole("menuitem", {name: "By mail"}).click();
  await expect(state(page)).toHaveText("MAIL chosen");
});

test("ZCL_GG_EX_223 — the program builds a menu when it is opened", async ({page, host}) => {
  await openExample(page, host, 223);
  await button(page, "Recent menu").click();
  const menu = bar(page).getByRole("menu", {name: "Recent"});
  await expect(menu.getByRole("menuitem")).toHaveText(["Document 1", "Document 2"]);
  await menu.getByRole("menuitem", {name: "Document 2"}).click();
  await expect(state(page)).toHaveText("DOC2 chosen");
  await button(page, "Recent menu").click();
  await expect(menu.getByRole("menuitem")).toHaveText(["Document 2", "Document 3"]);
});

test("ZCL_GG_EX_223 — the program locks, hides, renames and deletes buttons", async ({page, host}) => {
  await openExample(page, host, 223);
  await submit(page, "Disable");
  await expect(button(page, "Save")).toBeDisabled();
  await submit(page, "Enable");
  await expect(button(page, "Save")).toBeEnabled();
  await submit(page, "Hide week");
  await expect(button(page, "Week")).toHaveCount(0);
  await submit(page, "Show week");
  await expect(button(page, "Week")).toBeVisible();
  await submit(page, "Rename");
  await expect(button(page, "Post")).toHaveAttribute("title", "Post the document");
  await bar(page).getByLabel("Print menu").click();
  await expect(bar(page).getByRole("menuitem", {name: "Printer LP01"})).toBeVisible();
  await expect(bar(page).getByRole("menuitem", {name: "Print preview"})).toBeDisabled();
  await submit(page, "Delete print");
  await expect(state(page)).toHaveText("Print deleted");
  await expect(button(page, "Print")).toHaveCount(0);
  await expect(bar(page).locator("summary", {hasText: "Extras"})).toBeVisible();
  await submit(page, "Delete print");
  await expect(state(page)).toHaveText("There is no print button");
});
