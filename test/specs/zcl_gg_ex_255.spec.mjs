import {expect, openExample, test} from "../fixtures.mjs";

const state = (page) => page.locator("#gg-dynpro-control-n-GV_STATE");
const press = (page, name) => page.locator(".gg-dynpro").getByRole("button", {name, exact: true}).click();
const doc = (page) => page.frameLocator('iframe[title="HTML viewer"]');
const cell = (page, name) => doc(page).getByRole("cell", {name, exact: true});
const top = async (locator) => (await locator.boundingBox()).y;

test("ZCL_GG_EX_255 — texts have styles, continuous lines and fixed lines", async ({page, host}) => {
  await openExample(page, host, 255);
  const texts = doc(page).locator(".gg-dd-text");
  await expect(texts.nth(0)).toHaveText("Texts");
  await expect(texts.nth(0)).toHaveCSS("font-size", "28px");
  await expect(texts.nth(1)).toHaveText("Line 1Line 2");
  await expect(texts.nth(2).locator("br")).toHaveCount(1);
  await expect(doc(page).getByText("Strong")).toHaveCSS("font-weight", "700");
  await expect(doc(page).getByText("Emphasis")).toHaveCSS("font-style", "italic");
  await expect(doc(page).getByTitle("Another font")).toHaveCSS("font-family", /Times/);
  await expect(doc(page).getByRole("heading", {name: "Section", level: 2})).toBeVisible();
  await expect(doc(page).getByRole("img", {name: "Done"})).toBeVisible();
  // One line of 20 pixels ends the text, a second one stays blank.
  expect(await top(texts.nth(2)) - await top(texts.nth(1))).toBeCloseTo(40, 0);
});

test("ZCL_GG_EX_255 — a table has column styles, row styles and spans", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Table");
  await expect(doc(page).getByRole("table", {name: "Flights"})).toBeVisible();
  await expect(doc(page).getByRole("columnheader")).toHaveText(["Flight", "Seats", "Note"]);
  await expect(cell(page, "LH 402")).toHaveCSS("background-color", "rgb(204, 227, 227)");
  await expect(cell(page, "7")).toHaveCSS("background-color", "rgb(205, 236, 196)");
  await expect(cell(page, "12")).toHaveCSS("text-align", "right");
  await expect(cell(page, "Two flights a day")).toHaveAttribute("rowspan", "2");
  await expect(cell(page, "No more flights")).toHaveAttribute("colspan", "3");
  await expect(cell(page, "No more flights")).toHaveCSS("font-weight", "700");
});

test("ZCL_GG_EX_255 — a light table is filled cell by cell", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Light table");
  await expect(doc(page).getByRole("row")).toHaveCount(4);
  await expect(doc(page).getByRole("row").nth(2).getByRole("cell")).toHaveText(["Oil", "Refill"]);
  await expect(cell(page, "Engine")).toHaveAttribute("rowspan", "2");
  await expect(cell(page, "All checked")).toHaveAttribute("colspan", "3");
  await expect(cell(page, "Oil")).toHaveCSS("border-top-width", "0px");
  await doc(page).getByRole("link", {name: "Check"}).click();
  await expect(state(page)).toHaveText("Link ENGINE");
});

test("ZCL_GG_EX_255 — links raise an event, open a page or go to a position", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Links");
  await expect(doc(page).getByRole("link", {name: "Web page"})).toHaveAttribute("href", "https://example.com/flights");
  await expect(doc(page).getByText("The end", {exact: true})).not.toBeInViewport();
  await doc(page).getByRole("link", {name: "To the end"}).click();
  await expect(doc(page).getByText("The end", {exact: true})).toBeInViewport();
  await doc(page).getByTitle("Shows the details").click();
  await expect(state(page)).toHaveText("Link DETAILS");
});

test("ZCL_GG_EX_255 — a form tells the entries, the keys and the selection", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Form");
  const city = doc(page).getByRole("textbox", {name: "City"});
  await expect(city).toBeFocused();
  await expect(city).toHaveValue("Berlin");
  await expect(city).toHaveAttribute("maxlength", "10");
  await city.fill("Paris & Co");
  await city.press("Enter");
  await expect(state(page)).toHaveText("Enter in CITY: Paris & Co");
  await expect(city).toHaveValue("Paris & Co");
  await city.press("F1");
  await expect(state(page)).toHaveText("Help for CITY");
  await doc(page).getByRole("combobox", {name: "Class"}).selectOption("Economy");
  await expect(state(page)).toHaveText("Selected Y");
  await city.fill("Oslo");
  await doc(page).getByRole("button", {name: "Book"}).click();
  await expect(state(page)).toHaveText("BOOK Oslo Y");
});

test("ZCL_GG_EX_255 — elements can be hidden, locked and set later", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Form");
  const city = doc(page).getByLabel("City");
  await expect(city).toBeVisible();
  await press(page, "Hide input");
  await expect(city).toBeHidden();
  await press(page, "Lock button");
  await expect(doc(page).getByRole("button", {name: "Book"})).toBeDisabled();
  // Locking the fields leaves the input hidden and the selection visible.
  await expect(city).toBeHidden();
  await expect(city).toHaveAttribute("readonly", "");
  await expect(city).toHaveAttribute("maxlength", "4");
  await expect(doc(page).getByRole("combobox")).toBeDisabled();
  await press(page, "Hide input");
  await press(page, "Set value");
  await expect(city).toHaveValue("Rome");
  await expect(doc(page).getByRole("combobox")).toHaveValue("Y");
  await expect(doc(page).getByRole("button", {name: "Book"})).toBeEnabled();
  await expect(city).toBeEditable();
  await expect(doc(page).getByRole("combobox")).toBeEnabled();
});

test("ZCL_GG_EX_255 — a split document has two parts, one without a place fails", async ({page, host}) => {
  await openExample(page, host, 255);
  await press(page, "Two parts");
  const left = await doc(page).getByText("Left", {exact: true}).boundingBox();
  const right = await doc(page).getByText("Right", {exact: true}).boundingBox();
  expect(right.y).toBeCloseTo(left.y, 0);
  expect(right.x).toBeGreaterThan(left.x + 100);
  await press(page, "No container");
  await expect(state(page)).toHaveText("Display ended with 1");
  await press(page, "Print without");
  await expect(state(page)).toHaveText("Print ended with 1");
});
