extends Node3D
## Runs the shift: Sarah and Joel, dirty plates, the rack in the sink, the dish machine,
## the makeline, stress, smoke breaks, food cleanup, the chef, and the HUD.

# --- Where things are (metres). Move the level? Update these too. ---
const SINK_MIN := Vector3(-0.45, 0.5, -1.93)
const SINK_MAX := Vector3(0.45, 0.98, -1.37)
const RACK_IN_SINK := Vector3(0, 0.905, -1.65)      # sitting on the sink bars
const RACK_IN_MACHINE := Vector3(1.35, 0.905, -1.65)
const CLEAN_SLOTS := [Vector3(2.12, 0.905, -1.65), Vector3(2.68, 0.905, -1.65), Vector3(3.24, 0.905, -1.65)]
const DOOR_CLOSED_Y := 1.13
const DOOR_OPEN_Y := 1.46
const SPOTS := [
	Vector3(-2.05, 0.92, -1.82), Vector3(-1.75, 0.92, -1.82), Vector3(-1.45, 0.92, -1.82), Vector3(-1.15, 0.92, -1.82), Vector3(-0.85, 0.92, -1.82),
	Vector3(-2.05, 0.92, -1.48), Vector3(-1.75, 0.92, -1.48), Vector3(-1.45, 0.92, -1.48), Vector3(-1.15, 0.92, -1.48), Vector3(-0.85, 0.92, -1.48),
]
const STACK_MAX := 6              # most plates in one stack on the dirty counter
const STACK_GAP := 0.04           # height of each plate in a stack (plate + the food on it)
const MAKELINE_DINNER := Vector3(1.4, 0.9, 3.6)
const MAKELINE_BREAD := Vector3(2.5, 0.9, 3.6)
const MAKELINE_PAN := Vector3(0.95, 0.9, 3.6)
# Walking routes
const OUTSIDE_DINING := Vector3(-5.6, 0, 1.6)
const DINING_DOOR := Vector3(-3.7, 0, 1.6)
const MID_KITCHEN := Vector3(-1.5, 0, 0.6)
const DISH_DROP := Vector3(-1.45, 0, -0.9)          # middle of the dirty counter (Joel drops pans here)
const SARAH_DROP := Vector3(-0.95, 0, -0.9)         # Sarah's spot: your end of the counter, by the sink
const SARAH_STACK_TARGET := Vector3(-0.7, 0.92, -1.45)   # Sarah puts plates as close to this as she can
const JOEL_GRILL := Vector3(-1.2, 0, 2.85)
const JOEL_MAKELINE := Vector3(1.9, 0, 2.85)
const BACK_DOOR_IN := Vector3(3.6, 0, 1.0)
const BACK_DOOR_OUT := Vector3(4.6, 0, 1.0)
const ALLEY_SMOKE := Vector3(6.6, 0, -1.9)
const CHEF_PASS := Vector3(3.3, 0, 2.5)
const CHEF_MAKELINE := Vector3(2.6, 0, 2.85)

# --- Pacing ---
const START_DIRTY := 6
const SARAH_GAP_START := 22.0     # seconds between Sarah's trips at the start
const SARAH_GAP_MIN := 10.0       # ...and how busy it gets
const JOEL_SMOKE_EVERY := 5       # Joel takes a smoke break every 5th pan run
const JOEL_SMOKE_TIME := 20.0
const SARAH_YAP_EVERY := 4        # every 4th drop-off, Sarah traps you in a conversation
const WASH_TIME := 4.0
const BREAD_CHANCE := 0.4         # chance a plate Sarah brings back is a bread plate

# --- Service. Tickets come in; Joel and Chef need a clean PAN to cook each one
# --- and a clean PLATE to put it on. No pan or plate on the makeline = they're stuck and ask you.
const TICKET_GAP_START := 20.0    # seconds between new tickets at the start
const TICKET_GAP_MIN := 8.0       # ...and how busy it gets
const COOK_TIME := Vector2(7, 12) # seconds to cook one ticket
const BREAD_SIDE_CHANCE := 0.3    # chance a ticket also needs a bread plate
const START_MAKELINE := {"dinner": 4, "bread": 2, "pan": 3}
const JOEL_PAN_RUN_AT := 2        # Joel brings dirty pans back once this many have piled up at the grill
const ASK_AGAIN := 20.0           # seconds before a stuck cook asks you again
const CHEF_CHECK_FAIL := 0.2      # chance Chef sends Joel's plate back to get fixed
const SLAMMED_PILE := 10          # dirty plates waiting + a cook stuck = they give you shit about smoke breaks
const RIB_GAP := 25.0             # ...but not more often than this (seconds)

# --- Stress (0-100). Hit 100 and you walk out. ---
const STRESS_SPRAY := 0.45        # per second while spraying
const STRESS_RACK := 0.3          # per plate racked
const STRESS_PUSH := 1.0          # per rack pushed through
const PILE_OK := 12               # this many dirty plates waiting is just a normal night
const STRESS_PILE := 0.04         # per second, per dirty plate over PILE_OK
const STRESS_YAP := 0.8           # per line of Sarah talking at you
const STRESS_BREAK := 4.0         # breaking a plate
const STRESS_SPLASH := 1.0        # spraying yourself in the face
const STRESS_FLOOR := 1.0         # every 4th piece of food on the floor
const STRESS_CRUSTY := 1.0        # per plate that comes out of the machine still dirty
const STRESS_DIRTY_UP := 2.0      # putting a dirty plate up on the makeline
const STRESS_ASKED := 1.5         # a cook has to ask you for pans or plates
const STRESS_STUCK := 0.25        # per second while a cook is stuck waiting on you
const STRESS_SMOKE := 14.0        # per second on a smoke break (goes DOWN)
const SMOKE_TIME := 7.0

