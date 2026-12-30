import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const item = (page, key, name) => page.locator(`[data-node-key="${key}"] [data-item-name="${name}"]`);

test("ZCL_GG_EX_231 — items of each kind raise the events of the model", async ({page, host}) => {
  await openExample(page, host, 231);
  await item(page, "T1", "DONE").click();
  await expect(state(page)).toHaveText("T1 DONE set");
  await expect(item(page, "T1", "DONE")).toHaveAttribute("aria-checked", "true");
  await item(page, "T1", "DOC").click();
  await expect(state(page)).toHaveText("Link DOC of T1");
  await item(page, "T2", "GO").click();
  await expect(state(page)).toHaveText("Button GO of T2");
  await item(page, "T2", "AMOUNT").dblclick();
  await expect(state(page)).toHaveText("Double click on T2 AMOUNT");
  await page.getByRole("columnheader", {name: "Task"}).click();
  await expect(state(page)).toHaveText("Heading HierarchyHeader");
});

test("ZCL_GG_EX_231 — the program changes items and headings", async ({page, host}) => {
  await openExample(page, host, 231);
  await submit(page, "Change items");
  await expect(state(page)).toHaveText("Changed; a button cannot be chosen: 3");
  await expect(item(page, "T1", "DONE")).toHaveAttribute("aria-checked", "true");
  await expect(item(page, "T1", "DONE")).toBeDisabled();
  await expect(item(page, "T2", "GO")).toBeDisabled();
  await expect(item(page, "T2", "AMOUNT")).toHaveText("900.00");
  await expect(item(page, "T2", "AMOUNT")).toHaveClass(/gg-tree-font-fixed/);
  await submit(page, "Headings");
  await expect(state(page)).toHaveText("More, 40 characters");
  await expect(page.getByRole("columnheader")).toHaveText(["To do", "More"]);
});

test("ZCL_GG_EX_231 — finds, removes and copies items", async ({page, host}) => {
  await openExample(page, host, 231);
  await submit(page, "Find items");
  await expect(state(page)).toHaveText("3 items; selected T1 DOC");
  await expect(item(page, "T1", "DOC")).toHaveClass(/gg-state-selected/);
  await submit(page, "Remove link");
  await expect(state(page)).toHaveText("2 items left, the link is gone: 2");
  await expect(item(page, "T1", "DOC")).toHaveCount(0);
  await submit(page, "Copy order task");
  await expect(state(page)).toHaveText("Copied 1 node with 3 items");
  await expect(page.locator(".gg-tree-node")).toHaveCount(1);
  await expect(item(page, "T2", "AMOUNT")).toHaveText("1,250.00");
});
