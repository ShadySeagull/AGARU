extends Control

@onready var action_label: Label = $Keybind/Rebind_Label
@onready var rebind_button: Button = $Keybind/Rebind_Button

var action_name: String = ""
var listening: bool = false

func _ready() -> void:
	rebind_button.pressed.connect(_on_rebind_button_pressed)

func setup(p_action_name: String) -> void:
	action_name = p_action_name
	action_label.text = action_name.capitalize()
	_update_button_text()

func _on_rebind_button_pressed() -> void:
	listening = true
	rebind_button.text = "Press a key..."

func _input(event: InputEvent) -> void:
	if not listening:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		InputMap.action_erase_events(action_name)
		InputMap.action_add_event(action_name, event)
		listening = false
		_update_button_text()
		get_viewport().set_input_as_handled()

func _update_button_text() -> void:
	var events = InputMap.action_get_events(action_name)
	if events.size() > 0 and events[0] is InputEventKey:
		rebind_button.text = OS.get_keycode_string(events[0].physical_keycode)
	else:
		rebind_button.text = "Unbound"
