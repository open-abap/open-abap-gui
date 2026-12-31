import {test, expect, guiPath, openExample, expectPageKind, expectWorkbench, statusMessage} from "../fixtures.mjs";

// The function module the report calls does not exist here, so the step
// fails with CX_SY_DYN_CALL_ILLEGAL_FUNC, which has no text of its own. The
// HTTP handler answers it with the exception's class and attributes.
const EXPLANATION = "CX_SY_DYN_CALL_ILLEGAL_FUNC (FUNCTION = Z_GG_EX_NOT_THERE)";

test("ZCL_GG_EX_283 — a step posted as JSON fails with the missing function module", async ({page, host}) => {
  await openExample(page, host, 283);
  await expectPageKind(page, "SELECTION");
  const program = page.locator("[data-page-kind]");
  const response = await page.context().request.post(`${host.baseUrl}/dispatch`, {
    headers: {"content-type": "application/json"},
    data: {
      session_id: await program.getAttribute("data-session-id"),
      page_id: await program.getAttribute("data-page-id"),
      action: "SUBMIT",
      values: [{name: "P_RUN", value: "X"}],
    },
  });

  expect(response.status()).toBe(500);
  expect(await response.json()).toEqual({valid: false, error: EXPLANATION});
});

test("ZCL_GG_EX_283 — Execute shows the exception's details, Back returns to the menu", async ({page, host}) => {
  await openExample(page, host, 283);
  const failed = page.waitForResponse((response) => new URL(response.url()).pathname === `${guiPath(host)}/dispatch`);
  await page.getByRole("button", {name: "Execute"}).click();
  expect((await failed).status()).toBe(500);

  await expectPageKind(page, "ERROR");
  await expect(page.locator(".wb-app-title")).toHaveText("Unhandled exception");
  await expect(page.locator("main pre")).toHaveText(
    "Unhandled exception CX_SY_DYN_CALL_ILLEGAL_FUNC\nRaised at zcl_gg_ex_283.clas.abap, line 110\nFUNCTION = Z_GG_EX_NOT_THERE");
  await expect(statusMessage(page)).toBeEmpty();

  await page.locator(".wb-commandbar").getByRole("button", {name: "Return to workbench"}).click();
  await expectWorkbench(page);

  // The server keeps serving.
  await openExample(page, host, 283);
  await expectPageKind(page, "SELECTION");
});
