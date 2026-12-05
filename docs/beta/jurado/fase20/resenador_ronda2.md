# Store page review, round 2: Fish Business Simulator ("Coming Soon" package)

Simulated jury member: demanding Steam reviewer and store-page critic. This was a read-only review of `wt20/`.
All paths below are relative to `wt20/marketing/paquete_steam/` unless they start with `docs/`.

## Overall score: 4 / 5

This round fixed the biggest problems from round 1:

- **Norway now looks like a working business.** Screenshot 03 shows a staffed line inside the plant ("Boxes today:
  204 · $108,268"). Screenshot 08 is a readable aerial of all eight lines. Screenshot 09, the fleet and salmon pens
  under the aurora, is now the best image in the set.
- **The trailer opens on real play.** Frame 0 is the hands scaling a fish, with the HUD on screen.
- **The About section has GIFs.** Five loops break up the text, each 616 px wide and 2.2–2.8 MB.
- **Every asset is the exact size Steam asks for.**

I found no high-severity problems. The page sells the game honestly at the level of the short description and the
headline beats.

What keeps it from a 5:
- The long description still promises a lot that no image shows.
- The Spanish page gets GIFs with an English UI.
- Three of the ten screenshots, two of them in the hover set, show the same minute at the same cart.
- Slot 4 is the weakest image of the first four.
- The capsule art still has no action in it.

## What I measured

| Item | Result |
|---|---|
| Header 920×430, small 462×174, main 1232×706, vertical 748×896 | All exact, RGB |
| Page background 1438×810, library 600×900, hero 3840×1240 | All exact. The hero has no text |
| Library logo 1280×720 | Exact. RGBA, alpha 0–255, content bbox (87,20)–(1192,700), so there is margin on every side |
| Community icon 184×184 | Exact (JPG) |
| Event images 1920×622 and 800×450 | Exact |
| Screenshots | 10 EN + 10 ES, all 1920×1080 RGB, same order and content in both languages |
| Every file named in `GUIA_PASO_A_PASO.md` | Exists at the size its table states |
| GIFs | All 616×346: tabla 4.0 s, regateo 4.5 s, antes_despues 4.2 s, planta 4.5 s, flota 4.0 s |
| Trailer EN / ES | 50.07 s each. H.264 1920×1080 at 30 fps, video about 3.75 Mbit/s. AAC 48 kHz stereo |
| Loudness (ebur128) | EN: −16.0 LUFS integrated, LRA 3.0 LU, peak −2.3 dBFS. ES: −16.0 LUFS, LRA 2.9 LU, −2.5 dBFS. No silences or black gaps |
| Short description | EN 255/300, ES 234/300 characters |
| Tags | 16 (Steam allows 20). Cooking, Sandbox and Life Sim are gone, as requested |

Frames, contact sheets and test images are in this folder:
- `frames/en_sheet_0-6.png`, `frames/en_sheet_6-50.png` and the `es_` sheets: one frame every 0.5 s for 0–6 s, then
  one every 2 s.
- `shots/hover4.png`: the first four screenshots at hover size.
- `gifs/all.png`: GIF strips.
- `caps/small_test.png`: capsules at small sizes.

## Round-1 issues: status

| # (round 1) | Issue | Status |
|---|---|---|
| 1 | Norway empty, foggy, "Boxes today: 0" | **Fixed** in the screenshots (03, 08, 09). Partly left in the trailer (0:32–0:35) and in `planta.gif`, which still show "No worker · Boxes today: 0 · $0.00" (see M4) |
| 2 | Trailer opens on a 4 s establishing pan | **Fixed.** Play starts at 0.0 s |
| 3 | Screenshot order wastes slots 2–3 | **Mostly fixed.** Slot 4 is now the weak one, and slots 1–2 show the same scene (M2) |
| 4 | Near-duplicate screenshots | **Moved, not fixed.** 01 and 05 are now the near-duplicates (M2) |
| 5 | Text promises things no image shows | **Partly fixed.** Haggling, festivals, the market hall, staff and king crab are now visible. Rain, Girón, Floridablanca, the inspector and others are still not (M1) |
| 6 | Unmeasured FPS in the requirements | **Fixed** ("estimated", no FPS). The integrated-GPU line and the CPU mismatch remain (L5) |
| 7 | Staged or stale HUD | **Better.** Mood and days now vary. Some leftovers remain (L2) |
| 8 | Capsules have no action and a stray pop-up | **Half fixed.** The pop-up is gone, but the vendor is still idle (M3) |
| 9 | Press kit gaps | **Partly fixed.** Next Fest is marked "to be confirmed", ES files are linked one by one, and the alt texts are honest. Still no ZIP and no GIFs (L6) |
| 10 | Wall of text, no GIFs | **Fixed** |
| 11 | Community icon does not match the logo | **Not fixed** (L7) |
| 12 | Low trailer bitrate | **Not fixed** (L4) |
| 14, 16 | Guide: client icon, event images, Steam Deck | **Not fixed** (L8) |
| 15 | Odd closing line about US dollars | **Softened** in the store text. Still in the press kit (L6) |

## Problems

### HIGH

None.

### MEDIUM

**M1. The long description still promises features that no screenshot, GIF or trailer frame shows.**
- File: `docs/TIENDA_STEAM.md` (About and Features, in both languages, mirrored in `kit_prensa/index.html`).
- Checked against all 20 screenshots, the 5 GIFs and both trailers:
  - "Five areas: … **Girón, Floridablanca** …": only the neighborhood, the market hall and Norway are ever shown.
  - "sun and **rain**": every image is Sunny or Clear.
  - "the **health inspector** can show up any day": never shown.
  - "**influencers**", "a **tricycle**", "**phone orders**": never shown.
  - "build mode … for **your home**": never shown.
  - "a **ledger with charts**": never shown.
  - "the **fish auction**", "a **lab**", "a **plant manager**": never shown.
  - "**sell the company** and start over": never shown.
  - Weddings appear only as a tiny world label in EN 07.
  - The renovation verbs (clean, replace tiles, fix the pipes, paint) are never shown as actions, only as
    before/after states.
- Each promise is individually fine. Together, "Every day is different" and the Norway feature bullet read as a
  list of systems the buyer has to take on faith.
- Fix (pick one):
  - Replace the weakest screenshot (05 or 06, see M2) with a rainy day in Girón or Floridablanca that has the
    inspector or a wedding order on screen. Add a 2 s ledger-chart or auction beat to the trailer.
  - Or cut the bullets down to what the media shows. Move the rest into one line, for example "plus the fish
    auction, a lab and an ending", so it doesn't read like a promise list.

**M2. The first four screenshots are not the strongest, varied set.**
- Files: `capturas/en|es/01_fila_y_venta.png`, `02_tabla.png`, `04_modo_construir.png`, `05_regateo.png`.
- Slots 1 and 2 show the same moment: Day 12 Friday, 08:03 and 08:06, the same cart and the same customers.
  Screenshot 05 is the same camera on the same queue at 08:20. So 3 of the 10 images are one scene, and the hover
  carousel spends half its slots on it. At hover size (`shots/hover4.png`), 01 and 02 both read as "orange umbrella,
  cart, fish".
- Slot 4, build mode, is the weakest image of the four:
  - A paragraph of control hints covers the top third, including "X: sell (80%; just bought: full price) · Z: undo
    · WASD…".
  - A checklist panel and a tab bar cover the rest.
  - The room holds one case, a brown box and a green ghost.
  - At 306 px wide it reads as a menu screen.
- The best image in the set, 09 (aurora, fleet, salmon pens, HUD with 204 boxes), is in slot 9.
- Fix:
  - Reorder to 01 (sale), 02 (hands on the board), 09 (aurora fleet), 03 (Norway line), then 10 (market hall,
    third person), 06/07 (before/after), 04 (build), 08.
  - Re-shoot 04 with the hint panel collapsed and a half-furnished shop: two cases, the register, a placement
    ghost.
  - Re-shoot 05 at a different place (the market hall stall) or merge the haggle bubble into 01.
  - Update the guide sentence in Paso 4 ("las cuatro primeras son…") to match.

**M3. The capsule key art still has no action.**
- Files: `imagenes/principal_1232x706.png`, `cabecera_920x430.png`, `vertical_748x896.png`,
  `biblioteca_600x900.png`.
- The logo is excellent and reads down to 231×87. "FISH BUSINESS" holds at 120×45.
- The scene under it shows the vendor standing a metre from his cart, arms at his sides, looking at nothing. The
  fish is a small red blob on the board.
- In the vertical and library capsules, the street's upper third is washed out by haze. The Norway band at the
  bottom is cropped below the aurora, so at 150×225 it becomes a dark smear with boats. That is the half of the
  pitch that sells, and it is the least readable part of the capsule.
- Fix:
  - Re-pose the vendor at the board, mid-stroke (scaler raised, scales flying), with the customer handing over
    money and the "+$8.75" pop between them.
  - Turn the street haze down.
  - In the vertical and library crops, move the diagonal split up and keep the aurora in the Norway band.

**M4. The GIFs are shared by both language pages, so each page shows the other language.**
- Files: `gifs/*.gif`, and both `[img]{STEAM_APP_IMAGE}/extras/…` blocks in `docs/TIENDA_STEAM.md`.
- `tabla.gif`, `regateo.gif` and `planta.gif` have an English HUD ("Hold click on the cutting board…", "A customer
  wants a discount: E accepts…", "Receiving and weighing", "No worker"). The Spanish page, for the home market,
  shows them.
- `flota.gif` shows the dock sign "La flota y la acuicultura" on the English page. In the EN screenshot 08 the same
  sign reads "The Fleet and Fish Farm", so this is a localized label captured in Spanish, not a painted street sign.
  The EN trailer has the same Spanish sign at 0:42.
- `planta.gif` (and the trailer at 0:32–0:35) also shows "Day 12 · Friday", "$1850", "Mood 40%", "No worker",
  "Boxes today: 0 · $0.00" and "F1: show the controls". "Day 12 · Friday" is the same date as the Colombia shots,
  which gives away the test save. The GIF's last frames do cut to the busy aerial view.
- Fix:
  - Export `_es` versions of tabla, regateo and planta, and an `_en` flota, and reference them per language in
    `docs/TIENDA_STEAM.md`. Steam keeps a separate About text per language, so this costs nothing.
  - Re-cut the EN trailer's 0:42 shot from the English build.

### LOW

**L1. The opening 4 s of the trailer is one static shot of a progress bar.**
- File: `trailer/trailer_en.mp4` and `trailer_es.mp4`, 0:00–0:04.
- It is real play and it passes the hook test. But the camera never moves, and the only change is "Scaling 10% →
  98%", with "Gutting 13%" at 4.0 s.
- Fix: scale for about 1.5 s, hard-cut to the knife (gut or fillet) for about 1 s, then to the "+$2.61" sale pop,
  all before 3.5 s.

**L2. Smaller capture artefacts.**
- The white centre-reticle dot appears in every screenshot. In 10 (third person) it sits on the player's face.
- EN 07 has overlapping world labels ("Wedding planner" under "Delivery rider: waiting for orders") and a
  half-hidden "Assistant: preparing…" label.
- In 01, two green-shirt customers stand inside each other at the right edge.
- In 06 and 07, a big brown counter fills the bottom-right quarter of the frame.
- The "after" shop in 07 is sparse (one case, Mood 40 %) and sells the renovation worse than `antes_despues.gif`.
- In 03 and 08, "The farm" is the location shown inside the processing plant.
- Money drops from $303k on day 46 to $279k on day 89.
- Fix: hide the reticle for marketing captures, use the GIF's camera and dressing for 07, frame 06/07 without the
  counter, and fix the label overlap.

**L3. The renovation GIF crossfades through ghosted, half-transparent people.**
- File: `gifs/antes_despues.gif`.
- Fix: use a hard cut or a wipe.

**L4. The trailer master bitrate is still low.**
- File: `trailer/*.mp4`, video about 3.75 Mbit/s at 1080p30.
- Steam re-encodes uploads, so give it a 15–20 Mbit/s (or CRF 16–18) master.
- Loudness (−16 LUFS, peak −2.3 dBFS) is fine.

**L5. The system requirements still contain guesses.**
- File: `docs/TIENDA_STEAM.md`.
- "With integrated graphics, Low quality at 720p" is unmeasured.
- The minimum CPU pair (i5-3550 from 2012 and Ryzen 5 2500X from 2018) is not equivalent.
- The "DirectX / API" field lists three APIs. Steam's DirectX field expects a version.
- Fix: drop the integrated-graphics sentence until `tools/medir_mi_pc.bat` has been run, pair the i5-3550 with a
  Ryzen 3 1200 or FX-8350, and put "Version 12" (or leave it blank) with the API list in Notes.

**L6. Press kit leftovers.**
- File: `kit_prensa/index.html`.
- There is no single `press_kit.zip`.
- The five GIFs, which press reuse the most, are not offered.
- There is no two-line developer bio.
- It still ends both language sections with "including in Colombia / también en Colombia".
- The placeholders are accepted.

**L7. The community icon does not match the logo.**
- File: `imagenes/icono_comunidad_184x184.jpg`.
- It is a flat orange fish with a $ coin. The logo is the outlined yellow fish.
- Fix: use the logo fish on the blue tile.

**L8. Guide gaps.**
- File: `GUIA_PASO_A_PASO.md`.
- The controller row still says "(Xbox, PlayStation y Steam Deck)", which implies Deck verification.
- The event images (1920×622, 800×450) are only in `borradores/anuncio_steam.md`.
- The client icon (`.ico` and the 32×32 client image, needed before release, not for Coming Soon) is not
  mentioned.
- Fix: add those rows to Paso 4 and drop "y Steam Deck".

**L9. The store text still ends on "[i]In-game prices are shown in US dollars in every language.[/i]"**
- File: `docs/TIENDA_STEAM.md`.
- It is useful, but it reads like a footnote after the feature list.
- Fix: move it into the Features list as "Prices in US dollars in every language", or drop it.

## What works

- The short description is concrete, verb-led and honest. Everything in it (cart, scaling, haggle, shop, Norway
  plant) has an image.
- 02 (hands scaling, "Hold · Scaling 69%") and 09 (aurora fleet) are store-grade shots.
- 01 has the queue, a world-label order, the "+$2.61" pop and the full HUD, so it explains the loop in one frame.
- The trailer's beat order works: prep, haggle and sale, Colombia, market hall, renovation, build, staff,
  festivals, ocean, line, eight lines, export, fleet, aurora, then a 5 s end card with "Wishlist it now".
- The ES trailer is fully localized.
- The Norway re-shoots answer round 1's main complaint.
- The GIF placement under each bold paragraph is exactly what the page needed.
