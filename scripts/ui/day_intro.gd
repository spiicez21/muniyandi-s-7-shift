extends Control
## Day title card with the day's SHIFT rule.


func _ready() -> void:
	var i: int = GameState.day - 1
	var v: VBoxContainer = UiKit.screen(self, MeshKit.MUSTARD)
	UiKit.label(v, "Day %d of %d" % [GameState.day, Balance.DAYS], 26)
	UiKit.label(v, TextBank.DAY_TITLES[i], 52, MeshKit.CHILLI)
	UiKit.label(v, TextBank.DAY_INTRO[i], 26)
	UiKit.label(v, TextBank.DAY_HELP[i], 22, MeshKit.NIGHT)
	if GameState.day == 1:
		UiKit.label(v, TextBank.HOW_TO, 20)
	UiKit.label(v, "Target today: Rs %d    Debt left: Rs %d" % [Balance.target_for_day(GameState.day), GameState.debt_left()], 22)
	var b: Button = UiKit.button(v, TextBank.UI.continue, func() -> void: UiKit.go(self, "res://scenes/service.tscn"))
	b.grab_focus()
	Audio.play_sfx("pop")