# Chef is busy running the line. He's nice to you; he just cares about getting food out.
const CHEF_LINES := {
	"start": ["Hey! Good to have you tonight.", "Big night, buddy. Keep the plates coming and we're golden."],
	"ordering": ["Ordering! Two burgers, one salmon!", "Ordering! Table twelve, three wings, one pasta!", "Ordering, six-top! Let's go!",
		"Fire table four!", "Ordering! Brunch for two, eggs over!", "Ordering! One fried rice, extra egg!"],
	"check_ok": ["Beautiful. Hands!", "Perfect. Sending it.", "Nice, Joel.", "That's the one. Hands please!"],
	"check_fix": ["Wipe that rim, Joel.", "More sauce. Come on, man.", "Joel. Garnish.", "That's for six, not twelve. ...Fine, send it."],
	"idle": ["Hands please!", "Where's my fries on twelve?", "Behind!", "Corner!", "Heard!", "How long on that burger?"],
	"ask_pan": ["Hey, could I get some pans when you get a sec?", "Pans when you can, my friend. I'm stuck."],
	"ask_dinner": ["Hey buddy, I'm out of plates! Need a few up here.", "Plates when you get a chance! Food's dying in the window."],
	"ask_bread": ["Couple bread plates when you can?", "Need a bread plate, buddy!"],
	"rib_smoking": ["You on another smoke break? Makeline's empty, buddy!", "Dishes first, cigarette after, buddy!", "Smoke break NOW? Look at that pile, man."],
	"rib": ["You sneaking smoke breaks back there? Makeline's empty!", "Did you go out back again? Line's dry, buddy."],
	"good": ["Look at that rack. You're a legend.", "Beautiful. Thank you!"],
	"broke": ["Eh, happens. Watch your feet.", "Don't worry about it, we got more.", "You good? Okay. Grab a broom later."],
	"dirty_makeline": ["Ah, that one's still got food on it, buddy. Run it again?"],
	"talk": ["Hey man! Need anything?", "You're doing great. Keep 'em coming.", "Can't talk, four tickets up. Love you though.", "Hands! ...oh, not you. You're good."],
}

const JOEL_LINES := {
	"ask_pan": ["Homie, I'm outta pans!", "Pans, homie. I got nothing to cook in."],
	"ask_dinner": ["Yo, I need plates, homie!", "No plates up here, bro."],
	"ask_bread": ["Need bread plates, homie."],
	"rib_smoking": ["Yo you smokin' without me? Makeline's dry, bro.", "Homie's out back and I'm cookin' in my hand."],
	"rib": ["You been smokin'? We got nothin' up here, bro.", "Homie, where you been? Makeline's dry."],
}

const SARAH_YAPS := [
	["Okay so you know Brittany? From patio?", "She told Marcus I took her six-top. Which. I did. But she was in the bathroom for like twenty minutes.", "And THEN she asks me to cover her Sunday.", "Like girl, I have brunch Sunday. Bottomless.", "Anyway I said yes. I'm so mad."],
	["Table nine asked if the salmon was ethically sourced.", "I said yes. I have no idea.", "Then they asked where from. I said 'the ocean.'", "He tipped eleven percent. ELEVEN.", "Who picks eleven? That's not a number people pick."],
	["My roommate's cat keeps sitting in my closet.", "Only my closet. Not hers.", "My aunt says cats can see auras.", "So basically my aura is closet-coded.", "I'm getting a crystal for it. Rose quartz probably."],
	["Okay don't tell anyone but Tyler texted me.", "'hey stranger.' At 1 AM. On a TUESDAY.", "I left him on read for six hours, which is huge for me.", "Then I sent him a four minute voice memo.", "It was mostly about Brittany, honestly."],
	["Mercury's in retrograde, did you know that?", "That's why the POS ate my whole ticket for table four.", "Kevin says it's because I hit void instead of send.", "But like. Why would void be RIGHT next to send.", "Mercury. That's why."],
	["I'm thinking about getting bangs.", "Everyone says don't get bangs. Which is exactly why I want bangs.", "Brittany got bangs last year and she looked like a Lego.", "Not in a bad way. Okay, in a bad way.", "Anyway I'm getting bangs Thursday."],
	["This lady wanted her well-done steak 'pink in the middle.'", "I told Joel and he stared at the wall for a full minute.", "Then he said 'sup homie' to the steak.", "I think he's going through something.", "She sent it back anyway. Too pink."],
]
const YOU_REPLIES := ["Uh-huh.", "Okay.", "Right.", "That bitch.", "She said that?"]

var score := 0
var pile := 0
var floor_food := 0
var stress := 0.0
var game_over := false
var smoking := 0.0
var rack: Rack                       # the rack on the sink, being loaded and sprayed
var machine_rack: Rack = null        # the rack inside the machine
var clean_racks: Array = [null, null, null]   # racks on the clean counter, nearest the machine first
var washing := false
var wash_left := 0.0
var pan_pile := 0
var makeline := START_MAKELINE.duplicate()
var tickets := 0                     # orders waiting to be cooked
var window := 0                      # Joel's plates waiting for Chef to check them
var dirty_pans_grill := 0            # used pans piling up at the grill until Joel brings them over
var _last_ask := {}                  # what was last asked for, and when
var stuck := {}                      # cook name -> what they're waiting on ("pan", "dinner", "bread")
var sarah: Npc
var joel: Npc
var chef_npc: Npc
var talking := false              # Sarah has you trapped in a conversation
var joel_smoking := false
var _yap_lines: Array = []
var _yap_i := 0
var _yap_reply := false
var _yap_count := 0
var _crash := 0.0
var _spot_plates: Array = []   # one stack (Array of plates, bottom first) per spot on the dirty counter
var _elapsed := 0.0
var _check_timer := 0.0
var _chef_timer := 0.0
var _last_rib := -30.0
var _stack_nodes := {}

var _score_label: Label
var _pile_label: Label
var _machine_label: Label
var _makeline_label: Label
var _hint_label: Label
var _chef_label: Label
var _chef_panel: PanelContainer
var _splash_layer: Control
var _stress_bar: ProgressBar
var _stress_fill: StyleBoxFlat
var _vignette: ColorRect
var _over_panel: PanelContainer
var _over_label: Label
var _talk_panel: PanelContainer
var _talk_name: Label
var _talk_text: Label
var _talk_you: Label

