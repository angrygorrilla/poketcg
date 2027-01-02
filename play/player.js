// Plays the game in the browser with binjgb (MIT, see binjgb/LICENSE).
// The player's own copy of the original game, the patched game and the saves never leave the device:
// the site only sends a BPS patch (the differences) for each version, made by tools/make_player.py.
"use strict";

const $ = id => document.getElementById(id);
const CPU_HZ = 4194304;
const NEW_FRAME = 1, AUDIO_FULL = 2, UNTIL_TICKS = 4; // events of binjgb
const AUDIO_FRAMES = 1024;
const SPEEDS = [1, 2, 4];
const SAVE_SIZE = 0x8000;

// ---- storage: IndexedDB, for the original game ("rom") and the save of each version ("save:<version>")

let dbPromise;
function db() {
  return dbPromise ??= new Promise((ok, fail) => {
    const r = indexedDB.open("tcg-hoenn", 1);
    r.onupgradeneeded = () => r.result.createObjectStore("files");
    r.onsuccess = () => ok(r.result);
    r.onerror = () => fail(r.error);
  });
}
async function store(mode, f) {
  const t = (await db()).transaction("files", mode), q = f(t.objectStore("files"));
  return new Promise((ok, fail) => {
    t.oncomplete = () => ok(q.result);
    t.onerror = t.onabort = () => fail(t.error);
  });
}
const dbGet = k => store("readonly", s => s.get(k));
const dbSet = (k, v) => store("readwrite", s => s.put(v, k));
const dbDel = k => store("readwrite", s => s.delete(k));

// ---- patching

const CRC = Uint32Array.from({length: 256}, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? n >>> 1 ^ 0xEDB88320 : n >>> 1; return n; });
function crc32(d) { let c = ~0; for (const b of d) c = CRC[(c ^ b) & 255] ^ c >>> 8; return ~c >>> 0; }

function applyBps(s, p) {
  const le = o => (p[o] | p[o + 1] << 8 | p[o + 2] << 16 | p[o + 3] << 24) >>> 0, end = p.length - 12;
  let i = 4, n = 0, c = 0;
  function num() { let d = 0, k = 1; for (;;) { const x = p[i++]; d += (x & 127) * k; if (x & 128) return d; k *= 128; d += k; } }
  if (s.length !== num() || crc32(s) !== le(end)) throw Error("wrong");
  const o = new Uint8Array(num()), meta = num();
  i += meta;
  while (i < end) {
    const d = num(), l = Math.floor(d / 4) + 1, a = d & 3;
    if (a === 0) o.set(s.subarray(n, n + l), n);
    else if (a === 1) { o.set(p.subarray(i, i + l), n); i += l; }
    else if (a === 2) { const x = num(); c += (x & 1 ? -1 : 1) * (x >> 1); o.set(s.subarray(c, c + l), n); c += l; }
    else throw Error("The patch is damaged.");
    n += l;
  }
  if (crc32(o) !== le(end + 4)) throw Error("The patch is damaged.");
  return o;
}

async function getPatch(version) {
  const r = await fetch(version + ".bps", {cache: "no-cache"}); // always the newest build
  if (!r.ok) throw Error("The game couldn't be downloaded (" + r.status + ").");
  return new Uint8Array(await r.arrayBuffer());
}

// ---- emulator

class Machine {
  constructor(module, rom, save, audio) {
    this.m = module;
    this.romPtr = module._malloc(rom.length);
    this.bytes(this.romPtr, rom.length).set(rom);
    this.audio = audio;
    this.e = module._emulator_new_simple(this.romPtr, rom.length, audio.ctx.sampleRate, AUDIO_FRAMES, 2);
    if (!this.e) throw Error("The emulator couldn't start the game.");
    this.pad = module._joypad_new();
    module._emulator_set_default_joypad_callback(this.e, this.pad);
    this.frame = this.bytes(module._get_frame_buffer_ptr(this.e), module._get_frame_buffer_size(this.e));
    this.sound = this.bytes(module._get_audio_buffer_ptr(this.e), module._get_audio_buffer_capacity(this.e));
    if (save) this.save = save;
  }
  // a view of the emulator's memory. always made again, since the memory can grow
  bytes(ptr, size) { return new Uint8Array(this.m.HEAP8.buffer, ptr, size); }
  withRam(f) {
    const file = this.m._ext_ram_file_data_new(this.e);
    try { return f(file, this.bytes(this.m._get_file_data_ptr(file), this.m._get_file_data_size(file))); }
    finally { this.m._file_data_delete(file); this.m._free(file); }
  }
  get save() { return this.withRam((file, b) => { this.m._emulator_write_ext_ram(this.e, file); return b.slice(); }); }
  set save(data) {
    this.withRam((file, b) => { b.fill(0xff); b.set(data.subarray(0, b.length)); this.m._emulator_read_ext_ram(this.e, file); });
  }
  get saveChanged() { return this.m._emulator_was_ext_ram_updated(this.e) !== 0; }
  key(name, down) { this.m["_set_joyp_" + name](this.e, down); }
  get ticks() { return this.m._emulator_get_ticks_f64(this.e); }
  // onFrame is called when a picture is complete. after that, the emulator draws the next one over it
  runUntil(ticks, onFrame) {
    for (;;) {
      const event = this.m._emulator_run_until_f64(this.e, ticks);
      if (event & NEW_FRAME) onFrame(this.frame);
      if (event & AUDIO_FULL) this.audio.push(this.sound);
      if (event & UNTIL_TICKS) return;
    }
  }
  delete() { this.m._emulator_delete(this.e); this.m._joypad_delete(this.pad); this.m._free(this.romPtr); }
}

