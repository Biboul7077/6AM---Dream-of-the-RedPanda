extends OptionButton


func _ready() -> void:
	var index := SettingsManager.LANGUAGES.find(SettingsManager.get_language())
	if index != -1:
		select(index)


func _on_item_selected(index: int) -> void:
	SettingsManager.set_language(SettingsManager.LANGUAGES[index])
