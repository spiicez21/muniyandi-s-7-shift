extends Control
## Cinematic day card: live dusk street behind, hanging "Day X" banner, the day's SHIFT twist,
## a 3-step "how to serve" strip with key caps, and today's goal. Staggered reveal.

const STEPS: Array = [
	["1", "SUGAR", "Walk with A / D.\nTap SPACE once\nper sugar dot."],
	["2", "SNACK", "If the order shows\na snack, tap SPACE\nat the snack tray."],
	["3", "POUR", "At the Kettle HOLD\nSPACE, let go when\nthe marker is GREEN."],
]


func _ready() -> void:
	var i: int = GameState.day - 1
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT)
	v.get_parent().custom_minimum_size = Vector2(900, 0)
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	UiKit.banner(head, "DAY %d OF %d" % [GameState.day, Balance.DAYS], 30)
	UiKit.label(v, TextBank.DAY_TITLES[i], 44, Color("#B3261E"))
	UiKit.label(v, TextBank.DAY_INTRO[i], 20, MeshKit.DARK)
	var twist: PanelContainer = PanelContainer.new()
	twist.add_theme_stylebox_override("panel", UiKit.sprite("panel_brown_dark", 22, 16))
	UiKit.label(twist, "TODAY'S SHIFT:  " + TextBank.DAY_HELP[i], 18, MeshKit.CREAM)
	v.add_child(twist)

	if GameState.day == 1:
		var steps: HBoxContainer = HBoxContainer.new()
		steps.alignment = BoxContainer.ALIGNMENT_CENTER
		steps.add_theme_constant_override("separation", 14)
		v.add_child(steps)
		for s: Array in STEPS:
			var card: PanelContainer = PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiKit.sprite("panel_border_brown_detail", 22, 12))
			card.custom_minimum_size = Vector2(250, 0)
			var col: VBoxContainer = VBoxContainer.new()
			card.add_child(col)
			UiKit.label(col, s[0] + "  " + s[1], 22, Color("#B3261E"))

			UiKit.label(col, s[2], 16, MeshKit.DARK)
			steps.add_child(card)

	var keys: HBoxContainer = HBoxContainer.new()
	keys.alignment = BoxContainer.ALIGNMENT_CENTER
	keys.add_theme_constant_override("separation", 26)
	v.add_child(keys)
	UiKit.key_hint(keys, "A / D", "move")
	UiKit.key_hint(keys, "SPACE", "tap / hold")
	UiKit.key_hint(keys, "SHIFT", "day power")
	UiKit.key_hint(keys, "E", "flag Kumar")

	var goal: HBoxContainer = HBoxContainer.new()
	goal.alignment = BoxContainer.ALIGNMENT_CENTER
	goal.add_theme_constant_override("separation", 40)
	v.add_child(goal)
	UiKit.label(goal, "Target today  Rs %d" % Balance.target_for_day(GameState.day), 22, Color("#2E7D4F"))
	UiKit.label(goal, "Debt left  Rs %d" % GameState.debt_left(), 22, Color("#7A1E1A"))

	var b: Button = UiKit.button(v, "Open the stall  ▶", func() -> void: UiKit.go(self, "res://scenes/service.tscn"))
	b.custom_minimum_size = Vector2(0, 54)
	b.grab_focus()
	Audio.play_sfx("whistle", 1.2)
