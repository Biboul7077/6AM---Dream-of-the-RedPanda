extends Node
## Tout est enregistré dans %APPDATA%\Godot\app_userdata\Dream of a Red Panda v0.4.3\

signal bindings_changed

const SAVE_PATH := "user://settings.cfg"
const SECTION := "controls"
const SECTION_AUDIO := "audio"
const SECTION_GRAPHICS := "graphics"
const SECTION_GENERAL := "general"

const AUDIO_BUSES: Array[String] = ["Master", "SFX", "Music"]
const LANGUAGES: Array[String] = ["english", "french", "spanish", "german"]

var _save_queued := false
var _language := "english"

const REBINDABLE_ACTIONS: Array[String] = [
	"KeyLeft", "KeyUp", "KeyRight", "KeyDown",
	"keyAttack", "KeyDodge",
	"keySpell1", "keySpell2", "keySpell3",
	"keyInteract",
]


func _ready() -> void:
	load_bindings()
	_load_audio()
	_load_graphics()
	_load_general()


# --- Son -------------------------------------------------------------

func get_volume(bus_name: String) -> float:
	var id := AudioServer.get_bus_index(bus_name)
	return AudioServer.get_bus_volume_linear(id) if id != -1 else 1.0


func set_volume(bus_name: String, value: float) -> void:
	var id := AudioServer.get_bus_index(bus_name)
	if id == -1:
		return
	AudioServer.set_bus_volume_linear(id, value)
	_queue_save()


func _load_audio() -> void:
	var cfg := _load_cfg()
	for bus_name in AUDIO_BUSES:
		var id := AudioServer.get_bus_index(bus_name)
		if id != -1 and cfg.has_section_key(SECTION_AUDIO, bus_name):
			AudioServer.set_bus_volume_linear(id, clampf(cfg.get_value(SECTION_AUDIO, bus_name), 0.0, 1.0))


# --- Graphismes ------------------------------------------------------

func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	)
	_queue_save()


func _load_graphics() -> void:
	var cfg := _load_cfg()
	if cfg.has_section_key(SECTION_GRAPHICS, "fullscreen"):
		set_fullscreen(cfg.get_value(SECTION_GRAPHICS, "fullscreen"))


# --- Langue ----------------------------------------------------------

func get_language() -> String:
	return _language


func set_language(locale: String) -> void:
	_language = locale
	TranslationServer.set_locale(locale)
	_queue_save()


func _load_general() -> void:
	var cfg := _load_cfg()
	var locale: String = cfg.get_value(SECTION_GENERAL, "language", "english")
	if !(locale in LANGUAGES):
		locale = "english"
	_language = locale
	TranslationServer.set_locale(locale)


# --- Sauvegarde ------------------------------------------------------

func _load_cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH) # si le fichier n'existe pas encore, cfg reste vide
	return cfg


func _queue_save() -> void:
	if _save_queued:
		return
	_save_queued = true
	await get_tree().create_timer(0.5, true, false, true).timeout
	_save_queued = false
	save_settings()


func save_settings() -> void:
	var cfg := _load_cfg()
	for bus_name in AUDIO_BUSES:
		var id := AudioServer.get_bus_index(bus_name)
		if id != -1:
			cfg.set_value(SECTION_AUDIO, bus_name, AudioServer.get_bus_volume_linear(id))
	cfg.set_value(SECTION_GRAPHICS, "fullscreen", is_fullscreen())
	cfg.set_value(SECTION_GENERAL, "language", get_language())
	cfg.save(SAVE_PATH)


# --- Contrôles -------------------------------------------------------

func assign(action: String, index: int, new_event: InputEvent) -> int:
	var events := InputMap.action_get_events(action)
	var old_event: InputEvent = events[index] if index < events.size() else null

	for other in REBINDABLE_ACTIONS:
		if other == action:
			continue
		for e in InputMap.action_get_events(other):
			if e.is_match(new_event, true):
				InputMap.action_erase_event(other, e)
				if old_event != null:
					InputMap.action_add_event(other, old_event)

	if old_event != null:
		InputMap.action_erase_event(action, old_event)
	InputMap.action_add_event(action, new_event)

	save_bindings()
	bindings_changed.emit()
	return InputMap.action_get_events(action).size() - 1


func reset_to_defaults() -> void:
	InputMap.load_from_project_settings()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if cfg.has_section(SECTION):
		cfg.erase_section(SECTION)
	cfg.save(SAVE_PATH)
	bindings_changed.emit()


func save_bindings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	for action in REBINDABLE_ACTIONS:
		if !InputMap.has_action(action):
			continue
		var serialized: Array = []
		for e in InputMap.action_get_events(action):
			var data := _event_to_dict(e)
			if !data.is_empty():
				serialized.append(data)
		cfg.set_value(SECTION, action, serialized)
	cfg.save(SAVE_PATH)


func load_bindings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK or !cfg.has_section(SECTION):
		return
	for action in REBINDABLE_ACTIONS:
		if !InputMap.has_action(action) or !cfg.has_section_key(SECTION, action):
			continue
		InputMap.action_erase_events(action)
		for data in cfg.get_value(SECTION, action, []):
			var e := _dict_to_event(data)
			if e != null:
				InputMap.action_add_event(action, e)
	bindings_changed.emit()


func _event_to_dict(e: InputEvent) -> Dictionary:
	if e is InputEventKey:
		var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		return {"type": "key", "code": code}
	if e is InputEventMouseButton:
		return {"type": "mouse", "button": e.button_index}
	if e is InputEventJoypadButton:
		return {"type": "joy", "button": e.button_index}
	return {}


func _dict_to_event(data: Dictionary) -> InputEvent:
	match data.get("type", ""):
		"key":
			var k := InputEventKey.new()
			k.physical_keycode = data["code"]
			return k
		"mouse":
			var m := InputEventMouseButton.new()
			m.button_index = data["button"]
			return m
		"joy":
			var j := InputEventJoypadButton.new()
			j.button_index = data["button"]
			return j
	return null
