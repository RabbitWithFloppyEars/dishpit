# DISH PIT — Design Document

The plan for turning the prototype into a complete game. Claude Code: read this whole file and
CLAUDE.md before starting. Build the **first unchecked milestone** at the bottom, test it, tick its
box (`[x]`), and add a short note under it saying what you built and anything left rough.
One milestone per session. Don't skip ahead, and don't rewrite working systems unless the milestone
says to.

---

## 1. The pitch

A first-person dish pit survival game, made by someone who actually worked the job.
You're the dishwasher at a busy restaurant. Each **shift** is one dinner service: a slow open, a
brutal rush, then close. Keep the kitchen stocked with clean dishes, survive your coworkers, don't
lose your mind. Get paid, pay rent, come back tomorrow. Funny, but the pressure is real.

What should make it fun (current prototype lacks these):
- **A shape to every shift**: calm → slam → close, with a clear finish and a grade.
- **Decisions every few seconds**: which request first, what to rack, when to run the machine,
  when you can afford a smoke break.
- **Mastery**: a good player is visibly faster (rack loading, routing, timing the machine).
- **Progression**: days get harder, new dishes and events appear, money buys upgrades.
- **Story**: coworkers have running storylines that unfold across days.

## 2. Keep these (owner's rules — never change without being asked)
- Stress only goes **down** on smoke breaks. Everything else raises it or leaves it alone.
- Plates that hit the floor break. Chef notices but is nice about it (he cares about service, not you).
- Sarah forces a conversation every 4th drop-off; replies cycle "Uh-huh / Okay / Right / That bitch /
  She said that?".
- Joel: black flatbill, red hair, mustache, tattoos, black tee, blue jeans, green apron, says "sup
  homie", brings pans, smokes every 5th pan run.
- Rack sits on bars over the sink at counter height and slides into the machine.
  1 rack on the sink, 1 in the machine, 3 on the clean counter.
- All sounds go through `Sfx` and `sounds/`; document every new sound name in `sounds/README.txt`.
  The owner makes the audio himself — never add audio files.
- The owner writes dialogue himself. All dialogue lives in one plain file (see milestone 1).

## 3. The shift

- One shift = one dinner service, about **10 real minutes**, shown as a clock from **4:00 PM to
  10:00 PM** on the HUD.
- **Pace curve**: 4:00–5:30 slow, 5:30–6:30 building, **6:30–8:30 the rush**, 8:30–10:00 winding
  down. Dirty dishes, requests and coworker visits follow this curve.
- **Close**: at 10:00 no more dishes come in. You finish what's left, then the shift ends
  (with a short "closing" grace period). Leaving dishes dirty at close costs grade points.
- **Lose**: stress hits 100% → you walk out (existing). Shift failed, no pay, day repeats.
- **End-of-shift screen**: dishes washed, requests filled / missed, plates broken, smoke breaks,
  longest wait, grade (A–F), pay earned, tip-out, Chef's one-line review of your night.

## 4. Requests (the core decision-maker)