signal yap_done
var _steam: CPUParticles3D
var _hum: AudioStreamGeneratorPlayback
var _hum_vol := 0.0
var _hum_noise := 0.0

@onready var player: CharacterBody3D = $Player
@onready var door_in: Node3D = $Level/DoorIn
@onready var door_out: Node3D = $Level/DoorOut


func _enter_tree() -> void:
	add_to_group("world")  # plates and racks use this to find the level


func _ready() -> void:
	randomize()
	_setup_restart_key()
	for i in SPOTS.size():
		_spot_plates.append([])
	pile = START_DIRTY
	_build_hud()
	_build_machine_fx()
	_build_makeline_stacks()
	_new_rack()
	_spawn_coworkers()
	say_to_you(chef_npc, CHEF_LINES.start.pick_random())
	_sarah_loop()
	_ticket_loop()
	_joel_loop()
	_chef_loop()


func _setup_restart_key() -> void:
	if not InputMap.has_action("restart"):
		InputMap.add_action("restart")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_R
		InputMap.action_add_event("restart", ev)


func _unhandled_input(event: InputEvent) -> void:
	if game_over and event.is_action_pressed("restart"):
		Sfx.stop_all()
		get_tree().reload_current_scene()
	if talking and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") \
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)):
		advance_yap()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if game_over:
		return
	_elapsed += delta
	_check_timer += delta
	if _check_timer >= 0.15:
		_check_timer = 0.0
		_fill_spots()
		_check_slammed()
		_check_food(0.15)
		_check_broken()
	if washing:
		wash_left = max(0.0, wash_left - delta)
	_update_stress(delta)
	_update_hud(delta)


func _process(_delta: float) -> void:
	var outside := player.global_position.x > 4.15
	Sfx.loop("music", not game_over)
	Sfx.set_loop_offset("music", -14.0 if outside else 0.0)   # muffled through the back door
	Sfx.loop("kitchen_ambience", not outside and not game_over)
	Sfx.loop("alley_ambience", outside and not game_over)
	Sfx.loop("smoking", smoking > 0.0)
	if _hum == null:
		return
	var running := washing and wash_left > 0.0
	Sfx.loop("machine", running, RACK_IN_MACHINE + Vector3.UP * 0.4)
	_hum_vol = lerp(_hum_vol, 0.35 if running and not Sfx.has("machine") else 0.0, 0.05)
	for i in _hum.get_frames_available():
		_hum_noise = _hum_noise * 0.97 + randf_range(-1.0, 1.0) * 0.03
		_crash *= 0.9996
		var s := _hum_noise * 6.0 * _hum_vol + randf_range(-1.0, 1.0) * _crash
		_hum.push_frame(Vector2.ONE * s)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


# ---------------- Coworkers ----------------

func _spawn_coworkers() -> void:
	sarah = Npc.new()
	add_child(sarah)
	sarah.setup("Sarah", "server", "omg", {
		"shirt": Color(0.2, 0.55, 0.55), "pants": Color(0.22, 0.3, 0.48), "sleeves": "short",
		"skin": Color(0.93, 0.76, 0.64), "hair": Color(0.45, 0.28, 0.14),
		"apron": Color(0.06, 0.06, 0.07), "apron_style": "waist"})
	sarah.global_position = OUTSIDE_DINING
	sarah.visible = false
	sarah.voice = "sarah_omg"

	joel = Npc.new()
	add_child(joel)
	joel.setup("Joel", "line cook", "sup homie", {
		"shirt": Color(0.07, 0.07, 0.08), "pants": Color(0.2, 0.32, 0.55), "sleeves": "short",
		"skin": Color(0.95, 0.8, 0.7), "hair": Color(0.75, 0.3, 0.12), "hair_style": "short",
		"mustache": Color(0.68, 0.27, 0.1), "flatbill": Color(0.1, 0.1, 0.12), "tattoos": true,
		"apron": Color(0.18, 0.45, 0.25), "apron_style": "bib"})
	joel.global_position = JOEL_GRILL
	joel.face(Vector3(0, 0, 1))
	joel.voice = "joel_sup_homie"

	chef_npc = Npc.new()
	add_child(chef_npc)
	chef_npc.setup("Chef", "head chef", "Get back to work.", {
		"shirt": Color(0.96, 0.96, 0.94), "pants": Color(0.3, 0.3, 0.32),
		"skin": Color(0.78, 0.6, 0.48), "goatee": Color(0.2, 0.15, 0.12),
		"toque": Color(0.98, 0.98, 0.98), "scale": 1.08})
	chef_npc.global_position = CHEF_PASS
	chef_npc.face(Vector3(-1, 0, -0.4))


## Sarah busses tables and brings the dirty plates back to the dish pit.
## She's annoying, but she stacks them and puts them right by the sink for you.
## Every 4th time, she stops to tell you about her life.
func _sarah_loop() -> void:
	await _wait(6.0)
	while is_inside_tree() and not game_over:
		var n := randi_range(2, 5)
		sarah.visible = true
		sarah.carry(n)
		sarah.walk([DINING_DOOR, MID_KITCHEN, SARAH_DROP])
		await sarah.arrived
		sarah.face(Vector3(0, 0, -1))
		sarah.say()
		pile += n
		_fill_spots(true)   # put them all down now (any that don't fit wait in the pile)
		Sfx.play("plate_down", sarah.global_position + Vector3.UP)
		sarah.carry(0)
		_yap_count += 1
		await _wait(1.2)
		if _yap_count % SARAH_YAP_EVERY == 0 and not game_over:
			sarah.face(player.global_position - sarah.global_position)
			_start_yap()
			await yap_done
		sarah.walk([MID_KITCHEN, DINING_DOOR, OUTSIDE_DINING])
		await sarah.arrived
		sarah.visible = false
		await _wait(max(SARAH_GAP_MIN, SARAH_GAP_START - _elapsed / 15.0) * randf_range(0.8, 1.2))


