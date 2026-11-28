extends Button


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	pressed.connect(SettingsManager.reset_to_defaults)
