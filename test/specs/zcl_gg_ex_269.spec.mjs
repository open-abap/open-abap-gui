import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const editor = (page, index) => page.locator(".gg-dynpro textarea").nth(index);

test("ZCL_GG_EX_269 — rows in pixels and in parts", async ({page, host}) => {
  await openExample(page, host, 269);
  const share = async () => {
    const top = await editor(page, 0).boundingBox();
    const bottom = await editor(page, 2).boundingBox();
    return (bottom.y - top.y);
  };
  const parts = await share();
  await submit(page, "Heights in pixels");
  await expect(state(page)).toHaveText("The first row has 80 pixels");
  expect(await share()).toBeLessThan(parts);
  await submit(page, "Heights in parts");
  expect(Math.abs(await share() - parts)).toBeLessThan(3);
  await submit(page, "No border");
  await expect(state(page)).toHaveText("The splitter has no border");
  await submit(page, "Read sash");
  await expect(state(page)).toHaveText("The sash is at 30");
});

test("ZCL_GG_EX_269 — focus and life of a control", async ({page, host}) => {
  await openExample(page, host, 269);
  await submit(page, "Focus");
  await expect(state(page)).toHaveText("The right text has the focus");
  await expect(editor(page, 1)).toBeFocused();
  await submit(page, "Free text");
  await expect(state(page)).toHaveText("Left valid 0, alive , right alive X");
  await expect(editor(page, 0)).toHaveValue("Right");
});

test("ZCL_GG_EX_269 — a window has a title and a size", async ({page, host}) => {
  await openExample(page, host, 269);
  await submit(page, "Window");
  await expect(page.getByRole("dialog", {name: "New window"})).toBeVisible();
  await submit(page, "Window");
  const dialog = page.getByRole("dialog", {name: "Renamed window"});
  await expect(dialog).toBeVisible();
  await submit(page, "Size");
  await expect(state(page)).toHaveText("The window measures 420 x 160");
  expect(Math.round((await dialog.boundingBox()).width)).toBeGreaterThanOrEqual(420);
  await dialog.getByRole("button", {name: "Close"}).click();
  await expect(dialog).toHaveCount(0);
  await expect(state(page)).toHaveText("The window is closed");
});