# ---------------- Service: tickets, cooking, plating ----------------

## New orders print on the ticket machine and Chef calls them out.
func _ticket_loop() -> void:
	await _wait(4.0)
	while is_inside_tree() and not game_over:
		tickets += 1
		if randf() < 0.6:
			chef_npc.say(CHEF_LINES.ordering.pick_random(), 2.5)
			Sfx.play("chef_order", chef_npc.global_position + Vector3.UP * 1.7)
		await _wait(max(TICKET_GAP_MIN, TICKET_GAP_START - _elapsed / 12.0) * randf_range(0.7, 1.3))


## A cook grabs a clean pan or plate ("pan", "dinner", "bread") off the makeline.
## If there isn't one, they're stuck: they ask you for it and wait until you bring some.
func _take_from_makeline(cook: Npc, kind: String) -> void:
	var asked_at := -INF
	while makeline[kind] <= 0 and not game_over:
		stuck[cook.display_name] = kind
		if _elapsed - asked_at > ASK_AGAIN:
			asked_at = _elapsed
			if _elapsed - _last_ask.get(kind, -INF) > ASK_AGAIN * 0.5:   # the other cook just asked for it
				_last_ask[kind] = _elapsed
				_ask_for(cook, kind)
		await _wait(0.5)
	stuck.erase(cook.display_name)
	if game_over:
		return
	makeline[kind] -= 1
	_refresh_makeline()


func _ask_for(cook: Npc, kind: String) -> void:
	var lines: Dictionary = CHEF_LINES if cook == chef_npc else JOEL_LINES
	say_to_you(cook, lines["ask_" + kind].pick_random())
	add_stress(STRESS_ASKED)


## Joel cooks at the grill. Each ticket: grab a clean pan, cook, grab a clean plate,
## put it up in the window for Chef to check. When dirty pans pile up he brings them
## over to the dish pit ("Hot!"). Every 5th pan run he goes out back for a smoke.
func _joel_loop() -> void:
	var pan_runs := 0
	while is_inside_tree() and not game_over:
		if tickets <= 0:
			await _wait(1.0)
			continue
		tickets -= 1
		var bread := randf() < BREAD_SIDE_CHANCE
		# Grab a clean pan
		joel.walk([JOEL_MAKELINE])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		await _take_from_makeline(joel, "pan")
		if game_over:
			return
		joel.carry(1, "pan")
		joel.walk([JOEL_GRILL])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		joel.carry(0)
		# Cook
		await _wait(randf_range(COOK_TIME.x, COOK_TIME.y))
		dirty_pans_grill += 1
		# Plate it
		joel.walk([JOEL_MAKELINE])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		await _take_from_makeline(joel, "dinner")
		if bread:
			await _take_from_makeline(joel, "bread")
		if game_over:
			return
		await _wait(1.0)
		window += 1    # up in the window for Chef to check
		if dirty_pans_grill < JOEL_PAN_RUN_AT:
			joel.walk([JOEL_GRILL])
			await joel.arrived
			joel.face(Vector3(0, 0, 1))
			continue
		# Pan run: grab the dirty pans off the grill and drop them wherever at the dish pit
		var pans: int = min(dirty_pans_grill, 3)
		dirty_pans_grill -= pans
		joel.walk([JOEL_GRILL])
		await joel.arrived
		joel.carry(pans, "pan")
		joel.walk([Vector3(-0.6, 0, 1.6), DISH_DROP])
		await joel.arrived
		joel.face(Vector3(0, 0, -1))
		joel.say("Hot!", 1.5)
		Sfx.play("joel_hot", joel.global_position + Vector3.UP * 1.6)
		pan_pile += pans
		_fill_spots(true)
		Sfx.play("plate_down", joel.global_position + Vector3.UP)
		joel.carry(0)
		pan_runs += 1
		await _wait(1.0)
		if pan_runs % JOEL_SMOKE_EVERY == 0:
			joel_smoking = true
			joel.walk([Vector3(2.4, 0, 0.6), BACK_DOOR_IN, BACK_DOOR_OUT, ALLEY_SMOKE])
			await joel.arrived
			joel.face(Vector3(0.5, 0, -1))
			joel.smoke(true)
			Sfx.play("lighter", joel.global_position + Vector3.UP * 1.5)
			await _wait(JOEL_SMOKE_TIME)
			joel.smoke(false)
			joel.walk([BACK_DOOR_OUT, BACK_DOOR_IN, Vector3(1.0, 0, 2.0), JOEL_GRILL])
			await joel.arrived
			joel_smoking = false
		else:
			joel.walk([Vector3(-0.6, 0, 1.6), JOEL_GRILL])
			await joel.arrived
		joel.face(Vector3(0, 0, 1))


