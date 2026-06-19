class_name CameraInstanceCM
extends RefCounted

var _name: String
var _camera: Camera3D
var _on_enter: Callable
var _on_exit: Callable

static func create(name: String, camera: Camera3D, on_enter: Callable = Callable(), on_exit: Callable = Callable()) -> CameraInstanceCM:
	var instance = CameraInstanceCM.new()
	instance._name = name
	instance._camera = camera
	instance._on_enter = on_enter
	instance._on_exit = on_exit
	return instance

func activate() -> void:
	if !_camera:
		push_warning("CameraInstanceCM: no camera found")
		return
	if _on_enter.is_valid():
		_on_enter.call()

func prepare_exit() -> void:
	if _on_exit.is_valid():
		_on_exit.call()