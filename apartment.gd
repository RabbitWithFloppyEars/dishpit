extends Control
## Between shifts: your apartment. See your money, buy upgrades, start the next shift.
## Upgrades and prices live in game.gd. "Tomorrow" text lives in dialogue.txt ([day preview N]).

var _money_label: Label
var _list: VBoxContainer
var _reset_button: Button
var _reset_armed := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.11, 0.09, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(760, 0)
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	_label(box, "YOUR APARTMENT", 40, Color(1, 0.85, 0.5))
	_label(box, "Day %d done. The ceiling fan clicks. Your feet hurt." % (Game.day - 1) if Game.day > 1 \
		else "Day 1 tomorrow. Get some sleep.", 20, Color(0.8, 0.78, 0.74))
	_money_label = _label(box, "", 34, Color(0.6, 1.0, 0.6))
	var preview := "day preview %d" % Game.day
	_label(box, Dialogue.pick(preview if Dialogue.has(preview) else "day preview later"), 20, Color(0.85, 0.85, 1.0))

	_label(box, "SPEND IT", 24, Color(1, 0.85, 0.5))
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	box.add_child(_list)

	var start := Button.new()
	start.text = "Go to work: Day %d" % Game.day
	start.add_theme_font_size_override("font_size", 28)
	start.custom_minimum_size = Vector2(0, 60)
	start.pressed.connect(_start_shift)
	box.add_child(start)

	_reset_button = Button.new()
	_reset_button.add_theme_font_size_override("font_size", 16)
	_reset_button.pressed.connect(_reset_pressed)
	box.add_child(_reset_button)
	_refresh()
	start.grab_focus()


func _refresh() -> void:
	_money_label.text = "You've got $%.2f" % Game.money
	for c in _list.get_children():
		c.queue_free()
	for id in Game.UPGRADES:
		var u: Dictionary = Game.UPGRADES[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		_list.add_child(row)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		_label(text, u.name, 22, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		_label(text, u.desc, 16, Color(0.75, 0.73, 0.7), HORIZONTAL_ALIGNMENT_LEFT)
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 44)
		b.add_theme_font_size_override("font_size", 20)
		if Game.has(id):
			b.text = "Got it"
			b.disabled = true
		else:
			b.text = "Buy  $%d" % u.price
			b.disabled = Game.money < u.price
			b.pressed.connect(_buy.bind(id))
		b.name = "Buy_" + id
		row.add_child(b)
	_reset_button.text = "Really? Click again to wipe your save and start from Day 1." if _reset_armed \
		else "Start over from Day 1"


func _buy(id: String) -> void:
	if Game.buy(id):
		Sfx.play("buy")
	_refresh()


func _start_shift() -> void:
	get_tree().change_scene_to_file("res://main.tscn")


func _reset_pressed() -> void:
	if not _reset_armed:
		_reset_armed = true
		_refresh()
		return
	Game.new_game()
	get_tree().reload_current_scene()


func _label(parent: Node, text: String, size: int, colour: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l
