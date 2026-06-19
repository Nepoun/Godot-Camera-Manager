@tool
extends EditorPlugin

func _enable_plugin() -> void:
	add_autoload_singleton("CameraManager", "res://addons/camera_manager/camera_manager.gd")

func _disable_plugin() -> void:
	remove_autoload_singleton("CameraManager")