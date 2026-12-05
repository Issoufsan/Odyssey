# Blip 00: Free Dialogue Voices Sampler

**32 dialogue sounds, free. 16 speakers, four from each of the four Blip casts, 2 cues each: a demo cut of the series.**

Free to download and use in commercial games. No credit required. The full terms are in `LICENSE.txt`.

---

## What this is

The beeps, ticks and chirps a text box plays as a line of dialogue types out. The Blip series is four paid casts of
thirteen speakers each, 8 cues per speaker. This free demo cut lets you hear 16 of those speakers in your own
game: each one's first tick take (`_blip_01`) and its rising question (`_question`). That is 8 of the
104 sounds in each paid pack (7.7%).

What the paid packs add for every speaker: `_blip_02`, `_blip_03`, `_soft`, `_loud`, `_exclaim` and `_advance`, i.e. the two further tick takes
that stop a repeated glyph repeating a file, the soft and raised versions, the emphatic hit and the page-turn cue, plus
nine more speakers per cast. Each paid page also carries a larger free demo: the same four speakers with every cue.

Every file here is the same file as the one with the same name in the paid pack it comes from, byte for byte, at the
same sample rate, length and loudness. Nothing is watermarked, shortened or lowered in quality. `sampler_proof.json`
lists the sha256 of every file and the pack it came from.

| pack | speakers in this download | the full pack | page |
| --- | --- | --- | --- |
| Blip 01 | Narrator, Knight, Youth, Automaton | 13 speakers, 104 sounds | https://csaf.itch.io/blip-dialogue-voices |
| Blip 02 | Giant, Envoy, Imp, Fae | 13 speakers, 104 sounds | https://csaf.itch.io/blip-02-dialogue-voices |
| Blip 03 | Principal, Classmate, Rival, Cat | 13 speakers, 104 sounds | https://csaf.itch.io/blip-03-dialogue-voices |
| Blip 04 | Peddler, Blacksmith, Innkeeper, Mail Carrier | 13 speakers, 104 sounds | https://csaf.itch.io/blip-04-dialogue-voices |

The four full packs hold 52 speakers and 416 sounds between them. This download is 16 speakers and 32 sounds.

## The sixteen speakers

| voice | from | synthesis method | brightness | length |
| --- | --- | --- | --- | --- |
| **Narrator** | Blip 01 | `neutral-soft-wide` | 375 Hz | 52 ms |
| **Knight** | Blip 01 | `square-with-body` | 628 Hz | 62 ms |
| **Youth** | Blip 01 | `triangle-soft` | 1094 Hz | 48 ms |
| **Automaton** | Blip 01 | `bitcrushed-square` | 5012 Hz | 42 ms |
| **Giant** | Blip 02 | `subharmonic-slow-swell` | 152 Hz | 130 ms |
| **Envoy** | Blip 02 | `inharmonic-additive` | 1038 Hz | 146 ms |
| **Imp** | Blip 02 | `chirp-drop` | 2479 Hz | 34 ms |
| **Fae** | Blip 02 | `ring-mod-sparkle` | 6180 Hz | 30 ms |
| **Principal** | Blip 03 | `drawbar-organ` | 138 Hz | 196 ms |
| **Classmate** | Blip 03 | `phase-distortion` | 746 Hz | 41 ms |
| **Rival** | Blip 03 | `filter-env-pluck` | 2490 Hz | 70 ms |
| **Cat** | Blip 03 | `pitch-arch-meow` | 5886 Hz | 90 ms |
| **Peddler** | Blip 04 | `fm-brass-envelope` | 383 Hz | 175 ms |
| **Blacksmith** | Blip 04 | `struck-anvil-modal` | 595 Hz | 133 ms |
| **Innkeeper** | Blip 04 | `notch-saw-hum` | 1020 Hz | 229 ms |
| **Mail Carrier** | Blip 04 | `narrow-pulse-oboe` | 3602 Hz | 134 ms |

