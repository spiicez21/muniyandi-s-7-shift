class_name Anna
extends Node3D
## The player. Moves between 3 stations; SPACE tap vs hold is decided here.

signal tapped(station: int)
signal pour_started
signal pour_released
signal moved(station: int)

const STATION_X: Array[float] = [-2.2, 0.0, 2.2]
const SUGAR: int = 0
const KETTLE: int = 1
const SNACK: int = 2

var station: int = KETTLE
var stunned: float = 0.0
var input_enabled: bool = true
var _press_time: float = -1.0
var _pouring: bool = false
var _body: Node3D
var _lids: Array[MeshInstance3D] = []


func _ready() -> void:
	_body = ModelLib.anna(self)
	# droopy-lid overlay only fits the primitive head; the Tripo cast keeps its own face
	var lid_xs: Array = [] if _body.find_child("AnimationPlayer", true, false) else [-0.11, 0.11]
	for x: float in lid_xs:
		var lid: MeshInstance3D = MeshKit.add(_body, MeshKit.box(Vector3(0.18, 0.1, 0.05)), MeshKit.SKIN, Vector3(x, 1.33, 0.3))
		lid.scale.y = 0.01
		_lids.append(lid)
	position.x = STATION_X[station]


## 0 = wide awake, 1 = nearly asleep (Work Shift).
func set_sleepy(amount: float) -> void:
	for lid: MeshInstance3D in _lids:
		lid.scale.y = maxf(0.01, amount * 1.6)
		lid.position.y = 1.33 - amount * 0.06


func stun(seconds: float) -> void:
	stunned = maxf(stunned, seconds)
	cancel_pour()
	Juice.jelly(_body)


func cancel_pour() -> void:
	_press_time = -1.0
	if _pouring:
		_pouring = false


func _process(delta: float) -> void:
	_body.position.y = absf(sin(Time.get_ticks_msec() * 0.004)) * 0.04
	if stunned > 0.0:
		stunned -= delta
		_body.rotation.z = sin(Time.get_ticks_msec() * 0.02) * 0.2
		return
	_body.rotation.z = 0.0
	if not input_enabled:
		return
	if not _pouring:
		if Input.is_action_just_pressed("move_left"):
			_move(-1)
		elif Input.is_action_just_pressed("move_right"):
			_move(1)
	if Input.is_action_just_pressed("pour"):
		_press_time = 0.0
	if _press_time >= 0.0:
		if Input.is_action_pressed("pour"):
			_press_time += delta
			if not _pouring and _press_time >= Balance.POUR_HOLD_THRESHOLD and station == KETTLE:
				_pouring = true
				pour_started.emit()
		else:
			if _pouring:
				_pouring = false
				pour_released.emit()
			else:
				tapped.emit(station)
				Juice.squash(_body, 0.12)
			_press_time = -1.0


func is_pouring() -> bool:
	return _pouring


func _move(dir: int) -> void:
	var next: int = clampi(station + dir, 0, STATION_X.size() - 1)
	if next == station:
		Juice.jelly(_body)
		return
	station = next
	var tw: Tween = create_tween()
	tw.tween_property(self, "position:x", STATION_X[station], 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Juice.squash(_body, 0.15)
	Audio.play_sfx("tick")
	moved.emit(station)
