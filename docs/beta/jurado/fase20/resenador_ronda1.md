# Store page review: Fish Business Simulator ("Coming Soon" package)

Simulated jury member: demanding Steam reviewer / store-page critic. Read-only review of `wt20/`.

## Overall score: 3 / 5

The package is technically correct. Every capsule is the exact pixel size Steam asks for, the logo really is
transparent, the screenshots are 1920x1080, and both descriptions fit Steam's limits (EN 255/300, ES 234/300). The
Colombia half sells well. Screenshot 01 (queue plus sale pop) and 09 (hands scaling on the board) are good, honest
shots of the core loop with UI on screen. The weak spot is the second half of the pitch. "Seafood empire in Norway"
is in the title line, the capsules and the short description, but every Norway image looks foggy, washed out and
empty, and the HUD shows "Boxes today: 0 · $0.00". The trailer also opens on a 4-second distant establishing pan
instead of play. The text promises several features (Girón, Floridablanca, rain, inspector, weddings, haggling in
stills, 60 FPS) that no image shows or that nobody measured.

## What I checked

| Item | Result |
|---|---|
| Header 920x430 | OK (`cabecera_920x430.png`) |
| Small 462x174 | OK |
| Main 1232x706 | OK |
| Vertical 748x896 | OK |
| Page background 1438x810 | OK |
| Library capsule 600x900 | OK |
| Library hero 3840x1240 | OK, no text apart from in-world signs |
| Library logo 1280x720 | OK, RGBA, alpha 0-255, about 49 % fully transparent |
| Community icon 184x184 | OK (JPG) |
| Library header (guide reuses header) | OK, 920x430 |
| Screenshots EN/ES | 10 + 10, all 1920x1080 RGB (16:9, above 1280x720) |
| Event images (in `borradores/anuncio_steam.md`) | 1920x622 and 800x450, correct sizes |
| Every file named in `GUIA_PASO_A_PASO.md` | Exists, size matches the table |
| Trailer EN | 52.07 s, H.264 High 1920x1080 30 fps, AAC 48 kHz stereo, 3.96 Mbit/s, 25.8 MB |
| Trailer loudness (ebur128) | Integrated -16.0 LUFS, LRA 2.8 LU, true peak -1.5 dBFS |

Frames were extracted every 2 s (plus 2 fps for the first 6 s) into `f20/jurado_resenador/frames/`.

## Problems

### HIGH

1. **Act two (Norway) looks empty and lifeless, but it is half of the pitch.**
   - Files: `capturas/en/05_ocho_lineas.png`, `capturas/en/10_muelle_flota.png` (and the ES versions), and
     `trailer/trailer_en.mp4` from 0:32 to 0:45.
   - Both Norway screenshots are fogged near-white with low contrast. 05 is a far aerial view with tiny workers.
     10 is a deserted dock.
   - The HUD reads "Boxes today: 0 · $0.00" (05, and the trailer at 0:32-0:40) and "2 · $0.00" (10). The export
     house at 0:40 is a bare warehouse. The objective panel says "Work the tray at Packing and loading" on a
     top-down shot where nobody is working.
   - The capsules sell Norway with an aurora, and no screenshot shows that mood.
   - A buyer who reads "country's biggest seafood company" will feel misled.
   - Fix: re-capture from a mid-production save where boxes and income are above zero and workers and the forklift
     are moving. Turn the fog down or use the clear/aurora sky. Add one ground-level shot of a busy line, plus a full
     export house or the fish auction. Hide or match the objective panel.
2. **The trailer's first 4 seconds are not a hook.**
   - File: `trailer/trailer_en.mp4`, 0:00 to 0:04.
   - The trailer opens on a slow, distant cinematic pan over the street. The figures are tiny and nothing happens
     except the captions "Bucaramanga, Colombia" and "Start with a fish cart".
   - Real play (hands on the board, HUD) only starts with a crossfade at 4.0 s.
   - On Steam the trailer autoplays muted in the carousel, so viewers judge it in these seconds.
   - Fix: open on the hands-scaling shot (0:04) or the haggle-and-sale shot (0:08, "Would you take $2.40?" with the
     "+$2.71" pop). Cut the establishing pan to about 1.5 s, or put it after the first action beat.

### MEDIUM

3. **Screenshot order wastes the first four slots.**
   - Files: `capturas/en/02_feria.png` and `capturas/en/03_local_antes.png` sit in slots 2-3. The best action shot,
     `09_tabla.png`, is in slot 9.
   - 02 shows the player's back on an empty road, with the cart unattended in the distance and a "Trash bin" label
     clipping his head. 03 is a grey empty room.
   - Steam surfaces the first 4 screenshots on hover and in lists.
   - Suggested order: 01 queue/sale, 09 board, a re-shot Norway line, 07 build mode, 08 market hall, 03+04
     (before/after, kept adjacent), 06 or a replacement, 02, 10.
4. **Two screenshots are near-duplicates.**
   - Files: `04_local_despues.png` and `06_pescaderia.png`.
   - Both have the same assistant cutting the same red tilapia, the same chef, delivery rider and cleaner, and the
     same objective text.
   - Fix: replace 06 with a feature the page claims but never shows: a haggle prompt, the health inspector, a
     wedding or restaurant order, rain, Girón or Floridablanca, or the ledger chart.
5. **Text promises features no image shows.**
   - File: `docs/TIENDA_STEAM.md` (About and Features).
   - Not shown anywhere: "Five areas ... Girón, Floridablanca", "sun and rain" (every capture is "Sunny"), health
     inspector, weddings, influencers, tricycle, build mode "for your home", ledger with charts, fish auction, lab,
     king crab.
   - Haggling and the ñapa are in the short description and appear only in the trailer, never in a still.
   - Fix: add stills for haggling and at least one of Girón, Floridablanca or rain. Otherwise trim the feature list
     to what the media shows.
