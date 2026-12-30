import {test as base, expect} from "playwright/test";
import {spawn} from "node:child_process";
import {once} from "node:events";

const HOST_STARTUP_TIMEOUT_MS = 30_000;

export async function stopHost(child) {
  if (child.exitCode === null) {
    child.kill();
    await once(child, "close");
  }
}

// Starts test/start-server.mjs, or another entry point given as Node arguments.
export async function startHost(args = ["test/start-server.mjs"], env = {}) {
  const child = spawn(process.execPath, args, {
    cwd: process.cwd(),
    env: {...process.env, ...env, OPEN_ABAP_GUI_PORT: "0"},
    stdio: ["ignore", "pipe", "pipe"],
  });
  const started = new Promise((resolve, reject) => {
    let settled = false;
    let stdout = "";
    let stderr = "";
    const timeout = setTimeout(() => {
      if (settled) return;
      settled = true;
      reject(new Error("Timed out starting the ABAP HTML host"));
    }, HOST_STARTUP_TIMEOUT_MS);
    const finish = (callback) => {
      if (settled) return;
      settled = true;
      clearTimeout(timeout);
      callback();
    };
    child.stdout.setEncoding("utf8");
    child.stdout.on("data", (chunk) => {
      stdout += chunk;
      const match = stdout.match(/ABAP HTML server started at (http:\/\/127\.0\.0\.1:\d+\S*)/);
      if (match) finish(() => resolve(match[1]));
    });
    child.stderr.setEncoding("utf8");
    child.stderr.on("data", (chunk) => {
      stderr += chunk;
    });
    child.once("error", (error) => {
      finish(() => reject(new Error(`Unable to start the ABAP HTML host: ${error.message}`)));
    });
    child.once("exit", (code) => {
      const details = stderr.trim() || stdout.trim();
      finish(() => reject(new Error(
        `ABAP HTML host exited during startup (${code})${details ? `: ${details}` : ""}`)));
    });
  });
  try {
    const baseUrl = await started;
    return {child, baseUrl};
  } catch (error) {
    await stopHost(child);
    throw error;
  }
}

export const test = base.extend({
  host: [async ({}, use) => {
    const {child, baseUrl} = await startHost();

    try {
      await use({baseUrl});
    } finally {
      await stopHost(child);
    }
  }, {scope: "worker"}],
});

export {expect};

// The workbench page itself. The address bar's / opens the session shell,
// with the rail and a frame per session; the workbench's own form back to it
// asks for /? , and so do tests of the page.
export function workbenchUrl(host) {
  return `${host.baseUrl}/?`;
}

// The path of the SICF node the GUI is served at, /sap/zgg_gui: its pages link
// and post below it. A page is one segment below the node, so a page's own
// requests resolve relative to its URL, as new URL("dispatch", page.url()).
export function guiPath(host) {
  return new URL(host.baseUrl).pathname;
}

export async function openExample(page, host, number) {
  const id = String(number).padStart(3, "0");
  const response = await page.goto(`${host.baseUrl}/ZCL_GG_EX_${id}`);
  expect(response?.status()).toBe(200);
  await expect(page.locator("[data-page-kind]")).toHaveCount(1);
}

// A program that has ended after its first run, with no selection screen and
// no list, leaves the user on the workbench it was started from (decision 15).
export async function openEndedExample(page, host, number) {
  const id = String(number).padStart(3, "0");
  const response = await page.goto(`${host.baseUrl}/ZCL_GG_EX_${id}`);
  expect(response?.status()).toBe(200);
  await expectWorkbench(page);
}

// Search help bubbles are revealed only while their field has focus, so a test
// has to put the cursor in the field before it can press the bubble.
export async function clickHelp(page, fieldName, helpName) {
  await page.locator(`[name="${fieldName}"]`).first().focus();
  await page.getByRole("button", {name: helpName}).click();
}

export async function submit(page, buttonName = "Execute") {
  await page.getByRole("button", {name: buttonName}).click();
  await page.waitForLoadState("load");
}

// Opens a drop-down menu of an ALV toolbar and chooses one of its functions.
export async function gridMenu(page, buttonName, item) {
  const toolbar = page.getByRole("toolbar", {name: "ALV toolbar"});
  await toolbar.getByRole("button", {name: buttonName, exact: true}).click();
  await page.waitForLoadState("load");
  await toolbar.getByRole("menuitem", {name: item, exact: true}).click();
  await page.waitForLoadState("load");
}

export async function dispatch(page, request) {
  const sessionId = await page.locator("[data-page-kind]").getAttribute("data-session-id");
  const pageId = await page.locator("[data-page-kind]").getAttribute("data-page-id");
  const response = await page.context().request.post(
    new URL("dispatch", page.url()).href,
    {
      headers: {"content-type": "application/json"},
      data: {session_id: sessionId, page_id: pageId, ...request},
    });
  const html = await response.text();
  expect(response.status(), html).toBe(200);
  await page.setContent(html, {waitUntil: "load"});
  // A program that ends returns to the workbench, which is not a runtime page.
  await expect(page.locator("[data-page-kind], #wb-app-panel")).toHaveCount(1);
}

export function expectPageKind(page, kind) {
  return expect(page.locator("[data-page-kind]")).toHaveAttribute("data-page-kind", kind);
}

// The message in the shell's status bar; every page shows its messages there.
export function statusMessage(page) {
  return page.locator(".wb-statusbar #wb-status-message");
}

// The workbench a program started from it returns to when it ends.
export async function expectWorkbench(page) {
  await expect(page.locator("#wb-app-panel")).toBeVisible();
  await expect(page.locator("[data-page-kind]")).toHaveCount(0);
}

// The title of a box takes the first line inside the frame, so a control the
// program puts there is hidden behind the band instead of sitting in the body.
// The frame and the controls it encloses are absolutely positioned siblings,
// so only geometry can tell that a control belongs to a frame.
export async function expectFramesClearOfTheirTitles(page) {
  const collisions = await page.locator(".gg-dynpro").evaluate((root) => {
    const hits = [];
    for (const box of root.querySelectorAll("fieldset.gg-dynpro-control")) {
      const frame = box.getBoundingClientRect();
      const band = box.querySelector("legend").getBoundingClientRect();
      for (const control of root.querySelectorAll(".gg-dynpro-control")) {
        if (control === box || control.tagName === "FIELDSET") continue;
        const bounds = control.getBoundingClientRect();
        if (bounds.width === 0 || bounds.height === 0) continue;
        const inside = bounds.left >= frame.left - 1 && bounds.right <= frame.right + 1
          && bounds.bottom > frame.top && bounds.top < frame.bottom;
        if (inside && bounds.top < band.bottom - 0.5) {
          hits.push(`${control.getAttribute("data-abap-name") || control.getAttribute("name") || control.textContent.trim()} behind "${box.querySelector("legend").textContent.trim()}"`);
        }
      }
    }
    return hits;
  });
  expect(collisions, "Dynpro controls must sit below the title of their frame").toEqual([]);
}
