import {readFile} from "node:fs/promises";
import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const does = async (page, name, expected) => {
  await press(page, name);
  await expect(state(page)).toHaveText(expected);
};

async function download(page, name) {
  const started = page.waitForEvent("download");
  await press(page, name);
  const file = await started;
  return [file.suggestedFilename(), await readFile(await file.path(), "utf8")];
}

test("ZCL_GG_EX_253 — the frontend has directories of its own", async ({page, host}) => {
  await openExample(page, host, 253);
  await does(page, "Directories", "Desktop SapWorkDir XX");
  await does(page, "Computer", 'Known: ""');
});

test("ZCL_GG_EX_253 — a file is written, copied, listed and read", async ({page, host}) => {
  await openExample(page, host, 253);
  await does(page, "Create directory", "Create: done");
  await does(page, "Create directory", "Create: exception 1");
  expect(await download(page, "Write file")).toEqual(["plan.txt", "LH 0400\r\n"]);
  await expect(state(page)).toHaveText("Written: X");
  await does(page, "File size", "9 bytes");
  await does(page, "Copy file", "Copy: done");
  await does(page, "Copy file", "Copy: exception 2");
  expect(await download(page, "Append line")).toEqual(["plan.txt", "LH 0400\r\nSK 0901\r\n"]);
  await does(page, "List directory", "2 files: copy.txt (9) plan.txt (18)");
  await does(page, "Read file", "LH 0400 / SK 0901");
  expect(await download(page, "Open file")).toEqual(["plan.txt", "LH 0400\r\nSK 0901\r\n"]);
});

test("ZCL_GG_EX_253 — a missing file raises the exceptions of the methods", async ({page, host}) => {
  await openExample(page, host, 253);
  await does(page, "Delete directory", "Delete directory: exception 2");
  await does(page, "List directory", "-1 files:");
  await does(page, "File size", "No size");
  await does(page, "Read file", "Cannot open");
  await does(page, "Open file", "Open: exception 1");
  await does(page, "Copy file", "Copy: exception 1");
  await does(page, "Delete file", "Delete: exception 1");
  // Without its directory the browser gets the file, and the session does not.
  expect(await download(page, "Write file")).toEqual(["plan.txt", "LH 0400\r\n"]);
  await expect(state(page)).toHaveText("Written:");
});

test("ZCL_GG_EX_253 — a directory is deleted when it is empty", async ({page, host}) => {
  await openExample(page, host, 253);
  await does(page, "Create directory", "Create: done");
  await download(page, "Write file");
  await does(page, "Delete directory", "Delete directory: exception 1, still there");
  await does(page, "Delete file", "Delete: done");
  await does(page, "Delete directory", "Delete directory: done");
});

test("ZCL_GG_EX_253 — a folder is chosen in a window", async ({page, host}) => {
  await openExample(page, host, 253);
  await press(page, "Browse");
  const dialog = page.getByRole("dialog", {name: "Folder for the plan"});
  await expect(dialog.getByLabel("Folder")).toHaveValue("/browser/session-owned/flights");
  await dialog.getByLabel("Folder").fill("C:\\plans");
  await dialog.getByRole("button", {name: "OK"}).click();
  await expect(state(page)).toHaveText("Folder C:\\plans");
  await press(page, "Browse");
  await dialog.getByRole("button", {name: "Cancel"}).click();
  await expect(state(page)).toHaveText("No folder");
});
