DISH PIT SOUNDS

Drop audio files in this folder named exactly as below and they get used automatically.
Formats: .wav  .ogg  .mp3
Godot imports new files when you click back into the editor. Then press F5.

VARIANTS: add _1, _2, _3... to a name and one is picked at random each time.
  e.g. break_1.wav, break_2.wav, break_3.wav
  Every one-shot also gets a tiny random pitch wobble (+-4%) so repeats don't sound robotic.

MIXING: volume levels for every sound are in the MIX list at the top of sfx.gd
  (in dB: 0 = as recorded, -6 = about half). Anything not listed plays at 0 dB.

LOOPS (start/stop with a short fade; the whole file loops, so bounce them loop-ready)
  Tip: use .wav or .ogg for loops. MP3 adds a little silence at the start, which clicks/gaps.
  music              background music / kitchen radio. Muffled when you're out back.
  kitchen_ambience   room tone: hood fans, fryer, ticket printer, distant dining room
  alley_ambience     out back: traffic, AC units, night
  spray              the pre-rinse sprayer, while you hold click
  machine            dish machine running (comes from the machine)
  footsteps          while you walk (one loop of steps)
  smoking            during your smoke break (inhale/exhale bed)
  heartbeat          stress over 75%: fades in, louder the closer you get to 100%
                     (everything else goes muffled at the same time)

ONE-SHOTS
  pickup             grabbing a plate
  plate_down         setting a plate on a counter
  rack               standing a plate in the rack
  rack_slide         rack sliding across the sink bars / out of the machine
  machine_door       machine doors slamming shut / opening
  machine_done       end of the wash cycle
  makeline           putting clean plates up on the makeline
  break              a plate shattering on the floor
  splash             spraying yourself in the face
  lighter            lighting a cigarette (you, or Joel out back)
  walkout            when you rage-quit (game over)
  shift_over         you made it to close: end-of-shift screen
  request            a new request ticket goes up on the rail (ticket printer / call)
  request_done       you filled a request (ka-ching)
  request_missed     a request ran out of time
  buy                buying an upgrade at your apartment (ka-ching / bag rustle)

VOICES (come from the character, so they get quieter when far away)
  sarah_omg          Sarah's "omg"
  sarah_yap          plays on each line when Sarah is trapping you in a conversation
  you_reply          your "uh-huh / okay / right / that bitch / she said that?"
  joel_sup_homie     Joel's "sup homie"
  joel_hot           Joel's "Hot!" when he drops pans on the dish counter
  joel_talk          Joel talking to you (asking for pans/plates, giving you shit)
  chef_talk          Chef talking to you or checking Joel's plates
  sarah_talk         Sarah talking to you (the day 3 Brittany warning)
  brittany_talk      Brittany talking to you (not used yet)
  chef_order         Chef calling out a new ticket ("Ordering! Two burgers...")

Missing files are fine: spray, machine and break fall back to built-in placeholder
noise, everything else just stays silent until you add it.
