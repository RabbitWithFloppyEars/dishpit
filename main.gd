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
const STACK_GAP := 0.04           # height of each plate in a stack (plate + the food on it)
const MAKELINE_DINNER := Vector3(1.4, 0.9, 3.6)
const MAKELINE_BREAD := Vector3(2.5, 0.9, 3.6)
const MAKELINE_PAN := Vector3(0.95, 0.9, 3.6)
const MAKELINE_BOWL := Vector3(1.95, 0.9, 3.6)
# Walking routes
const OUTSIDE_DINING := Vector3(-5.6, 0, 1.6)
const DINING_DOOR := Vector3(-3.7, 0, 1.6)
const MID_KITCHEN := Vector3(-1.5, 0, 0.6)
const DISH_DROP := Vector3(-1.45, 0, -0.9)          # middle of the dirty counter (Joel drops pans here)
const SARAH_DROP := Vector3(-0.95, 0, -0.9)         # Sarah's spot: your end of the counter, by the sink
const SARAH_STACK_TARGET := Vector3(-0.7, 0.92, -1.45)   # Sarah puts plates as close to this as she can
const BRITTANY_DROP := Vector3(-2.0, 0, -0.9)       # Brittany's spot: the FAR end of the counter
const FAR_TARGET := Vector3(-2.3, 0.92, -1.45)      # Brittany puts plates as close to this as she can
const JOEL_GRILL := Vector3(-1.2, 0, 2.85)
const JOEL_MAKELINE := Vector3(1.9, 0, 2.85)
const BACK_DOOR_IN := Vector3(3.6, 0, 1.0)
const BACK_DOOR_OUT := Vector3(4.6, 0, 1.0)
const ALLEY_SMOKE := Vector3(6.6, 0, -1.9)
const CHEF_PASS := Vector3(3.3, 0, 2.5)
const CHEF_MAKELINE := Vector3(2.6, 0, 2.85)

# =====================================================================
#  TUNING - click the Main node in Godot and look in the Inspector.
#  Every number below shows up there, in groups, with a slider.
#  Hover over one to read what it does. (Changing them here sets the default.)
# =====================================================================

@export_group("Days")
## FOR TESTING: play this day instead of the one in your save (0 = use your save). Finishing the
## shift still pays you and moves your save on to the next day. Set back to 0 when you're done.
@export_range(0, 30) var force_day := 0
## How busy day 1 is compared to a normal night (1 = normal). Day 1 is the easy, plates-only day.
@export_range(0.1, 2.0, 0.05) var day1_busy := 0.55
## How busy day 2 is (pans and requests start).
@export_range(0.1, 2.0, 0.05) var day2_busy := 0.8
## How busy day 3 is (bowls, and Brittany's working). Later days add a bit more each.
@export_range(0.1, 2.0, 0.05) var day3_busy := 1.0
## Extra busyness for each day after day 3.
@export_range(0.0, 0.5, 0.01) var busy_per_day_after := 0.05
## Day 3+: share of the dishes coming back that are bowls.
@export_range(0.0, 1.0, 0.05) var bowl_chance := 0.2
## Day 3+: share of food orders that are soup (need a bowl instead of a dinner plate).
@export_range(0.0, 1.0, 0.05) var soup_chance := 0.3
## Day 3+: clean bowls on the makeline at the start.
@export_range(0, 40) var start_bowls := 3
## When Brittany's working the servers split the tables: each one's trips are this much further apart.
@export_range(1.0, 3.0, 0.05) var two_servers_gap := 1.8

@export_group("Upgrades")
## With AirPods you only hear the first this-many lines of Sarah's story, then the last one.
@export_range(0, 6) var airpods_lines := 1

@export_group("Shift (4:00 PM to 10:00 PM)")
## How long the whole shift, 4:00 to 10:00 PM, takes in real time. 600 = 10 minutes.
@export_range(60.0, 3600.0, 10.0, "suffix:s") var shift_length := 600.0
## After 10:00 no more dishes come in. You get this long to finish up before the shift ends anyway.
@export_range(0.0, 600.0, 5.0, "suffix:s") var closing_grace := 90.0
## How busy it is 4:00-5:30 (0 = dead, 1 = full rush).
@export_range(0.0, 1.0, 0.05) var pace_slow := 0.2
## How busy the rush is, 6:30-8:30. (5:30-6:30 builds up to it.)
@export_range(0.0, 1.0, 0.05) var pace_rush := 1.0
## How busy it is by 10:00 (8:30-10:00 winds down to this).
@export_range(0.0, 1.0, 0.05) var pace_late := 0.3

@export_group("Sarah")
## Seconds between Sarah's trips with dirty plates when it's dead.
@export_range(3.0, 120.0, 0.5, "suffix:s") var sarah_gap_quiet := 32.0
## Seconds between Sarah's trips in the middle of the rush.
@export_range(3.0, 120.0, 0.5, "suffix:s") var sarah_gap_rush := 9.0
## Plates Sarah carries per trip when it's dead / in the rush (x = dead, y = rush).
@export var sarah_plates := Vector2(2, 6)
## Every Nth drop-off, Sarah traps you in a conversation.
@export_range(1, 20) var sarah_yap_every := 4
## Chance a plate Sarah brings back is a (green) bread plate instead of a dinner plate.
@export_range(0.0, 1.0, 0.05) var bread_chance := 0.4
## Dirty plates already waiting when the shift starts.
@export_range(0, 60) var start_dirty := 6
## Most plates in one stack on the dirty counter.
@export_range(1, 12) var stack_max := 6

@export_group("Joel")
## Joel takes a smoke break every Nth time he brings pans over.
@export_range(1, 20) var joel_smoke_every := 5
## How long Joel's smoke breaks last.
@export_range(0.0, 120.0, 1.0, "suffix:s") var joel_smoke_time := 20.0
## Joel brings dirty pans over once this many have piled up at the grill.
@export_range(1, 6) var joel_pan_run_at := 2

@export_group("Service (tickets and cooking)")
## Seconds between new tickets when it's dead.
@export_range(2.0, 120.0, 0.5, "suffix:s") var ticket_gap_quiet := 30.0
## Seconds between new tickets in the middle of the rush.
@export_range(2.0, 120.0, 0.5, "suffix:s") var ticket_gap_rush := 7.0
## How long it takes to cook one ticket: x = fastest, y = slowest (seconds).
@export var cook_time := Vector2(7, 12)
## Chance a ticket also needs a bread plate.
@export_range(0.0, 1.0, 0.05) var bread_side_chance := 0.3
## Clean dinner plates on the makeline when the shift starts.
@export_range(0, 40) var start_dinner_plates := 4
## Clean bread plates on the makeline when the shift starts.
@export_range(0, 40) var start_bread_plates := 2
## Clean pans on the makeline when the shift starts.
@export_range(0, 40) var start_pans := 12
## A stuck cook waits this long before asking you again.
@export_range(3.0, 120.0, 1.0, "suffix:s") var ask_again := 20.0
## Chance Chef sends one of Joel's plates back to get fixed.
@export_range(0.0, 1.0, 0.05) var chef_check_fail := 0.2
## Dirty plates waiting (with a cook stuck) before they give you shit about smoke breaks.
@export_range(0, 60) var slammed_pile := 10
## ...but they won't rib you more often than this.
@export_range(5.0, 300.0, 1.0, "suffix:s") var rib_gap := 25.0

