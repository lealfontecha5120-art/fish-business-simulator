# Accessibility jury, Phase 22, round 1

> **Simulated.** An agent (Claude) wrote this in the role of a games accessibility expert. It did not build any of
> this work, and it did not test on a Steam Deck. The review is based on 78 screenshots at 1280×800 (`f22/capturas`:
> es/en × text at 100 % and 120 %, menus, and the Norway plant at 120 %), the code on branch `fase-22`
> (`wt22`, HEAD `44a3129`), `FASE_22.md`, D-380 to D-391, and the earlier accessibility reports
> (`docs/beta/jurado/accesibilidad.md`, `fase21/accesibilidad_ronda1.md`, `ronda2.md`).
> I ran the `fase22_acceso` test battery once: **0 failures**. To check one claim, I ran a throwaway probe on a scratch
> copy of the project. Nothing in the repository was changed.

**Measuring note.** The project's base size is 1920×1080 with `canvas_items` stretch, so at 1280×800 the whole UI is
drawn at ×0.667. "Text 100 %" is a 14.7 px font on a Deck, and "120 %" is 17.6 px. All pixel sizes below are measured
on the screenshots.

## Score

**Overall accessibility: 3.5 / 5** (up from 3 / 5 in Phase 21)

This phase closed most of what the earlier juries asked for:
- Captions are offered at the start, say what happened, and can be resized.
- The price board says its levels in words.
- You can look around with the keyboard, set running to a single press, make the crosshair bigger, change the
  brightness, and turn on a repair assist.
- "Reduce motion" now covers more effects.
- Build mode writes ✓/✗ next to the preview.

The options page is now one of the better ones for an indie sim. What keeps the score below 4 has not changed:
- Text in the 3D world at the plant is still tiny, clipped at the screen edge, or visible through the notices.
- One night-summary layout does not fit at 120 %.
- The "120 %" menu screenshots were actually taken at 100 %.

## The three goal items (aspect 10)

### Colorblind mode: **YES** (complete and tested, with three small color-only spots left)

**Evidence that it is complete**
- One toggle switches every status color through `UIStyle.good/bad` (Okabe–Ito blue and orange).
- Help texts that name colors have `_CB` versions (`UIStyle.color_key`).
- The Phase 21 gap is closed: the price board now has a "For customers" column with Fair / A bit pricey / Too pricey
  (`1_pizarra_palabras`, en/es, 100 % and 120 %, fits).
- Build mode labels the preview "✓ Fits" / "✗ Doesn't fit" (D-384).
- The plant's "Can't keep up" has a clock icon (seen in `04_enlatadora`).
- The machine's green zone carries a ✓ (seen in the same capture).
- The gold mark on the ordered fish now pulses and glows. It is clearly visible in `2_subtitulo_mira_marca`.
- A symbol fallback font (`NotoSansSymbols2-simbolos.ttf`) exists, so ✓ and ✗ no longer depend on the system font.

**Evidence that it is tested**
- `fase12_tests` has colorblind checks for the prices, the map, how-to-play, and the minigame flash.
- `fase22_acceso` has the slow-clock check with and without the option, and the price-word checks.

**Gaps**
- There is not a single screenshot in colorblind mode this round (see M5).
- Three status cues still rely on color only (L1).
- There is one palette only. A tritan user still sees blue and gold as alike, which matters for the tray marks.

### Text size: **NO** (the setting is complete, but the 120 % pass was not actually captured, and two screens fail)

**What is there**
- Text size runs from 85 to 140 %, and the Deck starts at 120 %.
- World text follows the setting (Phase 21).
- There are automated fit tests at 120 and 140 %: `fase12` `_test_menus_fit_steam_deck`, including the
  Accessibility page, and `fase13` for the plant menus.
- New fit tests this phase cover the price board and the captions question.

**Why NO**
- **The 120 % menu screenshots are 100 % screenshots** (M2). `capture_menus.gd` sets `content_scale_factor = 1.2`, but
  the next `Settings.set_value()` calls `apply_all()`, which resets it to `ui_scale` (1.0).
  - In `en_1.2/menus` and `es_1.2/menus`, 5 of 10 screens are pixel-identical to the 100 % ones and 3 more differ by
    under 80 pixels. Only `menu_principal` and `partidas` are really at 120 %.
  - `accesibilidad.png` in the 1.2 folder literally shows "Text and menu size 100%".
  - So the Accessibility page with its 5 new rows has never been looked at at 120 %. Only the automated test covers
    it.