## Chef runs the pass. He checks every plate Joel puts up, and cooks tickets
## himself when he's free. He doesn't have time to watch you.
func _chef_loop() -> void:
	while is_inside_tree() and not game_over:
		if window > 0:
			# Quality check on Joel's food
			window -= 1
			chef_npc.face(Vector3(-1, 0, 0.3))
			await _wait(1.5)
			var fix := randf() < CHEF_CHECK_FAIL
			chef_npc.say(CHEF_LINES.check_fix.pick_random() if fix else CHEF_LINES.check_ok.pick_random(), 2.2)
			Sfx.play("chef_talk", chef_npc.global_position + Vector3.UP * 1.7)
			await _wait(3.0 if fix else 1.0)
		elif tickets > 0 and not joel_smoking and tickets < 2:
			# Joel's got it. Keep the line moving.
			await _wait(1.0)
		elif tickets > 0:
			# Cook one himself
			tickets -= 1
			chef_npc.walk([CHEF_MAKELINE])
			await chef_npc.arrived
			chef_npc.face(Vector3(0, 0, 1))
			await _take_from_makeline(chef_npc, "pan")
			chef_npc.walk([CHEF_PASS])
			await chef_npc.arrived
			chef_npc.face(Vector3(-1, 0, -0.4))
			await _wait(randf_range(COOK_TIME.x, COOK_TIME.y))
			dirty_pans_grill += 1    # Joel takes Chef's pans back too
			chef_npc.walk([CHEF_MAKELINE])
			await chef_npc.arrived
			chef_npc.face(Vector3(0, 0, 1))
			await _take_from_makeline(chef_npc, "dinner")
			if randf() < BREAD_SIDE_CHANCE:
				await _take_from_makeline(chef_npc, "bread")
			chef_npc.say(CHEF_LINES.check_ok.pick_random(), 2.0)
			chef_npc.walk([CHEF_PASS])
			await chef_npc.arrived
			chef_npc.face(Vector3(-1, 0, -0.4))
		else:
			await _wait(randf_range(3.0, 6.0))
			if randf() < 0.3:
				chef_npc.say(CHEF_LINES.idle.pick_random(), 2.0)


## Dishes piled up AND a cook stuck with nothing on the makeline: now they give
## you shit about smoke breaks. (Harder if you're actually out back smoking.)
func _check_slammed() -> void:
	if stuck.is_empty() or dirty_waiting() < SLAMMED_PILE or _elapsed - _last_rib < RIB_GAP:
		return
	_last_rib = _elapsed
	var key := "rib_smoking" if smoking > 0.0 else "rib"
	if not joel_smoking and randf() < 0.5:
		say_to_you(joel, JOEL_LINES[key].pick_random())
	else:
		say_to_you(chef_npc, CHEF_LINES[key].pick_random())


# ---------------- Sarah's yapping ----------------

func _start_yap() -> void:
	talking = true
	_yap_lines = SARAH_YAPS.pick_random()
	_yap_i = 0
	_yap_reply = false
	_show_yap()
	_talk_panel.visible = true


func advance_yap() -> void:
	if not talking:
		return
	if not _yap_reply:
		_yap_reply = true    # you nod along
	else:
		_yap_reply = false
		_yap_i += 1
		if _yap_i >= _yap_lines.size():
			talking = false
			_talk_panel.visible = false
			yap_done.emit()
			return
	_show_yap()


func _show_yap() -> void:
	_talk_text.text = _yap_lines[_yap_i]
	if _yap_reply:
		_talk_you.text = "You: " + YOU_REPLIES.pick_random()
		Sfx.play("you_reply")
	else:
		Sfx.play("sarah_yap", sarah.global_position + Vector3.UP * 1.6)
		_talk_you.text = ""
		add_stress(STRESS_YAP)
		sarah.say("omg" if randf() < 0.3 else "...", 1.5)


# ---------------- Plates ----------------

## Moves waiting plates onto the dirty counter (one at a time, or all that fit).
## Plates always stack on the same kind (white on white, green on green, pans on pans).
##   pile     = Sarah's plates (and rewashes): stacked at YOUR end, by the sink.
##   pan_pile = Joel's pans: he doesn't care, they go wherever.
func _fill_spots(all := false) -> void:
	while pile > 0 or pan_pile > 0:
		if pan_pile > 0 and _place("pan", false):
			pan_pile -= 1
		elif pile > 0 and _place("bread" if randf() < BREAD_CHANCE else "dinner", true):
			pile -= 1
		else:
			return   # counter is full; the rest wait in the pile
		if not all:
			return


func _place(t: String, by_sink: bool) -> bool:
	var i := _spot_for(t, by_sink)
	if i < 0:
		return false
	var stack: Array = _spot_plates[i]
	var plate := Plate.new()
	plate.setup(t)
	plate.state = "spot"
	plate.spot_index = i
	plate.freeze = true
	plate.position = SPOTS[i] + Vector3.UP * STACK_GAP * stack.size()
	plate.rotation.y = randf() * TAU
	add_child(plate)
	stack.append(plate)
	return true


## Which spot a new plate of type t goes on: an empty spot or a same-kind stack
## with room. by_sink = the one closest to the sink (Sarah); otherwise any old one (Joel).
## -1 if there's nowhere to put it.
func _spot_for(t: String, by_sink: bool) -> int:
	var options := []
	for i in SPOTS.size():
		var stack: Array = _spot_plates[i]
		if stack.is_empty() or (stack.back().type == t and stack.size() < STACK_MAX):
			options.append(i)
	if options.is_empty():
		return -1
	if not by_sink:
		return options.pick_random()
	var best: int = options[0]
	for i in options:
		if SPOTS[i].distance_to(SARAH_STACK_TARGET) < SPOTS[best].distance_to(SARAH_STACK_TARGET):
			best = i
	return best


## The plate you actually get when you grab a stack: the one on top.
func top_plate(plate: Plate) -> Plate:
	if plate.state != "spot" or plate.spot_index < 0:
		return plate
	return _spot_plates[plate.spot_index].back()


## The player picked a plate off the dirty counter.
func plate_taken(plate: Plate) -> void:
	if plate.spot_index >= 0:
		_spot_plates[plate.spot_index].erase(plate)
		plate.spot_index = -1


func dirty_waiting() -> int:
	var n := pile + pan_pile
	for stack in _spot_plates:
		n += stack.size()
	return n


func _new_rack() -> void:
	rack = Rack.new()
	rack.position = RACK_IN_SINK
	rack.scale = Vector3.ONE * 0.01
	add_child(rack)
	create_tween().tween_property(rack, "scale", Vector3.ONE, 0.25)


func is_clean_rack(r: Rack) -> bool:
	return r != null and r in clean_racks


# ---------------- Makeline ----------------

