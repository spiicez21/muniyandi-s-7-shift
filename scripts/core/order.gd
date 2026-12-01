class_name Order
extends RefCounted
## { drink, sweetness, snack?, patience } plus mutator extras.

const DRINKS: Array[String] = ["chai", "kaapi", "cutting", "double"]
const SNACKS: Array[String] = ["vadai", "bonda", "bun"]
const DRINK_COLORS: Dictionary = {
	"chai": Color("#C68642"), "kaapi": Color("#5A3A22"), "cutting": Color("#E0B07A"), "double": Color("#8B4A1E"),
}

var drink: String = "chai"
var sweetness: int = 2  # sugar taps 1..3
var snack: String = ""
var patience: float = 20.0
var fill: int = 0  # Bit Shift target, 0 = unused
var pay_mult: float = 1.0
var tip_mult: float = 1.0
var label_override: String = ""


static func random(day: int, ctype: String) -> Order:
	var o: Order = Order.new()
	o.drink = DRINKS[randi() % DRINKS.size()]
	if ctype == "auto":
		o.drink = "cutting"
	elif ctype == "auntie":
		o.drink = "kaapi"
	o.sweetness = randi_range(1, Balance.MAX_SUGAR)
	if day >= Balance.SNACK_FROM_DAY and randf() < Balance.SNACK_CHANCE:
		o.snack = SNACKS[randi() % SNACKS.size()]
	return o


func price() -> int:
	var p: int = Balance.DRINK_PRICES[drink]
	if snack != "":
		p += Balance.SNACK_PRICES[snack]
	return p


## One compact line. Only the front customer shows the full order (less screen clutter).
func text(full: bool = true) -> String:
	var d: String = (label_override if label_override != "" else drink).capitalize()
	if fill > 0:
		d += " %d kudu" % fill
	if not full:
		return d
	var parts: PackedStringArray = [d, "Sugar %d" % sweetness]
	if snack != "":
		parts.append("+" + snack.capitalize())
	return "  |  ".join(parts)


func color() -> Color:
	return DRINK_COLORS.get(drink, Color.WHITE)
