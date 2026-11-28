extends OptionButton

var languages: Array = ["english","french","spanish","german"]


func _on_item_selected(index: int) -> void:
	TranslationServer.set_locale(languages[index])
