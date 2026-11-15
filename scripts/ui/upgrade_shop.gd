extends Control
## Upgrade shop: debt progress at the top, repay buttons, then six upgrade cards
## (icon badge, name, effect, price / OWNED / can't afford). Wallet animates on spend.

const ICONS: Dictionary = {
	"kettle": ["+25%", "#2E7D4F"], "radio": ["+25%", "#2E5E8C"], "stirrer": ["AUTO", "#7A4A2A"],
	"dog": ["DOG", "#7A4A2A"], "banner": ["+15%", "#B3261E"], "bell": ["2x", "#C99245"],
}

var _wallet: Label
var _debt_bar: ProgressBar
var _debt_text: Label
var _cards: Dictionary = {}
var _shown_wallet: int = 0


func _ready() -> void:
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT)
	v.get_parent().custom_minimum_size = Vector2(900, 0)
	var head: CenterContainer = CenterContainer.new()
	v.add_child(head)
	UiKit.banner(head, "MUNIYANDI'S MONEY BOX", 28)
	_wallet = UiKit.label(v, "", 46, Color("#2E7D4F"))
	_debt_text = UiKit.label(v, "", 20, Color("#7A1E1A"))
	_debt_bar = UiKit.progress(v, Balance.DEBT_TOTAL, "progress_red", 28)
	var repay: HBoxContainer = HBoxContainer.new()
	repay.alignment = BoxContainer.ALIGNMENT_CENTER
	repay.add_theme_constant_override("separation", 12)
	v.add_child(repay)
	UiKit.label(repay, "Pay Vatti Velu:", 22, MeshKit.DARK)
	var first: Button = null
	for step: int in Balance.REPAY_STEPS:
		var b: Button = UiKit.button(repay, "Rs %d" % step, _repay.bind(step))
		b.custom_minimum_size = Vector2(130, 48)
		first = first if first else b
	var all: Button = UiKit.button(repay, "Pay all I can", _repay.bind(Balance.DEBT_TOTAL))
	all.custom_minimum_size = Vector2(190, 48)
	UiKit.label(v, "Upgrades help tomorrow, but every rupee spent is a rupee not repaid.", 17, Color(0.3, 0.22, 0.16))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	v.add_child(grid)
	for id: String in Balance.UPGRADES.keys():
		var parts: Array = UiKit.card_button(grid, _buy.bind(id), Vector2(420, 86))
		var row: HBoxContainer = parts[1]
		UiKit.badge(row, ICONS[id][0], Color(ICONS[id][1]), 18).custom_minimum_size = Vector2(64, 64)
		var col: VBoxContainer = VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)
		var name_l: Label = UiKit.label(col, Balance.UPGRADES[id].name, 22, MeshKit.DARK)
		var desc_l: Label = UiKit.label(col, Balance.UPGRADES[id].desc, 15, Color(0.3, 0.22, 0.16))
		var price: Label = UiKit.label(row, "", 22, Color("#2E7D4F"))
		price.custom_minimum_size = Vector2(110, 0)
		for l: Label in [name_l, desc_l, price]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cards[id] = {"button": parts[0], "price": price}
	var cont: Button = UiKit.button(v, ("See the ending  ▶" if GameState.day >= Balance.DAYS else "Close up for the night  ▶"), _continue)
	cont.custom_minimum_size = Vector2(0, 56)
	_shown_wallet = GameState.wallet
	_refresh()
	first.grab_focus()


func _process(_delta: float) -> void:
	if _shown_wallet != GameState.wallet:  # wallet ticks toward its new value
		_shown_wallet += clampi(GameState.wallet - _shown_wallet, -max(8, absi(GameState.wallet - _shown_wallet) / 6), max(8, absi(GameState.wallet - _shown_wallet) / 6))
		_wallet.text = "Wallet  Rs %d" % _shown_wallet


func _refresh() -> void:
	_wallet.text = "Wallet  Rs %d" % _shown_wallet
	_debt_text.text = "Repaid Rs %d of %d   ·   Rs %d to go" % [GameState.debt_repaid, Balance.DEBT_TOTAL, GameState.debt_left()]
	var tw: Tween = _debt_bar.create_tween()
	tw.tween_property(_debt_bar, "value", float(GameState.debt_repaid), 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for id: String in _cards:
		var c: Dictionary = _cards[id]
		var cost: int = Balance.UPGRADES[id].cost
		var owned: bool = GameState.has_upgrade(id)
		var b: Button = c.button
		var price: Label = c.price
		b.disabled = owned
		if owned:
			price.text = "OWNED"
			price.add_theme_color_override("font_color", Color("#2E7D4F"))
		else:
			price.text = "Rs %d" % cost
			price.add_theme_color_override("font_color", Color("#2E7D4F") if GameState.wallet >= cost else Color("#B3261E"))


func _repay(amount: int) -> void:
	var paid: int = GameState.repay(amount)
	if paid > 0:
		Audio.play_sfx("coin", 1.2)
		_debt_bar.pivot_offset = _debt_bar.size * 0.5
		Juice.pop_in(_debt_bar, 0.25)
	else:
		Audio.play_sfx("buzzer")
	_refresh()


func _buy(id: String) -> void:
	var b: Button = _cards[id].button
	if GameState.buy_upgrade(id):
		Audio.play_sfx("combo")
		b.pivot_offset = b.size * 0.5
		Juice.pop_in(b, 0.3)
	else:
		Audio.play_sfx("buzzer")
		var tw: Tween = b.create_tween()  # "can't afford" shake
		for k: int in 4:
			tw.tween_property(b, "position:x", b.position.x + (8 if k % 2 == 0 else -8), 0.04)
		tw.tween_property(b, "position:x", b.position.x, 0.04)
	_refresh()


func _continue() -> void:
	if GameState.day >= Balance.DAYS:
		GameState.resolve_ending()
		UiKit.go(self, "res://scenes/ending.tscn")
	else:
		UiKit.go(self, "res://scenes/midnight_kettle.tscn")
