extends HSlider

@export var audio_bus_name: String = ""


func _ready() -> void:
	# Affiche le volume actuel (chargé depuis la sauvegarde) sans redéclencher value_changed
	set_value_no_signal(SettingsManager.get_volume(audio_bus_name))


func _on_value_changed(_value: float) -> void:
	SettingsManager.set_volume(audio_bus_name, _value)
