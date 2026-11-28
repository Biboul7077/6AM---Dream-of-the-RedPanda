class_name RebindButton
extends Button

@export var action: String
@export var action_event_index: int = 0

const CONTROLLER_LABELS: Dictionary = {
	JoyButton.JOY_BUTTON_A: "A",
	JoyButton.JOY_BUTTON_B: "B",
	JoyButton.JOY_BUTTON_X: "X",
	JoyButton.JOY_BUTTON_Y: "Y",
	JoyButton.JOY_BUTTON_LEFT_SHOULDER: "LB",
	JoyButton.JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JoyButton.JOY_BUTTON_LEFT_STICK: "L3",
	JoyButton.JOY_BUTTON_RIGHT_STICK: "R3",
	JoyButton.JOY_BUTTON_DPAD_UP: "↑",
	JoyButton.JOY_BUTTON_DPAD_DOWN: "↓",
	JoyButton.JOY_BUTTON_DPAD_LEFT: "←",
	JoyButton.JOY_BUTTON_DPAD_RIGHT: "→",
	JoyButton.JOY_BUTTON_START: "Start",
	JoyButton.JOY_BUTTON_BACK: "Select",
	JoyButton.JOY_BUTTON_GUIDE: "Guide"
}

const MOUSE_LABELS: Dictionary = {
	MOUSE_BUTTON_LEFT: "mouse_left",
	MOUSE_BUTTON_RIGHT: "mouse_right",
	MOUSE_BUTTON_MIDDLE: "mouse_middle"
}


func _ready() -> void:
	SettingsManager.bindings_changed.connect(refresh_text)
	refresh_text()


## Attend la prochaine touche / clic / bouton manette quand le bouton est enfoncé.
## Échap annule. Passe par _input pour pouvoir capter aussi les clics souris.
func _input(event: InputEvent) -> void:
	if !button_pressed or !InputMap.has_action(action):
		return

	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_stop_listening()
		return

	var new_event := _to_bindable_event(event)
	if new_event == null:
		return

	get_viewport().set_input_as_handled()
	action_event_index = SettingsManager.assign(action, action_event_index, new_event)
	_stop_listening()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and !button_pressed:
		refresh_text()


func _toggled(toggled_on: bool) -> void:
	if toggled_on:
		text = tr("control_awaiting")
	else:
		refresh_text()


func refresh_text() -> void:
	if !action or !InputMap.has_action(action):
		return

	var events := InputMap.action_get_events(action)
	if action_event_index >= events.size():
		text = tr("control_unassigned")
		return

	var input := events[action_event_index]
	if input is InputEventJoypadButton:
		if CONTROLLER_LABELS.has(input.button_index):
			text = CONTROLLER_LABELS[input.button_index]
		else:
			text = tr("controller_button_other") % input.button_index
	elif input is InputEventMouseButton:
		if MOUSE_LABELS.has(input.button_index):
			text = tr(MOUSE_LABELS[input.button_index])
		else:
			text = tr("mouse_other") % input.button_index
	elif input is InputEventKey:
		var keycode: Key = input.keycode
		if input.physical_keycode != 0:
			# Affiche la touche selon la disposition du clavier (AZERTY, QWERTY...)
			keycode = DisplayServer.keyboard_get_keycode_from_physical(input.physical_keycode)
		text = OS.get_keycode_string(keycode)


func _stop_listening() -> void:
	button_pressed = false # déclenche _toggled(false) -> refresh_text()
	release_focus()


## Retourne un event "propre" à enregistrer, ou null si l'event ne nous intéresse pas.
func _to_bindable_event(event: InputEvent) -> InputEvent:
	if event is InputEventKey and event.pressed and !event.echo:
		var k := InputEventKey.new()
		k.physical_keycode = event.physical_keycode
		return k
	if event is InputEventMouseButton and event.pressed:
		var m := InputEventMouseButton.new()
		m.button_index = event.button_index
		return m
	if event is InputEventJoypadButton and event.pressed:
		var j := InputEventJoypadButton.new()
		j.button_index = event.button_index
		return j
	return null