class Sound {
  constructor() {
    this.ctx = new AudioContext({latencyHint: "interactive"});
    this.out = this.ctx.createGain();
    this.out.connect(this.ctx.destination);
    this.next = 0;
  }
  push(samples) {
    if (this.ctx.state !== "running") return;
    const now = this.ctx.currentTime;
    if (this.next < now + 0.01) this.next = now + 0.06; // it ran dry
    if (this.next > now + 0.2) return; // too far ahead, as in fast forward
    const b = this.ctx.createBuffer(2, AUDIO_FRAMES, this.ctx.sampleRate), l = b.getChannelData(0), r = b.getChannelData(1);
    for (let i = 0; i < AUDIO_FRAMES; i++) { l[i] = samples[2 * i] / 255; r[i] = samples[2 * i + 1] / 255; }
    const s = this.ctx.createBufferSource();
    s.buffer = b; s.connect(this.out); s.start(this.next);
    this.next += AUDIO_FRAMES / this.ctx.sampleRate;
  }
  set muted(m) { this.out.gain.value = m ? 0 : 0.5; }
}

// ---- the game

let game = null; // {machine, version, rom, ...} while playing
let sound = null, modulePromise = null, speed = 0, muted = false;
const held = new Set(); // what holds each button down, as "<source>:<button>"
const canvas = $("canvas"), ctx2d = canvas.getContext("2d", {alpha: false});
const picture = ctx2d.createImageData(160, 144);

function setKey(source, name, down) {
  const id = source + ":" + name;
  if (down === held.has(id)) return;
  down ? held.add(id) : held.delete(id);
  if (name !== "fast") game?.machine.key(name, [...held].some(h => h.endsWith(":" + name)));
}
function releaseAll() { for (const h of [...held]) setKey(...h.split(":"), false); document.querySelectorAll(".down").forEach(b => b.classList.remove("down")); }

function loop(ms) {
  if (!game || game.paused) return;
  game.raf = requestAnimationFrame(loop);
  const sec = Math.min((ms - (game.last ?? ms)) / 1000, 5 / 60);
  game.last = ms;
  pollGamepad();
  const fast = [...held].some(h => h.endsWith(":fast")) ? SPEEDS.at(-1) : SPEEDS[speed];
  game.until = Math.max(game.until, game.machine.ticks - CPU_HZ / 30) + sec * CPU_HZ * fast;
  let drawn = false;
  game.machine.runUntil(game.until, frame => { picture.data.set(frame); drawn = true; });
  if (drawn) ctx2d.putImageData(picture, 0, 0);
  if (game.machine.saveChanged) game.dirty = true;
}

function pause() { if (game && !game.paused) { game.paused = true; cancelAnimationFrame(game.raf); releaseAll(); sound.ctx.suspend(); writeSave(); } }
function resume() {
  if (!game || !game.paused || document.hidden || $("menu").open) return;
  game.paused = false; game.last = undefined; sound.ctx.resume(); game.raf = requestAnimationFrame(loop); canvas.focus({preventScroll: true});
}

// keeps the save in the browser. the game writes it in several steps, and each version of it is one the game can recover from
async function writeSave() {
  if (!game?.dirty) return;
  game.dirty = false;
  const g = game;
  try { await dbSet("save:" + g.version, g.machine.save); }
  catch (e) { g.dirty = true; $("m-msg").textContent = "The browser couldn't store your save (" + e.message + "). Download it now."; openMenu(); }
}
setInterval(writeSave, 1000);

function boot(save) {
  game.machine?.delete();
  game.machine = new Machine(game.module, game.rom, save, sound);
  game.until = game.machine.ticks;
  game.dirty = false;
}

