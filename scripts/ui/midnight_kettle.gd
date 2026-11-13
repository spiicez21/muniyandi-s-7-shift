extends Control
## Midnight: the kettle whistles and announces the next day's SHIFT.


func _ready() -> void:
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT.darkened(0.4))
	var kettle: Label = UiKit.label(v, "( Paati Kettle )", 40, MeshKit.BRASS.darkened(0.2))
	UiKit.label(v, TextBank.UI.kettle_whistle, 28)
	var next: int = mini(GameState.day + 1, Balance.DAYS)
	UiKit.label(v, "Tomorrow: %s" % TextBank.DAY_TITLES[next - 1], 34, MeshKit.CHILLI)
	var b: Button = UiKit.button(v, TextBank.UI.continue, func() -> void:
		GameState.day = next
		UiKit.go(self, "res://scenes/day_intro.tscn"))
	b.grab_focus()
	Audio.play_sfx("whistle")
	kettle.pivot_offset = Vector2(380, 24)
	var tw: Tween = kettle.create_tween().set_loops()
	tw.tween_property(kettle, "scale", Vector2(1.1, 0.92), 0.25)
	tw.tween_property(kettle, "scale", Vector2(0.95, 1.08), 0.25)
