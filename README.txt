DISH PIT (Godot 4.7)

HOW TO INSTALL THIS UPDATE
  Close Godot. Delete everything inside C:\GameDev\dishpit.
  Unzip this into C:\GameDev\dishpit (project.godot should sit directly inside it).
  Open the project in Godot and press F5.

CONTROLS
  Click the game window   capture the mouse
  WASD / arrows            walk
  Mouse                    look
  E                        grab / rack / push rack / put plates up / talk / smoke
  Hold left mouse          spray
  Esc                      free the mouse
  R                        clock back in after you walk out

THE CREW
  Sarah (server) brings dirty plates from the dining room. She's annoying, but she stacks
  them and sets them at YOUR end of the counter, right by the sink. Every 4th drop-off she
  traps you in a conversation. You can't leave. Press E / click to keep nodding.
  Joel (line cook) cooks at the grill. He brings dirty pans to the dish pit when they pile
  up, yells "Hot!", and drops them wherever. Every 5th pan run he goes out back for a smoke.
  Chef runs the pass: calls out orders, checks every plate Joel puts up, and cooks too.
  He's nice to you. He just cares about getting the food out.

SERVICE
  Food orders come in all night ("Orders cooking" on screen). Every order needs a clean PAN to
  cook in and a clean PLATE (sometimes a bread plate too) from the makeline.
  No pan or plate on the makeline = the cook is stuck. They ask you for it, the screen shows
  "Joel needs PANS!", and your stress creeps up until you bring some.
  If the dirty pile is big AND someone's stuck, they give you shit about smoke breaks.

REQUESTS (the ticket rail, top middle of the screen)
  When the makeline runs low, Chef or Joel puts up a ticket: "3 DINNER", "2 PANS"... with a timer
  bar. Put that many clean ones up on the makeline before it runs out. They want more stocked in
  the rush, so more tickets come then. A stuck cook puts up an urgent ticket with half the time.
  Filled fast = bigger tip. Missed = Chef mentions it, stress goes up, grade goes down.
  They only ever ask for dishes that actually exist somewhere in the kitchen.

THE NIGHT
  One shift = 4:00 PM to 10:00 PM (about 10 real minutes). The clock is top right.
    4:00-5:30 slow · 5:30-6:30 picking up · 6:30-8:30 THE RUSH · 8:30-10:00 winding down.
  At 10:00 the doors lock: no more dishes come in. Finish what's left (the clock waits while the
  cooks finish their last tickets) and the shift ends by itself once everything's washed and put
  up, or when the closing time runs out. Then you get your stats, a grade (A-F), your pay and
  tip-out, and Chef's review of your night. Stress hits 100% = you walk out: no pay, try again.
  Press R on either screen to start the shift again.

DAYS, MONEY, SAVING
  Each shift is one day. Finish it and you get paid (hourly + tip-out + request tips), then you go
  home to your apartment: spend money on upgrades (gloves, shoes, sprayer, AirPods) and start the
  next day. Walk out and you get nothing and work that day again.
    Day 1: plates only, slow.   Day 2: + pans and requests.   Day 3: + bowls, and Brittany's working
    (she doesn't stack, and she dumps everything at the FAR end of the counter).   After that: busier.
  The game saves after every shift and every purchase, and continues where you left off when you start it.
  "Start over from Day 1" on the apartment screen wipes the save.
  Testing a later day: click Main, set Days -> Force Day to 2 or 3. Set it back to 0 after.
  Upgrade prices are in game.gd (top of the file); how strong they are is on the Player node.

THE WORK
  1. Grab dirty plates from the DIRTY counter (they come in stacks: white, green, pans), stand them up in the rack on the sink bars.
  2. Spray the rack. Food falls through the bars into the sink trap. Butter is stubborn.
  3. Aim at the rack and press E to slide it across into the MACHINE.
  4. Washed racks get pushed out onto the clean counter, which holds 3. If it's full,
	 the finished rack waits in the machine and you can't run another one.
  5. Unload clean racks (up to 8 plates in your hands), carry them to the MAKELINE, put them up.
  Clean pans go on the makeline too. The cooks need both.

STRESS
  Goes up (slowly) when you spray, rack, push racks, get splashed, break a plate, the pile
  gets big, food hits the floor, a cook has to ask you for dishes, a ticket is missed, or
  Sarah talks to you. All the amounts are on the Main node (the Stress group) if you want to tune it.
  It gets to you:
    over 50%   the screen edges pulse red, and your aim wobbles (spraying and grabbing too)
    over 75%   your hands shake: a carried stack trembles and the top plate can slip off.
               Sound goes muffled and your heartbeat kicks in.
  Hit 100% and you walk out.
  The ONLY way it goes down is a smoke break: out the BACK DOOR, look at the blue crate
  by the dumpster, press E. You need at least 20% stress or Chef says no.
  The plates and tickets keep piling up while you're out there.

BREAKING THINGS
  Drop a plate on the floor (or let one fall off a counter) and it shatters. Chef's cool about it.

CHANGING THINGS YOURSELF
  Dialogue: open dialogue.txt (double-click it in Godot's FileSystem panel). Every line anyone
    says is in there. Instructions are at the top of the file.
  Numbers: click the Main node (or the Player node) in the Scene panel. All the tuning shows up
    in the Inspector on the right, in groups: Sarah, Joel, Service, Dish machine, Stress, Smoke
    break / Moving, Sprayer. Hover over any setting to see what it does. Drag the slider, press F5.
    To go back to the default, click the little circle-arrow next to the setting.

FILES
  game.gd       day, money, upgrades, saving (always loaded). Upgrade prices at the top.
  apartment.gd  the between-shifts screen (apartment.tscn)
  dialogue.txt  ALL the dialogue. Yours to write.
  dialogue.gd   reads dialogue.txt (you shouldn't need to touch it)
  main.tscn   the kitchen, dish pit, makeline, grill, alley
  main.gd     the shift: Sarah, Joel & Chef, tickets, machine, makeline, stress, HUD
  player.gd   you: walking, carrying, racking, spraying, smoking
  npc.gd      coworkers: walking, carrying plates, speech bubbles
  rack.gd     the peg rack
  plate.gd    dinner and bread plates, meals, sauce
  food.gd     food types and how tough they are
