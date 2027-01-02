import {test, expect, dispatch, expectFramesClearOfTheirTitles} from "../fixtures.mjs";

test("SE38 offers registered reports and reads their repository source", async ({page, host}) => {
  await page.goto(`${host.baseUrl}/transaction?tcode=SE38`);
  const program = page.locator('input[name="P_PROGRAM"]');
  await program.fill("ZGG_EX_001");
  await program.press("F4");
  const help = page.getByRole("dialog", {name: "Value help", exact: true});
  const search = help.getByRole("searchbox", {name: "Search values"});
  await expect(search).toHaveValue("ZGG_EX_001");
  await expect(help.getByRole("option")).toHaveText(["ZGG_EX_001"]);
  await search.fill("ZGG_DRAFT");
  await expect(help.getByRole("option")).toHaveText(["ZGG_DRAFT"]);
  await search.fill("ZGG_EX_001");
  await help.getByRole("option", {name: "ZGG_EX_001", exact: true}).press("Enter");
  await expect(help).toBeHidden();
  await expect(program).toHaveValue("ZGG_EX_001");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.getByRole("textbox", {name: "Text editor"})).toHaveValue(/REPORT zgg_ex_001\.[\s\S]*WRITE 'hello world'\./);
  // The page handles F3 once its scripts have run.
  await page.waitForLoadState("load");
  await page.keyboard.press("F3");
  await expect(program).toHaveValue("ZGG_EX_001");
  await page.getByRole("button", {name: "Execute (F8)", exact: true}).click();
  await expect(page.getByText("hello world", {exact: true})).toBeVisible();
});

test("SE38 displays source and executes through the report runtime", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE38`);
  expect(response?.status()).toBe(200);
  await expect(page.getByText("Subobjects", {exact: true})).toBeVisible();
  await expect(page.locator('[name="gg-radio-SUB"][value="R_SOURCE"]')).toBeChecked();
  await expectFramesClearOfTheirTitles(page);
  await expect(page.getByText("Variants", {exact: true})).toHaveCount(0);
  await expect(page.getByRole("button", {name: "With Variant", exact: true})).toHaveCount(0);
  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_EX_015");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0200"]')).toHaveCount(1);
  // The whole source shows in a read-only editor in a fixed font, unwrapped.
  const source = page.getByRole("textbox", {name: "Text editor"});
  await expect(source).toHaveValue(/^REPORT zgg_ex_015\.\n\nPARAMETERS p_carr .*\n\nSTART-OF-SELECTION\.\n {2}WRITE p_carr\.$/);
  await expect(source).toBeEnabled();
  await expect(source).not.toBeEditable();
  await expect(source).toHaveAttribute("wrap", "off");
  await expect(source).toHaveCSS("font-family", /monospace/);
  await expect(page.getByRole("status", {name: "Text editor status"})).toBeVisible();
  await dispatch(page, {action: "SUBMIT", ucomm: "BACK"});
  await expect(page.locator('[data-screen="0100"]')).toHaveCount(1);
  // The editor belongs to the source screen only.
  await expect(page.getByRole("textbox", {name: "Text editor"})).toHaveCount(0);
  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_DRAFT");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(source).toHaveValue("REPORT zgg_draft.\n* This version has never been activated.");
  await dispatch(page, {action: "SUBMIT", ucomm: "BACK"});
  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_EX_015");
  await page.getByRole("button", {name: "Execute (F8)", exact: true}).click();
  await expect(page.locator("[data-page-kind]")).toHaveAttribute("data-page-kind", "SELECTION");
  await expect(page.locator('input[name="P_CARR"]')).toHaveValue("LH");
});

test("SE38 opens the subobject chosen on the initial screen", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE38`);
  expect(response?.status()).toBe(200);
  await expect(page.locator('[name="gg-radio-SUB"][value="R_VARIANTS"]')).toHaveCount(0);
  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_EX_015");
  await page.locator('[name="gg-radio-SUB"][value="R_TEXT_ELEMENTS"]').check();
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0230"]')).toHaveCount(1);
  await expect(page.getByText("Carrier; Execute", {exact: true})).toBeVisible();
});

test("SE38 distinguishes program states and keeps the entered selection", async ({page, host}) => {
  const response = await page.goto(`${host.baseUrl}/transaction?tcode=SE38`);
  expect(response?.status()).toBe(200);
  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_LOCKED");
  await page.locator('[name="gg-radio-SUB"][value="R_ATTRIBUTES"]').check();
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0100"]')).toHaveCount(1);
  await expect(page.getByRole("alert")).toContainText("You are not authorized to display this program.");
  await expect(page.locator('input[name="P_PROGRAM"]')).toHaveValue("ZGG_LOCKED");
  await expect(page.locator('[name="gg-radio-SUB"][value="R_ATTRIBUTES"]')).toBeChecked();

  await page.locator('input[name="P_PROGRAM"]').fill("ZGG_DRAFT");
  await page.getByRole("button", {name: "Display", exact: true}).click();
  await expect(page.locator('[data-screen="0210"]')).toHaveCount(1);
  await expect(page.getByText("INACTIVE", {exact: true})).toBeVisible();
  await dispatch(page, {action: "SUBMIT", ucomm: "BACK"});
  await page.getByRole("button", {name: "Execute (F8)", exact: true}).click();
  await expect(page.getByRole("alert")).toContainText("Program ZGG_DRAFT is inactive; activate it before execution.");
});
