class_name GearShift
extends ShiftMutator
## Day 6: three gears trade green-zone width for money and customer rate.

var gear: int = 1  # 0..2


func _init() -> void:
	day_title = TextBank.DAY_TITLES[5]
	day_blurb = TextBank.DAY_HELP[5]


func on_shift_pressed(side: String) -> void:
	var next: int = clampi(gear + (1 if side == "right" else -1), 0, 2)
	if next == gear:
		return
	gear = next
	say(TextBank.GEAR[gear], MeshKit.MUSTARD)
	Audio.play_sfx("clunk")
	Juice.shake_camera(0.03 * (gear + 1))


func green_mult() -> float:
	return Balance.GEAR_GREEN[gear] / Balance.GREEN_WIDTH


func money_mult() -> float:
	return Balance.GEAR_MONEY[gear]


func spawn_mult() -> float:
	return Balance.GEAR_SPAWN[gear]


func status_text() -> String:
	var knob: String = ""
	for i: int in 3:
		knob += "[%d]" % (i + 1) if i == gear else " %d " % (i + 1)
	return "Gear %s   Money x%s" % [knob, Balance.GEAR_MONEY[gear]]
