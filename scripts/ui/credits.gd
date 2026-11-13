extends Control
## Credits roll.


func _ready() -> void:
	var v: VBoxContainer = UiKit.screen(self, MeshKit.NIGHT)
	for line: String in TextBank.CREDITS:
		UiKit.label(v, line, 24)
	var b: Button = UiKit.button(v, TextBank.UI.back, func() -> void: UiKit.go(self, "res://scenes/main_menu.tscn"))
	b.grab_focus()
