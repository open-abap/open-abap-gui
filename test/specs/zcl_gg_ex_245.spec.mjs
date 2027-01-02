import {readFile} from "node:fs/promises";
import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const submit = async (page, name) => {
  await page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
  await page.waitForLoadState("load");
};
const text = (page) => page.getByRole("textbox", {name: "Text editor"});
const tool = (page, name) => page.getByRole("toolbar", {name: "Text editor tools"}).getByRole("button", {name, exact: true});
const select = async (page, from, to) => {
  await text(page).focus();
  await text(page).evaluate((t, range) => t.setSelectionRange(...range), [from, to]);
};
// An event of the editor reloads the page, and the new page's startup script
// restores the selection. The state can show before that script has run, so
// wait for the load as well, or the script overwrites a selection made here.
const expectReloaded = async (page, expected) => {
  await expect(state(page)).toHaveText(expected);
  await page.waitForLoadState("load");
};
const line = async (page, index) => (await text(page).inputValue()).split("\n")[index - 1];

test("ZCL_GG_EX_245 — the tools of the toolbar", async ({page, host}) => {
  await openExample(page, host, 245);
  const names = await page.getByRole("toolbar", {name: "Text editor tools"}).getByRole("button").evaluateAll((all) => all.map((b) => b.title));
  expect(names).toEqual(["Cut (Control+X)", "Copy (Control+C)", "Insert (Control+V)", "Undo (Control+Z)", "Restore (Control+Y)",
    "Find/Replace (Control+F)", "Find next (Control+G)", "Load local file", "Save as local file"]);
  for (const name of ["Cut", "Copy", "Undo", "Restore", "Find next"]) {
    await expect(tool(page, name)).toBeDisabled();
  }
  await select(page, 0, 7);
  await expect(tool(page, "Copy")).toBeEnabled();
  await tool(page, "Cut").click();
  expect(await line(page, 1)).toBe("zdemo.");
  await tool(page, "Undo").click();
  expect(await line(page, 1)).toBe("REPORT zdemo.");
  await tool(page, "Restore").click();
  expect(await line(page, 1)).toBe("zdemo.");
  await expect(tool(page, "Restore")).toBeDisabled();
});

test("ZCL_GG_EX_245 — finding and replacing by the user", async ({page, host}) => {
  await openExample(page, host, 245);
  const dialog = page.getByRole("dialog", {name: "Replace"});
  const status = page.getByRole("status", {name: "Text editor status"});
  await tool(page, "Find/Replace").click();
  await dialog.getByLabel("Find what:").fill("write");
  await dialog.getByRole("button", {name: "Find Next"}).click();
  await expect(status).toContainText("Li 2, Co 3 - Li 2, Co 8");
  await dialog.getByLabel("Find what:").press("Enter");
  await expect(status).toContainText("Li 3, Co 3 - Li 3, Co 8");
  await dialog.getByLabel("Replace with:").fill("PUT");
  await dialog.getByRole("button", {name: "Replace", exact: true}).click();
  expect(await line(page, 3)).toBe("  PUT 1.");
  await dialog.getByLabel("Match case").check();
  await dialog.getByRole("button", {name: "Replace All"}).click();
  await expect(dialog.getByRole("alert")).toHaveText("0 replaced");
  await dialog.getByLabel("Match case").uncheck();
  await dialog.getByLabel("Match whole word only").check();
  await dialog.getByLabel("Find what:").fill("1");
  await dialog.getByLabel("Replace with:").fill("one");
  await dialog.getByRole("button", {name: "Replace All"}).click();
  await expect(dialog.getByRole("alert")).toHaveText("1 replaced");
  await page.keyboard.press("Escape");
  await expect(dialog).toBeHidden();
  expect(await line(page, 3)).toBe("  PUT one.");
  expect(await line(page, 12)).toBe("  WRITE 10.");
  await tool(page, "Find next").click();
  await expect(dialog.getByRole("alert")).toHaveText("The text was not found");
});

test("ZCL_GG_EX_245 — events of the editor", async ({page, host}) => {
  await openExample(page, host, 245);
  await text(page).dblclick({position: {x: 30, y: 12}});
  await expectReloaded(page, "Double click on REPORT at 1/1");
  await select(page, 16, 21);
  await page.keyboard.press("F4");
  await expectReloaded(page, "Values for WRITE at 2/3");
  await select(page, 7, 12);
  await page.keyboard.press("F1");
  await expectReloaded(page, "Help for zdemo at 1/8");
  await text(page).click({button: "right"});
  const menu = page.getByRole("menu", {name: "Context menu"});
  await expect(menu.getByRole("menuitem")).toHaveText(["Check", "Pretty Printer"]);
  await menu.getByRole("menuitem", {name: "Pretty Printer"}).click();
  await expectReloaded(page, "Chosen PRETTY");
  await expect(menu).toHaveCount(0);
  await submit(page, "No double click");
  await expect(state(page)).toHaveText("Result 0");
  await submit(page, "No double click");
  await expect(state(page)).toHaveText("Result 1");
});

test("ZCL_GG_EX_245 — modes of the editor", async ({page, host}) => {
  await openExample(page, host, 245);
  await select(page, 15, 15);
  await text(page).press("End");
  await text(page).press("Enter");
  await text(page).pressSequentially("ENDLOOP.");
  expect(await line(page, 3)).toBe("  ENDLOOP.");
  await submit(page, "Read-only");
  await expect(text(page)).not.toBeEditable();
  await expect(tool(page, "Insert")).toBeDisabled();
  await tool(page, "Find/Replace").click();
  await expect(page.getByRole("dialog", {name: "Find"}).getByRole("button")).toHaveText(["Find Next", "Cancel"]);
  await submit(page, "Read-only");
  await expect(text(page)).toBeEditable();
  await submit(page, "Bars on/off");
  await expect(page.getByRole("toolbar", {name: "Text editor tools"})).toHaveCount(0);
  await expect(page.getByRole("status", {name: "Text editor status"})).toHaveCount(0);
  await submit(page, "Bars on/off");
  await submit(page, "Word wrap");
  await expect(state(page)).toHaveText("Word wrap 0");
  await expect(text(page)).toHaveAttribute("wrap", "off");
  await submit(page, "Fixed font");
  await expect(text(page)).toHaveCSS("font-family", /Courier New/);
  await submit(page, "Wrap to lines");
  await expect(state(page)).toHaveText("42 lines, the third is a rather long line of text'., 0 files");
  expect((await text(page).boundingBox()).width).toBeLessThan(330);
  await submit(page, "Scroll to 30");
  await expect(state(page)).toHaveText("Lines to the border were visible");
  expect(await text(page).evaluate((t) => t.scrollTop)).toBeGreaterThan(200);
});

test("ZCL_GG_EX_245 — local files", async ({page, host}) => {
  await openExample(page, host, 245);
  const byTool = page.waitForEvent("download");
  await tool(page, "Save as local file").click();
  expect(await readFile(await (await byTool).path(), "utf8")).toMatch(/^REPORT zdemo\.\r\n/);
  const byProgram = page.waitForEvent("download");
  await submit(page, "Save file");
  expect((await byProgram).suggestedFilename()).toBe("demo.txt");
  await page.getByLabel("Local file", {exact: true}).setInputFiles({name: "new.txt", mimeType: "text/plain", buffer: Buffer.from("One\r\nTwo")});
  await expect(text(page)).toHaveValue("One\nTwo");
  await submit(page, "Open file");
  await expect(state(page)).toHaveText("The file cannot be read");
  await expect(text(page)).toHaveValue("One\nTwo");
});
