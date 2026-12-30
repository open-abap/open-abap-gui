import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = async (page, name) => {
  await page.locator(`.gg-dynpro button[value="${name}"]`).click();
  await page.waitForLoadState("load");
};
const partner = (page, name) => page.locator("tr.gg-grid-row").filter({hasText: name});

test("ZCL_GG_EX_264 — a link and a tooltip change while the list is shown", async ({page, host}) => {
  await openExample(page, host, 264);
  await expect(partner(page, "Contoso").getByRole("link")).toHaveAttribute("href", "https://example.com/contoso");
  await press(page, "LINK");
  await expect(state(page)).toHaveText("https://example.com/contoso moved");
  await expect(partner(page, "Contoso").getByRole("link")).toHaveAttribute("href", "https://example.com/moved");
  await expect(partner(page, "Northwind").getByRole("link")).toHaveAttribute("href", "https://example.com/northwind");
  await expect(page.getByTitle("Blocked partner")).toHaveCount(1);
  await press(page, "TIP");
  await expect(state(page)).toHaveText("0 tooltips");
  await expect(page.getByTitle("Blocked partner")).toHaveCount(0);
});

test("ZCL_GG_EX_264 — the exception column as lights or LEDs", async ({page, host}) => {
  await openExample(page, host, 264);
  const light = () => partner(page, "Northwind").locator("td").first().innerHTML();
  const lights = await light();
  await press(page, "LED");
  await expect(state(page)).toHaveText("LEDs");
  expect(await light()).not.toBe(lights);
  await press(page, "LED");
  await expect(state(page)).toHaveText("Lights");
  expect(await light()).toBe(lights);
});

test("ZCL_GG_EX_264 — the settings of the parts read back", async ({page, host}) => {
  await openExample(page, host, 264);
  for (const [code, text] of [
    ["COLS", "F4 X, check table LFA1, interface X"],
    ["HELPS", "Enabled by LIGHT, lists by LINKS"],
    ["FUNC", "SHOW, flavour 3, standard X"],
    ["FORM", "Partner names Northwind, align 3, X"],
    ["FRAME", "9 headers and footers"],
    ["MODE", "In the dialog"],
  ]) {
    await press(page, code);
    await expect(state(page)).toHaveText(text);
  }
});