Coworkers call out what they need. Each request: who, what, how many, a timer.
- Chef / Joel: "6 dinner plates!", "sauté pans!", "sheet trays!", "need bowls for the soup special".
- Bar (later): "glasses!" (new dish type, own rack type).
- Sarah: "silverware!" (roll-ups, later milestone).
- Requests show as order **tickets** on a ticket rail in the HUD (and as speech bubbles).
- Fill a request by putting the item up in the right spot (makeline, pan shelf, bar...).
- Filled fast → tip bonus, stress unchanged. Missed → Chef calls it out (nicely, he's stressed about service), stress up, grade down.
- Requests only ask for things that exist in the dirty pile or will soon — they must be possible.

## 5. Dishes and racking

Dish types (add gradually): dinner plate, bread plate, sauté pan (exist), **bowl**, **sheet tray**,
**glass** (needs a glass rack), **silverware** (goes in a silverware cylinder, gets its own mini task),
**cutting board**, **hotel pan** (huge, awkward, 1 per rack).
- **Rack loading matters**: different racks for plates / glasses / flatware / pans. A packed rack
  is efficient; running a half-empty rack wastes machine time. Big items take more slots.
- **Machine cycle** stays ~4 s for now; upgrades can shorten it.
- Food toughness stays (butter, burnt crust...). Crusty dishes out of the machine go back.

## 6. Stress (rework, within the owner's rule)

- Stress still only goes down on smoke breaks.
- Stress has **effects** so it isn't just a timer: above 50% the screen edges pulse and spray aim
  wobbles; above 75% hands shake (carried stacks wobble, small chance to drop one), muffled audio,
  heartbeat sound slot (`heartbeat`).
- **Smoke break trade-off**: while you're out, the pile and requests keep going. You can only take
  a break when your stress is above 20% (or Chef says "no").
- Upgrades and items can slow stress gain (see 8).

## 7. Coworkers and story

Characters (keep existing looks): **Sarah** (server), **Joel** (line cook), **Chef**.
Add over time: **Brittany** (rival server Sarah complains about — finally appears on day 3),
**Kevin** (manager, rarely seen, schedules you), **Health inspector** (event).
- Each day has a small **story beat**: a scripted moment at shift start, mid-shift or at close
  (e.g. day 2 Sarah got bangs, day 3 Brittany shows up, day 5 Joel quits... or doesn't).
- Story beats, all dialogue and Chef's lines live in the dialogue file so the owner can write them.
- Sarah's forced conversations continue her storylines instead of repeating random ones.

## 8. Progression

- **Days 1–7** form the main game (a week of shifts). Each day adds something:
  - Day 1: tutorial-ish, slow, plates only.
  - Day 2: pans + requests.
  - Day 3: bowls, Brittany.
  - Day 4: glasses + bar requests.
  - Day 5: health inspector event (keep floor clean, no food on the floor, no smoking during visit).
  - Day 6: silverware + busiest rush.
  - Day 7: "Saturday double" — final shift, everything at once.
  - After day 7: endless mode with rising difficulty.
- **Money**: hourly pay + tips from filled requests. **Rent** due every 7 days (end of day 7);
  short on rent = bad ending text.
- **Between shifts**: a simple screen (your apartment / bus stop) to spend money:
  - Better sprayer (stronger, wider), rubber gloves (fewer splashes), non-slip shoes (walk faster),
    AirPods (Sarah's conversations are shorter), energy drink (one-shift stress slowdown),
    second rack on the sink, faster machine (Kevin pays half), lighter that doesn't suck.
- **Unlocks/achievements** for fun stuff (break 50 plates, never smoke a whole shift, "That bitch"
  20 times).

## 9. Random events (from day 2, more as days go)
- Machine jams (open the door, fix it: hold E for a few seconds).
- Wedding party: a huge wave of identical plates.
- Sarah drops a full bus tub (broken plates, mess to clean).
- Drain clogs: sink fills up, food doesn't drain until you clear the trap.
- Chef's in a good mood (requests slower) / terrible mood (everything louder, more requests).
- Power flicker, no hot water for 30 seconds, someone left a knife in the bus tub.

## 10. Menus and game feel (needed for Steam)
- Title screen (New game / Continue / Settings / Quit), pause menu (Esc), settings: mouse
  sensitivity, invert Y, FOV, volume sliders (master / music / sfx / voices), fullscreen / windowed,
  resolution, key rebinding for move / interact / spray.
- **Save system**: day, money, upgrades, unlocks, settings (`user://` save file).
- Controller support (sticks + triggers: right trigger sprays).
- Day intro card ("DAY 3 — THURSDAY — Brittany's working"), end-of-shift screen, week-end screen.
- Juice: rack slide shake, steam, plate clink particles, screen shake on breaks, ticket rail
  animations, Chef's big order calls shake his bubble.

## 11. Look (later)
Keep blocky characters (it's part of the charm), but improve the kitchen: tile textures, grime,
signage, posters, a real dish machine model, the dining room door window, alley details.
Lighting pass for a warm, greasy, late-night feel.

## 12. Steam readiness (last)
- Windows export preset, app icon, splash, version number in the corner.
- Steamworks via GodotSteam: achievements matching section 8.
- Performance check, no errors in the output log, default settings sensible.

---

## Milestones

Each milestone should leave the game playable. Test headless as described in CLAUDE.md
(import check + a scripted test). Note anything the owner should try by hand.

- [x] **1. Dialogue file + tuning in the editor**
  Move ALL dialogue (Chef lines, Sarah's stories, replies, catchphrases) into one easy-to-edit file
  `dialogue.json` (or `dialogue.gd` if simpler) with comments explaining the format. Convert tuning
  constants that the owner would want to tweak (stress rates, spray strength, Sarah yap frequency,
  smoke time, timings) into `@export` variables grouped in the Inspector on the Main / Player nodes.

  > **Done.** What I built:
  > - **`dialogue.txt`**: every line anyone says (Chef, Joel, Sarah's 7 stories, your replies,
  >   catchphrases, "Hot!", the notices, the walk-out line). It's plain text, not JSON: `[list name]`
  >   then one line per row, and `#` comments explaining it at the top. You don't need quotes or commas,
  >   so there's nothing to break. Each `[sarah story]` block is one conversation, said in order. I checked
  >   that all 102 old lines moved over word for word. `dialogue.gd` reads it. If a list goes missing,
  >   Godot's Output panel warns you and the character says "..." instead of crashing.
  > - **Inspector tuning**: click **Main** to see 36 settings in groups: Sarah, Joel, Service, Dish machine,
  >   Stress, Smoke break. Click **Player** to see 10 more: Moving, Sprayer. Each one has a slider and a
  >   tooltip. Fixed positions in the level stay in code.
  >
  > **Try by hand:**
  > - Open `dialogue.txt` in Godot, change a Chef line or add a `[sarah story]`, press F5, and check you see it.
  > - Delete a `[name]` line on purpose and check the warning appears in Output.
  > - Click Main, drag **Stress spray** up and **Smoke time** down, and play. Hover a few settings to check
  >   the tooltips read well.
  >
  > **Still rough / for later:**
  > - Godot leaves `.txt` files out of exported games unless you tell it to include them. At milestone 11
  >   (export preset), add `*.txt` to the export's "Filters to export non-resource files", or the shipped
  >   game will be silent.
  > - (Fixed after: the Chef-yells-vs-nice clash was settled by coin flip: nice. Section 2 now says so.
  >   Your replies to Sarah now cycle in order, as section 2 says. The makeline starts with 12 pans.)
  > - Meal names on dirty plates ("Spaghetti carnage") are still in `plate.gd`, because they're tied to
  >   which food appears on the plate. Say if you want them in the dialogue file too.
- [x] **2. The shift**
  Clock 4:00–10:00, pace curve, close + grace period, end-of-shift screen with stats and grade,
  walk-out screen reuse, restart. Day 1 only.

  > **Done.** What I built:
  > - **Clock**: top right, 4:00 PM → 10:00 PM over 10 real minutes, showing the part of the night
  >   ("slow", "picking up", "THE RUSH" in orange, "winding down", "CLOSING").
  > - **Pace curve**: Sarah's trips, how many plates she carries, and the tickets all follow it. In a
  >   test shift she brought about 10 plates in the slow part, 15 while it picked up, 62 in the rush and
  >   28 winding down. Chef calls out when the rush starts and when the doors lock.
  > - **Close**: at 10:00 Sarah and the tickets stop. The cooks finish their last tickets and Joel
  >   brings over his last pans. The shift ends 2 s after everything's washed and put up, or when the
  >   90 s closing time runs out. That countdown waits while the cooks are still finishing (not your
  >   fault), unless they're stuck waiting on you. It can never run more than 2 minutes past the grace.
  > - **End screen**: time you clocked out, dishes washed, plates put up, times the cooks asked, how
  >   long they waited (total and longest), broken, crusty, smoke breaks, dirty/clean left at close,
  >   grade A–F, Chef's review, pay ($15/hr × 6) and tip-out ($40 for a C, more or less by grade).
  >   Walking out uses the same screen: "WALKED OUT", no pay. R starts the shift again.
  > - **Grade**: you start at 100 points and lose some for cook wait time, breaks, crusty dishes, dishes
  >   left at close and food on the floor. A = 90+, B = 80+, C = 70+, D = 60+.
  > - **New Inspector settings** on Main: "Shift" (shift length, closing time, how busy each part is),
  >   Sarah's and the tickets' gaps for dead vs rush, and "Grade and pay" (every penalty, wage, tip-out).
  > - New dialogue lists: `[chef rush]`, `[chef closing]`, `[chef review a]` … `[chef review f]`,
  >   `[chef review walkout]`. I wrote placeholder lines, so rewrite them.
  > - New sound name: `shift_over` (end screen).
  >
  > **Try by hand:**
  > - Play a whole shift. Does the rush feel like a rush? Is 6:30–8:30 too much or too little?
  > - At close, finish everything and check the shift ends by itself.
  > - Walk out on purpose (set Stress Spray very high on Main) and press R.
  > - To test quickly, set **Shift Length** on Main to 120 (a 2-minute shift).
  >
  > **Still rough / for later:**
  > - "Requests filled / missed" isn't on the end screen yet, because requests come in milestone 3. For
  >   now it shows how often the cooks had to ask you and how long they waited.
  > - In the rush the cooks fall behind (up to about 11 tickets waiting). That doesn't hurt you, but it
  >   means they keep cooking after 10:00.
  > - Pay and tips aren't saved anywhere yet. That's milestone 5 (days and money).
  > - The grade numbers are first guesses and all live under "Grade and pay" on Main.
- [x] **3. Requests**
  Ticket rail HUD, requests from Chef/Joel tied to dish types and the pace curve, fill by putting
  dishes up, tips / penalties, stats on the end screen.

  > **Done.** What I built:
  > - **Ticket rail** at the top middle of the screen (up to 4 tickets). Each ticket shows who asked,
  >   what and how many ("3 DINNER"), how many you've put up so far, and a timer bar that goes from
  >   green to red. In the last 10 seconds the ticket shakes. The cook also says it out loud (speech
  >   bubble and the text box).
  > - **When tickets come**: Chef or Joel checks the makeline and asks for whatever's running lowest
  >   compared to what they want stocked (3 of each when it's dead, 8 in the rush). More often in the
  >   rush: every ~45 s when it's dead, ~14 s in the rush. A cook who gets **stuck** puts up an urgent
  >   ticket with half the time.
  > - **Always possible**: a ticket never asks for more than exist in the kitchen (dirty, in a rack,
  >   in the machine, in your hands, at the grill, or on the way). I checked every ticket in the test runs.
  > - **Filling**: put clean dishes up on the makeline and they count toward the oldest ticket of that
  >   kind. Filled = the cook thanks you and you get a tip ($3 if instant, down to $1.20 at the buzzer),
  >   with a green "+$2.40 tip" popup.
  > - **Missed**: Chef mentions it nicely ("Never got those pans, buddy. We made it work."), +3 stress,
  >   −4 grade points, red "Missed" popup.
  > - **Closing**: open tickets are cleared at 10:00 without counting as missed.
  > - **End screen**: "Requests filled / missed" line, and request tips are added to your pay.
  > - The "Tickets" count for food orders is now called "Orders cooking" so it's not mixed up with requests.
  > - New Inspector group on Main: **Requests (the ticket rail)**. There's also "Points lost per missed
  >   request" under Grade and pay.
  > - New dialogue lists (placeholders, rewrite them): `[chef request dinner/bread/pan]`,
  >   `[joel request dinner/bread/pan]`, `[chef thanks]`, `[joel thanks]`, `[chef request missed]`.
  > - New sound names: `request`, `request_done`, `request_missed`.
  >
  > **Try by hand:**
  > - Play into the rush. Do the tickets give you real choices ("pans first or plates?")?
  > - Fill one fast and one slow and compare the tips.
  > - Let one run out on purpose.
  >
  > **Still rough / for later:**
  > - Players who keep the makeline well stocked get fewer tickets, and so fewer request tips. That
  >   feels realistic, but say if you'd rather they kept coming.
  > - There's no separate "pan shelf" yet: pans still go on the makeline with the plates.
  > - Tickets only come from Chef and Joel. Bar and Sarah tickets need glasses and silverware (later milestones).
- [x] **4. Stress effects**
  Aim wobble, screen pulse, shaky hands with occasional drop, muffled audio, heartbeat sound slot,
  smoke-break minimum. Keep the "only smoke lowers stress" rule.

  > **Done.** What I built:
  > - **Over 50%**: the screen edges pulse red like a heartbeat, faster and stronger toward 100%.
  >   Your view slowly wobbles (up to ~2.5° at 100%). That moves the sprayer and your grab aim too,
  >   so it really does make you worse at the job.
  > - **Over 75%**: carried plates tremble, the top of the stack the most. There's a small chance per second
  >   (5% at 100%, much less around 80%) that the top plate slips off. On the floor it breaks; on a
  >   counter it just lands. All the sound gets muffled (it closes in smoothly toward 100%), and the
  >   `heartbeat` sound fades in.
  > - **Smoke minimum**: under 20% stress, Chef says no ("Smoke break? You just got here, buddy.").
  >   The hint at the crate tells you why.
  > - Still only smoke breaks lower stress. I checked this in the test.
  > - New Inspector settings: Main → **Stress effects** (where each effect starts, red edge strength,
  >   how muffled, heartbeat volume) and **Smoke break → Smoke Min Stress**. Player → **Stress effects**
  >   (aim wobble, hand shake, drop chance).
  > - New dialogue: `[chef smoke no]`, `[notice dropped plate]`. New sound name: `heartbeat` (a loop).
  >
  > **Try by hand:**
  > - Quick way to get stressed: on Main set Stress Spray to 5 and just spray.
  > - Watch the red edges at 50%. At 75%+ carry a big stack of clean plates across the kitchen and see if
  >   one slips. Listen to the muffling.
  > - Try a smoke break at the very start of the shift.
  > - Check the wobble isn't nauseating. If it is, lower Aim Wobble on Player.
  >
  > **Still rough / for later:**
  > - With no `heartbeat` sound file yet, you'll only notice the muffle. Drop a heartbeat loop in sounds/.
  > - The muffle covers everything, menus included, once menus exist (milestone 6). It might need its
  >   own audio bus then.
- [x] **5. Days and money**
  Day counter, pay + tips, between-shift screen with upgrades from section 8 (start with 4),
  save/continue. Days 1–3 content (plates → pans → bowls + Brittany).

  > **Done.** What I built:
  > - **Days**: "DAY 3" top left. Day 1 is plates only and slower (55% as busy): no pans, no tickets.
  >   Day 2 adds pans and requests (80% busy). Day 3 adds **bowls** and **Brittany** (full busy). Every day
  >   after that is 5% busier in the quiet parts of the night. Chef has a start-of-shift line for days 1–3.
  > - **Bowls**: a new blue, deeper dish with soup and noodle leftovers. Sarah and Brittany bring them
  >   back, and soup orders (30%) go out in a bowl instead of a dinner plate. They have their own makeline
  >   stack, can be requested, and cooks get stuck without them. They go in the rack like plates.
  > - **Brittany** (day 3+): the other server, blonde ponytail. She **doesn't stack**: one plate per spot,
  >   dumped at the **far end** of the counter (she only stacks if there's no empty spot). With two servers
  >   they split the tables, so each makes fewer trips. Day 3's story beat: Sarah's first drop-off is
  >   "omg. Brittany's working tonight. Do NOT talk to her."
  > - **Money**: finishing a shift pays you (hourly + tip-out + request tips) into your savings.
  >   Walking out pays nothing and you redo the day.
  > - **Apartment screen** (after each finished shift): your money, tomorrow's preview, the upgrade shop,
  >   "Go to work: Day N", and "Start over from Day 1" (asks twice).
  > - **4 upgrades**: rubber gloves $40 (¼ the splashes), non-slip shoes $75 (25% faster walking),
  >   better sprayer head $110 (food comes off 1.6× faster, 1.35× wider), AirPods $140 (Sarah's stories
  >   are just the first line and the last). Prices are in `game.gd`; strengths are on Player/Main
  >   under "Upgrades".
  > - **Save/continue**: saved to `user://save.cfg` after every shift and every purchase, and loaded when
  >   the game starts, so you pick up on the day you're on.
  > - **Force Day** setting on Main (Days group) so you can test day 2 or 3 without playing through.
  > - New dialogue: `[chef start day 1/2/3]`, `[chef ask bowl]`, `[chef request bowl]`, `[joel ask bowl]`,
  >   `[joel request bowl]`, `[sarah brittany warning]`, `[brittany catchphrase]`, `[day preview 2/3/later]`.
  >   New sounds: `buy`, `sarah_talk`, `brittany_talk`.
  >
  > **Try by hand:**
  > - Your first run starts at day 1 now (plates only, calmer). Finish it and check the apartment screen
  >   and the shop.
  > - Quit at the apartment and restart Godot: it should continue at the next day.
  > - Day 3 (Force Day = 3): watch where Brittany leaves her plates vs Sarah. Wash some bowls.
  >
  > **Still rough / for later:**
  > - There's no title screen yet, so the game boots straight into your saved day (milestone 6).
  > - Joel only smokes after pan runs, so on day 1 (no pans) he never takes a smoke break.
  > - Brittany has no conversations or story yet beyond Sarah's warning. More of that comes with the
  >   story days (milestone 9).
  > - Prices are first guesses: about one upgrade per good shift.
- [ ] **6. Title, pause, settings**
  Title screen, pause menu, settings from section 10 (no rebinding yet), day intro cards.
- [ ] **7. Rack types and new dishes**
  Glass rack + glasses + bar requests, sheet trays, hotel pans, rack loading efficiency.
- [ ] **8. Random events**
  At least 5 from section 9, scheduled by day.
- [ ] **9. Story days 4–7**
  Health inspector, silverware mini task, Saturday double, rent at end of week, endings, endless mode.
- [ ] **10. Polish pass**
  Juice from section 10, kitchen look pass from section 11, key rebinding, controller support.
- [ ] **11. Steam prep**
  Export preset, icon, version label, GodotSteam achievements, performance and error check.
