# New casual player: the plant in Norway (round 1)

> Simulated jury member: a casual newcomer who has finished act 1 and did not build the game. Judged only from the screenshots (1280×800, text at 120 %, EN and ES), with the help text used for reference. These are not observations of a real person.

## (1) What I think I must do first, and how

The end-of-day card "An old plant in Norway · See the plant" is clear. The purchase window says what I keep, what stays in Colombia and that the move is one-way, so I buy it on purpose.

On arrival the objective panel says **"Work the tray at Receiving and weighing (Hold click)"**. A large "Receiving and weighing" sign stands right in front of me, with trays of fish on the belt below it. So I walk to that tray and hold the mouse button. I expect the objective to point me to the next station (Gutting, then Cutting) and the tray to move along. At the canning machine the outline and the bar ("E with the needle in the green") are easy to read. The "Boxes today: 0" counter tells me that a box is the goal, and the toast "First box sold! $6.00" confirms it.

## (2) First box in under 5 minutes?

**Yes. Confidence 4/5.** The objective names the station and the input, the station sign is huge and in view, and the trays are visible. I lose a point because nothing on the floor marks the tray or spot I should work: the canning machine gets a yellow outline, but the first tray does not. The 01 screenshot also shows no prompt on the station yet. A player who looks around first might wander for a minute, but not for five.

## (3) Where I would get confused

| # | Where | What confuses me | Severity | Concrete fix |
|---|---|---|---|---|
| 1 | Office (10) and plant summary (11) vs. the board (09) | The office says "workers: 4" and the board shows every station with a check mark "Working". The mission still says "**Hire your first worker (0/1)**". In 01 the stations said "No worker", and in 03 there are suddenly people at them. I don't know whether I hired someone, whether they came free, or what the mission wants. | **Medium** (high if this happens in a real save and is not just the capture script) | If the starting crew is free, count it toward the mission or change the mission, e.g. "Hire a worker for a station you work by hand". If the capture hired them, check that a real save starts with "No worker" and the mission at 0/1, matching what the player sees. |
| 2 | Purchase window (13) vs. office (10) and summary (11) | Before buying I am told "Stays in Colombia: your fish shop, run by a manager who sends you $214.36 every night". At the plant the office says "**You no longer have fish shops in Colombia.**", and the day summary has no remittance line. I would think I lost my shop or got cheated. | **Medium** (could come from the quick test (F6); verify in a real save) | Show "Remittance from your fish shop: +$X" in the plant summary, and the shop and manager in the office. In a quick test without a shop, word it as "Quick test: no fish shop in Colombia". |
| 3 | Canning machine (04) | Minutes after I arrive, a clock icon and an orange "**Can't keep up**" float over the machine. To a newcomer that reads as "something is broken". "(+10%)" in the prompt is also unclear: 10 % of what? | **Medium** | Don't show the bottleneck alert during the first box or the first minutes. Make the prompt say what you gain: "E with the needle in the green: seal faster (+10 % progress)". |
| 4 | Arrival (01–02) vs. later (03) | The story line "Welcome to your plant in Norway… the first tray of mackerel is here" appears only after I have made 2 boxes (06:09). At 06:05 the banner shows only the day and the quick-test notice. The welcome arrives after the fact. | Low | Show the welcome first, or together with the objective, on arrival. |
| 5 | First station (01) | No highlight on the tray or the station I must work, even though the machine gets an outline. | Low | Give the active station the same yellow outline or floor marker as the machine, until the first box. |
| 6 | Board (09) | "cost in boxes: 2" next to a $ price: does it cost boxes or money? The list also opens scrolled, with the first rows cut off ("Gutting" is half hidden), so the hire controls the mission asks for are not in view. | Low | Use "≈ 2 boxes of income". Open the list at the top, or at the row the objective refers to. |
| 7 | Controls | The HUD says "Hold click: work the station", while the help says "hold {interact}" (E). On a Steam Deck I'd expect a button glyph. | Low | Use one wording everywhere. Make sure the gamepad token (TOKEN_HOLD_PAD) shows on a Deck. |
| 8 | ES wording | In Colombian Spanish "finca" means a farm. A fish-processing plant reads better as "la planta" or "la procesadora". The board already says "Toda la planta", so it mixes both. | Low (translator's call) | Pick one word, or explain once: "una vieja procesadora (la finca)". |
| 9 | Overlap (04) | The 3D "Canning machine" sign is drawn behind or into the top banner and the objective panel at 120 %. | Low | Fade 3D signs near the HUD panels, or put them lower. |

## (4) Whole transition

**4 / 5.** The offer, the purchase window and the first objective are clear, and the first box would come quickly. What costs the point is contradictions, not difficulty: the hire mission with 4 workers already present, the promised shop income that the office says doesn't exist, and an alarming "Can't keep up" in the first minute. These would make me doubt the game rather than block me.
