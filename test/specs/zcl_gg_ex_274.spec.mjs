import {expect, openExample, submit, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const document = (page) => page.frameLocator('iframe[title="HTML viewer"]').first();

test("ZCL_GG_EX_274 — pictures and HTML of a document", async ({page, host}) => {
  await openExample(page, host, 274);
  const logo = document(page).getByRole("img", {name: "Company logo"});
  await expect(logo).toBeVisible();
  await expect(logo).not.toHaveAttribute("src");
  await expect(document(page).getByRole("img", {name: "Background"})).toHaveAttribute("width", "24");
  await submit(page, "Own HTML");
  await expect(document(page).getByRole("listitem")).toHaveText(["First", "Second"]);
  await expect(state(page)).toHaveText("HTML inserted");
});

test("ZCL_GG_EX_274 — the program raises a user command", async ({page, host}) => {
  await openExample(page, host, 274);
  await submit(page, "Raise event");
  await expect(state(page)).toHaveText("before CHECK, CHECK, after CHECK");
});

test("ZCL_GG_EX_274 — the program closes its page", async ({page, host}) => {
  await openExample(page, host, 274);
  await submit(page, "Show page");
  const help = page.getByRole("dialog", {name: "Help page"});
  await expect(help.frameLocator("iframe").getByText("Page of the program")).toBeVisible();
  await submit(page, "Close page");
  await expect(help).toHaveCount(0);
  await expect(state(page)).toHaveText("The page is closed");
});
