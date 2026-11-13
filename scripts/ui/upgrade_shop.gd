extends Control
## Split the wallet between repaying Vatti Velu and buying upgrades.

var _info: Label
var _buttons: Dictionary = {}


func _ready() -> void:
	var v: VBoxContainer = UiKit.screen(self, MeshKit.CREAM.darkened(0.15))
	UiKit.label(v, TextBank.UI.shop, 44, MeshKit.CHILLI)
	_info = UiKit.label(v, "", 26)
	var repay: HBoxContainer = HBoxContainer.new()
	repay.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(repay)
	var first: Button = null
	for step: int in Balance.REPAY_STEPS:
		var b: Button = UiKit.button(repay, "%s Rs %d" % [TextBank.UI.repay, step], _repay.bind(step))
		if first == null:
			first = b
	UiKit.button(repay, TextBank.UI.repay_all, _repay.bind(Balance.DEBT_TOTAL))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	for id: String in Balance.UPGRADES.keys():
		var b: Button = UiKit.button(grid, "", _buy.bind(id))
		b.custom_minimum_size = Vector2(360, 64)
		b.add_theme_font_size_override("font_size", 20)
		_buttons[id] = b
	var cont: Button = UiKit.button(v, TextBank.UI.continue, _continue)
	first.grab_focus()
	cont.focus_neighbor_top = cont.get_path_to(first)
	_refresh()


func _refresh() -> void:
	_info.text = "Wallet Rs %d    Repaid Rs %d / %d" % [GameState.wallet, GameState.debt_repaid, Balance.DEBT_TOTAL]
	for id: String in _buttons:
		var u: Dictionary = Balance.UPGRADES[id]
		var b: Button = _buttons[id]
		var owned: bool = GameState.has_upgrade(id)
		b.text = "%s - %s\n%s" % [u.name, TextBank.UI.bought if owned else "Rs %d" % u.cost, u.desc]
		b.disabled = owned


func _repay(amount: int) -> void:
	var paid: int = GameState.repay(amount)
	if paid > 0:
		Audio.play_sfx("coin")
		Juice.pop_in(_info, 0.2)
	_refresh()


func _buy(id: String) -> void:
	if GameState.buy_upgrade(id):
		Audio.play_sfx("combo")
	else:
		Audio.play_sfx("buzzer")
		_info.text = TextBank.UI.too_poor
		return
	_refresh()


func _continue() -> void:
	if GameState.day >= Balance.DAYS:
		GameState.resolve_ending()
		UiKit.go(self, "res://scenes/ending.tscn")
	else:
		UiKit.go(self, "res://scenes/midnight_kettle.tscn")
