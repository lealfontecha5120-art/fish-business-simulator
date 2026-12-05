> SIMULATED jury review (written by an AI agent playing a native US-English game localizer; not a real person).

# Jury 22, round 1: in-game English (localizer)

Material: all 1,599 rows of `translations/textos.csv` (every `en` value read, `es` checked wherever the meaning was
unclear), `docs/GLOSARIO_INGLES.md`, and the code where a placeholder is filled with a name or a number
(`ui/day_summary.gd`, `autoload/game_state.gd`, `autoload/settings.gd`, `ui/controls_panel.gd`,
`world/tycoon/finca_builder.gd`, `tests/fase22_tests.gd`).

## 1. Score: **4.5 / 5**

The English now reads like a game written in English almost everywhere. Every high issue from Phase 17
("buy the farm", "board" for two things, "1 scale stains", "Last 1 days", "extra" for ñapa, the STAGE_TEXT_5 meaning
flip) is fixed, and so is nearly all of the Phase 20 list (Title Case achievements, "premises", "export house",
"Owner of the line", "seafood company"…). The glossary is followed: no "farm" outside "fish farm", no "cages",
"premises", "helper" (outside the wholesaler), "day summary", "gamepad", "lemons", "damaged" or "State".
Number plurals are safe: the `PLURAL_OK` exceptions in `tests/fase22_tests.gd` hold up against the code.

What is left is small: one sentence that drops a zone title into the middle of a sentence ("…in Market hall",
"…in Norway: Bergvik harbor"), one false friend in Accessibility ("States"), a few mixed terms in newer features
(captions/subtitles, local/neighborhood price, fixed/reserved key) and some leftover literal phrasing.

**Counts: 2 high, 16 medium, 34 low** (low rows group related keys).

## 2. Is the glossary good English?

Yes. The choices are the ones I would make: *the plant*, *dockside plant*, *processing hall*, *salmon pens*,
*export company*, *Norway's biggest seafood company*, *conveyor belt → belt*, *task board / price board / cutting
board*, *end-of-day summary*, *save / save slot / corrupted*, *counter assistant*, *assistant's job*, *controller*,
*Key bindings / Restore defaults*, *Requires 3.5 reputation*, *3.5 out of 5*, *Neighborhood regular*,
*Sancocho cook*. The plural, placeholder, percent, quote and 24-hour rules are sound. A few gaps:

- **Zone names in sentences.** The glossary says zone names are titles and gives a safe pattern
  ("New zone unlocked: %s!"), but two strings still put `%s` after "in"/"to unlock" (M1, H1). Add a rule:
  never put a zone name after a preposition; use "Label: %s" or "(%s)". Also, "Norway: Bergvik harbor" contains a
  colon and a lowercase proper noun; "Bergvik Harbor, Norway" (or just "Bergvik Harbor") works in every slot (L2).
- **Missing entries** that newer strings already disagree on: *captions* (not subtitles; the game has no
  dialogue), *local price* vs *neighborhood price*, *reserved key* vs *fixed key*, *sancocho cook* in hints
  ("sancocho lady"), *display cases and fridges* (not "coolers", which is the hardware-store category).
- **"right click" as a noun without a hyphen**: acceptable as a key label, and it is consistent. (Microsoft style
  hyphenates both noun and verb, "right-click"; optional.)
- **Missions in sentence case, achievements in Title Case**: fine, but the same title appears twice on the same
  screen in two cases ("A thousand boxes" / "A Thousand Boxes"). Acceptable; just be aware of it.
- **"market hall"** still sounds slightly European to a US player ("public market"/"city market"), but it is
  consistent everywhere, so leave it.

## 3. Issues

Severity: **High** = a native reader sees an error or is misled; **Medium** = clearly unnatural or inconsistent;
**Low** = polish. Proposed English keeps placeholders in the same order.

