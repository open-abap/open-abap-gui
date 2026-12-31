import {test, expect, openExample, submit} from "../fixtures.mjs";

test("ZCL_GG_EX_214 — a parameter that is not ready for input keeps its lower case letters", async ({page, host}) => {
  await openExample(page, host, 214);
  await expect(page.locator('[name="P_NAME"]')).toHaveValue("Apple");
  await submit(page);
  await expect(page.locator(".gg-list")).toContainText("Apple 4");
  await expect(page.locator(".gg-list")).toContainText("Changes: 1");
});