@export_group("Requests (the ticket rail)")
## Seconds between new requests when it's dead.
@export_range(5.0, 300.0, 1.0, "suffix:s") var request_gap_quiet := 45.0
## Seconds between new requests in the rush.
@export_range(5.0, 300.0, 1.0, "suffix:s") var request_gap_rush := 14.0
## How long you get to fill a request before it's missed.
@export_range(10.0, 300.0, 1.0, "suffix:s") var request_time := 70.0
## When a cook gets stuck with nothing on the makeline, the urgent ticket gets this fraction of the time.
@export_range(0.1, 1.0, 0.05) var urgent_time_share := 0.5
## How many of each dish the cooks like to have on the makeline: x = when it's dead, y = in the rush.
## They put in a request when the makeline drops below this.
@export var makeline_wanted := Vector2(3, 8)
## Most tickets on the rail at once.
@export_range(1, 8) var max_requests := 4
## Tip for filling a request right away. Slower = less (down to 40% of this at the buzzer).
@export_range(0.0, 50.0, 0.25, "prefix:$") var request_tip := 3.0
## Stress when a request is missed.
@export_range(0.0, 20.0, 0.5) var stress_request_missed := 3.0

@export_group("Dish machine")
## How long one wash cycle takes.
@export_range(0.5, 30.0, 0.5, "suffix:s") var wash_time := 4.0

@export_group("Stress (0-100, hit 100 and you walk out)")
## Stress per second while you're spraying.
@export_range(0.0, 10.0, 0.05) var stress_spray := 0.45
## Stress per plate you stand up in the rack.
@export_range(0.0, 10.0, 0.05) var stress_rack := 0.3
## Stress per rack you push into the machine.
@export_range(0.0, 20.0, 0.1) var stress_push := 1.0
## This many dirty plates waiting is just a normal night (no stress from the pile).
@export_range(0, 60) var pile_ok := 12
## Stress per second, for each dirty plate over the number above.
@export_range(0.0, 2.0, 0.01) var stress_pile := 0.04
## Stress per line of Sarah talking at you.
@export_range(0.0, 10.0, 0.1) var stress_yap := 0.8
## Stress for breaking a plate.
@export_range(0.0, 30.0, 0.5) var stress_break := 4.0
## Stress for spraying yourself in the face.
@export_range(0.0, 20.0, 0.5) var stress_splash := 1.0
## Stress for every 4th piece of food on the floor.
@export_range(0.0, 20.0, 0.5) var stress_floor := 1.0
## Stress per plate that comes out of the machine still dirty.
@export_range(0.0, 20.0, 0.5) var stress_crusty := 1.0
## Stress for putting a dirty plate up on the makeline.
@export_range(0.0, 20.0, 0.5) var stress_dirty_up := 2.0
## Stress each time a cook has to ask you for pans or plates.
@export_range(0.0, 20.0, 0.5) var stress_asked := 1.5
## Stress per second while a cook is stuck waiting on you.
@export_range(0.0, 5.0, 0.05) var stress_stuck := 0.25

@export_group("Grade and pay")
## You start the night with 100 grade points. A = 90+, B = 80+, C = 70+, D = 60+, below that F.
## Points lost per second the cooks spent stuck waiting on you for pans or plates.
@export_range(0.0, 5.0, 0.05) var grade_per_wait_second := 0.25
## Points lost per missed request.
@export_range(0.0, 30.0, 0.5) var grade_per_missed_request := 4.0
## Points lost per broken plate.
@export_range(0.0, 20.0, 0.5) var grade_per_broken := 3.0
## Points lost per dish that came out of the machine crusty.
@export_range(0.0, 20.0, 0.5) var grade_per_crusty := 1.0
## Points lost per dish still dirty when the shift ends.
@export_range(0.0, 20.0, 0.5) var grade_per_dirty_left := 2.0
## Points lost per clean dish you didn't put up before the shift ended.
@export_range(0.0, 20.0, 0.5) var grade_per_clean_left := 1.0
## Points lost for every 5 pieces of food on the floor.
@export_range(0.0, 20.0, 0.5) var grade_per_5_floor := 1.0
## Your hourly wage (the shift is 6 hours).
@export_range(0.0, 100.0, 0.25, "prefix:$") var hourly_wage := 15.0
## The servers' tip-out for an average (C) night. Better grades get more, worse get less.
@export_range(0.0, 500.0, 1.0, "prefix:$") var tip_out := 40.0

@export_group("Stress effects")
## Above this much stress the screen edges pulse red and your aim starts to wobble.
@export_range(0.0, 100.0, 1.0, "suffix:%") var pulse_from := 50.0
## Above this much stress your hands shake (you can drop plates), sound goes muffled, heartbeat plays.
@export_range(0.0, 100.0, 1.0, "suffix:%") var shake_from := 75.0
## How strong the red edges get at 100% stress (0 = off, 1 = solid red edges).
@export_range(0.0, 1.0, 0.05) var pulse_strength := 0.75
## How muffled the sound gets at 100% stress. Lower = more muffled (20000 = not muffled at all).
@export_range(200.0, 20000.0, 50.0, "suffix:Hz") var muffle_at_max := 900.0
## Heartbeat volume at 100% stress (it fades in from 20 dB quieter at the shaky-hands point).
@export_range(-30.0, 10.0, 0.5, "suffix:dB") var heartbeat_volume := 0.0

@export_group("Smoke break")
## You can't take a smoke break below this much stress. Chef says no.
@export_range(0.0, 100.0, 1.0, "suffix:%") var smoke_min_stress := 20.0
## How long a smoke break lasts.
@export_range(1.0, 60.0, 0.5, "suffix:s") var smoke_time := 7.0
## How fast stress goes DOWN per second while you smoke (the only thing that lowers it).
@export_range(0.0, 100.0, 0.5) var stress_smoke := 14.0

## Red edges of the screen: see-through in the middle, red toward the edges. `strength` 0..1.
const VIGNETTE_SHADER := """
shader_type canvas_item;
uniform float strength = 0.0;
void fragment() {
	vec2 d = UV - vec2(0.5);
	d.x *= 1.4;
	float edge = smoothstep(0.32, 0.8, length(d));
	COLOR = vec4(0.75, 0.0, 0.0, edge * strength);
}
"""
## Closing can't drag on longer than the grace period plus this, even if the cooks are still going.
const CLOSING_MAX_EXTRA := 120.0
## What each kind of dish is called on tickets and in dialogue ({what}).
const KIND_NAMES := {"dinner": "dinner plates", "bread": "bread plates", "pan": "pans", "bowl": "bowls"}
const CARD_NAMES := {"dinner": "DINNER", "bread": "BREAD", "pan": "PANS", "bowl": "BOWLS"}   # short, for the ticket rail
## How much of the tip-out you get for each grade.
const TIP_SHARE := {"A": 1.5, "B": 1.2, "C": 1.0, "D": 0.6, "F": 0.25}
const GRADE_COLOURS := {"A": Color(0.35, 0.9, 0.45), "B": Color(0.6, 0.9, 0.35), "C": Color(0.95, 0.85, 0.3),
	"D": Color(0.95, 0.55, 0.2), "F": Color(0.9, 0.2, 0.15)}

