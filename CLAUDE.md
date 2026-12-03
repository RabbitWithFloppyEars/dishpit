# Dish Pit

First-person dishwasher simulator in **Godot 4.7, GDScript**. The owner worked as a real dishwasher;
the game is built from his experience and a video of his old job. Tone: realistic workflow, funny.
The owner is not a programmer — explain changes in plain language and keep code readable. Tuning numbers
the owner might tweak are `@export` vars (with `@export_group`, `@export_range` and a `##` tooltip) at the
top of `main.gd` / `player.gd`, so they show in the Inspector. Fixed level positions stay `const`.
The owner's plan is in `DESIGN.md`: build one milestone per session, tick it and add a note.

## Workflow (owner's choice)
1. The owner says what to do; Claude builds it, tests it headless, and commits.
2. Push straight to `main` (no branches, no pull requests) so the owner can pull it to his desktop.
3. The owner tests it by hand; we iterate if needed, otherwise back to step 1.
At the end, say plainly what changed and what to try by hand.

## Files
- `dialogue.txt` – ALL dialogue (owner writes it). `[list name]` + one line each; each `[sarah story]` block is
  one conversation in order; `{n}` placeholders. Never hard-code spoken text in scripts: add a list here,
  add its name to `Dialogue.REQUIRED`, and use `Dialogue.pick("name")` / `Dialogue.story("name")`.
- `dialogue.gd` – `class_name Dialogue`, static loader for dialogue.txt (warns on missing lists, says "...").
- `game.gd` – autoload `Game`: day, money, owned upgrades (`UPGRADES` table with prices), save/load in
  `user://save.cfg` (loads on boot = continue). `finish_day(earned, grade)` pays + advances + saves.
- `apartment.gd` / `apartment.tscn` – between-shift screen: money, buy upgrades, start next day, start over.
- `main.tscn` – the level (kitchen, dish table, machine, makeline, grill, alley). Built from CSG shapes.
- `main.gd` – the shift: Sarah/Joel/Chef routines (coroutines with `await`), tickets/cooking/plating,
  rack → machine → clean counter queue, makeline, stress, smoke breaks, breakage, food cleanup, HUD, Sarah's forced conversations.
- `player.gd` – first-person controller, carrying (stack of clean plates), racking, spraying, smoking.
- `npc.gd` – coworkers: blocky look options, walking along waypoints, speech bubbles, carrying, smoking.
- `rack.gd` – peg rack, 2 rows x 6 slots, plates stand up leaning back.
- `plate.gd` – dish types (dinner, bread, pan), food chunks with toughness, sauce (grime).
- `food.gd` – food kinds and loose food physics.
- `sfx.gd` – autoload `Sfx`. Plays files from `sounds/` by name (see `sounds/README.txt`), with variants
  (`name_1`, `name_2`...). The owner makes the sounds himself; only wire up new sound names and document them.

## Game rules the owner has asked for (keep these)
- Stress only goes DOWN on a smoke break (blue crate by the dumpster). Everything else only raises it.
- Plates that hit the floor break. Chef notices but is nice about it.
- Chef is service-focused and NICE to the player: calls orders, quality-checks Joel's plates, cooks.
  He does not patrol or yell at you. Machine/rack feedback uses `notice()` (no speaker, no stress).
- Service: tickets need a clean pan (cook) and clean plate (plate it) from the makeline. A cook with
  nothing to use is "stuck", asks you for dishes, and stress creeps up. Only when the dirty pile is big
  AND a cook is stuck do Chef/Joel give you shit about smoke breaks.
- Sarah stacks her plates at the player's end of the counter (by the sink). Joel drops pans anywhere
  and says "Hot!". (Future idea: other servers who don't stack and use the far end.)
- Sarah (server, says "omg") forces a conversation every 4th drop-off; player replies cycle in order
  "Uh-huh / Okay / Right / That bitch / She said that?".
- Joel (line cook, says "sup homie"): black flatbill, red hair, mustache, tattoos, black tee, jeans,
  green apron. Cooks tickets, brings dirty pans; smoke break every 5th pan run.
- The shift: 4:00-10:00 PM clock (`shift_length` real seconds), pace curve slow → building → RUSH
  (6:30-8:30) → winding down drives Sarah's trips/plates and tickets (`pace()`). At 10:00 (`closed()`)
  nothing new comes in; the shift ends when `kitchen_done()` or the closing grace runs out (grace waits
  while the cooks finish their last tickets). End screen: stats, grade A-F, pay, tip-out, Chef review.
  Walk-out reuses it (no pay). R restarts. Stats live in `stats`.
- Requests (ticket rail, top middle): cooks request a dish kind when the makeline is below
  `makeline_wanted` (more in the rush), never more than `supply(kind)`; a stuck cook adds an urgent one.
  Clean dishes put up fill the oldest matching request. Filled → tip (faster = more). Missed → Chef
  mentions it nicely, stress + grade penalty. Open requests are cleared at 10:00 with no penalty.
  Food orders are `tickets` in code but shown as "Orders" so they don't get mixed up with requests.
- Stress effects (`stress_amount(from)` gives 0..1): over `pulse_from` (50%) red edge pulse (shader on
  `_vignette`) + camera aim wobble; over `shake_from` (75%) carried stack trembles with a small
  chance to drop the top plate, Master-bus low-pass muffle, `heartbeat` loop. Smoke breaks need
  `smoke_min_stress` (20%) or Chef says no (`start_smoke()` returns false).
- Days: day 1 plates only + slow (`day1_busy`), day 2 + pans + requests, day 3 + bowls (soup orders) +
  Brittany (second server: no stacking, far end, one per spot). `pans_on()/requests_on()/bowls_on()/
  brittany_on()` gate it. Finished shift → paid into `Game.money`, next day, R → apartment. Walk-out →
  same day again. Upgrades: sprayer, gloves, shoes (player.gd `_apply_upgrades`), AirPods (Sarah's story
  shortened). `force_day` on Main is for testing.
- Stress should fill slowly (owner said it was too fast). Keep rates gentle.
- Dirty plates stack on the DIRTY counter by kind (white on white, green on green, pans on pans),
  up to `STACK_MAX` high. Grabbing a stack takes the top plate.
- Rack sits on bars over the sink at counter height and slides straight into the machine.
  Room for 1 rack on the sink, 1 in the machine, 3 on the clean counter.

## Testing
No display in cloud sessions, so test headless. Download Godot from GitHub releases
(`Godot_v4.7.x-stable_linux.x86_64.zip`), then:
- `godot --headless --path . --import` (catches script errors)
- write a throwaway `extends SceneTree` script that loads `main.tscn`, drives the player
  (`player._interact()`, `player.test_spray = true`, aim by setting rotation) and prints results;
  run with `godot --headless --path . --script res://_test.gd`. Delete test scripts before committing.
- Don't commit the `.godot/` folder.
