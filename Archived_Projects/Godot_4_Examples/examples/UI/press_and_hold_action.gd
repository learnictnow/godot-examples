extends Control

signal action_completed

@export var input_action: StringName = &"ui_accept"
@export_range(0.1, 60.0, 0.1) var hold_duration_seconds: float = 2.0
@export var status_label: Label
@export var progress_bar: ProgressBar

var held_seconds: float = 0.0
var _completed: bool = false


func _ready() -> void:
	if not InputMap.has_action(input_action):
		push_error("Input action '%s' is not defined in the Input Map." % input_action)
		set_process(false)
		return

	if progress_bar:
		progress_bar.max_value = hold_duration_seconds

	_update_display()


func _process(delta: float) -> void:
	if Input.is_action_pressed(input_action):
		if _completed:
			return

		held_seconds = minf(held_seconds + delta, hold_duration_seconds)
		_update_display()

		if held_seconds >= hold_duration_seconds:
			_completed = true
			if status_label:
				status_label.text = "Complete! Held for %.1f seconds" % held_seconds
			action_completed.emit()
	else:
		held_seconds = 0.0
		_completed = false
		_update_display()


func _update_display() -> void:
	if status_label:
		status_label.text = "Held for %.1f / %.1f seconds" % [held_seconds, hold_duration_seconds]

	if progress_bar:
		progress_bar.value = held_seconds