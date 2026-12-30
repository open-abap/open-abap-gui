import {test, expect, openExample, submit, expectPageKind, statusMessage} from "../fixtures.mjs";

async function chooseBranch(page, radio) {
  await Promise.all([
    page.waitForNavigation({waitUntil: "load"}),
    page.locator(`[name="gg-radio-G1"][value="${radio}"]`).check(),
  ]);
  await expectPageKind(page, "SELECTION");
}

test("ZCL_GG_EX_070 — switches radio-driven blocks and validation", async ({page, host}) => {
  await openExample(page, host, 70);
  await expectPageKind(page, "SELECTION");
  await expect(page.locator('[name="P_ALLV"]')).toBeVisible();
  await expect(page.locator('[name="P_ONEV"]')).toBeHidden();
  await page.locator('[name="P_REQ"]').fill("ready");
  await chooseBranch(page, "P_ONE");
  await expect(page.locator('[name="P_ALLV"]')).toBeHidden();
  await expect(page.locator('[name="P_ONEV"]')).toBeVisible();
  await submit(page);
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("alert")).toContainText("Enter a value for one flight");
  await page.locator('[name="P_ONEV"]').fill("one");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("ONE");
});

// A frame whose fields are all inactive is hidden with them, not left empty.
test("ZCL_GG_EX_070 — hides the inactive block's frame", async ({page, host}) => {
  const frameOf = (field) => page.locator("fieldset").filter({has: page.locator(`[name="${field}"]`)});
  const expectFrames = async (shown, hidden) => {
    await expect(frameOf(shown)).toBeVisible();
    await expect(frameOf(hidden)).toBeHidden();
    await expect(page.locator("fieldset:visible")).toHaveCount(1);
  };

  await openExample(page, host, 70);
  await expectPageKind(page, "SELECTION");
  await expectFrames("P_ALLV", "P_ONEV");
  // The mandatory field is checked before the radio buttons' command runs.
  await chooseBranch(page, "P_ONE");
  await expect(statusMessage(page)).toHaveText(/^Make an entry in mandatory field/);
  await page.locator('[name="P_REQ"]').fill("ready");
  await page.locator('[name="gg-radio-G1"][value="P_ALL"]').evaluate((radio) => { radio.checked = true; });
  await chooseBranch(page, "P_ONE");
  await expectFrames("P_ONEV", "P_ALLV");
  await chooseBranch(page, "P_ALL");
  await expectFrames("P_ALLV", "P_ONEV");
});