# All dialogue lives in dialogue.txt (see dialogue.gd for how it is read).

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
var makeline := {}                   # clean "dinner" / "bread" / "pan" waiting on the makeline (filled in _ready)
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
var _reply_i := 0
var day := 1                         # which day this shift is (from Game)
var brittany: Npc = null             # day 3+
var brittany_pile := 0               # Brittany's plates waiting to go on the counter
var _walked_out := false
var requests: Array = []             # open requests on the ticket rail (see _add_request)
var _cooks_busy := 0                 # tickets Joel/Chef are in the middle of cooking
var _phase := ""
var _closing_left := 0.0             # grace period left after 10:00
var _closing_total := 0.0            # how long we've been closed
var _done_for := 0.0                 # how long the kitchen has been all clean during closing
## What happened this shift, for the end screen.
var stats := {"washed": 0, "broken": 0, "smokes": 0, "asks": 0, "wait_total": 0.0, "wait_longest": 0.0,
	"crusty": 0, "dirty_left": 0, "clean_left": 0,
	"requests_filled": 0, "requests_missed": 0, "request_tips": 0.0}                    # which of your replies to Sarah comes next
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
var _over_title: Label
var _over_stats: Label
var _over_grade: Label
var _over_review: Label
var _over_pay: Label
var _clock_label: Label
var _muffle: AudioEffectLowPassFilter = null
var _muffle_index := 0
var _rail: HBoxContainer             # the ticket rail (requests), top middle of the screen
var _hud: Control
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
	if force_day > 0:
		Game.day = force_day
	day = Game.day
	pile = start_dirty
	makeline = {"dinner": start_dinner_plates, "bread": start_bread_plates,
		"pan": start_pans if pans_on() else 0, "bowl": start_bowls if bowls_on() else 0}
	_build_hud()
	_build_machine_fx()
	_build_makeline_stacks()
	_new_rack()
	_spawn_coworkers()
	var start_list := "chef start day %d" % day
	say_to_you(chef_npc, Dialogue.pick(start_list if Dialogue.has(start_list) else "chef start"))
	_sarah_loop()
	if brittany_on():
		_brittany_loop()
	_ticket_loop()
	if requests_on():
		_request_loop()
	_joel_loop()
	_chef_loop()


# ---------------- What each day has ----------------
# Day 1: plates only, slow. Day 2: + pans and requests. Day 3: + bowls, and Brittany's working.

func pans_on() -> bool:
	return day >= 2


func requests_on() -> bool:
	return day >= 2


func bowls_on() -> bool:
	return day >= 3


func brittany_on() -> bool:
	return day >= 3


## How busy today is compared to a normal night.
func day_busy() -> float:
	match day:
		1: return day1_busy
		2: return day2_busy
		3: return day3_busy
	return day3_busy + busy_per_day_after * (day - 3)


## A random dirty dish coming back from the dining room.
func _random_dish() -> String:
	if bowls_on() and randf() < bowl_chance:
		return "bowl"
	return "bread" if randf() < bread_chance else "dinner"


## The dish kinds in play today.
func kinds_today() -> Array:
	var k := ["dinner", "bread"]
	if pans_on(): k.append("pan")
	if bowls_on(): k.append("bowl")
	return k


func _setup_restart_key() -> void:
	if not InputMap.has_action("restart"):
		InputMap.add_action("restart")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_R
		InputMap.action_add_event("restart", ev)


func _unhandled_input(event: InputEvent) -> void:
	if game_over and (event.is_action_pressed("restart") or event.is_action_pressed("ui_accept")):
		Sfx.stop_all()
		if _walked_out:
			get_tree().reload_current_scene()   # same day again
		else:
			get_tree().change_scene_to_file("res://apartment.tscn")   # head home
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
	_update_shift(delta)
	if game_over:
		return
	_update_requests(delta)
	_update_stress(delta)
	_update_hud(delta)


func _process(_delta: float) -> void:
	var outside := player.global_position.x > 4.15
	Sfx.loop("music", not game_over)
	Sfx.set_loop_offset("music", -14.0 if outside else 0.0)   # muffled through the back door
	Sfx.loop("kitchen_ambience", not outside and not game_over)
	Sfx.loop("alley_ambience", outside and not game_over)
	Sfx.loop("smoking", smoking > 0.0)
	_update_stress_audio()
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


# ---------------- The clock ----------------

## The time on the kitchen clock, in hours: 16.0 = 4:00 PM, 22.0 = 10:00 PM (goes past 22 while closing).
func clock_hours() -> float:
	return 16.0 + 6.0 * _elapsed / shift_length


## "6:42 PM"
func clock_text() -> String:
	var mins := int(clock_hours() * 60.0)
	var h := (mins / 60) % 12
	return "%d:%02d %s" % [12 if h == 0 else h, mins % 60, "PM" if mins / 60 < 24 else "AM"]


## How busy the kitchen is right now, 0 (dead) to 1 (full rush). Sarah and the tickets follow this.
##   4:00-5:30 slow · 5:30-6:30 building · 6:30-8:30 THE RUSH · 8:30-10:00 winding down · 10:00 closed
func pace() -> float:
	var h := clock_hours()
	var p := 0.0
	if h < 17.5:
		p = pace_slow
	elif h < 18.5:
		p = lerp(pace_slow, pace_rush, h - 17.5)
	elif h < 20.5:
		p = pace_rush
	elif h < 22.0:
		p = lerp(pace_rush, pace_late, (h - 20.5) / 1.5)
	return clamp(p * day_busy(), 0.0, 1.0)   # later days: the quiet parts get busier, the rush is already flat out


func phase() -> String:
	var h := clock_hours()
	if h < 17.5: return "slow"
	if h < 18.5: return "picking up"
	if h < 20.5: return "THE RUSH"
	if h < 22.0: return "winding down"
	return "CLOSING"


## 10:00 PM: no more dishes come in.
func closed() -> bool:
	return _elapsed >= shift_length


# ---------------- Coworkers ----------------