6. **System requirements quote unmeasured performance.**
   - File: `docs/TIENDA_STEAM.md`, "Additional Notes": "Medium quality at 1080p, 60 FPS" and "Low quality at 720p" on
     UHD 620.
   - The same file admits no GPU was available and the owner's measurement is "optional".
   - Fix: make `tools/medir_mi_pc.bat` mandatory before submitting for review, or drop the FPS and integrated-GPU
     claims until they are measured.
   - The minimum CPU pair is also mismatched: the i5-3550 (2012) and Ryzen 5 2500X (2018) are not equivalent. Use
     something like Ryzen 3 1200 or FX-8350.
7. **Captures show staged or stale HUD state.**
   - Files: all screenshots and the trailer.
   - The objective "Hold click on the cutting board..." appears in 02 and 08, where the player is nowhere near a
     board.
   - "Mood 40%" is frozen in every image. "Day 12 · Friday" shows $143, $215, $3,480 and $177,430 across shots,
     which reads as debug saves.
   - "F1: show the controls" sits in every corner. In 04 the world labels overlap ("Restaurant owner" over
     "Delivery rider: waiting for orders"), and in 02 a floating "Fish: 17/20 · Ice..." label hangs over the cart.
   - Fix: hide the objective panel and the F1 hint for marketing captures, or set them to match the action. Vary
     days, mood and money plausibly. Stop world labels from overlapping.
8. **The capsules lack a focal action and have small artefacts.**
   - Files: `imagenes/principal_1232x706.png`, `vertical_748x896.png`, `biblioteca_600x900.png`.
   - The main capsule has a stray, half-hidden "$21.30" pop-up behind the logo, next to "+$8.75".
   - In the vertical and library capsules the street half is hazy and low-contrast, and the vendor just stands idle
     beside the cart.
   - The logo itself reads well down to 231x87. At 120x45, "SIMULATOR" is unreadable but "FISH BUSINESS" holds.
   - Fix: re-render with one pop-up only and fog off, with the vendor mid-cut (knife or scaler raised, scales
     flying) and the fish larger in frame.
9. **The press kit cannot be sent as it is.**
   - File: `kit_prensa/index.html`.
   - Placeholders remain: `[Developer name]` (3 times), `[email]` and `[Steam link]`.
   - There is no single ZIP download of the assets. The link `../capturas/es/` points to a directory, which most
     static hosts will not list. There is no "about the developer" paragraph.
   - It states the Next Fest dates (June 14-21, 2027) as fact, while the guide says to confirm them first.
   - Some alt texts overclaim: the 10 alt mentions "a crane ... salmon pens", which are not visible in that shot.
   - Fix: fill the placeholders, add `press_kit.zip`, link the ES files one by one, add a 2-line dev bio, and mark
     the dates "planned".
10. **The About section is a wall of text.**
    - File: `docs/TIENDA_STEAM.md`.
    - Steam allows images and animated GIF/WebM in "About this game", and successful sims break each section with
      one. The vertical/horizontal clips already exist in `borradores/clips/` (tabla, clientes, antes_despues,
      planta, flota).
    - Fix: export 3-5 short looping GIFs (616 px wide, under 3 MB) and place one under each `[h2]` / bold paragraph.

### LOW

11. **The community icon does not match the logo.**
    - File: `imagenes/icono_comunidad_184x184.jpg`.
    - It is a different fish (flat orange with a $ coin) from the outlined yellow fish in the logo.
    - Fix: use the logo fish on the blue tile.
12. **The trailer master bitrate is low.**
    - File: `trailer/trailer_en.mp4`, 3.96 Mbit/s at 1080p30.
    - Steam re-encodes uploads, so give it a high-quality source: about 15-20 Mbit/s, or CRF 16-18, optionally at
      60 fps.
    - Loudness (-16 LUFS integrated, -1.5 dBTP) is fine. LRA 2.8 LU is heavily compressed but acceptable for web.
13. **Weak trailer shots.**
    - File: `trailer/trailer_en.mp4`.
    - "Seasons and festivals" (0:28) shows an unattended cart. "Grow to eight processing lines" (0:36-0:39) is the
      same washed-out aerial as screenshot 05.
    - Fix: re-shoot both together with item 1.
14. **The guide omits the client icon.**
    - File: `GUIA_PASO_A_PASO.md`.
    - It does not mention the Steam client/shortcut icon (`.ico`, plus the 32x32 client image in Steamworks →
      Community assets), which the release checklist asks for.
    - It also leaves the event images (1920x622, 800x450) to the draft announcement file only.
    - Fix: add both rows to the Paso 4 table.
15. **An odd closing line on the store text.**
    - File: `docs/TIENDA_STEAM.md`.
    - The page ends with "In-game prices are in US dollars in every language, even in Colombia." It reads like an
      internal note.
    - Fix: drop it, or move it into a short FAQ line.
16. **A Steam Deck mention is unbacked.**
    - File: `GUIA_PASO_A_PASO.md`.
    - The controller row says "(Xbox, PlayStation y Steam Deck)", while the store doc says Deck was not tested.
    - Fix: don't imply Deck verification. Leave the Deck compatibility review to Valve.

## What works

- The short description is concrete and verb-led, and an English reader gets the ñapa glossed in-line.
- Screenshots 01, 07 and 09 show real UI, real actions and readable text at thumbnail size.
- The before/after pair (03/04) uses the same camera, and the trailer's structure (Colombia, then Norway, then a
  5 s end card with "Wishlist it now") is sound.
- The press kit is self-contained, bilingual, credits its licences and invites streaming without asking.