## The player put clean plates on the makeline. Returns how many were accepted.
func deliver(plates: Array) -> int:
	var n := 0
	for p in plates:
		if not p.clean:
			say_to_you(chef_npc, CHEF_LINES.dirty_makeline.pick_random())
			add_stress(STRESS_DIRTY_UP)
			continue
		makeline[p.type] += 1
		p.queue_free()
		n += 1
	score += n
	if n > 0:
		Sfx.play("makeline")
	_refresh_makeline()
	return n


func _build_makeline_stacks() -> void:
	for t in ["dinner", "bread", "pan"]:
		var holder := Node3D.new()
		holder.position = {"dinner": MAKELINE_DINNER, "bread": MAKELINE_BREAD, "pan": MAKELINE_PAN}[t]
		add_child(holder)
		_stack_nodes[t] = holder
	_refresh_makeline()


func _refresh_makeline() -> void:
	for t in _stack_nodes:
		var holder: Node3D = _stack_nodes[t]
		for c in holder.get_children():
			c.queue_free()
		var r: float = Plate.TYPES[t].radius
		var shown: int = min(makeline[t], 30)
		for i in shown:
			var m := CylinderMesh.new()
			m.top_radius = r
			m.bottom_radius = r * 0.72
			m.height = 0.02
			m.radial_segments = Plate.TYPES[t].sides
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Plate.TYPES[t].clean
			mat.roughness = 0.22
			m.material = mat
			var mi := MeshInstance3D.new()
			mi.mesh = m
			mi.position.y = 0.01 + i * 0.016
			holder.add_child(mi)


# ---------------- Dish machine ----------------

## Slide the sink rack across the bars into the machine.
func push_rack(r: Rack) -> void:
	if r != rack:
		return
	if machine_rack != null:
		notice("Machine's still running." if washing else "Clean counter's full. Unload a rack first.")
		return
	if r.plates().is_empty():
		return
	machine_rack = r
	washing = true
	wash_left = WASH_TIME
	add_stress(STRESS_PUSH)
	for p in r.plates():
		p.state = "washing"
	Sfx.play("rack_slide", RACK_IN_SINK)
	var tw := create_tween()
	tw.tween_property(r, "position", RACK_IN_MACHINE, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_new_rack)
	tw.tween_callback(func(): Sfx.play("machine_door", RACK_IN_MACHINE))
	tw.tween_property(door_in, "position:y", DOOR_CLOSED_Y, 0.25)
	tw.parallel().tween_property(door_out, "position:y", DOOR_CLOSED_Y, 0.25)
	tw.tween_callback(func(): _steam.emitting = true)
	tw.tween_interval(WASH_TIME)
	tw.tween_callback(func(): _steam.emitting = false)
	tw.tween_callback(func(): Sfx.play("machine_door", RACK_IN_MACHINE))
	tw.tween_property(door_in, "position:y", DOOR_OPEN_Y, 0.25)
	tw.parallel().tween_property(door_out, "position:y", DOOR_OPEN_Y, 0.25)
	tw.tween_callback(_finish_wash.bind(r))


func _finish_wash(r: Rack) -> void:
	washing = false
	Sfx.play("machine_done", RACK_IN_MACHINE)
	var good := 0
	var bad := 0
	for p in r.plates():
		p.rinse(1.0)  # the machine takes care of leftover sauce...
		if p.clean:   # ...but not food you didn't spray off
			p.state = "done"
			good += 1
		else:
			bad += 1
			r.remove_plate(p)
			if p.type == "pan":
				pan_pile += 1
			else:
				pile += 1
			p.queue_free()
	if bad > 0:
		notice("%d came out crusty. Back on the pile. (Spray 'em better first.)" % bad)
		add_stress(STRESS_CRUSTY * bad)
	elif good >= 8:
		say_to_you(chef_npc, CHEF_LINES.good.pick_random())
	_try_unload_machine()


## Push the finished rack out onto the clean counter. It shoves the racks already
## there further down the counter, like the real thing. If all 3 spots are full,
## the rack waits in the machine (and the machine is blocked).
func _try_unload_machine() -> void:
	if machine_rack == null or washing:
		return
	if machine_rack.plates().is_empty():
		var empty := machine_rack
		machine_rack = null
		_remove_rack(empty)
		return
	var gap := clean_racks.find(null)
	if gap < 0:
		notice("Clean counter's full. Unload a rack so the machine can empty.")
		return
	for i in range(gap, 0, -1):
		clean_racks[i] = clean_racks[i - 1]
		create_tween().tween_property(clean_racks[i], "position", CLEAN_SLOTS[i], 0.5)
	clean_racks[0] = machine_rack
	create_tween().tween_property(machine_rack, "position", CLEAN_SLOTS[0], 0.5)
	Sfx.play("rack_slide", RACK_IN_MACHINE)
	machine_rack = null


## Called when plates are taken out of a clean rack. Empty racks go back on the stack.
func check_landing(r: Rack) -> void:
	var i := clean_racks.find(r)
	if i < 0 or not r.plates().is_empty():
		return
	clean_racks[i] = null
	_remove_rack(r)
	_try_unload_machine()


func _remove_rack(r: Rack) -> void:
	var tw := create_tween()
	tw.tween_property(r, "scale", Vector3.ONE * 0.01, 0.25)
	tw.tween_callback(r.queue_free)


func _build_machine_fx() -> void:
	_steam = CPUParticles3D.new()
	_steam.emitting = false
	_steam.amount = 60
	_steam.lifetime = 1.6
	_steam.position = Vector3(1.35, 1.72, -1.65)
	_steam.direction = Vector3.UP
	_steam.spread = 25.0
	_steam.initial_velocity_min = 0.2
	_steam.initial_velocity_max = 0.5
	_steam.gravity = Vector3(0, 0.15, 0)
	_steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_steam.emission_box_extents = Vector3(0.35, 0.02, 0.3)
	_steam.scale_amount_min = 0.5
	_steam.scale_amount_max = 1.6
	var puff := SphereMesh.new()
	puff.radius = 0.06
	puff.height = 0.12
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1, 0.18)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = m
	_steam.mesh = puff
	add_child(_steam)

	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.15
	var ap := AudioStreamPlayer.new()
	ap.stream = gen
	add_child(ap)
	ap.play()
	_hum = ap.get_stream_playback() as AudioStreamGeneratorPlayback


