extends Node
## Autoload "Game": everything that lasts between shifts. Which day it is, your money,
## what you've bought. Saved to user://save.cfg after every shift and every purchase,
## and loaded when the game starts, so quitting and coming back continues where you were.
##
## Where is user://?  Windows: %APPDATA%\Godot\app_userdata\Dish Pit\save.cfg
## Delete that file (or use "Start over" on the apartment screen) to start from day 1.

# =====================================================================
#  UPGRADES - what's for sale between shifts. Change prices and text here.
#  How strong each one is lives in the Inspector: Player node -> "Upgrades" group,
#  and Main node -> "Upgrades" group (AirPods).
# =====================================================================
const UPGRADES := {
	"gloves": {"name": "Rubber gloves", "price": 40.0,
		"desc": "Way fewer splashes in the face."},
	"shoes": {"name": "Non-slip shoes", "price": 75.0,
		"desc": "Walk faster. Stop shuffling around like it's your first day."},
	"sprayer": {"name": "Better sprayer head", "price": 110.0,
		"desc": "Stronger, wider spray. Crust and butter come off faster."},
	"airpods": {"name": "AirPods", "price": 140.0,
		"desc": "Sarah's stories get a lot shorter. You only catch the start and the end."},
}

const SAVE_PATH := "user://save.cfg"

var day := 1
var money := 0.0
var owned := {}          # upgrade id -> true
var total_earned := 0.0
var best_grades := {}    # day -> best grade letter


func _ready() -> void:
	load_game()


func has(upgrade: String) -> bool:
	return owned.get(upgrade, false)


## Buy an upgrade if you can afford it and don't have it yet. Saves. Returns true if bought.
func buy(upgrade: String) -> bool:
	var price: float = UPGRADES[upgrade].price
	if has(upgrade) or money < price:
		return false
	money -= price
	owned[upgrade] = true
	save_game()
	return true


## A shift was finished (not walked out): get paid, move on to the next day, save.
func finish_day(earned: float, grade: String) -> void:
	money += earned
	total_earned += earned
	var old: String = best_grades.get(day, "")
	if old == "" or grade < old:   # "A" < "B" alphabetically, so smaller = better
		best_grades[day] = grade
	day += 1
	save_game()


func new_game() -> void:
	day = 1
	money = 0.0
	owned = {}
	total_earned = 0.0
	best_grades = {}
	save_game()


func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "day", day)
	cfg.set_value("game", "money", money)
	cfg.set_value("game", "owned", owned)
	cfg.set_value("game", "total_earned", total_earned)
	cfg.set_value("game", "best_grades", best_grades)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("Couldn't save the game (error %d)" % err)


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return   # no save yet: day 1, no money
	day = cfg.get_value("game", "day", 1)
	money = cfg.get_value("game", "money", 0.0)
	owned = cfg.get_value("game", "owned", {})
	total_earned = cfg.get_value("game", "total_earned", 0.0)
	best_grades = cfg.get_value("game", "best_grades", {})
