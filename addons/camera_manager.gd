# camera_manager.gd
extends Node

signal transition_started(from: String, to: String)
signal transition_finished(camera_name: String)

## Duration in seconds of the transition between cameras.
@export var transition_duration: float = 0.25
## Default FOV applied to all registered cameras.
@export var default_fov: float = 75.0

var main_camera: CameraInstanceCM
var active_camera: CameraInstanceCM
var transition_camera: CameraInstanceCM
var cameras: Array = []
var transition_tween: Tween
var is_transitioning: bool = false

func _setup_camera(cam: Camera3D) -> void:
	cam.fov = default_fov

func add_main_camera(target: Camera3D, on_enter: Callable = Callable(), on_exit: Callable = Callable()) -> void:
	main_camera = CameraInstanceCM.create("MAIN", target, on_enter, on_exit)
	active_camera = main_camera
	cameras.append(main_camera)
	_setup_camera(target)
	var named = CameraInstanceCM.create(target.name, target, on_enter, on_exit)
	cameras.append(named)

func add_transition_camera(target: Camera3D) -> void:
	transition_camera = CameraInstanceCM.create("TRANSITION", target)
	cameras.append(transition_camera)
	_setup_camera(target)

func add_camera(target: Camera3D, cam_name: String = "", on_enter: Callable = Callable(), on_exit: Callable = Callable()) -> void:
	var instance = CameraInstanceCM.create(cam_name, target, on_enter, on_exit)
	cameras.append(instance)
	_setup_camera(target)

func name_camera(cam_name: String) -> void:
	var target_cam = get_cam_instance(cam_name)
	if target_cam:
		target_cam._name = cam_name

func _process(_delta: float) -> void:
	if is_transitioning:
		return
	if transition_camera and active_camera:
		transition_camera._camera.global_transform = active_camera._camera.global_transform
		transition_camera._camera.fov = active_camera._camera.fov

func change_camera(cam_name: String) -> void:
	if is_transitioning:
		return
	is_transitioning = true

	var _transition_camera = transition_camera._camera
	var _desired_camera_instance = get_cam_instance(cam_name)
	var _desired_camera = _desired_camera_instance._camera
	print("change_camera called | target: %s | found: %s" % [cam_name, _desired_camera_instance._name if _desired_camera_instance else "NULL"])

	assert(_desired_camera, "CameraManager failed to find %s" % cam_name)

	emit_signal("transition_started", active_camera._name if active_camera else "", cam_name)

	_transition_camera.make_current()

	if active_camera:
		active_camera.prepare_exit()

	if transition_tween:
		transition_tween.kill()

	var captured_instance : CameraInstanceCM = _desired_camera_instance
	var captured_camera : Camera3D = _desired_camera
	var captured_name := cam_name

	transition_tween = create_tween()
	transition_tween.tween_property(_transition_camera, "global_transform", captured_camera.global_transform, transition_duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	transition_tween.parallel().tween_property(_transition_camera, "fov", captured_camera.fov, transition_duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

	transition_tween.finished.connect(func():
		captured_camera.global_transform = _transition_camera.global_transform
		captured_instance.activate()
		captured_camera.make_current()
		active_camera = captured_instance
		is_transitioning = false
		emit_signal("transition_finished", captured_name)
	)

func go_to_camera(cam_name: String) -> void:
	if !get_cam_instance(cam_name):
		push_warning("CameraManager: no camera named '%s'" % cam_name)
		return
	change_camera(cam_name)

func reset_camera() -> void:
	change_camera("MAIN")

func get_cam_instance(instance_name: String) -> CameraInstanceCM:
	for cam in cameras:
		if cam._name == instance_name:
			return cam
	push_warning("CameraManager: instance '%s' not found" % instance_name)
	return null

func remove_cam_instance(instance_name: String) -> void:
	for cam in cameras:
		if cam._name == instance_name:
			if main_camera._name == instance_name:
				reset_camera()
			cameras.erase(cam)
			return
	push_warning("CameraManager: tried to remove '%s' but it doesn't exist" % instance_name)

func recreate_cam_instance(instance_name: String, camera: Camera3D, on_enter: Callable = Callable(), on_exit: Callable = Callable()) -> CameraInstanceCM:
	remove_cam_instance(instance_name)
	var new_instance = CameraInstanceCM.create(instance_name, camera, on_enter, on_exit)
	cameras.append(new_instance)
	return new_instance
