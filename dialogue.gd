class_name Dialogue
extends RefCounted
## Reads every spoken line in the game from dialogue.txt (the owner writes that file).
## Use it from anywhere:
##   Dialogue.pick("chef ordering")          one random line from a list
##   Dialogue.pick("notice crusty", {"n": 3}) ...with {n} swapped for 3
##   Dialogue.story("sarah story")           one random whole conversation (Array of lines)
## The file is read once, the first time a line is needed.

const PATH := "res://dialogue.txt"

## Every [name] the game asks for. If one is missing from dialogue.txt you get a warning
## in Godot's Output panel, and the character says "..." instead of crashing.
const REQUIRED := [
	"chef catchphrase", "chef start", "chef ordering", "chef check ok", "chef check fix", "chef idle",
	"chef ask pan", "chef ask dinner", "chef ask bread", "chef rib smoking", "chef rib",
	"chef good", "chef broke", "chef dirty makeline", "chef talk", "chef rush", "chef closing",
	"chef review a", "chef review b", "chef review c", "chef review d", "chef review f", "chef review walkout", "chef smoke no",
	"chef start day 1", "chef start day 2", "chef start day 3", "chef ask bowl", "chef request bowl",
	"joel ask bowl", "joel request bowl", "sarah brittany warning", "brittany catchphrase",
	"day preview 2", "day preview 3", "day preview later",
	"chef request dinner", "chef request bread", "chef request pan", "chef thanks", "chef request missed",
	"joel request dinner", "joel request bread", "joel request pan", "joel thanks",
	"joel catchphrase", "joel hot", "joel ask pan", "joel ask dinner", "joel ask bread",
	"joel rib smoking", "joel rib",
	"sarah catchphrase", "sarah filler", "sarah story",
	"you reply",
	"notice machine busy", "notice clean counter full", "notice machine blocked",
	"notice rack full", "notice clean plates", "notice crusty", "notice dropped plate",
	"walkout",
]

static var _lists := {}      # name -> Array of lines
static var _stories := {}    # name -> Array of conversations (each an Array of lines)
static var _loaded := false


## One random line from a list. vars swaps {name} for a value, e.g. {"n": 3}.
static func pick(list_name: String, vars := {}) -> String:
	_load()
	var lines: Array = _lists.get(list_name, [])
	if lines.is_empty():
		return "..."
	var text: String = lines.pick_random()
	for k in vars:
		text = text.replace("{" + str(k) + "}", str(vars[k]))
	return text


## Is there a list with this name (with at least one line)?
static func has(list_name: String) -> bool:
	_load()
	return not _lists.get(list_name, []).is_empty()


## All the lines in a list, in order.
static func all(list_name: String) -> Array:
	_load()
	return _lists.get(list_name, ["..."])


## One random whole conversation from a story list (each [name] block is one story).
static func story(list_name: String) -> Array:
	_load()
	var options: Array = _stories.get(list_name, [])
	if options.is_empty():
		return ["..."]
	return options.pick_random()


## Forget what was loaded, so the next line re-reads the file.
static func reload() -> void:
	_loaded = false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_lists.clear()
	_stories.clear()
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		push_warning("Dialogue: couldn't open %s. Everyone will just say '...'." % PATH)
		return
	var current := ""
	var block: Array = []
	var n := 0
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		n += 1
		if line == "" or line.begins_with("#"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			current = line.substr(1, line.length() - 2).strip_edges().to_lower()
			# Each header starts a new block. Lists just keep adding; stories keep each block separate.
			block = []
			if not _stories.has(current):
				_stories[current] = []
			_stories[current].append(block)
			if not _lists.has(current):
				_lists[current] = []
			continue
		if current == "":
			push_warning("Dialogue line %d is above any [name], so it's ignored: %s" % [n, line])
			continue
		block.append(line)
		_lists[current].append(line)
	# Drop empty story blocks (a header with nothing under it)
	for k in _stories:
		_stories[k] = _stories[k].filter(func(b): return not b.is_empty())
	for k in REQUIRED:
		if _lists.get(k, []).is_empty():
			push_warning("Dialogue: [%s] is missing or empty in dialogue.txt" % k)
