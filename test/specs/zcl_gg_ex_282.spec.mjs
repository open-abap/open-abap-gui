import {expect, openExample, submit, test} from "../fixtures.mjs";

const lines = (page) => page.locator(".gg-list-line");
const start = ["Call a transaction", "Submit a report"];

test("ZCL_GG_EX_282 — the list goes on behind the transaction it called", async ({page, host}) => {
  await openExample(page, host, 282);
  await page.getByText("Call a transaction").dblclick();
  await expect(page.getByRole("button", {name: "Remove orders"})).toBeVisible();
  await submit(page, "Back");
  await expect(lines(page)).toHaveText(["Back from the transaction, call 1"]);
  await submit(page, "Back");
  await expect(lines(page).filter({hasText: /Call|Submit/})).toHaveText(start);
});

test("ZCL_GG_EX_282 — the list goes on behind the report it submitted", async ({page, host}) => {
  await openExample(page, host, 282);
  await page.getByText("Submit a report").dblclick();
  await expect(page.getByRole("checkbox")).toHaveCount(4);
  await submit(page, "Back");
  await expect(lines(page)).toHaveText(["Back from the report, call 1"]);
  await submit(page, "Back");
  await page.getByText("Call a transaction").dblclick();
  await submit(page, "Back");
  await expect(lines(page)).toHaveText(["Back from the transaction, call 2"]);
});
