extends Node
## Sound system. Drop audio files into the "sounds" folder and they get used.
##
##   sounds/spray.wav          -> the "spray" sound
##   sounds/break_1.ogg        -> variants: break_1, break_2, break_3...
##   sounds/break_2.mp3           one is picked at random each time
##
## Formats: .wav .ogg .mp3. Names are listed in sounds/README.txt.
## If a sound has no file, the game stays silent there (or uses its built-in
## placeholder for spray / machine / break).
## This script is loaded automatically as "Sfx" (see Project > Project Settings > Globals).

const DIR := "res://sounds/"
const EXTS := ["wav", "ogg", "mp3"]

# --- Mix: volume per sound in dB (0 = as recorded, -6 = half as loud) ---
const MIX := {
	"music": -8.0,
	"kitchen_ambience": -6.0,
	"alley_ambience": -4.0,
	"spray": -2.0,
	"machine": -4.0,
	"footsteps": -8.0,
}
const FADE := 0.35            # seconds, for loops starting/stopping
const VOICE_RANGE := 6.0      # how far away voices/3D sounds can be heard (metres)

var _files := {}              # name -> [paths]
var _loops := {}              # name -> player
var _loop_target := {}        # name -> extra dB applied on top of MIX


func _ready() -> void:
	_scan()


func _scan() -> void:
	var d := DirAccess.open(DIR)
	if d == null:
		return
	var rx := RegEx.new()
	rx.compile("_\\d+$")
	for f in d.get_files():
		# exported games list "spray.wav.import" / ".remap" instead of the raw file
		var file := f.trim_suffix(".import").trim_suffix(".remap")
		if file.get_extension().to_lower() not in EXTS:
			continue
		var base := rx.sub(file.get_basename(), "")
		var path := DIR + file
		if not ResourceLoader.exists(path):
			continue
		if not _files.has(base):
			_files[base] = []
		if path not in _files[base]:
			_files[base].append(path)
	if not _files.is_empty():
		print("Sounds found: ", ", ".join(_files.keys()))


## Is there a file for this sound?
func has(sound: String) -> bool:
	return _files.has(sound)


func _stream(sound: String, looping := false) -> AudioStream:
	var s: AudioStream = load(_files[sound].pick_random())
	if looping:
		if s is AudioStreamWAV:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		elif "loop" in s:
			s.loop = true
	return s


## Play a one-shot. Pass a position to make it come from somewhere in the world.
func play(sound: String, at = null, extra_db := 0.0) -> bool:
	if not has(sound):
		return false
	var p: Node
	if at is Vector3:
		var p3 := AudioStreamPlayer3D.new()
		p3.unit_size = VOICE_RANGE
		add_child(p3)
		p3.global_position = at
		p = p3
	else:
		p = AudioStreamPlayer.new()
		add_child(p)
	p.stream = _stream(sound)
	p.volume_db = MIX.get(sound, 0.0) + extra_db
	p.pitch_scale = randf_range(0.96, 1.04)   # tiny variation so repeats don't sound robotic
	p.finished.connect(p.queue_free)
	p.play()
	return true


## Start or stop a looping sound (fades in/out). Safe to call every frame.
func loop(sound: String, on: bool, at = null) -> bool:
	if not has(sound):
		return false
	var p = _loops.get(sound)
	if on:
		if p == null:
			if at is Vector3:
				p = AudioStreamPlayer3D.new()
				p.unit_size = VOICE_RANGE
				add_child(p)
				p.global_position = at
			else:
				p = AudioStreamPlayer.new()
				add_child(p)
			p.stream = _stream(sound, true)
			_loops[sound] = p
		if not p.playing:
			p.volume_db = -40.0
			p.play()
			p.set_meta("fading_out", false)
		var target: float = MIX.get(sound, 0.0) + _loop_target.get(sound, 0.0)
		p.volume_db = move_toward(p.volume_db, target, 40.0 / FADE * get_process_delta_time())
	elif p != null and p.playing:
		p.volume_db = move_toward(p.volume_db, -40.0, 40.0 / FADE * get_process_delta_time())
		if p.volume_db <= -39.9:
			p.stop()
	return true


## Turn a loop up or down relative to its mix level (e.g. muffle music outside).
func set_loop_offset(sound: String, db: float) -> void:
	_loop_target[sound] = db


func stop_all() -> void:
	for p in _loops.values():
		p.stop()
	for c in get_children():
		if c is AudioStreamPlayer or c is AudioStreamPlayer3D:
			c.stop()
