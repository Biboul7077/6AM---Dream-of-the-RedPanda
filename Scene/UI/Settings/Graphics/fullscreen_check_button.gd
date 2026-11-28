extends CheckButton


func _ready() -> void:
	set_pressed_no_signal(SettingsManager.is_fullscreen())


func _on_toggled(toggled_on: bool) -> void:
	SettingsManager.set_fullscreen(toggled_on)