async function play() {
  const version = document.querySelector("[name=version]:checked").value;
  $("play").disabled = true;
  say("Loading…");
  try {
    sound ??= new Sound(); // needs the click that started this
    sound.ctx.resume();
    sound.muted = muted;
    // two tabs would overwrite each other's save
    const free = await lock(version);
    if (!free) throw Error("This version is already open in another tab.");
    const [module, patch, rom, save] = await Promise.all([modulePromise ??= Binjgb(), getPatch(version), dbGet("rom"), dbGet("save:" + version)]);
    game = {version, module, rom: applyBps(rom, patch), unlock: free, paused: true};
    boot(save);
    navigator.storage?.persist?.(); // asks the browser not to clear the save by itself
    localStorage.setItem("version", version);
    $("start").hidden = true; $("game").hidden = false; document.body.classList.add("playing");
    fit(); say(""); resume();
  } catch (e) {
    unlock?.(); game = null;
    say(e.message === "wrong" ? "The stored game file isn't the right one. Choose it again." : e.message);
  }
  $("play").disabled = false;
}

let unlock = null;
function lock(version) {
  if (!navigator.locks) return Promise.resolve(() => {});
  return new Promise(got => navigator.locks.request("play:" + version, {ifAvailable: true}, l => {
    if (!l) { got(null); return; }
    return new Promise(done => { unlock = () => { unlock = null; done(); }; got(unlock); });
  }));
}

async function quit() {
  pause(); await writeSave();
  game.machine.delete(); game.unlock(); game = null;
  if (document.fullscreenElement) document.exitFullscreen();
  $("menu").close();
  $("game").hidden = true; $("start").hidden = false; document.body.classList.remove("playing");
}

// ---- screen size: whole multiples of the real pixels where they fit well

function fit() {
  if (!game) return;
  const box = $("screen").getBoundingClientRect(), dpr = devicePixelRatio || 1;
  let k = Math.min(box.width * dpr / 160, box.height * dpr / 144);
  if (k >= 2) k = Math.floor(k);
  canvas.style.width = 160 * k / dpr + "px"; canvas.style.height = 144 * k / dpr + "px";
}
new ResizeObserver(fit).observe($("screen"));

// ---- input

const KEYS = {ArrowUp: "up", ArrowDown: "down", ArrowLeft: "left", ArrowRight: "right", KeyW: "up", KeyS: "down", KeyA: "left", KeyD: "right",
  KeyX: "A", KeyK: "A", KeyZ: "B", KeyJ: "B", Enter: "start", Backspace: "select", ShiftRight: "select", Space: "fast"};
addEventListener("keydown", e => {
  if (!game || game.paused || e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.target.closest("#bar") && (e.code === "Enter" || e.code === "Space")) return; // presses that button
  const k = KEYS[e.code];
  if (!k) { if (e.code === "Escape" && !document.fullscreenElement) openMenu(); return; }
  e.preventDefault();
  if (!e.repeat) { document.body.classList.remove("touch"); setKey("key-" + e.code, k, true); }
});
addEventListener("keyup", e => { const k = KEYS[e.code]; if (k) setKey("key-" + e.code, k, false); });
addEventListener("blur", releaseAll);
// iPhones can stop the sound when the page comes back, until the next touch
for (const t of ["pointerup", "keydown"]) addEventListener(t, () => { if (game && !game.paused && sound.ctx.state !== "running") sound.ctx.resume(); });

if (matchMedia("(pointer: coarse)").matches) document.body.classList.add("touch");
$("game").addEventListener("touchstart", () => { if (!document.body.classList.contains("touch")) { document.body.classList.add("touch"); fit(); } }, {passive: true});
for (const b of document.querySelectorAll("[data-key]")) {
  const set = down => e => { e.preventDefault(); if (down) b.setPointerCapture(e.pointerId); b.classList.toggle("down", down); setKey("touch", b.dataset.key, down); };
  b.addEventListener("pointerdown", set(true));
  for (const t of ["pointerup", "pointercancel", "lostpointercapture"]) b.addEventListener(t, set(false));
}
const dpad = $("dpad");
function moveDpad(e, down) {
  e.preventDefault();
  let dir = null;
  if (down) {
    const r = dpad.getBoundingClientRect(), x = (e.clientX - r.left) / r.width - .5, y = (e.clientY - r.top) / r.height - .5;
    if (Math.hypot(x, y) > .12) dir = Math.abs(x) > Math.abs(y) ? (x < 0 ? "left" : "right") : (y < 0 ? "up" : "down");
  }
  dpad.classList.toggle("down", dir !== null);
  for (const d of ["up", "down", "left", "right"]) setKey("dpad", d, d === dir); // menus only use one direction at a time
}
dpad.addEventListener("pointerdown", e => { dpad.setPointerCapture(e.pointerId); dpad.active = e.pointerId; moveDpad(e, true); });
dpad.addEventListener("pointermove", e => { if (dpad.active === e.pointerId) moveDpad(e, true); });
for (const t of ["pointerup", "pointercancel"]) dpad.addEventListener(t, e => { if (dpad.active === e.pointerId) { dpad.active = null; moveDpad(e, false); } });
$("game").addEventListener("contextmenu", e => e.preventDefault());