| # | Sev. | Key | Current English | Proposed English | Reason |
|---|---|---|---|---|---|
| H1 | High | `SUMMARY_REP_FALLING` | "Your reputation has dropped three days in a row in %s. La Esperanza is quieter: …" | "%s: your reputation has dropped three days in a row. La Esperanza is quieter: work there for a few days while you buy better tools." | `%s` is the zone title (`ui/day_summary.gd:627`), and it only appears outside La Esperanza, so the player reads "…in a row in Market hall." or "…in a row in Norway: Bergvik harbor." Both look broken. Putting the name first as a label works with every zone name. |
| H2 | High | `OPT_ACCESS_NOTE` | "States also show an icon, a number or text. Captions write out the sounds that warn you about something (the phone, a thief, a fine)." | "Colors are never the only signal: every status also has an icon, a number or text. Captions write out sounds that warn you about something (the phone, a thief, a fine)." | "States" is the false friend of *estados*; to a native speaker it means US states or nothing. The glossary already bans "State" for the map. This is the Accessibility screen, where clarity matters most. |
| M1 | Medium | `GOAL_NEXT_ZONE_REP` | "Next goal: reach %.1f reputation to unlock %s" | "Next goal: reach %.1f reputation (unlocks: %s)" | Shows "…to unlock Market hall" (missing "the") and "…to unlock Norway: Bergvik harbor". Same root cause as H1. Note: the Spanish says "to sell in", the English "to unlock"; both are fine. |
| M2 | Medium | `SEASON_SOON` | "%s is coming (in %d days): get fish and money ready" | "%s: coming in %d days. Stock up on fish and cash." | Gives "Bucaramanga Fair is coming", missing "The". The label form works with "Holy Week", "Payday", "Cod season (skrei)". (Plural is safe: 2 to 5 days.) |
| M3 | Medium | `OPT_SUBTITLES`, `OPT_SUBTITLE_SIZE`, `SUBTITLES_ASK_TITLE`, `SUBTITLES_ASK_YES` (vs `OPT_ACCESS_NOTE`, `CAPTION_*`) | "Captions for sounds" · "Subtitle size" · "Subtitles" · "Yes, show subtitles" | "Sound captions" · "Caption size" · "Captions" · "Yes, show captions" | One feature, two names on the same screen. With no voices, "captions" is the correct term (subtitles translate speech). Add it to the glossary. |
| M4 | Medium | `ACTION_CAMERA_LEFT`, `ACTION_CAMERA_RIGHT` | "Turn camera (build mode)" (both) | "Turn camera left" · "Turn camera right" | In Key bindings, `CONTROLS_BUILD_FIXED` lists "Turn camera (build mode): Q · Turn camera (build mode): E", and `CONTROLS_CONFLICT_FIXED` can say "Turn camera (build mode) uses it" without saying which one. The "(build mode)" is also redundant inside "Build mode (fixed keys): …". The Spanish has the same duplication. |
| M5 | Medium | `CONTROLS_FIXED_RESET` | "These keys were reset to default because their key is now reserved: %s. You can change them in Options > Key bindings." | "These actions were reset to their default keys because their key is now reserved: %s. You can rebind them in Options > Key bindings." | `%s` is a list of action names ("Map, Jump"), not keys; "These keys… their key" contradicts itself. |
| M6 | Medium | `HELP_INTERACT_PLANT` | "%s: use    Hold: work the station" | "%s: use    {hold}: work the station" | "Hold:" names no button, and `adapt_hold_text` does not change a bare "Hold", so with "Hold to work" off the help still says "Hold". `HELP_PAD_PLANT` already uses `{hold}`. The Spanish ("Mantener:") has the same problem. |
| M7 | Medium | `OBJ_PLANT_MACHINE` | "%s works on its own: help it with {interact} when the needle is in the green, or wait" | "%s: works on its own. Help it with {interact} when the needle is in the green, or just wait" | The first goal in Norway reads "Canning machine works on its own…" (headline style, missing "The"). The Spanish has "La %s". The label form fixes it without touching the name. |
| M8 | Medium | `HINT_CTYPE_SANCOCHO` | "The sancocho lady is here: …" | "The sancocho cook is here: she almost always wants fish cut into steaks for the pot, sometimes two, and she waits patiently." | The label over her head says "Sancocho cook" (glossary). The hint that introduces her uses another name, so the player may not connect them. |
| M9 | Medium | `PRICES_REFERENCE`, `PRICES_LEVELS` vs `NOTICE_PRICE_TOO_HIGH`, `SUMMARY_LEFTOVER_VALUE` | "Neighborhood price" · "Fair: up to the neighborhood price…" vs "the local price is %s/kg" · "at the local price" | "Local price" · "Fair: up to the local price. …" | Two names for the same reference price; "Neighborhood price" is also wrong in the market hall, Girón or Norway. (The Spanish differs too: "precio del barrio" / "precio de la zona".) |
| M10 | Medium | `SUMMARY_EXPENSIVE` | "Thought prices were too high: %d" | "Customers who found prices too high: %d" | A fragment with no subject, in every end-of-day summary, right under "Customers who got tired of waiting: %d". |
| M11 | Medium | `OFFICE_COMPANY` | "The big company" | "Company-wide" (or "Company upgrades") | A literal section header ("La empresa grande") that sounds childish. The section holds the forklift, manager, brand and lab. |
| M12 | Medium | `SESSION_LOG_ASK` | "If you agree, the game writes to a file on this computer how long each day takes, where you get stuck and when you close the game. …" | "If you agree, the game will keep a log file on this computer that records how long each day takes, where you get stuck and when you quit. The file is never sent over the internet: it stays here, and you decide whether to share it. You can change this anytime in Options." | The object comes after a long adverbial ("writes to a file on this computer how long…"), which reads as translated. This is a consent prompt, so it should read cleanly. |
| M13 | Medium | `GOALS_NOTICES` | "Recent messages (%d): what the game explained or told you" | "Recent messages (%d): tips and alerts you've seen" | "What the game explained or told you" is a literal calque, and it is a section header. |
| M14 | Medium | `OPT_GFX_OPEN_HINT` | "Each part of the graphics on its own (shadows, occlusion, edges, particles…), with what it does and how much it costs." | "Adjust each graphics setting separately (shadows, occlusion, edges, particles…) and see what it does and how much it affects performance." | A sentence with no verb. "How much it costs" can be read as money on the very first options screen. (Inside the advanced panel, "costs" is clear from context.) |
| M15 | Medium | `STAGE_TEXT_6` | "…cargo ships to Japan (…), Spain (cod) and the United States (king crab), which pay more for their line's boxes, up to what each route carries per day." | "The export company: cargo ships to Japan (sushi-grade salmon, very fresh), Spain (cod) and the United States (king crab). Each route pays more for its line's boxes, up to a daily limit. With it you can reach the ending: Norway's biggest seafood company." | "Which pay more" grammatically attaches to the ships. This is the same kind of meaning slip as the old STAGE_TEXT_5, in the most expensive purchase in the game. |
| M16 | Medium | `MISSION_NAPAS` | "With a ñapa" | "Throw in a ñapa" (or "A little something extra") | A literal calque of "Con ñapa"; "With a ñapa" doesn't work as a title. The description already says "throw in a ñapa". |
| L1 | Low | `MISSION_FINCA_DESC` and all 24 `MISSION_PLANT_*_DESC` without a period (`…FIRST_BOX`, `…FIRST_OPERATOR`, `…CREW`, `…BOXES_100`, `…PURCHASES`, `…LINE2`, `…CREW2`, `…BOXES_1000`, `…NAVE`, `…LINE3`, `…FORKLIFT`, `…TROPHY`, `…PLANTA`, `…CONTRACTS`, `…STAR`, `…COMPLEJO`, `…MANAGER`, `…LINES8`, `…NOTEBOOK`, `…SEAL`, `…FLEET`, `…EXPORT`, `…ROUTES`, `…FINAL`) | "Sell 100 boxes" | "Sell 100 boxes." | The other 74 mission/achievement descriptions end with a period; both appear in the same list. (Phase 20 T32: fixed for achievements, not for these missions.) |
| L2 | Low | `ZONE_NORWAY` | "Norway: Bergvik harbor" | "Bergvik Harbor, Norway" | The harbor is a proper name ("Harbor"). The colon also makes the name break other strings (`GOAL_NEXT_ZONE` "Next goal: Norway: Bergvik harbor permit"). |
| L3 | Low | `ZONE_UNLOCK` | "Buy permit %s" (→ "Buy permit $250.00") | "Buy permit · %s" | Other buy buttons use "Buy · %s" / "Buy for %s"; "Buy permit $250" reads like the permit's name. |
| L4 | Low | `FISHSTATE_STEAKS`, `PREP_STEAKS` | "in steaks" (→ "Red tilapia · in steaks") | "cut into steaks" (or "steaks") | "In steaks" isn't idiomatic; it appears in order bubbles all the time. |
| L5 | Low | `SUMMARY_LOW_MONEY` | "…plus enough for three fish if your coolers are nearly empty…" | "…if your cases and fridges are nearly empty…" | Everywhere else, the shop's storage is "cases and fridges"; "coolers" is the hardware-store category. |
| L6 | Low | `FINCA_STAYS` | "Stays in Colombia: your fish shop, …, your reputation and your staff." | "Staying in Colombia: your fish shop, …, your reputation and your staff." | A singular verb before a list; it also pairs better with `FINCA_KEEP` "You take with you:". |
| L7 | Low | `OFFICE_FINAL_ROUTES` | "It also needs your export routes open: %d of %d" | "You also need every export route open: %d of %d" | "It" has no clear referent in the office panel. |
| L8 | Low | `OFFICE_RESEARCH_COLD`, `OFFICE_RESEARCH_PACKING`, `OFFICE_RESEARCH_AUTOMATION`, `OFFICE_RESEARCH_MAXED`, `LAB_COLD` | "Lab, cold: freshness lasts longer…" · "Lab, %s: level %d (maxed out)" | "Lab · Cold storage: freshness lasts longer…" · "Lab · %s: level %d (maxed out)"; `LAB_COLD` "cold storage" | "Lab, cold" reads like a typo. |
| L9 | Low | `UPG_MACHINE_SMOKER` | "Shorter smoking" | "Faster smoking" | Matches the other upgrades ("Faster saw", "Faster peeler"); "shorter smoking" sounds like quitting cigarettes. |
| L10 | Low | `ST_SPLITTING` | "Butterfly split" | "Butterflying" (or "Splitting") | Other station names are activities ("Gutting", "Filleting", "Grading"). |
| L11 | Low | `EMPLOYEE_NEEDS_SHOP`, `LOCAL_NEEDS_ZONE` | "Needs a ready fish shop" · "Needs the zone permit" | "Requires a fish shop that's ready to open" · "Requires the zone permit" | The glossary chose "Requires…" for requirements; "a ready fish shop" is also awkward. |
| L12 | Low | `PLANT_PROMPT_BLOCKED` | "%s: waiting for room further on" | "%s: waiting for space down the line" | More natural on a conveyor line. |
| L13 | Low | `HUD_RESCUE_LOAN`, `HOWTO_MONEY` | "A neighbor lent you %s to start over." · "a neighbor lends you some to start over" | "…to get you back on your feet." · "…lends you some to get back on your feet" | In a game, "start over" suggests restarting the game. |
| L14 | Low | `CONTROLS_CONFLICT_FIXED` vs `CONTROLS_FIXED_RESET`, `ACTION_*` "(fixed key)" | "That key is fixed: %s uses it." | "That key is reserved for %s. Choose another one" | "Fixed" and "reserved" are used for the same idea; "fixed" can also be read as "repaired". Pick one (reserved) and use it everywhere, including "(reserved key)". |
| L15 | Low | `SUBTITLES_ASK` | "…in Options, Accessibility." | "…in Options > Accessibility." | Matches `CONTROLS_FIXED_RESET` "Options > Key bindings". |
| L16 | Low | `OPT_SPRINT_TOGGLE` | "Run: press once, no holding" | "Toggle run (no need to hold)" | The standard option name. |
| L17 | Low | `OPT_GFX_SHADOWS_HINT` | "Higher: sharper, softer-edged shadows that reach farther." | "Higher: crisper, smoother shadows that reach farther." | "Sharper, softer-edged" looks like a contradiction (it is faithful to the Spanish, but English readers trip on it). |
| L18 | Low | `OPT_GFX_PEOPLE_SHADOWS_HINT` | "How far away each person casts a shadow. With a full market it costs a lot; far away it is barely noticeable." | "How far away people still cast shadows. Heavy in a crowded market; at a distance you barely notice them." | Smoother wording. |
| L19 | Low | `OPT_PERF_TEST_HINT` | "…and shows the FPS so you can send them to the team." | "…and shows your FPS so you can send the results to the team." | "Them" refers to "FPS". |
| L20 | Low | `PERF_GOAL_PC` | "(the minimum PC's goal at Medium quality, 1080p)" | "(target for a minimum-spec PC at Medium quality, 1080p)" | Awkward possessive. |
| L21 | Low | `DECK_PRESET_NOTICE` | "Medium quality at 75% with AMD FSR 1 and 40 FPS." | "Medium quality, 75% 3D scale with AMD FSR 1, and a 40 FPS cap." | "At 75%" of what? |
| L22 | Low | `MOD_NOW`, `MOD_HOUR`, `MOD_EVENT` | "Right now" · "One hour later" · "Make it happen: %s" | "Now" · "+1 hour" · "Trigger: %s" | Button wording (moderator panel only). |
| L23 | Low | `PRICES_VERDICT` | "For customers" | "Customer view" | Column header for Fair / A bit pricey / Too pricey. |
| L24 | Low | `RENO_ACTION_PAINT` | "{offer_extra}: other color" | "{offer_extra}: change color" | `GOAL_RENO_PAINT_HINT` and `HOWTO_CONTROLS` say "change color". |
| L25 | Low | `PROMPT_PHONE` | "{interact}: call the wholesaler (order)" | "{interact}: call the wholesaler to order fish" | "(order)" dangles. |
| L26 | Low | `PROMPT_LOCAL`, `GOAL_SHOP_READY` | "see the shop (%s)" · "choose "Open" to receive customers" | "view the shop (%s)" · "choose "Open" to start serving customers" | Literal verbs. |
| L27 | Low | `FURN_PLANT`, `FURN_FLOOR_BLUE` | "Plant" · "Blue ceramic" | "Potted plant" · "Blue ceramic tile" | "Plant" is also the factory; the other floors are "… tile"; `FURN_PALM` is already "Large potted plant". |
| L28 | Low | `BOARD_PAYS_WITH` | "cost in boxes: %d" | "costs %d boxes" | Smoother inside the upgrade row. |
| L29 | Low | `HOWTO_FINAL` vs `MISSION_PLANT_FINAL_DESC` | "shown in the office" / "shown at the office" | "shown at the office" in both | Consistency. |
| L30 | Low | `HOWTO_FINCA` | "…hold {interact} at each station…" · "…the doors open new lines." | "…{hold_lc} at each station…" (or "use {interact}") · "…and open new lines at their doors." | The first doesn't adapt when "Hold to work" is off; "the doors open new lines" sounds like the doors act on their own. |
| L31 | Low | `GOAL_RENO_COMPLETE`, `HOWTO_BUILD`, `HOWTO_BUILD_CB`, `HOWTO_LOCAL` | "On the task board decide…" · "In your shop or home press…" · "When finished you can keep it…" | "On the task board, decide…" · "In your shop or home, press…" · "When it's finished, you can keep it…" | Missing commas after introductory phrases. |
| L32 | Low | `MISSION_REGULARS`, `ACH_STAR`, `EMPLOYEE_COURIER` | "Regular customers" (desc: "Sell 250 fish in total.") · "A Star" · "Delivery rider with motorbike" | "Steady business" · "Star Supplier" · "Delivery rider (with motorbike)" | The title doesn't match the goal; "A Star" is flat for a Steam achievement; missing article. |
| L33 | Low | `CREDITS_SOUND` | "…the jingles, the furniture, the neighborhood's motorbikes…" | "…the jingles, furniture sounds, the neighborhood's motorbikes…" | "The furniture" as a sound source reads oddly. |
| L34 | Low | `BUILD_HELP_KEYS` | "Keyboard without mouse: comma and period: item · …" | "Keyboard only — comma/period: item · …" | Two colons in a row. |

