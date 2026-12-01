class_name ShiftMutator
extends Node
## Base for a day's SHIFT twist (docs/03). Every hook defaults to "no change"
## so removing a mutator never breaks the base loop.

var day_title: String = ""
var day_blurb: String = ""
var ctx: Node = null  # the Service scene


func on_day_start(service: Node) -> void:
	ctx = service


func on_shift_pressed(_side: String) -> void:
	pass


func on_pour_tap() -> bool:
	return false


func modify_pour_quality(q: float) -> float:
	return q


func modify_order(_order: Order, _ctype: String) -> void:
	pass


func on_serve_done() -> void:
	pass


func on_day_end() -> void:
	pass


## Return true to take over a heart loss (Blame Shift).
func intercept_heart_loss() -> bool:
	return false


## Return a customer type to force (e.g. "ghost"), or "".
func spawn_override() -> String:
	return ""


func green_mult() -> float:
	return 1.0


func speed_mult() -> float:
	return 1.0


func money_mult() -> float:
	return 1.0


func tip_mult() -> float:
	return 1.0


func spawn_mult() -> float:
	return 1.0


func patience_mult() -> float:
	return 1.0


func pour_enabled() -> bool:
	return true


func patience_paused() -> bool:
	return false


func status_text() -> String:
	return ""


func say(text: String, color: Color = MeshKit.NIGHT) -> void:
	if ctx and ctx.has_method("say"):
		ctx.say(text, color)
