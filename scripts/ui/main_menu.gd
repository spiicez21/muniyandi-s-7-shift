extends Control
## Title screen.


func _ready() -> void:
	Audio.stop_music()
	Audio.stop_ambience()
	Audio.play_track("menu")
	var v: VBoxContainer = UiKit.screen(self, MeshKit.TEAL)
	UiKit.label(v, TextBank.UI.title, 56, MeshKit.CHILLI)
	UiKit.label(v, TextBank.UI.subtitle, 24)
	var start: Button = UiKit.button(v, TextBank.UI.start, func() -> void:
		GameState.reset_run()
		UiKit.go(self, "res://scenes/day_intro.tscn"))
	var unlocked: bool = SaveData.data.endless_unlocked
	var endless: Button = UiKit.button(v, TextBank.UI.endless if unlocked else TextBank.UI.endless_locked, func() -> void:
		GameState.start_endless()
		UiKit.go(self, "res://scenes/service.tscn"))
	endless.disabled = not unlocked
	if int(SaveData.data.high_score) > 0:
		UiKit.label(v, "Endless high score: %d" % int(SaveData.data.high_score), 20)
	UiKit.button(v, TextBank.UI.credits, func() -> void: UiKit.go(self, "res://scenes/credits.tscn"))
	if OS.get_name() != "Web":
		UiKit.button(v, TextBank.UI.quit, func() -> void: get_tree().quit())
	UiKit.label(v, TextBank.UI.controls, 16)
	start.grab_focus()
