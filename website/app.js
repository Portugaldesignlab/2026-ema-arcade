const GAMES = [
  {
    id: "01-number-marimba",
    index: "01",
    title: "Number Marimba",
    badge: "01 · Counting 1–10",
    bundleId: "com.ema2026.numbermarimba",
    instrument: "Pentatonic Marimba",
    sense: "Pitch & Quantity",
    plate: "/plates/01-number-marimba.jpg",
    waveform: "sine",
    decay: 0.65,
    description:
      "Warm Montessori wooden marimba bars tuned to C-major pentatonic. Every tap plays a resonant note and counts aloud from 1 to 10.",
    pads: [
      { label: "1", spoken: "One", freq: 261.63, color: "#FF7E67" },
      { label: "2", spoken: "Two", freq: 293.66, color: "#FFA351" },
      { label: "3", spoken: "Three", freq: 329.63, color: "#E9B949" },
      { label: "4", spoken: "Four", freq: 392.0, color: "#5DBE74" },
      { label: "5", spoken: "Five", freq: 440.0, color: "#3CB4C8" },
      { label: "6", spoken: "Six", freq: 523.25, color: "#509BF0" },
    ],
  },
  {
    id: "02-color-kalimba-garden",
    index: "02",
    title: "Color Kalimba Garden",
    badge: "02 · Colors & Blending",
    bundleId: "com.ema2026.colorkalimbagarden",
    instrument: "Thumb Piano (Kalimba)",
    sense: "Chromatic Sight",
    plate: "/plates/02-color-kalimba-garden.jpg",
    waveform: "triangle",
    decay: 0.95,
    description:
      "Pluck glowing rainbow kalimba tines nestled in a pastel meadow to bloom matching flowers and hear warm acoustic color chords.",
    pads: [
      { label: "Red", spoken: "Red", freq: 261.63, color: "#E85656" },
      { label: "Orange", spoken: "Orange", freq: 293.66, color: "#F28B30" },
      { label: "Yellow", spoken: "Yellow", freq: 329.63, color: "#E6B422" },
      { label: "Green", spoken: "Green", freq: 392.0, color: "#2DA866" },
      { label: "Blue", spoken: "Blue", freq: 440.0, color: "#3B94E8" },
      { label: "Purple", spoken: "Purple", freq: 523.25, color: "#8B5CF6" },
    ],
  },
  {
    id: "03-shape-drum-workshop",
    index: "03",
    title: "Shape Drum Workshop",
    badge: "03 · Geometry & Rhythm",
    bundleId: "com.ema2026.shapedrumworkshop",
    instrument: "Toddler Percussion Table",
    sense: "Tactile Rhythm",
    plate: "/plates/03-shape-drum-workshop.jpg",
    waveform: "drum",
    decay: 0.35,
    description:
      "Every wooden geometric shape is a real percussion instrument — Circle Bongo, Triangle Chime, Square Cajón, Star Tambourine, and Heart Woodblock.",
    pads: [
      { label: "● Circle", spoken: "Circle", freq: 160.0, color: "#F06464" },
      { label: "▲ Triangle", spoken: "Triangle", freq: 880.0, color: "#E4B126" },
      { label: "■ Square", spoken: "Square", freq: 210.0, color: "#3E92CC" },
      { label: "★ Star", spoken: "Star", freq: 659.25, color: "#3BA573" },
      { label: "♥ Heart", spoken: "Heart", freq: 392.0, color: "#9C6ADE" },
    ],
  },
  {
    id: "04-animal-orchestra-pond",
    index: "04",
    title: "Animal Orchestra Pond",
    badge: "04 · Timbre & Animals",
    bundleId: "com.ema2026.animalorchestrapond",
    instrument: "Mini Pond Symphony",
    sense: "Auditory Timbre",
    plate: "/plates/04-animal-orchestra-pond.jpg",
    waveform: "sine",
    decay: 0.85,
    description:
      "Conduct a cozy lily-pad orchestra with plush Bear on cello, Duck on flute, Turtle on steel drum, Frog on bass, and Owl on chimes.",
    pads: [
      { label: "Bear", spoken: "Bear plays cello", freq: 196.0, color: "#B5784A" },
      { label: "Duck", spoken: "Duck plays flute", freq: 523.25, color: "#E6B422" },
      { label: "Turtle", spoken: "Turtle plays steel drum", freq: 329.63, color: "#3CA370" },
      { label: "Frog", spoken: "Frog plays bass", freq: 146.83, color: "#58A878" },
      { label: "Owl", spoken: "Owl plays chimes", freq: 659.25, color: "#8172E5" },
    ],
  },
  {
    id: "05-alphabet-cloud-synth",
    index: "05",
    title: "Alphabet Cloud Synth",
    badge: "05 · Phonics & Lullaby",
    bundleId: "com.ema2026.alphabetcloudsynth",
    instrument: "Celesta Rainbow Bridge",
    sense: "Phonics & Calm Flow",
    plate: "/plates/05-alphabet-cloud-synth.jpg",
    waveform: "celesta",
    decay: 1.15,
    description:
      "Glide across fluffy twilight letter clouds to hear soothing celesta chimes paired with warm phonetic letter sounds.",
    pads: [
      { label: "A", spoken: "A, Apple", freq: 523.25, color: "#F27D89" },
      { label: "B", spoken: "B, Bear", freq: 587.33, color: "#F2967D" },
      { label: "C", spoken: "C, Cloud", freq: 659.25, color: "#E8AE68" },
      { label: "D", spoken: "D, Duck", freq: 783.99, color: "#58B99D" },
      { label: "E", spoken: "E, Echo", freq: 880.0, color: "#7795E8" },
      { label: "F", spoken: "F, Flute", freq: 1046.5, color: "#A97CE8" },
    ],
  },
];

