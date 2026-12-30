import {expect, openExample, statusMessage, test} from "../fixtures.mjs";

const start = async (page, host, kind, size) => {
  await openExample(page, host, 265);
  await page.getByLabel(kind).check();
  await page.locator('[name="P_SIZE"]').fill(size);
  await page.keyboard.press("F8");
  await page.waitForLoadState("load");
};
const box = (page, name) => page.getByRole("dialog", {name});

test("ZCL_GG_EX_265 — a page in a window over the list", async ({page, host}) => {
  await start(page, host, "HTML page", "M");
  const first = box(page, "Order overview");
  await expect(first).toBeVisible();
  const content = first.frameLocator("iframe");
  await expect(content.getByRole("heading", {name: "Order 4711"})).toBeVisible();
  await content.getByRole("button", {name: "Block it"}).click();
  await expect(box(page, "Order blocked").frameLocator("iframe").getByText("Blocked by BLOCK")).toBeVisible();
  await expect(first).toHaveCount(0);
  await box(page, "Order blocked").getByRole("button", {name: "Close"}).click();
  await expect(box(page, "Order blocked")).toHaveCount(0);
  await expect(statusMessage(page)).toHaveText("The window was closed");
  await expect(page.locator(".gg-list-line")).toHaveText(["Order 4711"]);
});

test("ZCL_GG_EX_265 — the size and an XML document", async ({page, host}) => {
  const width = async (size) => {
    await start(page, host, "XML document", size);
    const dialog = box(page, "Order as XML");
    await expect(dialog.frameLocator("iframe").getByText('<order id="4711">')).toBeVisible();
    return (await dialog.boundingBox()).width;
  };
  expect(await width("S")).toBeLessThan(await width("L"));
});