Not errors (checked): "Six hundred and fifty fish" / "A hundred and fifty fish" (fine in US English);
mixing "kg" and "kilos"; spelled-out mission titles next to "3,000 boxes"; "Endgame" in `ZONE_NORWAY_DESC`
(normal gamer usage); the Spanish folder name "capturas" in `HOWTO_CONTROLS` (it is the real folder name); money
format ("$999.00" below a thousand, "$1,900" above: grouped correctly).

## 4. Buttons and length

No button is dangerously longer than the Spanish. The longest growths are `MENU_GOALS` "Missions and achievements"
(17 → 25 characters), `SUMMARY_DELEGATE` "Let the plant manager take over tomorrow" (34 → 40) and the main-menu items with
"(today's progress will be lost)". They are worth a screenshot at 1280×800 with text at 120%, but none needs
shortening on paper. If space is tight: "Missions & achievements", "Plant manager runs tomorrow".

## 5. Earlier reports: are their issues fixed?

- **Phase 17** (6 high, 25 medium): all fixed in the CSV, including thousands separators in `format_money` and
  "%" spacing. Only one leftover from its row 48 ("names as titles inside a sentence"): it is fixed for
  `PLANT_LEARNED`, but `OBJ_PLANT_MACHINE` (M7) and the zone-name sentences (H1, M1) remain.
- **Phase 20** (in-game part: T1, T6, T8, T12–T14, T31–T42): all fixed except T32 for the plant missions (L1).
