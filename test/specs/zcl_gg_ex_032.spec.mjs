import {test, expect, openExample, dispatch, submit, expectPageKind} from "../fixtures.mjs";

test(`ZCL_GG_EX_032 — executes select-option validation`, async ({page, host}) => {
  await openExample(page, host, 32);
  await expectPageKind(page, "SELECTION");
  await dispatch(page, {
    action: "SUBMIT",
    values: [{
      name: "S_CARR",
      ranges: [
        {sign: "I", option: "EQ", low: "AA"},
        {sign: "I", option: "EQ", low: "BA"},
        {sign: "I", option: "EQ", low: "DL"},
        {sign: "I", option: "EQ", low: "JL"},
        {sign: "I", option: "EQ", low: "LH"},
        {sign: "I", option: "EQ", low: "SQ"},
      ],
    }],
  });
  await expectPageKind(page, "SELECTION");
  await expect(page.getByRole("alert")).toHaveText("at most five entries");
});

test(`ZCL_GG_EX_032 — five entries or fewer reach START-OF-SELECTION`, async ({page, host}) => {
  await openExample(page, host, 32);
  await dispatch(page, {
    action: "SUBMIT",
    values: [{
      name: "S_CARR",
      ranges: [
        {sign: "I", option: "EQ", low: "AA"},
        {sign: "I", option: "EQ", low: "LH"},
      ],
    }],
  });
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText(["2 airline entries chosen"]);
});

test(`ZCL_GG_EX_032 — an empty select-option has no rows`, async ({page, host}) => {
  await openExample(page, host, 32);
  await submit(page);
  await expectPageKind(page, "LIST");
  await expect(page.locator(".gg-list-line")).toHaveText(["0 airline entries chosen"]);
});

test(`ZCL_GG_EX_032 — F4 offers the fixed values of the domain next to multiple selection`, async ({page, host}) => {
  await openExample(page, host, 32);
  await expect(page.getByRole("button", {name: "Multiple selection for Carrier"})).toBeAttached();
  await page.locator('[name="S_CARR-LOW"]').focus();
  await page.keyboard.press("F4");
  await expect(page.getByRole("option")).toHaveText(["AA American Airlines", "LH Lufthansa", "SQ Singapore Airlines"]);
  await page.getByRole("option", {name: "Lufthansa"}).dblclick();
  await expect(page.locator('[name="S_CARR-LOW"]')).toHaveValue("LH");
});
