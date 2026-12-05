> SIMULATED jury review (written by an AI agent playing a native US-English game localizer; not a real person).

# Jury 22, round 2: in-game English (localizer)

Checked: commit `fc9b312` on `fase-22` (wt22): `translations/textos.csv`, `ui/hud.gd`, `docs/GLOSARIO_INGLES.md`. For
each fix I looked at the code that fills its placeholders (`ui/day_summary.gd`, `autoload/game_state.gd`,
`autoload/settings.gd` `key_text`/`adapt_hold_text`, `ui/controls_panel.gd`, `ui/plant_office_menu.gd`,
`world/tycoon/plant_site.gd`, `data/zones/*.tres`). Then I re-scanned the whole English column for leftover
terms, missing periods and new problems.

## 1. Score: **4.5 / 5** (5 / 5 once M1 below is fixed)

All 18 round-1 fixes read well with real values. Only one medium is left; it was low in round 1, but the same
check shows it now sits in the top-right goal text. No high issues.

**Counts: 0 high, 1 medium, 34 low** (32 lows left over from round 1, which was not asked to change, plus 2 new small
ones).

## 2. Round-1 fixes in context

| Round 1 | Key | How it reads now (real values) | Verdict |
|---|---|---|---|
| H1 | `SUMMARY_REP_FALLING` | "Market hall: your reputation has dropped three days in a row. La Esperanza is quieter: …" · "Girón (old town): …" · "Floridablanca (shopping district): …". `rep_falling_away_from_barrio()` only counts Colombian zones other than La Esperanza, so the Norway name never appears here. | OK |
| H2 | `OPT_ACCESS_NOTE` | "Colors are never the only signal: every status also has an icon, a number or text. Captions write out sounds…" | OK |
| M1 | `GOAL_NEXT_ZONE_REP` | "Next goal: reach 3.5 reputation (unlocks: Market hall)" · "(unlocks: Girón (old town))". Nested parentheses, but readable. **Norway** (4.8): "(unlocks: Norway: Bergvik harbor)". See new M1. | OK, except Norway |
| M2 | `SEASON_SOON` | "Bucaramanga Fair: coming in 3 days. Stock up on fish and cash." · "Holy Week: …" · "Payday: …" · "Cod season (skrei): …" | OK |
| M3 | captions | "Sound captions" · "Caption size" · "Captions" · "Yes, show captions"; no "subtitle" is left in the English column. | OK |
| M4 | `ACTION_CAMERA_LEFT/RIGHT` | "Turn camera left: Q · Turn camera right: E" in "Build mode (fixed keys): …". These two are now distinct (see L-new-1). | OK |
| M5 | `CONTROLS_FIXED_RESET` | "These actions were reset to their default keys because their key is now reserved: Map, Jump. You can rebind them in Options > Key bindings." | OK |
| M6 | `HELP_INTERACT_PLANT` + `ui/hud.gd` | `adapt_hold_text` runs first, then `key_text`: "E / Left click: use    Hold click: work the station". With "Hold to work" off it reads "Click: work the station". The controller uses `HELP_PAD_PLANT`. | OK |
| M7 | `OBJ_PLANT_MACHINE` | "Canning machine: works on its own. Help it with E when the needle is in the green, or just wait" (it goes through `key_text`, so `{interact}` is filled). | OK |
| M8 | `HINT_CTYPE_SANCOCHO` | "The sancocho cook is here: she…", which matches the label. | OK |
| M9 | `PRICES_REFERENCE`, `PRICES_LEVELS` | "Local price" / "up to the local price". This now matches `NOTICE_PRICE_TOO_HIGH` and `SUMMARY_LEFTOVER_VALUE`; "neighborhood price" no longer appears. | OK |
| M10 | `SUMMARY_EXPENSIVE` | "Customers who found prices too high: 4", which matches the line above it. | OK |
| M11 | `OFFICE_COMPANY` | "Company upgrades" over the forklift driver, plant manager, brand and lab. The two hires are a stretch, but it reads naturally. | OK |
| M12 | `SESSION_LOG_ASK` | Natural and clear. | OK |
| M13 | `GOALS_NOTICES` | "Recent messages (12): tips and alerts you've seen" | OK |
| M14 | `OPT_GFX_OPEN_HINT` | A full sentence, and it says "performance". | OK |
| M15 | `STAGE_TEXT_6` | "Each route pays more for its line's boxes, up to a daily limit." The meaning is now clear. | OK |
| M16 | `MISSION_NAPAS` | "Throw in a ñapa" (sentence case, like the other missions). | OK |
| L1 | 25 plant-mission descriptions | All 99 mission and achievement descriptions now end with a period. | OK |
| Glossary | new rules at the end | Sound, and in line with the fixes. | OK |

## 3. Remaining and new issues

| # | Sev. | Key | Current English | Proposed English | Reason |
|---|---|---|---|---|---|
| M1 | Medium | `ZONE_NORWAY` (shown through `GOAL_NEXT_ZONE_REP`, `GOAL_NEXT_ZONE`) | "Norway: Bergvik harbor" → "Next goal: reach 4.8 reputation (unlocks: Norway: Bergvik harbor)" · "Next goal: Norway: Bergvik harbor permit ($…)" | "Bergvik Harbor, Norway" | Round-1 L2. With the new label format, the last top-right goal of act one stacks two colons, and "harbor" should be capitalized as part of a proper name. The new form also works in the map, the zone list and "New zone unlocked: %s!". Fixing the name itself is enough. |
| L-new-1 | Low | `ACTION_CAMERA_LEFT/RIGHT` vs the other `ACTION_BUILD_*` | "Turn camera left" next to "Rotate item (build mode)", "Undo (build mode)"… | "Turn camera left (build mode)" / "Turn camera right (build mode)" (or drop "(build mode)" from all build actions) | Inconsistent inside the same fixed-key list. "(build mode)" is useful in `CONTROLS_CONFLICT_FIXED` ("That key is fixed: … uses it"), so keeping it everywhere is the safer choice. |
| L-new-2 | Low | `SEASON_SOON` | "…coming in 3 days. Stock up on fish and cash." | Fine as is; optionally drop the final period | Other "Plan for tomorrow" lines (`SEASON_CONTINUES`, `SUMMARY_NO_NEWS`) have none. Cosmetic. |
| L3–L34 | Low | Round-1 lows that were not applied (not asked to) | — | See round 1 | Still valid polish; none is a translation error. |

## 4. Re-scan of the whole English column

No new high or medium issue was introduced. The Spanish edits made alongside (`SEASON_SOON`, `SUMMARY_REP_FALLING`,
`PRICES_*`, `ACTION_CAMERA_*`, mission periods) keep the same placeholder order as the English. Checked again: no
"farm" outside "fish farm"; no "subtitle", "neighborhood price", "sancocho lady", "State(s)", "premises", "cages",
"gamepad" or "day summary" without "end-of-"; no missing periods in mission or achievement descriptions; plural
exceptions unchanged.

Side note: `git status` in wt22 shows an uncommitted change to `tests/capture_menus.gd` that is not part of
`fc9b312` (not touched by this review).
