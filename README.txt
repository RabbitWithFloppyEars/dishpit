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
  Sarah (server) brings dirty plates from the dining room. Every 4th drop-off she traps
  you in a conversation. You can't leave. Press E / click to keep nodding.
  Joel (line cook) takes clean plates off the makeline and brings his dirty pans back
  to the dish pit. Every 5th pan run he goes out back for a smoke.
  Chef runs the pass, wanders over to watch you, and yells. Every yell adds a little stress.

THE SHIFT
  1. Grab dirty plates from the DIRTY counter (they come in stacks: white, green, pans), stand them up in the rack on the sink bars.
  2. Spray the rack. Food falls through the bars into the sink trap. Butter is stubborn.
  3. Aim at the rack and press E to slide it across into the MACHINE.
  4. Washed racks get pushed out onto the clean counter, which holds 3. If it's full,
	 the finished rack waits in the machine and you can't run another one.
  5. Unload clean racks (up to 8 plates in your hands), carry them to the MAKELINE, put them up.
  If the makeline runs out, Joel has nothing to plate on and everyone's stress goes up.

STRESS
  Goes up when you spray, rack, push racks, get splashed, get yelled at, break a plate,
  the pile gets big, food hits the floor, the makeline runs dry, or Sarah talks to you.
  Hit 100% and you walk out.
  The ONLY way it goes down is a smoke break: out the BACK DOOR, look at the blue crate
  by the dumpster, press E. The plates keep piling up while you're out there.

BREAKING THINGS
  Drop a plate on the floor (or let one fall off a counter) and it shatters. Chef will notice.

FILES
  main.tscn   the kitchen, dish pit, makeline, grill, alley
  main.gd     the shift: Sarah & Joel's routines, machine, makeline, stress, HUD
  player.gd   you: walking, carrying, racking, spraying, smoking. Tuning at the top.
  npc.gd      coworkers: walking, carrying plates, speech bubbles
  rack.gd     the peg rack
  plate.gd    dinner and bread plates, meals, sauce
  food.gd     food types and how tough they are