func _spawn_coworkers() -> void:
	sarah = Npc.new()
	add_child(sarah)
	sarah.setup("Sarah", "server", Dialogue.pick("sarah catchphrase"), {
		"shirt": Color(0.2, 0.55, 0.55), "pants": Color(0.22, 0.3, 0.48), "sleeves": "short",
		"skin": Color(0.93, 0.76, 0.64), "hair": Color(0.45, 0.28, 0.14),
		"apron": Color(0.06, 0.06, 0.07), "apron_style": "waist"})
	sarah.global_position = OUTSIDE_DINING
	sarah.visible = false
	sarah.voice = "sarah_omg"

	joel = Npc.new()
	add_child(joel)
	joel.setup("Joel", "line cook", Dialogue.pick("joel catchphrase"), {
		"shirt": Color(0.07, 0.07, 0.08), "pants": Color(0.2, 0.32, 0.55), "sleeves": "short",
		"skin": Color(0.95, 0.8, 0.7), "hair": Color(0.75, 0.3, 0.12), "hair_style": "short",
		"mustache": Color(0.68, 0.27, 0.1), "flatbill": Color(0.1, 0.1, 0.12), "tattoos": true,
		"apron": Color(0.18, 0.45, 0.25), "apron_style": "bib"})
	joel.global_position = JOEL_GRILL
	joel.face(Vector3(0, 0, 1))
	joel.voice = "joel_sup_homie"

	if brittany_on():
		brittany = Npc.new()
		add_child(brittany)
		brittany.setup("Brittany", "server", Dialogue.pick("brittany catchphrase"), {
			"shirt": Color(0.2, 0.55, 0.55), "pants": Color(0.12, 0.12, 0.14), "sleeves": "short",
			"skin": Color(0.96, 0.82, 0.72), "hair": Color(0.93, 0.8, 0.45), "hair_style": "ponytail",
			"apron": Color(0.06, 0.06, 0.07), "apron_style": "waist"})
		brittany.global_position = OUTSIDE_DINING
		brittany.visible = false

	chef_npc = Npc.new()
	add_child(chef_npc)
	chef_npc.setup("Chef", "head chef", Dialogue.pick("chef catchphrase"), {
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
	while is_inside_tree() and not game_over and not closed():
		var p := pace()
		var n: int = clamp(roundi(lerp(sarah_plates.x, sarah_plates.y, p)) + randi_range(-1, 1), 1, 8)
		sarah.visible = true
		sarah.carry(n)
		sarah.walk([DINING_DOOR, MID_KITCHEN, SARAH_DROP])
		await sarah.arrived
		sarah.face(Vector3(0, 0, -1))
		if _yap_count == 0 and brittany_on() and day == 3:
			say_to_you(sarah, Dialogue.pick("sarah brittany warning"))   # day 3 story beat
		else:
			sarah.say()
		pile += n
		_fill_spots(true)   # put them all down now (any that don't fit wait in the pile)
		Sfx.play("plate_down", sarah.global_position + Vector3.UP)
		sarah.carry(0)
		_yap_count += 1
		await _wait(1.2)
		if _yap_count % sarah_yap_every == 0 and not game_over:
			sarah.face(player.global_position - sarah.global_position)
			_start_yap()
			await yap_done
		sarah.walk([MID_KITCHEN, DINING_DOOR, OUTSIDE_DINING])
		await sarah.arrived
		sarah.visible = false
		await _wait(_server_gap() * randf_range(0.8, 1.2))


## Seconds until a server's next trip. Two servers on = they split the tables.
func _server_gap() -> float:
	var gap: float = lerp(sarah_gap_quiet, sarah_gap_rush, clamp(pace(), 0.0, 1.0))
	return gap * (two_servers_gap if brittany_on() else 1.0)


## Brittany (day 3+): the other server. She doesn't stack, and she dumps everything at the
## FAR end of the counter, one plate per spot, so you have to reach over for it.
func _brittany_loop() -> void:
	await _wait(_server_gap() * 0.5 + 8.0)
	while is_inside_tree() and not game_over and not closed():
		var n: int = clamp(roundi(lerp(sarah_plates.x, sarah_plates.y, clamp(pace(), 0.0, 1.0))) + randi_range(-1, 1), 1, 8)
		brittany.visible = true
		brittany.carry(n)
		brittany.walk([DINING_DOOR, MID_KITCHEN, BRITTANY_DROP])
		await brittany.arrived
		brittany.face(Vector3(0, 0, -1))
		brittany.say()
		brittany_pile += n
		_fill_spots(true)
		Sfx.play("plate_down", brittany.global_position + Vector3.UP)
		brittany.carry(0)
		await _wait(1.0)
		brittany.walk([MID_KITCHEN, DINING_DOOR, OUTSIDE_DINING])
		await brittany.arrived
		brittany.visible = false
		await _wait(_server_gap() * randf_range(0.8, 1.2))


# ---------------- Service: tickets, cooking, plating ----------------

## New orders print on the ticket machine and Chef calls them out.
func _ticket_loop() -> void:
	await _wait(4.0)
	while is_inside_tree() and not game_over and not closed():
		tickets += 1
		if randf() < 0.6:
			chef_npc.say(Dialogue.pick("chef ordering"), 2.5)
			Sfx.play("chef_order", chef_npc.global_position + Vector3.UP * 1.7)
		await _wait(lerp(ticket_gap_quiet, ticket_gap_rush, pace()) * randf_range(0.7, 1.3))


## What a food order goes out on: a dinner plate, or (day 3+) a bowl if it's soup.
func _main_dish() -> String:
	return "bowl" if bowls_on() and randf() < soup_chance else "dinner"


## A cook grabs a clean pan or plate ("pan", "dinner", "bread") off the makeline.
## If there isn't one, they're stuck: they ask you for it and wait until you bring some.
func _take_from_makeline(cook: Npc, kind: String) -> void:
	var asked_at := -INF
	var stuck_since := _elapsed
	while makeline[kind] <= 0 and not game_over:
		stuck[cook.display_name] = kind
		if _elapsed - asked_at > ask_again:
			asked_at = _elapsed
			if _elapsed - _last_ask.get(kind, -INF) > ask_again * 0.5:   # the other cook just asked for it
				_last_ask[kind] = _elapsed
				_ask_for(cook, kind)
			# Nothing on the rail for it yet? Put up an urgent ticket.
			if requests_on() and not closed() and _open_request(kind).is_empty() and requests.size() < max_requests and supply(kind) > 0:
				_add_request(cook, kind, mini(randi_range(2, 4), supply(kind)), request_time * urgent_time_share, false)
		await _wait(0.5)
	stuck.erase(cook.display_name)
	var waited := _elapsed - stuck_since
	if waited > 0.0:
		stats.wait_total += waited
		stats.wait_longest = max(stats.wait_longest, waited)
	if game_over:
		return
	makeline[kind] -= 1
	_refresh_makeline()


func _ask_for(cook: Npc, kind: String) -> void:
	var who := "chef" if cook == chef_npc else "joel"
	say_to_you(cook, Dialogue.pick(who + " ask " + kind))
	add_stress(stress_asked)
	stats.asks += 1


# ---------------- Requests (the ticket rail) ----------------

## Every so often (more often in the rush) a cook checks the makeline and asks for
## whatever's running low. Requests only ask for dishes that actually exist somewhere.
func _request_loop() -> void:
	await _wait(15.0)
	while is_inside_tree() and not game_over and not closed():
		await _wait(lerp(request_gap_quiet, request_gap_rush, pace()) * randf_range(0.7, 1.3))
		if game_over or closed():
			return
		_try_request()


func _try_request() -> void:
	if requests.size() >= max_requests:
		return
	var wanted: int = roundi(lerp(makeline_wanted.x, makeline_wanted.y, pace()))
	# What's running lowest compared to what they want?
	var best := ""
	var short := 0
	for kind in kinds_today():
		var want: int = wanted if kind == "dinner" or kind == "pan" else maxi(2, wanted / 2)
		var missing: int = want - makeline[kind]
		if missing > short and _open_request(kind).is_empty() and supply(kind) > 0:
			best = kind
			short = missing
	if best == "":
		return
	var who: Npc = chef_npc if joel_smoking or randf() < 0.5 else joel
	_add_request(who, best, clampi(short + randi_range(0, 2), 2, supply(best)), request_time, true)


## How many dishes of this kind exist that aren't on the makeline yet: dirty, in a rack, in
## the machine, in your hands, at the grill, or on their way. Requests never ask for more than this.
func supply(kind: String) -> int:
	var n := 0
	for p in get_tree().get_nodes_in_group("plates"):
		if p.type == kind and not p.is_queued_for_deletion():
			n += 1
	if kind == "pan":
		n += pan_pile + dirty_pans_grill
	else:
		n += int((pile + brittany_pile) * _dish_share(kind))
	return n


## Roughly what share of the dishes coming back are this kind (see _random_dish).
func _dish_share(kind: String) -> float:
	var bowl := bowl_chance if bowls_on() else 0.0
	match kind:
		"bowl": return bowl
		"bread": return (1.0 - bowl) * bread_chance
		"dinner": return (1.0 - bowl) * (1.0 - bread_chance)
	return 0.0


func _open_request(kind: String) -> Dictionary:
	for r in requests:
		if r.kind == kind:
			return r
	return {}


func _add_request(who: Npc, kind: String, amount: int, seconds: float, speak: bool) -> void:
	if amount <= 0:
		return
	var r := {"who": who, "kind": kind, "amount": amount, "filled": 0, "time_left": seconds, "time_total": seconds}
	r.card = _make_ticket_card(r)
	requests.append(r)
	Sfx.play("request")
	if speak:
		var who_name := "chef" if who == chef_npc else "joel"
		say_to_you(who, Dialogue.pick(who_name + " request " + kind, {"n": amount}))


## A clean dish went up on the makeline: it counts toward the oldest request for that kind.
func _fill_request(kind: String) -> void:
	var r := _open_request(kind)
	if r.is_empty():
		return
	r.filled += 1
	if r.filled < r.amount:
		return
	# Filled! Faster = bigger tip.
	var tip: float = request_tip * (0.4 + 0.6 * r.time_left / r.time_total)
	stats.request_tips += tip
	stats.requests_filled += 1
	var who_name := "chef" if r.who == chef_npc else "joel"
	say_to_you(r.who, Dialogue.pick(who_name + " thanks"))
	Sfx.play("request_done")
	_popup("+$%.2f tip" % tip, Color(0.5, 1.0, 0.5))
	_remove_request(r)


func _update_requests(delta: float) -> void:
	for r in requests.duplicate():
		r.time_left -= delta
		if r.time_left <= 0.0:
			# Missed. Chef mentions it (nicely, he's just stressed about service).
			stats.requests_missed += 1
			add_stress(stress_request_missed)
			say_to_you(chef_npc, Dialogue.pick("chef request missed", {"what": KIND_NAMES[r.kind]}))
			Sfx.play("request_missed")
			_popup("Missed: %d %s" % [r.amount - r.filled, KIND_NAMES[r.kind]], Color(1.0, 0.45, 0.35))
			_remove_request(r)


func _remove_request(r: Dictionary) -> void:
	requests.erase(r)
	var card: Control = r.card
	var tw := card.create_tween()
	tw.tween_property(card, "modulate:a", 0.0, 0.25)
	tw.tween_callback(card.queue_free)


## Joel cooks at the grill. Each ticket: grab a clean pan, cook, grab a clean plate,
## put it up in the window for Chef to check. When dirty pans pile up he brings them
## over to the dish pit ("Hot!"). Every 5th pan run he goes out back for a smoke.
func _joel_loop() -> void:
	var pan_runs := 0
	while is_inside_tree() and not game_over:
		if tickets <= 0:
			if closed() and dirty_pans_grill > 0 and not joel_smoking:
				# Closing time: bring the last dirty pans over
				var last: int = min(dirty_pans_grill, 3)
				dirty_pans_grill -= last
				await _joel_drop_pans(last)
				joel.walk([Vector3(-0.6, 0, 1.6), JOEL_GRILL])
				await joel.arrived
				joel.face(Vector3(0, 0, 1))
				continue
			await _wait(1.0)
			continue
		tickets -= 1
		_cooks_busy += 1
		var bread := randf() < bread_side_chance
		# Grab a clean pan
		joel.walk([JOEL_MAKELINE])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		if pans_on():
			await _take_from_makeline(joel, "pan")
		if game_over:
			return
		joel.carry(1 if pans_on() else 0, "pan")
		joel.walk([JOEL_GRILL])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		joel.carry(0)
		# Cook
		await _wait(randf_range(cook_time.x, cook_time.y))
		if pans_on():
			dirty_pans_grill += 1
		# Plate it
		joel.walk([JOEL_MAKELINE])
		await joel.arrived
		joel.face(Vector3(0, 0, 1))
		await _take_from_makeline(joel, _main_dish())
		if bread:
			await _take_from_makeline(joel, "bread")
		if game_over:
			return
		await _wait(1.0)
		window += 1    # up in the window for Chef to check
		_cooks_busy -= 1
		if dirty_pans_grill < joel_pan_run_at:
			joel.walk([JOEL_GRILL])
			await joel.arrived
			joel.face(Vector3(0, 0, 1))
			continue
		# Pan run: grab the dirty pans off the grill and drop them wherever at the dish pit
		var pans: int = min(dirty_pans_grill, 3)
		dirty_pans_grill -= pans
		await _joel_drop_pans(pans)
		pan_runs += 1
		await _wait(1.0)
		if pan_runs % joel_smoke_every == 0:
			joel_smoking = true
			joel.walk([Vector3(2.4, 0, 0.6), BACK_DOOR_IN, BACK_DOOR_OUT, ALLEY_SMOKE])
			await joel.arrived
			joel.face(Vector3(0.5, 0, -1))
			joel.smoke(true)
			Sfx.play("lighter", joel.global_position + Vector3.UP * 1.5)
			await _wait(joel_smoke_time)
			joel.smoke(false)
			joel.walk([BACK_DOOR_OUT, BACK_DOOR_IN, Vector3(1.0, 0, 2.0), JOEL_GRILL])
			await joel.arrived
			joel_smoking = false
		else:
			joel.walk([Vector3(-0.6, 0, 1.6), JOEL_GRILL])
			await joel.arrived
		joel.face(Vector3(0, 0, 1))


## Joel grabs dirty pans off the grill, carries them to the dish pit, yells "Hot!" and drops them wherever.
func _joel_drop_pans(pans: int) -> void:
	joel.walk([JOEL_GRILL])
	await joel.arrived
	joel.carry(pans, "pan")
	joel.walk([Vector3(-0.6, 0, 1.6), DISH_DROP])
	await joel.arrived
	joel.face(Vector3(0, 0, -1))
	joel.say(Dialogue.pick("joel hot"), 1.5)
	Sfx.play("joel_hot", joel.global_position + Vector3.UP * 1.6)
	pan_pile += pans
	_fill_spots(true)
	Sfx.play("plate_down", joel.global_position + Vector3.UP)
	joel.carry(0)


## Chef runs the pass. He checks every plate Joel puts up, and cooks tickets
## himself when he's free. He doesn't have time to watch you.
func _chef_loop() -> void:
	while is_inside_tree() and not game_over:
		if window > 0:
			# Quality check on Joel's food
			window -= 1
			chef_npc.face(Vector3(-1, 0, 0.3))
			await _wait(1.5)
			var fix := randf() < chef_check_fail
			chef_npc.say(Dialogue.pick("chef check fix" if fix else "chef check ok"), 2.2)
			Sfx.play("chef_talk", chef_npc.global_position + Vector3.UP * 1.7)
			await _wait(3.0 if fix else 1.0)
		elif tickets > 0 and not joel_smoking and tickets < 2:
			# Joel's got it. Keep the line moving.
			await _wait(1.0)
		elif tickets > 0:
			# Cook one himself
			tickets -= 1
			_cooks_busy += 1
			chef_npc.walk([CHEF_MAKELINE])
			await chef_npc.arrived
			chef_npc.face(Vector3(0, 0, 1))
			if pans_on():
				await _take_from_makeline(chef_npc, "pan")
			chef_npc.walk([CHEF_PASS])
			await chef_npc.arrived
			chef_npc.face(Vector3(-1, 0, -0.4))
			await _wait(randf_range(cook_time.x, cook_time.y))
			if pans_on():
				dirty_pans_grill += 1    # Joel takes Chef's pans back too
			chef_npc.walk([CHEF_MAKELINE])
			await chef_npc.arrived
			chef_npc.face(Vector3(0, 0, 1))
			await _take_from_makeline(chef_npc, _main_dish())
			if randf() < bread_side_chance:
				await _take_from_makeline(chef_npc, "bread")
			chef_npc.say(Dialogue.pick("chef check ok"), 2.0)
			_cooks_busy -= 1
			chef_npc.walk([CHEF_PASS])
			await chef_npc.arrived
			chef_npc.face(Vector3(-1, 0, -0.4))
		else:
			await _wait(randf_range(3.0, 6.0))
			if randf() < 0.3:
				chef_npc.say(Dialogue.pick("chef idle"), 2.0)


## Dishes piled up AND a cook stuck with nothing on the makeline: now they give
## you shit about smoke breaks. (Harder if you're actually out back smoking.)
func _check_slammed() -> void:
	if stuck.is_empty() or dirty_waiting() < slammed_pile or _elapsed - _last_rib < rib_gap:
		return
	_last_rib = _elapsed
	var key := " rib smoking" if smoking > 0.0 else " rib"
	if not joel_smoking and randf() < 0.5:
		say_to_you(joel, Dialogue.pick("joel" + key))
	else:
		say_to_you(chef_npc, Dialogue.pick("chef" + key))


# ---------------- Sarah's yapping ----------------

func _start_yap() -> void:
	talking = true
	_yap_lines = Dialogue.story("sarah story")
	if Game.has("airpods") and _yap_lines.size() > airpods_lines + 1:
		# AirPods in: you catch the start and the end
		_yap_lines = _yap_lines.slice(0, airpods_lines) + [_yap_lines.back()]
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
		var replies := Dialogue.all("you reply")
		_talk_you.text = "You: " + replies[_reply_i % replies.size()]   # your replies go in order, round and round
		_reply_i += 1
		Sfx.play("you_reply")
	else:
		Sfx.play("sarah_yap", sarah.global_position + Vector3.UP * 1.6)
		_talk_you.text = ""
		add_stress(stress_yap)
		sarah.say(Dialogue.pick("sarah catchphrase") if randf() < 0.3 else Dialogue.pick("sarah filler"), 1.5)


# ---------------- Plates ----------------

## Moves waiting plates onto the dirty counter (one at a time, or all that fit).
## Plates always stack on the same kind (white on white, green on green, pans on pans).
##   pile          = Sarah's plates (and rewashes): stacked at YOUR end, by the sink.
##   pan_pile      = Joel's pans: he doesn't care, they go wherever.
##   brittany_pile = Brittany's plates (day 3+): one per spot, at the FAR end. She doesn't stack.
func _fill_spots(all := false) -> void:
	while pile > 0 or pan_pile > 0 or brittany_pile > 0:
		if pan_pile > 0 and _place("pan", "any"):
			pan_pile -= 1
		elif pile > 0 and _place(_random_dish(), "sink"):
			pile -= 1
		elif brittany_pile > 0 and _place(_random_dish(), "far"):
			brittany_pile -= 1
		else:
			return   # counter is full; the rest wait in the pile
		if not all:
			return


func _place(t: String, how: String) -> bool:
	var i := _spot_for(t, how)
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


## Which spot a new plate of type t goes on: an empty spot or a same-kind stack with room.
##   "sink" = the one closest to the sink (Sarah)
##   "any"  = any old one (Joel)
##   "far"  = an EMPTY spot at the far end if there is one, she only stacks if she has to (Brittany)
## -1 if there's nowhere to put it.
func _spot_for(t: String, how: String) -> int:
	var options := []
	var empty := []
	for i in SPOTS.size():
		var stack: Array = _spot_plates[i]
		if stack.is_empty():
			empty.append(i)
		if stack.is_empty() or (stack.back().type == t and stack.size() < stack_max):
			options.append(i)
	if options.is_empty():
		return -1
	if how == "any":
		return options.pick_random()
	var target := SARAH_STACK_TARGET
	if how == "far":
		target = FAR_TARGET
		if not empty.is_empty():
			options = empty
	var best: int = options[0]
	for i in options:
		if SPOTS[i].distance_to(target) < SPOTS[best].distance_to(target):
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
			say_to_you(chef_npc, Dialogue.pick("chef dirty makeline"))
			add_stress(stress_dirty_up)
			continue
		makeline[p.type] += 1
		p.queue_free()
		n += 1
		_fill_request(p.type)
	score += n
	if n > 0:
		Sfx.play("makeline")
	_refresh_makeline()
	return n


func _build_makeline_stacks() -> void:
	for t in ["dinner", "bread", "pan", "bowl"]:
		var holder := Node3D.new()
		holder.position = {"dinner": MAKELINE_DINNER, "bread": MAKELINE_BREAD, "pan": MAKELINE_PAN, "bowl": MAKELINE_BOWL}[t]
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
		notice(Dialogue.pick("notice machine busy" if washing else "notice clean counter full"))
		return
	if r.plates().is_empty():
		return
	machine_rack = r
	washing = true
	wash_left = wash_time
	add_stress(stress_push)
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
	tw.tween_interval(wash_time)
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
			stats.washed += 1
		else:
			bad += 1
			r.remove_plate(p)
			if p.type == "pan":
				pan_pile += 1
			else:
				pile += 1
			p.queue_free()
	if bad > 0:
		notice(Dialogue.pick("notice crusty", {"n": bad}))
		add_stress(stress_crusty * bad)
		stats.crusty += bad
	elif good >= 8:
		say_to_you(chef_npc, Dialogue.pick("chef good"))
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
		notice(Dialogue.pick("notice machine blocked"))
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
		add_stress(-stress_smoke * delta)
		return
	# Stress only ever goes down on a smoke break
	if player.spraying:
		add_stress(stress_spray * delta)
	var over: int = max(0, dirty_waiting() - pile_ok)
	if over > 0:
		add_stress(stress_pile * over * delta)
	if not stuck.is_empty():
		add_stress(stress_stuck * delta)   # the line is waiting on you


## Try to start a smoke break. Returns false if Chef says no (not stressed enough yet).
func start_smoke() -> bool:
	if smoking > 0.0:
		return false
	if stress < smoke_min_stress:
		say_to_you(chef_npc, Dialogue.pick("chef smoke no"))
		return false
	smoking = smoke_time
	stats.smokes += 1
	return true


func stop_smoke() -> void:
	smoking = 0.0


func _meltdown() -> void:
	_end_shift(true)


# ---------------- The shift: clock, closing, end screen ----------------

func _update_shift(delta: float) -> void:
	var ph := phase()
	if ph != _phase:
		if ph == "THE RUSH":
			say_to_you(chef_npc, Dialogue.pick("chef rush"))
		elif ph == "CLOSING":
			_closing_left = closing_grace
			say_to_you(chef_npc, Dialogue.pick("chef closing"))
			for r in requests.duplicate():
				_remove_request(r)   # doors are locked: nobody needs those anymore
		_phase = ph
	if not closed():
		return
	# Closing: end when everything's washed and put up, or when the grace period runs out.
	# The grace clock waits while the cooks finish their last tickets (that's not on you),
	# but not if they're stuck waiting on you for dishes.
	_closing_total += delta
	if not line_finishing():
		_closing_left -= delta
	_done_for = _done_for + delta if kitchen_done() else 0.0
	if _done_for > 2.0 or _closing_left <= 0.0 or _closing_total > closing_grace + CLOSING_MAX_EXTRA:
		_end_shift(false)


## The cooks are still working through their last tickets after 10:00 (and not stuck on you).
func line_finishing() -> bool:
	return (tickets > 0 or _cooks_busy > 0 or window > 0 or dirty_pans_grill > 0 or joel.carrying > 0) \
		and stuck.is_empty()


## True when there's nothing left to do: no dishes anywhere (dirty or clean-but-not-put-up),
## nobody bringing any, and the cooks are done.
func kitchen_done() -> bool:
	return get_tree().get_nodes_in_group("plates").is_empty() and pile == 0 and pan_pile == 0 and brittany_pile == 0 \
		and dirty_pans_grill == 0 and tickets == 0 and _cooks_busy == 0 and stuck.is_empty() \
		and sarah.carrying == 0 and joel.carrying == 0 and (brittany == null or brittany.carrying == 0)


## The shift's over: walked out (stress hit 100) or made it to close.
func _end_shift(walked_out: bool) -> void:
	if game_over:
		return
	game_over = true
	_walked_out = walked_out
	smoking = 0.0
	talking = false
	_talk_panel.visible = false
	Sfx.stop_all()
	if walked_out:
		Sfx.play("walkout")
	else:
		Sfx.play("shift_over")
	# Count what's left
	for p in get_tree().get_nodes_in_group("plates"):
		if p.clean:
			stats.clean_left += 1
		else:
			stats.dirty_left += 1
	stats.dirty_left += pile + pan_pile + brittany_pile + dirty_pans_grill
	var points := shift_points()
	var grade := "-" if walked_out else grade_for(points)
	var pay := 0.0 if walked_out else hourly_wage * 6.0
	var tips: float = 0.0 if walked_out else tip_out * TIP_SHARE[grade]
	var wait_mins := "%d:%02d" % [int(stats.wait_total) / 60, int(stats.wait_total) % 60]
	_over_title.text = Dialogue.pick("walkout") if walked_out else "SHIFT OVER  ·  DAY %d" % day
	_over_stats.text = "\n".join([
		("Walked out at %s" if walked_out else "Clocked out at %s") % clock_text(),
		"Dishes washed: %d" % stats.washed,
		"Plates put up on the makeline: %d" % score,
		"Requests filled: %d   ·   missed: %d" % [stats.requests_filled, stats.requests_missed],
		"Cooks had to ask you for dishes: %d times" % stats.asks,
		"Cooks waiting on you: %s total, longest %d s" % [wait_mins, int(stats.wait_longest)],
		"Plates broken: %d" % stats.broken,
		"Came out crusty: %d" % stats.crusty,
		"Smoke breaks: %d" % stats.smokes,
		"Left dirty at close: %d   ·   clean but not put up: %d" % [stats.dirty_left, stats.clean_left],
	])
	if walked_out:
		_over_grade.text = "WALKED OUT"
		_over_grade.add_theme_color_override("font_color", Color(0.9, 0.2, 0.15))
		_over_pay.text = "Shift failed. No pay.\nPress R to try Day %d again." % day
	else:
		_over_grade.text = grade
		_over_grade.add_theme_color_override("font_color", GRADE_COLOURS[grade])
		var earned: float = pay + tips + stats.request_tips
		Game.finish_day(earned, grade)   # get paid, on to the next day, saved
		_over_pay.text = "Pay: $%.2f   ·   Tip-out: $%.2f   ·   Request tips: $%.2f   ·   Total: $%.2f\nYou've got $%.2f.   Press R (or Enter) to head home." \
			% [pay, tips, stats.request_tips, earned, Game.money]
	var review := Dialogue.pick("chef review walkout" if walked_out else "chef review " + grade.to_lower())
	_over_review.text = "CHEF: \"%s\"" % review
	_over_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## 0 below `from`, rising to 1 at 100% stress. Used for all the stress effects.
func stress_amount(from: float) -> float:
	if game_over or from >= 100.0:
		return 0.0
	return clamp((stress - from) / (100.0 - from), 0.0, 1.0)


## Above shake_from: everything goes muffled (a low-pass filter on the main audio) and the heartbeat fades in.
func _update_stress_audio() -> void:
	var k := stress_amount(shake_from)
	if _muffle == null:
		_muffle = _find_or_add_muffle()
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_effect_enabled(bus, _muffle_index, k > 0.0)
	_muffle.cutoff_hz = 20000.0 * pow(muffle_at_max / 20000.0, k)   # curved, because that's how ears hear pitch
	Sfx.set_loop_offset("heartbeat", lerp(heartbeat_volume - 20.0, heartbeat_volume, k))
	Sfx.loop("heartbeat", k > 0.0)


func _find_or_add_muffle() -> AudioEffectLowPassFilter:
	var bus := AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(bus):   # already there from an earlier shift (R restarts)
		var fx := AudioServer.get_bus_effect(bus, i)
		if fx is AudioEffectLowPassFilter and fx.has_meta("stress_muffle"):
			_muffle_index = i
			return fx
	var lp := AudioEffectLowPassFilter.new()
	lp.set_meta("stress_muffle", true)
	lp.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(bus, lp)
	_muffle_index = AudioServer.get_bus_effect_count(bus) - 1
	AudioServer.set_bus_effect_enabled(bus, _muffle_index, false)
	return lp


## Grade points out of 100. Everything that went wrong takes some off (see the Grade settings).
func shift_points() -> float:
	var pts := 100.0
	pts -= stats.wait_total * grade_per_wait_second
	pts -= stats.requests_missed * grade_per_missed_request
	pts -= stats.broken * grade_per_broken
	pts -= stats.crusty * grade_per_crusty
	pts -= stats.dirty_left * grade_per_dirty_left
	pts -= stats.clean_left * grade_per_clean_left
	pts -= floor(floor_food / 5.0) * grade_per_5_floor
	return clamp(pts, 0.0, 100.0)


func grade_for(points: float) -> String:
	if points >= 90.0: return "A"
	if points >= 80.0: return "B"
	if points >= 70.0: return "C"
	if points >= 60.0: return "D"
	return "F"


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
	say_to_you(chef_npc, Dialogue.pick("chef broke"))
	stats.broken += 1
	add_stress(stress_break)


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
					add_stress(stress_floor)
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
	var voice := who.display_name.to_lower() + "_talk"   # chef_talk, joel_talk, sarah_talk, brittany_talk
	Sfx.play(voice, who.global_position + Vector3.UP * 1.7)


## Something you notice yourself (rack full, machine busy...). No one's talking.
func notice(text: String) -> void:
	_chef_label.text = text
	_chef_panel.visible = true
	_chef_timer = 3.2


func splash() -> void:
	# Water drops on the "camera" when you spray a plate head-on up close.
	add_stress(stress_splash)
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
	_hud = hud

	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	var vmat := ShaderMaterial.new()
	vmat.shader = Shader.new()
	vmat.shader.code = VIGNETTE_SHADER
	_vignette.material = vmat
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
	_clock_label = _big_label(sbox, 30)
	_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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
	_chef_panel.position.y = 150   # under the ticket rail
	_chef_label = Label.new()
	_chef_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_chef_label.add_theme_font_size_override("font_size", 22)
	_chef_panel.add_child(_chef_label)
	_chef_panel.visible = false
	hud.add_child(_chef_panel)

	# Ticket rail: requests hang here like order tickets
	_rail = HBoxContainer.new()
	_rail.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_rail.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_rail.position.y = 12
	_rail.add_theme_constant_override("separation", 8)
	_rail.alignment = BoxContainer.ALIGNMENT_CENTER
	hud.add_child(_rail)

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
	var ob := VBoxContainer.new()
	ob.add_theme_constant_override("separation", 14)
	_over_panel.add_child(ob)
	_over_title = _end_label(ob, 34, Color(1, 0.85, 0.5))
	_over_stats = _end_label(ob, 21, Color(0.92, 0.92, 0.9))
	_over_grade = _end_label(ob, 96, Color.WHITE)
	_over_review = _end_label(ob, 22, Color(0.85, 0.8, 1.0))
	_over_pay = _end_label(ob, 22, Color(0.75, 1.0, 0.75))
	_over_panel.visible = false
	hud.add_child(_over_panel)


## One ticket on the rail: who wants it, what, how many so far, and a timer bar.
func _make_ticket_card(r: Dictionary) -> Control:
	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.97, 0.88)
	sb.border_color = Color(0.25, 0.22, 0.18)
	sb.set_border_width_all(2)
	sb.border_width_top = 6
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", sb)
	card.custom_minimum_size = Vector2(118, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var who := Label.new()
	who.text = r.who.display_name.to_upper()
	who.add_theme_font_size_override("font_size", 14)
	who.add_theme_color_override("font_color", Color(0.45, 0.4, 0.35))
	box.add_child(who)
	var what := Label.new()
	what.add_theme_font_size_override("font_size", 20)
	what.add_theme_color_override("font_color", Color(0.12, 0.1, 0.08))
	box.add_child(what)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(100, 8)
	bar.max_value = 1.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.8, 0.78, 0.7)
	bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.75, 0.35)
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)
	card.set_meta("what", what)
	card.set_meta("bar", bar)
	card.set_meta("fill", fill)
	_rail.add_child(card)
	# drop in from above
	card.modulate.a = 0.0
	var tw := card.create_tween().set_parallel()
	tw.tween_property(card, "modulate:a", 1.0, 0.2)
	return card


