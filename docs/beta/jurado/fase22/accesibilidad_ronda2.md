# Accessibility jury, Phase 22, round 2

> **Simulated.** An agent (Claude) wrote this in the role of a games accessibility expert. It did not build any of
> this work, and it did not test on a Steam Deck. The review covers:
> - all 28 new screenshots in `f22/capturas2/{en_1.2,es_1.2}` (1280×800, text at 120 %, including `menus/`);
> - the diff `44a3129..7fddb47` on `fase-22` (`settings.gd`, `day_summary.gd`, `hud.gd`, `plant_board_menu.gd`,
>   `capture_menus.gd`, `capturar_fase22.gd`, `fase22_acceso_tests.gd`) and D-395.
>
> I ran the `fase22_acceso` battery once: **1715 OK, 0 failures**. That count includes the 4 new checks. Nothing in
> the repository was changed.

## Score

**Overall accessibility: 4 / 5** (round 1: 3.5)

All four medium fixes from round 1 that could be verified are real and covered by tests:
- M1, the captions offer: fixed and tested.
- M2, the 120 % menu captures: fixed and verified.
- M3, the night summary at 120 %: fixed and tested.
- M4, the HUD cards: fixed in code and visible in the screenshots.

The menus now really are at 120 %, and none of them has anything cut or overlapping. Two things keep the score below
4.5:
- The 3D text at the plant is still small, though the bottleneck is now also named in UI text.
- Two screens from round 1 were not captured again: the plant views, and the shop's night summary with a season
  notice.

## Status of the round 1 issues

| # | Status | Evidence |
|---|---|---|
| M1 captions offer lost | **Fixed** | `settings.gd:410–413` now marks captions as offered only when the key is missing from the file and the player has already answered the session-log question. The new test (`_test_subtitles_offer_on_load`, two cases) passes. Files written by this version keep the saved value. |
| M2 "120 %" menus were 100 % | **Fixed** | `capture_menus.gd` now sets `ui_scale` through `Settings.set_value`. `menus/accesibilidad.png` shows "Text and menu size 120%", and every menu is visibly larger than in round 1. |
| M3 night summary at 120 % | **Fixed for the street summary; the shop case was not shown** | The plant card now sits under the totals in the left column (`3_resumen_tarjeta_finca` en/es). The title and "Sleep and start the next day" are fully visible, and the zone list shows two places instead of one. The new test `_test_finca_summary_fits` fails with the old layout and passes now. The round 1 failing screen (`finca/12`: shop summary plus the Bucaramanga Fair notice) was neither captured again nor tested (see M-B). |
| M4 3D signs through the HUD cards | **Fixed in code, not shown at the plant** | `CARD_COLOR` alpha is now 0.95. In `2_subtitulo_mira_marca` the objective and status cards are solid. The plant views (`finca/04`) were not captured again. |
| H1 small or clipped 3D text at the plant | **Partly fixed → now medium** | The line board now writes "· Can't keep up" next to the slow station, and the new test checks it. The HUD objective already named that station. So the bottleneck no longer depends on 5–7 px 3D text, but that text itself is unchanged, and so are the edge clipping and the 6 px "Line 2" sign (see M-A). |
| M5 no colorblind or controller screenshots | **Partly fixed → now low** | `1b_pizarra_daltonismo` (en/es) shows the colorblind price board. Still missing: build mode, plant status, the ledger and the map in colorblind mode, and any controller or Deck screenshot. |
| L1–L12 | Unchanged | Ledger loss bar, ×1 chosen only by color, tray marks, faint off toggles, "Message duration 100 %", Spanish decimals, the plant card's gold border matching the focus ring, and the rest. |

## The three goal items

### Colorblind mode: **YES** (complete and tested, now also shown)

- `1b_pizarra_daltonismo` (en/es, 120 %) shows "Fair", "A bit pricey" and "Too pricey" in blue, yellow and orange, and
  the help line says "Blue / Yellow / Orange".
- Measured contrast against the panel:

  | Label | Contrast |
  |---|---|
  | Fair (blue) | about 6.7:1 |
  | A bit pricey (yellow) | about 8.4:1 |
  | Too pricey (orange) | about 5.8:1 |

  All three are readable. Yellow and orange differ only about 1.5:1 in brightness, but the words now carry the meaning,
  so this is fine.
- Automated tests from Phase 12 and Phase 22 pass.
- Remaining color-only spots are all low: the ledger loss bar, the chosen game speed ×1, and the tray marks.

### Text size: **YES** (the setting is complete; menus and summary are tested and shown at 120 %)

All 10 menus were checked in both languages at a real 120 %, 20 screenshots in all:
- **Fit with nothing cut:** main menu, saves, options, Accessibility, Advanced graphics, captions offer.
- **Scroll as designed:** Key bindings, How to play, Credits, Ledger (no clipped glyphs, and focus scrolls).
- **Overlaps:** none.
- **Summary at 120 %:** it fits, and it has a test that fails with the old layout.
- **Price board and captions offer:** fit, also covered by tests.

Caveats:
- 3D world text at the plant is still under 9 px in places (M-A). It is not part of the UI setting, and its
  information is now also in UI text.
- The worst-case summary (shop plus season notice) has not been shown (M-B).

### Captions: **YES** (complete and tested; the round 1 bug is fixed)

- The offer appears at 120 % in both languages (`subtitulos_pregunta`), with focus on "No, thanks".
- The captions themselves are unchanged (`2_subtitulo_mira_marca`: "[Phone ringing: a delivery order]" on a solid
  card).
- M1 is fixed and tested.
- Remaining (low): captions do not say which side a sound came from.

## Remaining high and medium issues

There are no high issues.

| # | Severity | Where | What | Concrete fix |
|---|---|---|---|---|
| M-A | Medium | Plant at 120 % (round 1 `finca/01`, `02`, `03`, `08`; not captured again) | The 3D text is unchanged: "Line 2: Pickled herring · $2,400" about 6 px cap height; station names and status 5–7 px further down the line; "ecepción y pesaje" cut at the left edge. The status now also appears in UI text, so this is no longer high, but it still breaks "nothing cut" in act 2. | Clamp 3D labels at least 16 px inside the screen edge. Give the "Line 2" door sign the hint size. Run `medir_texto` on two plant views. Capture `finca/01`–`08` again to show M4 at the plant. |
| M-B | Medium | Night summary in the shop with a season notice (round 1 `finca/12_resumen_oferta_finca`) | This is the exact screen that failed in round 1. The new fit test and capture 3 use the street cart on day 1 with a short plan. The fix probably helps, since the right column lost the card's height, but it is not shown or tested. | Add the shop + plant card + Fair notice case to `_test_finca_summary_fits`, and capture it again in both languages. |

**Low (new or still open)**
- Key bindings at 120 %: the build-mode keys, the "remap the controller in Steam" note and Reset/Back are below the
  fold. The scroll bar is a 4 px line, so first-time users may not notice there is more.
- The summary's zone list still cuts its third row ("Girón…") at the bottom edge.
- The colorblind run covers only the price board.
- The round 1 low issues L1–L12 are unchanged.
