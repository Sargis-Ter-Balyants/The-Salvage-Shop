class_name ShopAudio
extends Node

const CUES := {
	"press": preload("res://assets/audio/press.wav"),
	"coin": preload("res://assets/audio/coin.wav"),
	"drawer": preload("res://assets/audio/drawer.wav"),
	"wood": preload("res://assets/audio/wood.wav"),
	"tool": preload("res://assets/audio/tool.wav"),
	"screw": preload("res://assets/audio/screw.wav"),
	"metal": preload("res://assets/audio/metal.wav"),
	"gear": preload("res://assets/audio/gear.wav"),
	"brush": preload("res://assets/audio/brush.wav"),
	"polish": preload("res://assets/audio/polish.wav"),
	"static": preload("res://assets/audio/static.wav"),
	"tick": preload("res://assets/audio/tick.wav"),
	"complete": preload("res://assets/audio/complete.wav"),
	"discovery": preload("res://assets/audio/discovery.wav"),
	"collection": preload("res://assets/audio/collection.wav"),
	"expansion": preload("res://assets/audio/expansion.wav"),
}
const THEME := preload("res://assets/audio/theme.wav")
const AIR := preload("res://assets/audio/air.wav")

var _voices: Array[AudioStreamPlayer] = []
var _loops: Array[AudioStreamPlayer] = []
var _next_voice: int
var _clock_time: float
var _last_rub: int = -500

func _ready() -> void:
	for bus: String in ["Music", "Sound Effects", "Ambience"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for index: int in range(8):
		var voice := AudioStreamPlayer.new()
		voice.bus = "Sound Effects"
		add_child(voice)
		_voices.append(voice)
	if DisplayServer.get_name() != "headless":
		_play_loop(THEME, "Music")
		_play_loop(AIR, "Ambience")

func _process(delta: float) -> void:
	_clock_time += delta
	if _clock_time >= 1.0 and DisplayServer.get_name() != "headless":
		_clock_time = fmod(_clock_time, 1.0)
		play("tick", -21.0, "Ambience")

func _exit_tree() -> void:
	for source: AudioStreamPlayer in _loops + _voices:
		if is_instance_valid(source):
			source.stop()
			source.stream = null

func play(cue: String, gain: float = -5.0, bus: String = "Sound Effects") -> void:
	if DisplayServer.get_name() == "headless" or _voices.is_empty() or not CUES.has(cue):
		return
	if cue in ["brush", "polish", "gear"]:
		var now := Time.get_ticks_msec()
		if now - _last_rub < 105:
			return
		_last_rub = now
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.bus = bus
	voice.stream = CUES[cue]
	voice.volume_db = gain
	voice.play()

func apply(settings: Dictionary) -> void:
	for entry: Array in [["Master", "master", 0.85], ["Music", "music", 0.6], ["Sound Effects", "effects", 0.8], ["Ambience", "ambience", 0.65]]:
		var bus := AudioServer.get_bus_index(entry[0])
		if bus < 0:
			continue
		var gain: float = clampf(float(settings.get(entry[1], entry[2])), 0.0, 1.0)
		AudioServer.set_bus_mute(bus, gain <= 0.001 or (bus == 0 and bool(settings.get("mute", false))))
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(gain, 0.001)))

func _play_loop(source: AudioStreamWAV, bus: String) -> void:
	var audio: AudioStreamWAV = source.duplicate()
	audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
	audio.loop_begin = 0
	audio.loop_end = roundi(audio.get_length() * audio.mix_rate)
	var player := AudioStreamPlayer.new()
	player.stream = audio
	player.bus = bus
	add_child(player)
	_loops.append(player)
	player.play()
