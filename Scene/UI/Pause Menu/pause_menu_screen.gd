extends CanvasLayer

@onready var game_menu_settings: OptionMenu = $GameMenuSettings
@onready var margin_container: MarginContainer = $MarginContainer


func _ready() -> void:
	visible = false

func _input(event: InputEvent):
	if SceneManager.is_loading:
		return
	
	if Input.is_action_just_pressed("keyExit") && TimeManager.is_stopped_except(&"shop"):
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible = true
			get_tree().paused = true
			game_menu_settings.visible = false
			margin_container.visible = true


func _on_resume_button_pressed() -> void:
	visible = false
	get_tree().paused = false


func _on_option_button_pressed() -> void:
	game_menu_settings.visible = true
	margin_container.visible = false


func _on_game_menu_settings_exit_options_menu() -> void:
	game_menu_settings.visible = false
	margin_container.visible = true


func _on_main_menu_button_pressed() -> void:
	visible = false
	get_tree().paused = false
	TimeManager.set_initial_time()
	SkillManager.cooldown_reset()
	GameManager.show_game_menu_screen(DataTypes.Victory.GAVEUP)
	InventoryManager.reset_collectable()
