> Addon made by nepoun - find more at https://nepoun.itch.io

# Camera Manager for Godot 4
Smooth camera transitions between named Camera3D instances. Drop in the plugin, register your cameras, call `go_to_camera()`.

---

## Installation
1. Copy the `addons/camera_manager` folder into your project
2. Go to **Project > Project Settings > Plugins** and enable Camera Manager
3. The `CameraManager` autoload is now available globally

---

## Scene setup
Your scene needs at least three Camera3D nodes:

- One **main camera** - the starting camera
- One **transition camera** - used internally during animations, position doesn't matter
- One or more **named cameras** - the destinations you'll transition to

```
Node3D
  CamMain        (Camera3D)
  TransitionCam  (Camera3D)
  CamA           (Camera3D)
  CamB           (Camera3D)
```

---

## Registering cameras
Call these in `_ready()` before any transitions:

```gdscript
func _ready() -> void:
    CameraManager.add_main_camera($CamMain)
    CameraManager.add_transition_camera($TransitionCam)
    CameraManager.add_camera($CamA, "CamA")
    CameraManager.add_camera($CamB, "CamB")
```

The main camera is automatically registered under two names: `"MAIN"` and the name of the Camera3D node itself. Both work with `go_to_camera()`.

---

## Transitioning
```gdscript
CameraManager.go_to_camera("CamA")
CameraManager.reset_camera()
```

`reset_camera()` returns to the main camera.

---

## Per-camera callbacks
Each camera accepts an optional `on_enter` and `on_exit` Callable, called when a transition finishes entering or starts exiting that camera.

```gdscript
CameraManager.add_camera($CamA, "CamA", _on_enter_a, _on_exit_a)

func _on_enter_a() -> void:
    # runs when CamA becomes active
    pass

func _on_exit_a() -> void:
    # runs when CamA starts transitioning away
    pass
```

Works for the main camera too:

```gdscript
CameraManager.add_main_camera($CamMain, _on_enter_main, _on_exit_main)
```

---

## Signals
For reacting globally to any transition:

```gdscript
CameraManager.transition_started.connect(func(from, to): print(from, " -> ", to))
CameraManager.transition_finished.connect(func(cam_name): print("arrived at ", cam_name))
```

---

## Inspector options

| Property | Default | Description |
|---|---|---|
| `default_fov` | 75.0 | FOV applied to all registered cameras |
| `transition_duration` | 0.25 | Duration in seconds of each transition |

---

## Reference

```gdscript
CameraManager.add_main_camera(target: Camera3D, on_enter: Callable, on_exit: Callable)
CameraManager.add_transition_camera(target: Camera3D)
CameraManager.add_camera(target: Camera3D, cam_name: String, on_enter: Callable, on_exit: Callable)
CameraManager.go_to_camera(cam_name: String)
CameraManager.reset_camera()
CameraManager.remove_cam_instance(cam_name: String)
CameraManager.recreate_cam_instance(cam_name: String, camera: Camera3D, on_enter: Callable, on_exit: Callable)
```