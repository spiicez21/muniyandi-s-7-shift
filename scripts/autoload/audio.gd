extends Node
## Synthesized placeholder audio: SFX beeps and a 4-layer music loop that
## fades layers in with combo (docs/04). No external files needed.

const RATE: int = 22050
const BPM: float = 120.0
const LAYER_DB_ON: float = -16.0
const TRACK_DB: float = -14.0  # music sits under the street ambience
const AMBIENCE_DB: Dictionary = {"traffic": -18.0, "birds": -16.0, "crowd": -26.0, "boiling": -22.0}
## Recorded CC0 sounds that replace the synthesized placeholders when present.
const FILE_SFX: Dictionary = {
	"coin": "res://assets/audio/coin.ogg", "bark": "res://assets/audio/dog_bark.wav",
	"horn": "res://assets/audio/horn.wav",
}
const TRACKS: Dictionary = {
	"day": "res://assets/audio/music_day.mp3", "menu": "res://assets/audio/music_menu.ogg",
	"traffic": "res://assets/audio/traffic.ogg", "birds": "res://assets/audio/birds.ogg",
	"crowd": "res://assets/audio/crowd.ogg", "boiling": "res://assets/audio/boiling.ogg",
}
const LAYER_DB_OFF: float = -60.0
const SFX_POOL: int = 8

# name: [start_hz, end_hz, seconds, wave]  wave: 0 sine, 1 square, 2 noise
const SFX: Dictionary = {
	"clink": [1800.0, 2200.0, 0.12, 0],
	"pour": [300.0, 200.0, 0.25, 2],
	"coin": [1200.0, 1800.0, 0.15, 1],
	"pop": [400.0, 900.0, 0.08, 0],
	"buzzer": [160.0, 120.0, 0.35, 1],
	"siren": [600.0, 900.0, 0.6, 1],
	"whistle": [1400.0, 1900.0, 0.8, 0],
	"bark": [500.0, 250.0, 0.15, 1],
	"horn": [220.0, 220.0, 0.4, 1],
	"tick": [900.0, 900.0, 0.04, 1],
	"clunk": [140.0, 60.0, 0.12, 2],
	"combo": [700.0, 1400.0, 0.25, 1],
}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _layers: Array[AudioStreamPlayer] = []
var _music_on: bool = false
var _track: AudioStreamPlayer
var _track_name: String = ""
var _ambience: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key: String in SFX.keys():
		var s: Array = SFX[key]
		_streams[key] = _tone(s[0], s[1], s[2], s[3])
	for key: String in FILE_SFX:
		if ResourceLoader.exists(FILE_SFX[key]):
			_streams[key] = load(FILE_SFX[key])
	for i: int in SFX_POOL:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for i: int in 4:
		var lp: AudioStreamPlayer = AudioStreamPlayer.new()
		lp.stream = _music_layer(i)
		lp.volume_db = LAYER_DB_OFF
		add_child(lp)
		_layers.append(lp)
	apply_volume()


func apply_volume() -> void:
	var v: float = float(SaveData.data.volume)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))
	AudioServer.set_bus_mute(0, v <= 0.001)


func play_sfx(sfx_name: String, pitch: float = 1.0) -> void:
	if not _streams.has(sfx_name):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sfx_name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()


func start_music() -> void:
	if _music_on:
		return
	_music_on = true
	for lp: AudioStreamPlayer in _layers:
		lp.play()
	set_combo_layers(0)


func stop_music() -> void:
	_music_on = false
	for lp: AudioStreamPlayer in _layers:
		lp.stop()


## Base always on; +percussion at combo 3, +melody at 5, +full at 10.
func set_combo_layers(combo: int) -> void:
	var on: Array[bool] = [combo >= Balance.COMBO_MILESTONES[0], combo >= Balance.COMBO_MILESTONES[0], combo >= Balance.COMBO_MILESTONES[1], combo >= Balance.COMBO_MILESTONES[2]]
	for i: int in _layers.size():
		var target: float = LAYER_DB_ON if on[i] else LAYER_DB_OFF
		var tw: Tween = create_tween()
		tw.tween_property(_layers[i], "volume_db", target, 0.6)


func _make_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w: AudioStreamWAV = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = samples.size()
	return w


func _tone(f0: float, f1: float, secs: float, wave: int) -> AudioStreamWAV:
	var n: int = int(RATE * secs)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i: int in n:
		var t: float = float(i) / n
		phase += lerpf(f0, f1, t) / RATE
		var env: float = minf(1.0, t * 20.0) * (1.0 - t)
		var v: float
		match wave:
			1: v = 0.5 if fmod(phase, 1.0) < 0.5 else -0.5
			2: v = randf_range(-0.6, 0.6)
			_: v = sin(phase * TAU)
		out[i] = v * env * 0.6
	return _make_wav(out, false)


## One 2-second bar per layer: 0 bass/kick, 1 hats, 2 melody, 3 pad.
func _music_layer(layer: int) -> AudioStreamWAV:
	var beat: float = 60.0 / BPM
	var n: int = int(RATE * beat * 4.0)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var melody: Array[float] = [440.0, 523.3, 587.3, 659.3, 587.3, 523.3, 440.0, 392.0]
	for i: int in n:
		var t: float = float(i) / RATE
		var in_beat: float = fmod(t, beat)
		var in_eighth: float = fmod(t, beat * 0.5)
		var v: float = 0.0
		match layer:
			0:
				v = sin(TAU * 55.0 * t) * exp(-in_beat * 6.0) * 0.7
				v += sin(TAU * (110.0 if int(t / beat) % 2 == 0 else 98.0) * t) * 0.15
			1:
				v = randf_range(-1.0, 1.0) * exp(-in_eighth * 40.0) * 0.25
			2:
				var note: float = melody[int(t / (beat * 0.5)) % melody.size()]
				v = sin(TAU * note * t) * exp(-in_eighth * 5.0) * 0.25
			3:
				v = (sin(TAU * 220.0 * t) + sin(TAU * 277.2 * t) + sin(TAU * 329.6 * t)) * 0.07
		out[i] = v
	return _make_wav(out, true)


# --- CC0 music and ambience (see CREDITS.md) ---------------------------------

func _looping(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path)
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	elif s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true
	return s


## "day" during service, "menu" on menus. Crossfades if a different track plays.
func play_track(track: String) -> void:
	if track == _track_name and _track and _track.playing:
		return
	if _track:
		var old: AudioStreamPlayer = _track
		var tw: Tween = create_tween()
		tw.tween_property(old, "volume_db", LAYER_DB_OFF, 0.8)
		tw.tween_callback(old.queue_free)
	var stream: AudioStream = _looping(TRACKS.get(track, ""))
	_track_name = track
	if stream == null:
		_track = null
		return
	_track = AudioStreamPlayer.new()
	_track.stream = stream
	_track.volume_db = LAYER_DB_OFF
	add_child(_track)
	_track.play()
	create_tween().tween_property(_track, "volume_db", TRACK_DB, 1.0)


func start_ambience() -> void:
	if not _ambience.is_empty():
		return
	for key: String in AMBIENCE_DB:
		var stream: AudioStream = _looping(TRACKS[key])
		if stream == null:
			continue
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.stream = stream
		p.volume_db = AMBIENCE_DB[key]
		add_child(p)
		p.play(randf() * 5.0)
		_ambience.append(p)


func stop_ambience() -> void:
	for p: AudioStreamPlayer in _ambience:
		p.queue_free()
	_ambience.clear()
