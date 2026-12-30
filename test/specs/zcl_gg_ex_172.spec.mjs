import {test, expect, openExample, submit, expectPageKind} from "../fixtures.mjs";

test("ZCL_GG_EX_172 — RPY_TRANSACTION_READ finds the transaction", async ({page, host}) => {
  await openExample(page, host, 172);
  await expectPageKind(page, "SELECTION");
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText("Transaction SE38 read");
});
