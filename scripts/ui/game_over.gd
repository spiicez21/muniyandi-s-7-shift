extends Control
## Run loss (campaign) or end of Endless Night.


func _ready() -> void:
	Audio.stop_music()
	Audio.stop_ambience()
	var v: VBoxContainer = UiKit.screen(self, MeshKit.CHILLI.darkened(0.35))
	if GameState.endless_mode:
		var score: int = GameState.endless_total * maxi(1, GameState.peak_combo)
		var is_new: bool = SaveData.record_endless(score)
		UiKit.label(v, TextBank.UI.endless_over, 48, MeshKit.CHILLI)
		UiKit.label(v, "Waves survived: %d" % GameState.endless_wave, 26)
		UiKit.label(v, "Rs %d x peak combo %d = %d" % [GameState.endless_total, maxi(1, GameState.peak_combo), score], 28)
		UiKit.label(v, "NEW HIGH SCORE!" if is_new else "High score: %d" % int(SaveData.data.high_score), 30, MeshKit.MUSTARD.darkened(0.3))
		var again: Button = UiKit.button(v, TextBank.UI.endless, func() -> void:
			GameState.start_endless()
			UiKit.go(self, "res://scenes/service.tscn"))
		again.grab_focus()
	else:
		UiKit.label(v, TextBank.UI.game_over, 52, MeshKit.CHILLI)
		UiKit.label(v, TextBank.LOSS_REASONS.get(GameState.loss_reason, ""), 26)
		UiKit.label(v, "Day %d   Repaid Rs %d / %d" % [GameState.day, GameState.debt_repaid, Balance.DEBT_TOTAL], 22)
		var retry: Button = UiKit.button(v, TextBank.UI.retry_day, func() -> void:
			GameState.restore_day_snapshot()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
		retry.grab_focus()
		UiKit.button(v, TextBank.UI.restart, func() -> void:
			GameState.reset_run()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
	UiKit.button(v, TextBank.UI.menu, func() -> void: UiKit.go(self, "res://scenes/main_menu.tscn"))
	Audio.play_sfx("buzzer", 0.6)