# ---------------- Stress & smoke breaks ----------------

func add_stress(amount: float) -> void:
	if game_over or (amount < 0.0 and smoking <= 0.0):
		return
	stress = clamp(stress + amount, 0.0, 100.0)
	if stress >= 100.0:
		_meltdown()


func _update_stress(delta: float) -> void:
	if smoking > 0.0:
		smoking -= delta
		add_stress(-STRESS_SMOKE * delta)
		return
	# Stress only ever goes down on a smoke break
	if player.spraying:
		add_stress(STRESS_SPRAY * delta)
	var over: int = max(0, dirty_waiting() - PILE_OK)
	if over > 0:
		add_stress(STRESS_PILE * over * delta)
	if not stuck.is_empty():
		add_stress(STRESS_STUCK * delta)   # the line is waiting on you


func start_smoke() -> void:
	if smoking > 0.0:
		return
	smoking = SMOKE_TIME


func stop_smoke() -> void:
	smoking = 0.0


func _meltdown() -> void:
	game_over = true
	smoking = 0.0
	Sfx.stop_all()
	Sfx.play("walkout")
	_over_label.text = "You threw your apron in the dumpster and walked out.\n\nPlates put up: %d\nShift length: %d:%02d\n\nPress R to clock back in" % [score, int(_elapsed) / 60, int(_elapsed) % 60]
	_over_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# ---------------- Broken plates ----------------

func _check_broken() -> void:
	for p in get_tree().get_nodes_in_group("plates"):
		if p.state == "loose" and p.global_position.y < 0.15:
			shatter(p)


func shatter(p: Plate) -> void:
	var colour: Color = p.mat.albedo_color
	var at := p.global_position
	p.remove_from_group("plates")
	p.queue_free()
	for i in randi_range(6, 9):
		var shard := RigidBody3D.new()
		shard.mass = 0.05
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(randf_range(0.03, 0.08), 0.012, randf_range(0.02, 0.06))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = colour
		b.material = mat
		mi.mesh = b
		shard.add_child(mi)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = b.size
		cs.shape = sh
		shard.add_child(cs)
		add_child(shard)
		shard.global_position = at + Vector3(0, 0.05, 0)
		shard.linear_velocity = Vector3(randf_range(-1.5, 1.5), randf_range(1.0, 2.5), randf_range(-1.5, 1.5))
		shard.angular_velocity = Vector3(randf_range(-15, 15), randf_range(-15, 15), randf_range(-15, 15))
		var tw := shard.create_tween()
		tw.tween_interval(4.0)
		tw.tween_property(shard, "scale", Vector3.ONE * 0.01, 0.4)
		tw.tween_callback(shard.queue_free)
	if not Sfx.play("break", at):
		_crash = 0.9   # built-in crash if no break file
	say_to_you(chef_npc, CHEF_LINES.broke.pick_random())
	add_stress(STRESS_BREAK)


# ---------------- Food cleanup ----------------

func _in_box(p: Vector3, lo: Vector3, hi: Vector3) -> bool:
	return p.x > lo.x and p.x < hi.x and p.y > lo.y and p.y < hi.y and p.z > lo.z and p.z < hi.z


func _check_food(dt: float) -> void:
	for f in get_tree().get_nodes_in_group("food"):
		var food := f as Food
		var pos := food.global_position
		if _in_box(pos, SINK_MIN, SINK_MAX):
			# Fell through the bars into the sink trap (or got stuck on a bar for a bit)
			food.floor_time += dt
			if pos.y < 0.65 or food.floor_time > 1.5:
				food.vanish()
		elif pos.y < 0.25:
			food.floor_time += dt
			if food.floor_time > 1.5:
				floor_food += 1
				food.vanish()
				if floor_food % 4 == 1:
					add_stress(STRESS_FLOOR)
		if pos.y < -2.0:
			food.queue_free()


# ---------------- HUD ----------------

func set_hint(text: String) -> void:
	if _hint_label:
		_hint_label.text = text


## A coworker says something to you: speech bubble over them + the box at the top of the screen.
func say_to_you(who: Npc, text: String) -> void:
	_chef_label.text = who.display_name.to_upper() + ": " + text
	_chef_panel.visible = true
	_chef_timer = 3.2
	who.say(text, 3.2)
	var voice := "chef_talk" if who == chef_npc else "joel_talk"
	Sfx.play(voice, who.global_position + Vector3.UP * 1.7)


## Something you notice yourself (rack full, machine busy...). No one's talking.
func notice(text: String) -> void:
	_chef_label.text = text
	_chef_panel.visible = true
	_chef_timer = 3.2