- **The shop's night summary does not fit at 120 %** (M3, `12_resumen_oferta_finca` en/es).
  - The title is scrolled off the top, and the "Sleep" button touches the bottom edge.
  - The "Where to work tomorrow?" list shows one row.
  - In `3_resumen_tarjeta_finca` at 120 %, the zone list shows one row plus half a line ("Market hall / Busy, lots
    of…" cut).
  - The fit test covers the street-cart summary, not the shop summary with the new plant card and a season notice.
- **World text below 9 px is still there at 120 %** (H1).
  - "Line 2: Pickled herring · $2,400" has a cap height of about 6 px (`01_llegada`).
  - The station names and status signs further down the line measure 5–7 px (`02`, `03`, `08`).

### Captions: **YES** (complete, tested and shown, with one first-run bug to fix)

**Evidence that it is complete**
- The game offers captions the first time you go to play (`subtitulos_pregunta`, en/es).
  - Focus starts on "No, thanks", and B or Esc means no. That is a safe default, and it fits.
- Captions say what is happening: "[Phone ringing: a delivery order]", restaurant, wedding, influencer, and the ship
  horn.
  - Every sound that warns of something has a caption: phone, thief whistle, upset customer, fine, fanfare, ship.
  - There is no speech to caption.
- Caption size goes from 100 to 150 % and multiplies with text size. At 120 % text and 125 % captions, the caption
  font is about 22 px on the Deck (`2_subtitulo_mira_marca`).
- The caption background is 92 % opaque, giving 17.6:1 text contrast, so captions read fine over the street.
- Captions stay on screen for at least 3.5 s, or 1.5 s plus the time to read them at 14 characters per second. The
  "Message duration" setting stretches this.
- Captions are kept in the recent-notices list in the pause menu.

**Evidence that it is tested**
- 19 checks in `fase22_acceso`, all passing: the offer, its focus, Esc, that it fits at 120 % in both languages, the
  per-call keys, duration, size, background, and history.

**Bug (M1)**
- `autoload/settings.gd:410` sets `values["subtitles_asked"] = true` unconditionally whenever a settings file exists.
- On first launch, auto-quality (or any option change) writes that file from the main menu.
- So a new player who launches, looks around, and quits before pressing Play is never offered captions.

**Missing (low)**
- Captions do not say where a sound came from (thief whistle: which side?).

## What the rest of the phase delivered (verified)

- **Motor**
  - Keyboard look on I / J / K / L: these keys can be rebound, nothing else uses them, and they are listed in Key
    bindings.
  - "Run: press once" is tested with real behavior: it toggles, stops when you stop moving, and the default is
    unchanged.
  - "Hold to work" is still available.
  - Repair assist halves the needle speed and makes the zone 1.6× wider, capped at half the bar. Misses no longer
    count, so mashing the button finishes the job.
  - Repair assist window per pass, electrical job (0.25 / 0.55 = time in zone): about 0.45 s, against about 0.15 s
    without assist.
- **Vision**
  - Crosshair size goes from 100 to 200 %, with a darker border. The probe confirmed the setting does apply; it looks
    small only because the whole UI is drawn at ×0.667 on a Deck.
  - Brightness goes from 80 to 160 % and applies to 3D only.
  - The gold mark is much easier to see.
  - The pulse and the particles calm down with "Reduce motion".
- **Cognition**
  - The price board states each threshold ("up to 15 % more").
  - "Words from Colombia" glossary in How to play.
  - Key bindings now say the controller is remapped in Steam and list the fixed build-mode keys.
- **Hearing**: covered above.

## Issues

| # | Severity | Where | What | Concrete fix |
|---|---|---|---|---|
| H1 | **High** | Plant at 120 %: `finca/01_llegada`, `02_galpon`, `03_linea_andando`, `08_finca_desde_afuera` (en/es); es `02` | 3D text in act 2 is still under 9 px or clipped. "Line 2: Pickled herring · $2,400" is about 6 px cap height on a translucent red block. "Canning machine / Can't keep up" and the other station names further down the line are 5–7 px, and the overview (`08`) is illegible. "ecepción y pesaje" is cut at the left edge (es `02`). The P-70 test checks that the status sign and clock exist, not that they can be read. This is Phase 21 A2/B2, still open. | Put a "Line status" list in the HUD or the office ("Line 1 · Canning machine: can't keep up 🕓"), so the bottleneck does not depend on far-away 3D text. Give status signs the hint size, with a minimum on-screen height of 10 px. Measure the plant views in `tests/medir_texto.tscn`. Clamp clipped labels 16 px inside the screen edge. |
| M1 | Medium | `autoload/settings.gd:410` (`load_settings`) | The captions offer is lost for any new player whose settings file was saved before they first pressed Play (auto-quality writes it on the first main-menu visit). The intent was "do not ask players who already had settings", but the line runs on every load. | Replace it with `if not cfg.has_section_key(SECTION, "subtitles_asked"): values["subtitles_asked"] = true`. Add a test: save with `subtitles_asked = false`, reload, and check it is still false. |
| M2 | Medium | `tests/capture_menus.gd` (lines 12–14, then `Settings.set_value`); `*_1.2/menus/*` | The "120 %" menu captures are at 100 %. `content_scale_factor` is overwritten by `apply_all()` on the first `set_value`. 8 of 10 menus (Accessibility, Options, Key bindings, Advanced graphics, Ledger, How to play, Credits, captions offer) were never looked at at 120 %. | Run `capture_menus` with `captura_interfaz=1.2` (so `use_tool_defaults` sets `ui_scale`), or set `Settings.values["ui_scale"]` instead of the root factor. Re-capture, and add a check in the tool that fails if `content_scale_factor != requested`. |
| M3 | Medium | Night summary: `finca/12_resumen_oferta_finca` (en/es), `3_resumen_tarjeta_finca` 120 % (en/es); `ui/day_summary.gd` | At 120 % the shop's summary is taller than the screen: the title is scrolled off and the button touches the bottom. The "Where to work tomorrow?" list shrinks to one visible row, with half-cut text. Meanwhile the left column has about 250 px of empty space under the totals. | Move "Where to work tomorrow?" (or the plant card) into the empty left column, or replace the zone list with a single "Choose where to work (Tab: map)" button. Add "shop + plant card + season notice" to `_test_menus_fit_steam_deck`. |
| M4 | Medium | `finca/04_enlatadora` (en/es); HUD toast card (`CARD_COLOR` alpha 0.8) | 3D signs ("Canning machine", "Enlatadora") show through the semi-transparent top notice and run under the objective card: two layers of text at once. This is Phase 21 A7, still open in act 2 (the declutter only checks bubble-size text). | Make notice cards at least 0.95 opaque (captions already use 0.92), or add the HUD card rectangles as blockers for sign-size 3D text and hide signs that fall under them. |
| M5 | Medium | `f22/capturas` (whole set) | The goal says "colorblind mode … tested", but there is no screenshot with colorblind mode on, none with a controller, and none of repair assist, build-mode ✓/✗, brightness or reduce motion. A jury cannot see these. | Add one colorblind run (price board, build-mode preview, plant status, map, ledger, wholesaler), one controller/Deck run, the minigame with assist, and a night scene at brightness 80 / 160 %, in both languages at 120 %. |
| L1 | Low | `menus/cuentas` (D8), `finca/10_menu_oficina` (×1), plant tray marks (`plant_line_view.gd:51`), all toggles | Color-only cues remain. The loss day in the ledger is a 2 px red line with no value. The chosen game speed ×1 is shown only by a teal fill. First-grade and trophy tray marks are blue vs gold, which tritanopia confuses. An off toggle's track is 1.28:1 against its row, with no On/Off word (Phase 21 A11, A14, A15, A19). | Draw negative bars below the axis with their amount. Use "✓ ×1". Give each tray mark its own shape (★ trophy, ● first grade). Write "On/Off" next to each toggle and give its track a light outline (3:1 or more). |
| L2 | Low | Price board (`PRICES_HELP` + `PRICES_LEVELS`) | The levels are stated twice in different words: "Yellow: a bit expensive" and "A bit pricey"; in Spanish "no lo pagarán" and "no lo pagan". That is extra reading. | Merge them into one line: "Fair (green): up to the local price · A bit pricey (yellow): up to 15 % more · Too pricey (red): many won't pay". Keep the `_CB` version. |
| L3 | Low | Key bindings (`cambiar_teclas`), `ControlsPanel.build_keys_text()` | The build-mode line repeats "(build mode)" 8 times after the heading "Build mode (fixed keys):". Previous item and Next item are both shown as "Period" (the comma key is mislabeled in this capture). "Period", "PageUp", "PageDown" and "Kp Enter" are untranslated in Spanish. Even at 100 % the Reset/Back buttons sit below the fold. | Strip the "(build mode)" suffix in this line. Show "," "." "Pg Up/Pg Dn" and add `KEYNAME_*` translations. Check `keyboard_get_label_from_physical(KEY_COMMA)`. Move the build-key text into a collapsible row so the buttons stay visible. |
| L4 | Low | Options ("Controller sensitivity"), HUD controls help | Keyboard look speed uses the controller sensitivity slider, which keyboard-only players will not think to try. The on-screen help (WASD / Shift / Space…) does not mention I/J/K/L. | Rename it "Look speed (controller and keys)" or add a separate slider. Add "IJKL: look" to the keyboard help line. |
| L5 | Low | `ui/hud.gd` `Crosshair`, `2_subtitulo_mira_marca` | Because of the ×0.667 UI scale on a Deck, the crosshair at 175 % measures 12 px across (16 px at 120 % text), and at 200 % about 15 px. There is no color or shape choice. On white snow (`08`) it is a small dark ring. | Extend the range to 300 %. Add a color choice (white / yellow / cyan) and a "ring always" style. |
| L6 | Low | Accessibility page | "Message duration" still reads "100 %" with the knob at the far left (Phase 21 A12). | Show "×1.0 … ×2.0" or Normal / Long / Very long. |
| L7 | Low | Spanish: `3_resumen` ("0.0 kg vendidos", "Reputación: 2.5 → 2.5 de 5"), `09_menu_tablero` ("2.5× → 3.0×"), `10_menu_oficina` ("1.0×") | Decimal points sit next to "$2,00" decimal commas, which makes numbers harder to read (Phase 21 B7). | Use one locale number formatter for all numbers. |
| L8 | Low | `3_resumen_tarjeta_finca` (en/es, 100 %) | The plant card's gold border is the same gold as the focus ring (the "Sleep" button). Two gold frames on screen bring back the "which one is focused?" ambiguity of P-42. | Mark the card with a left accent bar or a dashed or thinner border in another tone. Keep solid 3 px gold for focus only. |
| L9 | Low | `como_jugar_palabras` (en/es) | The glossary is a run-on paragraph, which is hard to scan for people with dyslexia or reading in a second language. | One term per line: **Ñapa**: a little extra for free. |
| L10 | Low | `finca/09_menu_tablero` (en/es) | The scroll list starts with half a row ("Gutting" / "Eviscerado" cut at the top), as in Phase 21 A15. | Snap scroll to whole rows, or add top and bottom fade with "▲ more" / "▼ more". |
| L11 | Low | Captions (`autoload/audio.gd`) | A caption does not say where the sound came from: "[Whistle: a thief!]" does not tell a deaf player which side to look. | Add ◀ / ▶ from the sound's position relative to the camera, for world sounds (whistle, upset customer). |
| L12 | Low | `ui/timing_minigame.gd` | Even with assist, the repairs are still a timing task: you must press while the needle is in the zone, though mashing works. A one-switch or very slow user may still struggle, and the task blocks opening the shop. | With assist on, also accept "hold to fill" (3 s) or auto-complete after N attempts. |

**Count:** 1 high, 5 medium, 12 low.

## Nothing cut or overlapping at 1280×800 with text at 120 %?

**No.** These break it:
- `finca/01`, `02`, `03` and `08`: 3D text that is too small, or clipped at the edge.
- `finca/04`: a 3D sign through and under the HUD cards.
- `finca/12` and `13` (behind the modal): the summary is taller than the screen.
- `3_resumen_tarjeta_finca` at 120 %: the zone list is cut.
- `finca/09`: half a row at the top of the list.

These pass cleanly at 120 %: `1_pizarra_palabras`, `2_subtitulo_mira_marca`, `finca/05`, `06`, `07`, `10`, `11`, `13`
(the modal itself), `menu_principal` and `partidas`. The other menus could not be judged at 120 %, because their
screenshots are at 100 % (M2).