func _update_rail() -> void:
	for r in requests:
		var card: Control = r.card
		card.get_meta("what").text = "%d %s\n%d / %d up" % [r.amount, CARD_NAMES[r.kind], r.filled, r.amount]
		var left: float = r.time_left / r.time_total
		card.get_meta("bar").value = left
		card.get_meta("fill").bg_color = Color(0.9, 0.2, 0.15).lerp(Color(0.3, 0.75, 0.35), clamp(left * 1.6, 0.0, 1.0))
		# last 10 seconds: the ticket shakes
		card.rotation = sin(_elapsed * 30.0) * 0.03 if r.time_left < 10.0 else 0.0


## Floating text under the rail (tips, misses), drifts up and fades.
func _popup(text: String, colour: Color) -> void:
	var l := _big_label(_hud, 26)
	l.text = text
	l.add_theme_color_override("font_color", colour)
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position.y = 120
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", 70.0, 1.6)
	tw.tween_property(l, "modulate:a", 0.0, 1.6).set_delay(0.6)
	tw.chain().tween_callback(l.queue_free)


func _end_label(parent: Node, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 700
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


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
	_score_label.text = "DAY %d   ·   Plates put up: %d" % [day, score]
	var ph := phase()
	if closed():
		if line_finishing():
			_clock_label.text = "%s  ·  CLOSING (line finishing up)" % clock_text()
		else:
			_clock_label.text = "%s  ·  CLOSING (%d s)" % [clock_text(), ceil(max(0.0, _closing_left))]
	else:
		_clock_label.text = "%s  ·  %s" % [clock_text(), ph]
	_clock_label.add_theme_color_override("font_color", Color(1, 0.45, 0.3) if ph == "THE RUSH" or closed() else Color.WHITE)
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
	_update_rail()
	var line_text := "Makeline: %d dinner · %d bread" % [makeline.dinner, makeline.bread]
	if pans_on(): line_text += " · %d pans" % makeline.pan
	if bowls_on(): line_text += " · %d bowls" % makeline.bowl
	line_text += "   ·   Orders cooking: %d" % tickets
	var names := {"pan": "PANS", "dinner": "PLATES", "bread": "BREAD PLATES", "bowl": "BOWLS"}
	for cook in stuck:
		line_text += "\n%s needs %s!" % [cook, names[stuck[cook]]]
	_makeline_label.text = line_text
	_makeline_label.add_theme_color_override("font_color", Color(1, 0.4, 0.3) if not stuck.is_empty() else Color.WHITE)

	_stress_bar.value = stress
	_stress_fill.bg_color = Color(0.3, 0.8, 0.4).lerp(Color(0.95, 0.8, 0.2), clamp(stress / 50.0, 0, 1)).lerp(Color(0.9, 0.15, 0.1), clamp((stress - 50.0) / 50.0, 0, 1))
	# Red edges pulse above pulse_from, faster and stronger the closer you get to 100
	var k := stress_amount(pulse_from)
	var beat: float = lerp(1.0, 2.2, k)   # beats per second
	var thump := pow(abs(sin(_elapsed * PI * beat)), 4.0)
	_vignette.material.set_shader_parameter("strength", k * pulse_strength * (0.55 + 0.45 * thump))
	if _chef_timer > 0.0:
		_chef_timer -= delta
		if _chef_timer <= 0.0:
			_chef_panel.visible = false
