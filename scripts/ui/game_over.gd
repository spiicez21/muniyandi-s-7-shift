extends Control
## Run loss (campaign) or end of Endless Night: banner, reason in a dark plaque, the run's
## numbers, then clear next steps (retry the day first, it's the friendliest option).

func _ready() -> void:
	Audio.stop_music()
	var v: VBoxContainer = UiKit.screen(self, MeshKit.CHILLI.darkened(0.35))
	v.get_parent().custom_minimum_size = Vector2(760, 0)
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	if GameState.endless_mode:
		var score: int = GameState.endless_total * maxi(1, GameState.peak_combo)
		var is_new: bool = SaveData.record_endless(score)
		UiKit.banner(head, "THE NIGHT IS OVER", 30)
		UiKit.label(v, "Waves survived  %d" % GameState.endless_wave, 26, MeshKit.DARK)
		UiKit.label(v, "Rs %d  ×  peak combo %d" % [GameState.endless_total, maxi(1, GameState.peak_combo)], 22, MeshKit.DARK)
		var sc: Label = UiKit.label(v, "%d" % score, 70, Color("#2E7D4F"))
		sc.pivot_offset = Vector2(300, 40)
		Juice.pop_in(sc, 0.5)
		UiKit.label(v, "NEW HIGH SCORE!" if is_new else "Best  %d" % int(SaveData.data.high_score), 28, Color("#B3261E") if is_new else MeshKit.DARK)
		var again: Button = UiKit.button(v, "Brew another night  ▶", func() -> void:
			GameState.start_endless()
			UiKit.go(self, "res://scenes/service.tscn"))
		again.grab_focus()
	else:
		UiKit.banner(head, "STALL CLOSED", 30)
		UiKit.label(v, "Day %d" % GameState.day, 24, MeshKit.DARK)
		var plaque: PanelContainer = PanelContainer.new()
		plaque.add_theme_stylebox_override("panel", UiKit.sprite("panel_brown_dark", 22, 18))
		UiKit.label(plaque, TextBank.LOSS_REASONS.get(GameState.loss_reason, ""), 24, MeshKit.CREAM)
		v.add_child(plaque)
		UiKit.label(v, "Debt repaid", 18, MeshKit.DARK)
		var bar: ProgressBar = UiKit.progress(v, Balance.DEBT_TOTAL, "progress_red", 24)
		bar.value = GameState.debt_repaid
		UiKit.label(v, "Rs %d of %d" % [GameState.debt_repaid, Balance.DEBT_TOTAL], 20, Color("#7A1E1A"))
		UiKit.label(v, _tip(), 18, Color(0.3, 0.22, 0.16))
		var retry: Button = UiKit.button(v, "Try Day %d again  ▶" % GameState.day, func() -> void:
			GameState.restore_day_snapshot()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
		retry.grab_focus()
		UiKit.button(v, TextBank.UI.restart, func() -> void:
			GameState.reset_run()
			UiKit.go(self, "res://scenes/day_intro.tscn"))
	UiKit.button(v, TextBank.UI.menu, func() -> void: UiKit.go(self, "res://scenes/main_menu.tscn"))
	Audio.play_sfx("buzzer", 0.6)


## One concrete tip based on why the run ended.
func _tip() -> String:
	match GameState.loss_reason:
		"hearts":
			return "Tip: an angry customer costs a heart. Serve the front of the queue first, and watch the round timers."
		"target":
			return "Tip: green pours build your combo, and combo multiplies every cup's price."
		"siren":
			return "Tip: the moment the siren rings, tap SHIFT to slide the cart behind the wall."
		"velu":
			return "Tip: Vatti Velu only accepts a GREEN pour. Get his sugar right first."
	return "Tip: follow the yellow arrow and the prompt at the bottom of the screen."
