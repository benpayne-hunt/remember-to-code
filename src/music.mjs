// Generative ambient music via Web Audio. No audio files needed.
// Slow, warm pads over a gentle progression + sparse pentatonic bell notes,
// through a lowpass and a convolution reverb (no feedback loop, so it cannot ring).
let ctx, master, wet, timers = [], playing = false, vol = 0.6;

const mtof = (m) => 440 * Math.pow(2, (m - 69) / 12);
// Cmaj9 -> Am9 -> Fmaj9 -> G6/9  (midi voicings)
const PROG = [
  [48, 59, 64, 67, 74],
  [45, 55, 60, 64, 71],
  [41, 57, 64, 67, 72],
  [43, 59, 62, 69, 74],
];
const PENT = [60, 62, 64, 67, 69, 72, 74]; // dropped an octave: softer, less piercing

function build() {
  ctx = new (window.AudioContext || window.webkitAudioContext)();
  master = ctx.createGain();
  master.gain.value = 0;
  const lp = ctx.createBiquadFilter();
  lp.type = "lowpass"; lp.frequency.value = 800; lp.Q.value = 0.3;

  // convolution reverb from a generated decaying-noise impulse (no feedback path, so it cannot ring)
  const secs = 3.5, len = Math.floor(ctx.sampleRate * secs);
  const ir = ctx.createBuffer(2, len, ctx.sampleRate);
  for (let c = 0; c < 2; c++) {
    const d = ir.getChannelData(c);
    let lpState = 0;
    for (let i = 0; i < len; i++) {
      lpState += 0.15 * ((Math.random() * 2 - 1) - lpState); // darken the tail
      d[i] = lpState * Math.pow(1 - i / len, 3);
    }
  }
  const conv = ctx.createConvolver(); conv.buffer = ir; conv.normalize = true;
  wet = ctx.createGain(); wet.gain.value = 0.35;
  // limiter so overlapping pads/bells can never clip
  const lim = ctx.createDynamicsCompressor();
  lim.threshold.value = -18; lim.knee.value = 12; lim.ratio.value = 8; lim.attack.value = 0.01; lim.release.value = 0.3;
  lp.connect(master);
  lp.connect(conv); conv.connect(wet); wet.connect(master);
  master.connect(lim); lim.connect(ctx.destination);
  ctx._in = lp;
}

function voice(freq, t, dur, peak, type = "sine", attack = 2.5) {
  const o = ctx.createOscillator(), g = ctx.createGain();
  o.type = type; o.frequency.value = freq;
  o.detune.value = (Math.random() - 0.5) * 12;
  g.gain.setValueAtTime(0, t);
  g.gain.linearRampToValueAtTime(peak, t + attack);
  g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
  o.connect(g); g.connect(ctx._in);
  o.start(t); o.stop(t + dur + 0.1);
}

let bar = 0;
function playBar() {
  if (!playing) return;
  const t = ctx.currentTime + 0.05, len = 8;
  PROG[bar % PROG.length].forEach((m, i) => {
    voice(mtof(m), t + i * 0.12, len + 3, i === 0 ? 0.10 : 0.05, i < 2 ? "triangle" : "sine");
  });
  // sparse bells
  const n = 2 + Math.floor(Math.random() * 3);
  for (let i = 0; i < n; i++) {
    const at = t + 1 + Math.random() * (len - 1.5);
    const note = PENT[Math.floor(Math.random() * PENT.length)];
    voice(mtof(note), at, 3, 0.03, "sine", 0.25);
  }
  bar++;
  timers.push(setTimeout(playBar, len * 1000 - 600));
}

export const musicPlaying = () => playing;
export function musicStart() {
  if (!ctx) build();
  if (ctx.state === "suspended") ctx.resume();
  if (playing) return;
  playing = true;
  master.gain.cancelScheduledValues(ctx.currentTime);
  master.gain.linearRampToValueAtTime(vol, ctx.currentTime + 3);
  playBar();
}
export function musicStop() {
  if (!ctx || !playing) return;
  playing = false;
  timers.forEach(clearTimeout); timers = [];
  master.gain.cancelScheduledValues(ctx.currentTime);
  master.gain.setValueAtTime(master.gain.value, ctx.currentTime);
  master.gain.linearRampToValueAtTime(0, ctx.currentTime + 1.5);
}
export function musicSetVolume(v) { vol = v; if (ctx && playing) master.gain.linearRampToValueAtTime(v, ctx.currentTime + 0.2); }
// soft chime when an affirmation lands
export function musicChime() {
  if (!ctx || !playing) return;
  const t = ctx.currentTime;
  [64, 67, 71, 76].forEach((m, i) => voice(mtof(m), t + i * 0.09, 2, 0.04, "sine", 0.15));
}
