extends Node

var camera_names: Array = ["CamA", "CamB", "CamC", "CamD"]
var current_index: int = 0

func _ready() -> void:
	CameraManager.add_main_camera($CamA, _on_enter_a, _on_exit_a)
	CameraManager.add_transition_camera($TransitionCam)
	CameraManager.add_camera($CamB, "CamB", _on_enter_b, _on_exit_b)
	CameraManager.add_camera($CamC, "CamC", _on_enter_c, _on_exit_c)
	CameraManager.add_camera($CamD, "CamD")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		var from = camera_names[current_index]
		current_index = (current_index + 1) % camera_names.size()
		var to = camera_names[current_index]
		CameraManager.go_to_camera(to)
	if event.is_action_pressed("ui_left"):
		var from = camera_names[current_index]
		current_index = (current_index - 1 + camera_names.size()) % camera_names.size()
		var to = camera_names[current_index]
		CameraManager.go_to_camera(to)

func _on_enter_a() -> void:
	print("entered CamA")

func _on_exit_a() -> void:
	print("exited CamA")

func _on_enter_b() -> void:
	print("entered CamB")

func _on_exit_b() -> void:
	print("exited CamB")

func _on_enter_c() -> void:
	print("entered CamC")

func _on_exit_c() -> void:
	print("exited CamC")