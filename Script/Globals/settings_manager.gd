extends Node
## Gère la sauvegarde / chargement / réinitialisation des touches personnalisées.
## Autoload : SettingsManager

signal bindings_changed

const SAVE_PATH := "user://settings.cfg"
const SECTION := "controls"

## Actions affichées dans l'onglet Contrôles (Échap reste réservé : pause / sortie).
const REBINDABLE_ACTIONS: Array[String] = [
	"KeyLeft", "KeyUp", "KeyRight", "KeyDown",
	"keyAttack", "KeyDodge",
	"keySpell1", "keySpell2", "keySpell3",
	"keyInteract",
]


func _ready() -> void:
	load_bindings()


## Remplace l'event `index` de `action` par `new_event`.
## Si une autre action utilisait déjà cette touche, les deux touches sont échangées.
## Retourne l'index du nouvel event dans l'action.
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
	cfg.load(SAVE_PATH) # conserve les autres sections (son, graphismes...)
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