Brightness and length are measured on that voice's `_blip_01`, off the file in this folder. Each voice is a different
synthesis method rather than the same sound at a different pitch.

**Sixteen voices, no collisions.** All **120 pairs** of speakers in this download are separated by at
least 12% in brightness or 25% in length, and together they span
**44.78x** in brightness. 0 pairs fail. The same check over all
52 voices of the four full casts, 1326 pairs, separates 1326 of them; that
proof ships inside Blip 04 as `series_proof.json`.

## The 2 cues in this download, and the 8 in every paid pack

In this download, for every speaker:

- **`blip_01`** — tick for one glyph, take 1
- **`question`** — rising inflection, for a line ending in ?

In every paid pack, for every speaker, the same two plus:

- **`blip_02`** — tick for one glyph, take 2
- **`blip_03`** — tick for one glyph, take 3
- **`soft`** — the same voice lowered, for asides and whispers
- **`loud`** — the same voice raised, for shouting and emphasis
- **`exclaim`** — emphatic hit, for a line ending in !
- **`advance`** — page turn / next line, in this voice

The filenames are `<voice>_<cue>`, the same in all four paid packs, so a dialogue system wired for these sixteen
speakers takes any other Blip voice by changing the speaker id and nothing else, and takes the full cue set the day you
add a paid pack without renaming a file.

## Using it

Play `_blip_01` per glyph and switch to `_question` on the last glyph of a line that ends in a question mark. With a
paid pack, play a random one of the three `_blip_01/02/03` per glyph, add `_exclaim` for a line ending in an
exclamation mark, `_soft` for an aside, `_loud` for a raised voice and `_advance` on the page turn.

**Cadence.** Some voices are slow speakers by design (Principal, Peddler and Innkeeper), measuring 150 ms or more per tick. They suit
firing once per word, or every third or fourth glyph, rather than on every character. The quick voices (Narrator, Classmate, Youth, Imp, Automaton and Fae)
suit every character.

**Gain.** Every file is normalised to the same loudness target and the inner 80% of the download sits inside
**0.75 dB**, so switching speaker never changes how loud the text box is.

**Takes.** This cut ships one tick take per speaker (take 1 of 3; the gate counts 16 declared take sets, each of one
file here). The other two takes, which stop a repeated glyph repeating a file, are in the paid packs. `MANIFEST.md`
lists every file.

**Engines.** Every file is a plain one-shot `.ogg` and `.wav`; nothing loops and no file carries loop points. In
**Godot 4**, import the `ogg` folder with the default settings (Loop stays off). In **Unity**, **GameMaker**,
**RPG Maker MV / MZ** (`audio/se`) and the web, use the `ogg` files as ordinary sound effects; in **Unreal**, **FMOD**
or **Wwise** use the `wav` files.

## How it was made

Everything is synthesised from code: no recordings, no third-party samples, no library clips. The synthesis is
deterministic, so the same code run twice produces identical audio. There is no upstream rights holder behind these
sounds and no third party who could content-ID claim them against your project.

**AI disclosure, stated truthfully:** the code that generates these sounds was written with AI assistance. The sounds
themselves are self-contained procedural synthesis (oscillators, filters, delay lines and envelopes evaluated in code)
and no generative audio model was used at any point. The cover art and store graphics are AI-generated.

## Honest limits

- These are **synthesised character voices in the blip tradition**, not recorded speech and not a vocal synthesiser.
  They say *someone is talking*; they do not say words.
- The measurements in `pack_proof.json` (297 checks) are **signal** measurements: no clipping, no silence, edges
  trimmed, one loudness band, and the separations above. They are not a judgement that the voices sound good. That is
  what this free download is for: listen to them in your game.
- This is a demo cut, not a cast you can ship a whole game on: one tick take and one question per speaker, no soft,
  loud, exclaim or advance cue.

---

*Blip 00: Free Dialogue Voices Sampler* · Core Systems Asset Factory
