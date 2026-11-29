// Thin browser FFI for the Gleam app: storage, timers, keyboard, focus.

const key = (k) => "tg:" + k;
const read = (k) => { try { return JSON.parse(localStorage.getItem(key(k))); } catch { return null; } };
const write = (k, v) => { try { localStorage.setItem(key(k), JSON.stringify(v)); } catch {} };

export const getString = (k, d) => { const v = read(k); return typeof v === "string" ? v : d; };
export const getInt = (k, d) => { const v = read(k); return typeof v === "number" ? Math.trunc(v) : d; };
export const getBool = (k, d) => { const v = read(k); return typeof v === "boolean" ? v : d; };
export const setString = (k, v) => write(k, v);
export const setInt = (k, v) => write(k, v);
export const setBool = (k, v) => write(k, v);

export const now = () => performance.now();
export const setTimer = (ms, f) => { setTimeout(f, ms); };
export const setRepeating = (ms, f) => { setInterval(f, ms); };
export const setBodyTheme = (t) => { document.body.dataset.theme = t; };

export function focusStage() {
  requestAnimationFrame(() => document.getElementById("stage")?.focus());
}

// One document-level keydown listener. Calls f(keyName) for keys the typing game cares about
// and swallows the browser default for them. Cmd/Ctrl shortcuts pass through; Option (Mac) and
// AltGr (Windows) are allowed because many keyboards type # @ { } [ ] that way.
export function listenKeys(f) {
  document.addEventListener("keydown", (e) => {
    if (!document.getElementById("stage")) return; // only the typing page plays the game
    if (e.target.closest && e.target.closest("select,input,button,a")) return;
    if (e.metaKey || (e.ctrlKey && !e.getModifierState("AltGraph"))) return;
    if (e.key === "Escape" || e.key === "Backspace" || e.key === "Enter" || e.key === "Tab" || e.key.length === 1) {
      e.preventDefault();
      f(e.key);
    }
  });
}

export { musicPlaying, musicStart, musicStop, musicSetVolume, musicChime } from "./music.mjs";

export const setTitle = (t) => { document.title = t; };