func splash() -> void:
	# Water drops on the "camera" when you spray a plate head-on up close.
	add_stress(STRESS_SPLASH)
	Sfx.play("splash")
	var vp := get_viewport().get_visible_rect().size
	for i in randi_range(2, 4):
		var drop := Panel.new()
		var sb := StyleBoxFlat.new()
		var size := randf_range(40, 140)
		sb.bg_color = Color(0.78, 0.9, 1.0, 0.42)
		sb.border_color = Color(1, 1, 1, 0.5)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(int(size / 2))
		drop.add_theme_stylebox_override("panel", sb)
		drop.size = Vector2(size, size * randf_range(0.9, 1.1))
		drop.position = Vector2(randf_range(0, vp.x - size), randf_range(0, vp.y - size))
		drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_splash_layer.add_child(drop)
		var tw := create_tween().set_parallel()
		tw.tween_property(drop, "modulate:a", 0.0, randf_range(1.8, 3.2))
		tw.tween_property(drop, "position:y", drop.position.y + randf_range(20, 70), 3.0)
		tw.chain().tween_callback(drop.queue_free)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)

	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.color = Color(0.7, 0.0, 0.0, 0.0)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_vignette)

	_splash_layer = Control.new()
	_splash_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_splash_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_splash_layer)

	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 28)
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cross.position -= Vector2(10, 20)
	cross.size = Vector2(20, 40)
	hud.add_child(cross)

	var box := VBoxContainer.new()
	box.position = Vector2(20, 16)
	hud.add_child(box)
	_score_label = _big_label(box, 30)
	_pile_label = _big_label(box, 20)
	_machine_label = _big_label(box, 20)
	_makeline_label = _big_label(box, 20)

	# Stress meter, top right
	var sbox := VBoxContainer.new()
	sbox.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sbox.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sbox.position += Vector2(-20, 16)
	sbox.custom_minimum_size = Vector2(260, 0)
	var sl := _big_label(sbox, 20)
	sl.text = "Stress"
	_stress_bar = ProgressBar.new()
	_stress_bar.max_value = 100.0
	_stress_bar.show_percentage = false
	_stress_bar.custom_minimum_size = Vector2(260, 22)
	_stress_fill = StyleBoxFlat.new()
	_stress_fill.bg_color = Color(0.3, 0.8, 0.4)
	_stress_fill.set_corner_radius_all(6)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bg.set_corner_radius_all(6)
	_stress_bar.add_theme_stylebox_override("fill", _stress_fill)
	_stress_bar.add_theme_stylebox_override("background", bg)
	sbox.add_child(_stress_bar)
	hud.add_child(sbox)

	_hint_label = Label.new()
	_hint_label.add_theme_font_size_override("font_size", 20)
	_hint_label.add_theme_constant_override("outline_size", 6)
	_hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_label.position.y -= 70
	hud.add_child(_hint_label)

	_chef_panel = _panel(Color(1, 1, 1, 0.95))
	_chef_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_chef_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_chef_panel.position.y = 16
	_chef_label = Label.new()
	_chef_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_chef_label.add_theme_font_size_override("font_size", 22)
	_chef_panel.add_child(_chef_label)
	_chef_panel.visible = false
	hud.add_child(_chef_panel)

	_talk_panel = _panel(Color(0.98, 0.97, 0.94, 0.97))
	_talk_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_talk_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_talk_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_talk_panel.position.y -= 40
	_talk_panel.custom_minimum_size = Vector2(820, 0)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 8)
	_talk_panel.add_child(tv)
	_talk_name = Label.new()
	_talk_name.text = "Sarah"
	_talk_name.add_theme_font_size_override("font_size", 22)
	_talk_name.add_theme_color_override("font_color", Color(0.15, 0.5, 0.5))
	tv.add_child(_talk_name)
	_talk_text = Label.new()
	_talk_text.add_theme_font_size_override("font_size", 24)
	_talk_text.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_talk_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_talk_text.custom_minimum_size = Vector2(780, 0)
	tv.add_child(_talk_text)
	_talk_you = Label.new()
	_talk_you.add_theme_font_size_override("font_size", 22)
	_talk_you.add_theme_color_override("font_color", Color(0.45, 0.2, 0.1))
	tv.add_child(_talk_you)
	var th := Label.new()
	th.text = "E / click to keep nodding"
	th.add_theme_font_size_override("font_size", 15)
	th.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	th.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tv.add_child(th)
	_talk_panel.visible = false
	hud.add_child(_talk_panel)

	_over_panel = _panel(Color(0.08, 0.06, 0.06, 0.95))
	_over_panel.set_anchors_preset(Control.PRESET_CENTER)
	_over_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_over_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_over_label = Label.new()
	_over_label.add_theme_font_size_override("font_size", 26)
	_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over_panel.add_child(_over_label)
	_over_panel.visible = false
	hud.add_child(_over_panel)


func _panel(colour: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = colour
	sb.border_color = Color.BLACK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _big_label(parent: Node, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	parent.add_child(l)
	return l


func _update_hud(delta: float) -> void:
	_score_label.text = "Plates put up: %d" % score
	var waiting := dirty_waiting()
	_pile_label.text = "Dirty plates waiting: %d" % waiting
	_pile_label.add_theme_color_override("font_color", Color(1, 0.4, 0.3) if waiting >= 12 else Color.WHITE)
	var full := clean_racks.count(null) == 0
	if washing:
		_machine_label.text = "Machine: washing... %d" % ceil(wash_left)
	elif machine_rack:
		_machine_label.text = "Machine: done, but the clean counter is full!"
	else:
		_machine_label.text = "Machine: ready"
	_machine_label.text += "   ·   Clean racks: %d/3" % (3 - clean_racks.count(null))
	_machine_label.add_theme_color_override("font_color", Color(1, 0.4, 0.3) if full else Color.WHITE)
	var line_text := "Makeline: %d dinner · %d bread · %d pans   ·   Tickets: %d" % [makeline.dinner, makeline.bread, makeline.pan, tickets]
	var names := {"pan": "PANS", "dinner": "PLATES", "bread": "BREAD PLATES"}
	for cook in stuck:
		line_text += "\n%s needs %s!" % [cook, names[stuck[cook]]]
	_makeline_label.text = line_text
	_makeline_label.add_theme_color_override("font_color", Color(1, 0.4, 0.3) if not stuck.is_empty() else Color.WHITE)

	_stress_bar.value = stress
	_stress_fill.bg_color = Color(0.3, 0.8, 0.4).lerp(Color(0.95, 0.8, 0.2), clamp(stress / 50.0, 0, 1)).lerp(Color(0.9, 0.15, 0.1), clamp((stress - 50.0) / 50.0, 0, 1))
	var pulse := 0.0
	if stress > 70.0:
		pulse = (stress - 70.0) / 30.0 * (0.12 + 0.06 * sin(_elapsed * 6.0))
	_vignette.color.a = pulse
	if _chef_timer > 0.0:
		_chef_timer -= delta
		if _chef_timer <= 0.0:
			_chef_panel.visible = false
