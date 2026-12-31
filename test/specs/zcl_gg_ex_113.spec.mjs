import {test, expect, openExample, submit, expectWorkbench} from "../fixtures.mjs";

const out = (page, name) => page.locator(`#gg-dynpro-control-n-${name}`);

test("ZCL_GG_EX_113 — Back leaves with the recommended field empty", async ({page, host}) => {
  await openExample(page, host, 113);
  await submit(page, "Back");
  await expectWorkbench(page);
});

test("ZCL_GG_EX_113 — Save runs PAI with the field filled", async ({page, host}) => {
  await openExample(page, host, 113);
  await page.locator('[name="GV_CUSTOMER"]').fill("Ada");
  await page.locator(".wb-commandbar").getByRole("button", {name: "Save"}).click();
  await page.waitForLoadState("load");
  await expect(out(page, "GV_STATE")).toHaveText("Booked for Ada");
  await submit(page, "Back");
  await expectWorkbench(page);
});

for (const name of ["Cancel", "Exit"]) {
  test(`ZCL_GG_EX_113 — ${name} is of type E and leaves with the field empty`, async ({page, host}) => {
    await openExample(page, host, 113);
    await submit(page, name);
    await expectWorkbench(page);
  });
}