const PAD_BUTTONS = {0: "A", 1: "B", 2: "B", 3: "A", 8: "select", 9: "start", 7: "fast", 12: "up", 13: "down", 14: "left", 15: "right"};
function pollGamepad() {
  for (const p of navigator.getGamepads?.() ?? []) {
    if (!p) continue;
    const on = new Set();
    for (const [i, k] of Object.entries(PAD_BUTTONS)) if (p.buttons[i]?.pressed) on.add(k);
    const [x = 0, y = 0] = p.axes;
    if (x < -.5) on.add("left"); if (x > .5) on.add("right"); if (y < -.5) on.add("up"); if (y > .5) on.add("down");
    for (const k of new Set(Object.values(PAD_BUTTONS))) setKey("pad" + p.index, k, on.has(k));
  }
}

// ---- buttons and menu

function say(text) { $("msg").textContent = text; }
function openMenu() { pause(); if (!$("menu").open) $("menu").showModal(); }

$("b-menu").onclick = () => { $("m-msg").textContent = ""; openMenu(); };
$("b-speed").onclick = e => {
  speed = (speed + 1) % SPEEDS.length;
  e.target.textContent = SPEEDS[speed] + "×"; e.target.classList.toggle("on", speed > 0);
  e.target.setAttribute("aria-label", speed ? "Speed: " + SPEEDS[speed] + " times" : "Speed: normal");
  canvas.focus({preventScroll: true});
};
$("b-sound").onclick = e => {
  muted = !muted; sound.muted = muted;
  e.target.textContent = muted ? "Sound off" : "Sound on"; e.target.setAttribute("aria-pressed", !muted);
  canvas.focus({preventScroll: true});
};
if (!document.documentElement.requestFullscreen) $("b-full").hidden = true; // iPhone
$("b-full").onclick = () => { document.fullscreenElement ? document.exitFullscreen() : $("game").requestFullscreen(); canvas.focus({preventScroll: true}); };

$("m-resume").onclick = () => $("menu").close();
$("menu").addEventListener("close", resume);
$("m-export").onclick = () => {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([game.machine.save])); a.download = "poketcg_hoenn_" + game.version + ".sav"; a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 60000);
  $("m-msg").textContent = "Save downloaded.";
};
$("m-import").onclick = () => $("sav").click();
$("sav").onchange = async e => {
  const f = e.target.files[0]; e.target.value = "";
  if (!f) return;
  if (f.size < SAVE_SIZE || f.size > SAVE_SIZE + 64) { $("m-msg").textContent = "That isn't a save of this game. It should be a .sav file of 32 KB."; return; }
  if (!confirm("This replaces your save for this version. Continue?")) return;
  boot(new Uint8Array(await f.arrayBuffer()).subarray(0, SAVE_SIZE));
  game.dirty = true; await writeSave();
  $("menu").close();
};
$("m-reset").onclick = () => { if (confirm("Restart? Anything since the last in-game save is lost.")) { boot(game.machine.save); $("menu").close(); } };
$("m-quit").onclick = quit;

document.addEventListener("visibilitychange", () => document.hidden ? pause() : resume());
addEventListener("pagehide", writeSave);

// ---- start page

async function showStart() {
  let has = false;
  try { has = !!await dbGet("rom"); } catch { say("This browser won't let the page store files, so the game can't run here. Private windows often do this."); return; }
  $("have-rom").hidden = !has; $("need-rom").hidden = has;
}
$("rom").onchange = async e => {
  const f = e.target.files[0]; e.target.value = "";
  if (!f) return;
  say("Checking…");
  try {
    const rom = new Uint8Array(await f.arrayBuffer());
    applyBps(rom, await getPatch("normal")); // throws if it isn't the original
    await dbSet("rom", rom);
    say(""); await showStart(); $("play").focus();
  } catch (x) { say(x.message === "wrong" ? "That isn't the right file. You need the unmodified US version, unzipped, ending in .gbc." : "Something went wrong: " + x.message); }
};
$("forget").onclick = async () => { await dbDel("rom"); showStart(); };
$("play").onclick = play;
const wanted = new URLSearchParams(location.search).get("v") ?? localStorage.getItem("version");
for (const r of document.querySelectorAll("[name=version]")) if (r.value === wanted) r.checked = true;
showStart();
