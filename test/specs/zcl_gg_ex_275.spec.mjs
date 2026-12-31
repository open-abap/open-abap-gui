import {expect, openExample, submit, test} from "../fixtures.mjs";

const cases = [
  ["Attach service", "Without a key: 1, with a key: 0"],
  ["Lock service", "Status 1, locked"],
  ["Service in browser", "The service does not run in a browser"],
  ["Bar chart", "The chart has no command"],
  ["Graphic proxy", "The proxy returned 004"],
  ["Drag object", "LINE drags: X, FILE drops: X, state -1"],
];

test("ZCL_GG_EX_275 — services and controls answer the program", async ({page, host}) => {
  await openExample(page, host, 275);
  for (const [button, text] of cases) {
    await submit(page, button);
    await expect(page.locator("#gg-dynpro-control-n-GV_STATE")).toHaveText(text);
  }
});
