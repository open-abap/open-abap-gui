import {test, expect, openExample, dispatch, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_031 — executes field-level selection validation`, async ({page, host}) => {
  await openExample(page, host, 31);
  await expectPageKind(page, "SELECTION");
  await dispatch(page, {
    action: "SUBMIT",
    values: [{name: "P_CARR", value: "lh"}],
  });
  // Without output the report returns to its selection screen.
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("button", {name: "Back"})).toBeVisible();
});