let audioCtx = null;
let currentGameIndex = 0;

function ensureAudio() {
  if (!audioCtx) {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    audioCtx = new AudioContextClass();
  }
  if (audioCtx.state === "suspended") {
    audioCtx.resume();
  }
  return audioCtx;
}

function playTone(game, pad) {
  const ctx = ensureAudio();
  const now = ctx.currentTime;

  const master = ctx.createGain();
  master.gain.setValueAtTime(0.001, now);
  master.gain.exponentialRampToValueAtTime(0.32, now + 0.012);
  master.gain.exponentialRampToValueAtTime(0.0008, now + game.decay);
  master.connect(ctx.destination);

  const osc1 = ctx.createOscillator();
  const osc2 = ctx.createOscillator();

  if (game.waveform === "drum") {
    osc1.type = pad.freq > 500 ? "triangle" : "sine";
    osc1.frequency.setValueAtTime(pad.freq * 1.35, now);
    osc1.frequency.exponentialRampToValueAtTime(pad.freq * 0.72, now + 0.14);
    osc2.type = "sine";
    osc2.frequency.setValueAtTime(pad.freq * 2.02, now);
  } else if (game.waveform === "celesta") {
    osc1.type = "sine";
    osc1.frequency.setValueAtTime(pad.freq, now);
    osc2.type = "triangle";
    osc2.frequency.setValueAtTime(pad.freq * 2, now);
  } else {
    osc1.type = game.waveform;
    osc1.frequency.setValueAtTime(pad.freq, now);
    osc2.type = "sine";
    osc2.frequency.setValueAtTime(pad.freq * 2, now);
  }

  const harmGain = ctx.createGain();
  harmGain.gain.setValueAtTime(0.22, now);

  osc1.connect(master);
  osc2.connect(harmGain);
  harmGain.connect(master);

  osc1.start(now);
  osc2.start(now);
  osc1.stop(now + game.decay + 0.05);
  osc2.stop(now + game.decay + 0.05);

  const voiceEnabled = document.getElementById("voice-toggle")?.checked;
  if (voiceEnabled && "speechSynthesis" in window) {
    window.speechSynthesis.cancel();
    const utter = new SpeechSynthesisUtterance(pad.spoken);
    utter.rate = 0.92;
    utter.pitch = 1.12;
    window.speechSynthesis.speak(utter);
  }
}

function renderStage(index) {
  currentGameIndex = index;
  const game = GAMES[index];

  document.querySelectorAll(".plate-tab").forEach((btn, i) => {
    btn.setAttribute("aria-selected", String(i === index));
  });

  const img = document.getElementById("stage-image");
  img.src = game.plate;
  img.alt = `${game.title} rendered musical plate`;

  document.getElementById("stage-badge").textContent = game.badge;
  document.getElementById("stage-title").textContent = game.title;
  document.getElementById("stage-desc").textContent = game.description;

  const chips = document.getElementById("stage-chips");
  chips.innerHTML = `
    <span class="meta-chip">Instrument: ${game.instrument}</span>
    <span class="meta-chip">Sense: ${game.sense}</span>
    <span class="meta-chip">iPad &amp; macOS</span>
  `;

  const grid = document.getElementById("pad-grid");
  grid.innerHTML = "";
  game.pads.forEach((pad, padIdx) => {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "music-pad";
    btn.style.background = pad.color;
    btn.innerHTML = `<span>${pad.label}</span><small>Key ${padIdx + 1}</small>`;
    btn.addEventListener("click", () => {
      playTone(game, pad);
      btn.classList.add("is-playing");
      setTimeout(() => btn.classList.remove("is-playing"), 200);
    });
    grid.appendChild(btn);
  });
}

function init() {
  const tabs = document.getElementById("plate-tabs");
  const cards = document.getElementById("games-grid");

  GAMES.forEach((game, idx) => {
    const tab = document.createElement("button");
    tab.type = "button";
    tab.role = "tab";
    tab.className = "plate-tab";
    tab.textContent = `${game.index}. ${game.title}`;
    tab.addEventListener("click", () => renderStage(idx));
    tabs.appendChild(tab);

    const card = document.createElement("article");
    card.className = "game-card";
    card.innerHTML = `
      <img src="${game.plate}" alt="${game.title} 3D musical plate" loading="lazy" />
      <div class="game-card-body">
        <span class="eyebrow">${game.badge}</span>
        <h3>${game.title}</h3>
        <p>${game.description}</p>
        <div class="game-card-footer">
          <span>${game.instrument}</span>
          <button type="button" class="card-play-btn">Try Plate ♪</button>
        </div>
      </div>
    `;
    card.querySelector(".card-play-btn").addEventListener("click", () => {
      renderStage(idx);
      document.getElementById("studio-playground").scrollIntoView({ behavior: "smooth" });
    });
    cards.appendChild(card);
  });

  window.addEventListener("keydown", (event) => {
    const num = Number(event.key);
    const game = GAMES[currentGameIndex];
    if (num >= 1 && num <= game.pads.length) {
      const pad = game.pads[num - 1];
      playTone(game, pad);
      const btn = document.querySelectorAll(".music-pad")[num - 1];
      if (btn) {
        btn.classList.add("is-playing");
        setTimeout(() => btn.classList.remove("is-playing"), 200);
      }
    }
  });

  renderStage(0);
}

init();
