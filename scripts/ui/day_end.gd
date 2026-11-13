extends Control
## Earnings, accuracy, Kumar record, stars, pass or fail.


func _ready() -> void:
	Audio.stop_music()
	Audio.stop_ambience()
	var s: Dictionary = GameState.last_stats
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT)
	UiKit.label(v, "Day %d done" % GameState.day, 44, MeshKit.CHILLI)
	UiKit.label(v, "Earned Rs %d (tips Rs %d)   Target Rs %d" % [s.earned, s.tips, s.target], 26)
	UiKit.label(v, "Serves %d   Accuracy %d%%" % [s.serves, roundi(s.accuracy * 100.0)], 24)
	UiKit.label(v, "Kumar seen %d, caught %d, free teas today %d" % [s.kumar_seen, s.kumar_caught, s.free_today], 22)
	var stars: Label = UiKit.label(v, "*".repeat(s.stars) + "-".repeat(3 - s.stars), 60, MeshKit.MUSTARD.darkened(0.2))
	stars.pivot_offset = Vector2(380, 30)
	Juice.pop_in(stars, 0.6)
	UiKit.label(v, TextBank.UI.day_pass if s.passed else TextBank.UI.day_fail, 30, MeshKit.TEAL if s.passed else MeshKit.CHILLI)
	var b: Button = UiKit.button(v, TextBank.UI.continue, func() -> void:
		if s.passed:
			UiKit.go(self, "res://scenes/upgrade_shop.tscn")
		else:
			GameState.loss_reason = "velu" if s.get("velu_failed", false) else "target"
			UiKit.go(self, "res://scenes/game_over.tscn"))
	b.grab_focus()
	Audio.play_sfx("coin" if s.passed else "buzzer")
