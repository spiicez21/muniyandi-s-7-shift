extends Control
## Ending scene chosen by GameState.resolve_ending().


func _ready() -> void:
	var e: String = GameState.ending
	var won: bool = e != "failed"
	if won:
		SaveData.record_ending(e, GameState.total_stars())
	var v: VBoxContainer = UiKit.screen(self, MeshKit.TEAL if won else MeshKit.CHILLI.darkened(0.3))
	UiKit.label(v, TextBank.ENDING_TITLES[e], 52, MeshKit.CHILLI)
	UiKit.label(v, TextBank.ENDING_SCENES[e], 24)
	UiKit.label(v, TextBank.REVEAL[e], 24, MeshKit.NIGHT)
	UiKit.label(v, "Repaid Rs %d / %d    Free teas given: %d" % [GameState.debt_repaid, Balance.DEBT_TOTAL, GameState.free_teas_given], 22)
	if won:
		UiKit.label(v, "Stars %d   Grade %s   Peak combo x%d" % [GameState.total_stars(), GameState.grade(), GameState.peak_combo], 28, MeshKit.MUSTARD.darkened(0.3))
		UiKit.label(v, TextBank.SEQUEL_HOOK, 18)
		UiKit.label(v, "Endless Night unlocked!", 22, MeshKit.TEAL.darkened(0.3))
		var c: Button = UiKit.button(v, TextBank.UI.credits, func() -> void: UiKit.go(self, "res://scenes/credits.tscn"))
		c.grab_focus()
	else:
		var r: Button = UiKit.button(v, TextBank.UI.restart, func() -> void:
			GameState.reset_run()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
		r.grab_focus()
	UiKit.button(v, TextBank.UI.menu, func() -> void: UiKit.go(self, "res://scenes/main_menu.tscn"))
	Audio.play_sfx("whistle", 1.2 if won else 0.6)
