// Runs the GMWhisper HTML5 export in headless Edge and collects the console.
//   node tools/web/wh_cdp.mjs <url> <outdir> <plan.json>
// plan.json: {"pre": [steps run before the page loads], "steps": [steps run after]}. Steps:
//   {"wait": ms}
//   {"cdp": ["Domain.method", {params}]}   any DevTools command (sensor overrides: Emulation.setSensorOverrideEnabled,
//                                          Emulation.setSensorOverrideReadings, DeviceOrientation.setDeviceOrientationOverride)
//   {"eval": "js"}                          result to console.txt
//   {"click": [x, y]}                       mouse click (CSS pixels)
//   {"shot": "name"}                        screenshot -> name.png
//   {"until": "text", "timeout": ms}        wait until a console line contains text
// Writes <outdir>/console.txt. Based on GameNetworkingSockets/tools/html5_check/cdp.mjs.
import { spawn, spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const [url, out, planFile] = process.argv.slice(2);
const plan = JSON.parse(fs.readFileSync(planFile, "utf8"));
fs.mkdirSync(out, { recursive: true });
// EDGE_PORT: an Edge that runs already, on another machine through a tunnel (run_web_pc.sh). It is closed at the end too
const port = Number(process.env.EDGE_PORT) || 9400 + Math.floor(Math.random() * 80);
const profile = path.join(out, "profile_" + Date.now());
const edge = process.env.EDGE_PORT ? null : spawn("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", [
  "--headless=new", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "--no-first-run",
  "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--mute-audio", "--window-size=1280,720", ...(process.env.EDGE_ARGS ? process.env.EDGE_ARGS.split("|") : []), "about:blank"],
  { stdio: "ignore" });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
// Written at once, with the seconds since the start: a run that is stopped half-way still tells how far it came
const logs = [], began = Date.now(), logFile = path.join(out, "console.txt");
fs.writeFileSync(logFile, "");
logs.push = function (line) { fs.appendFileSync(logFile, `${((Date.now() - began) / 1000).toFixed(1).padStart(7)} ${line}\n`); return Array.prototype.push.call(this, line); };
// Never leave a headless Edge behind. Edge can relaunch itself, so edge.kill() may hit only the launcher: ask the browser
// to close over DevTools, then kill the process that listens on our port if it is still there.
async function closeEdge() {
  try {
    const v = await (await fetch(`http://127.0.0.1:${port}/json/version`, { signal: AbortSignal.timeout(3000) })).json();
    const b = new WebSocket(v.webSocketDebuggerUrl);
    await Promise.race([sleep(3000), new Promise((r) => { b.onopen = () => b.send('{"id":1,"method":"Browser.close"}'); b.onclose = r; b.onerror = r; })]);
  } catch {}
  if (!edge) return;
  await sleep(500);
  const listen = (spawnSync("netstat", ["-ano", "-p", "tcp"], { encoding: "utf8", timeout: 15000 }).stdout || "").split("\n")
    .map((l) => l.trim().split(/\s+/)).find((c) => c[1] === `127.0.0.1:${port}` && c[2] === "0.0.0.0:0");
  if (listen) spawnSync("taskkill", ["/PID", listen[4], "/T", "/F"], { timeout: 15000 });
  edge.kill();
}
setTimeout(async () => { logs.push("[timeout] whole run"); await closeEdge(); process.exit(1); }, plan.timeout || 150000);
let target;
for (let i = 0; i < 300 && !target; i++) {
  await sleep(200);
  try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === "page"); } catch {}
}
if (!target) { await closeEdge(); console.error("Edge did not start"); process.exit(1); }
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
ws.addEventListener("close", () => { logs.push("[timeout] the browser was closed"); process.exit(1); });
let id = 0; const pending = new Map();
ws.addEventListener("message", (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  if (msg.method === "Runtime.consoleAPICalled")
    logs.push(`[${msg.params.type}] ` + msg.params.args.map((a) => a.value ?? a.description ?? "").join(" "));
  if (msg.method === "Runtime.exceptionThrown") {
    const d = msg.params.exceptionDetails, e = d.exception;
    logs.push(`[exception] ${e?.description || d.text} at ${d.lineNumber}:${d.columnNumber}`);
    // GameMaker throws objects of its own: their fields say what is wrong
    if (e?.objectId) send("Runtime.callFunctionOn", { objectId: e.objectId, returnByValue: true, functionDeclaration: "function(){return JSON.stringify(this)}" })
      .then((r) => logs.push("[exception] " + r.result?.result?.value));
  }
});
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const mouse = async (type, x, y) => send("Input.dispatchMouseEvent", { type, x, y, button: "left", clickCount: 1 });

async function run(steps) {
  for (const s of steps) {
    if (s.wait) await sleep(s.wait);
    if (s.cdp) {
      const r = await send(s.cdp[0], s.cdp[1] || {});
      if (r.error) logs.push(`[cdp-error] ${s.cdp[0]}: ${JSON.stringify(r.error)}`);
    }
    if (s.eval) {
      const r = await send("Runtime.evaluate", { expression: s.eval, awaitPromise: true, returnByValue: true });
      logs.push("[eval] " + JSON.stringify(r.result?.result?.value ?? r.result?.exceptionDetails?.text));
    }
    if (s.click) { await mouse("mouseMoved", ...s.click); await sleep(50); await mouse("mousePressed", ...s.click); await sleep(400); await mouse("mouseReleased", ...s.click); }
    if (s.until) {
      const t0 = Date.now();
      while (!logs.some((l) => l.includes(s.until) || l.includes("done RESULT")) && Date.now() - t0 < (s.timeout || 60000)) await sleep(250);
      if (!logs.some((l) => l.includes(s.until))) logs.push(`[timeout] waiting for "${s.until}"`);
    }
    if (s.shot) {
      const r = await send("Page.captureScreenshot", { format: "png" });
      if (r.result?.data) fs.writeFileSync(path.join(out, s.shot + ".png"), Buffer.from(r.result.data, "base64"));
    }
  }
}

await send("Runtime.enable"); await send("Page.enable");
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 720, deviceScaleFactor: 1, mobile: false });
await send("Emulation.setScrollbarsHidden", { hidden: true });
await run(plan.pre || []);
await send("Page.navigate", { url });
await run(plan.steps || []);
await Promise.race([closeEdge(), sleep(20000)]);
process.exit(0);
