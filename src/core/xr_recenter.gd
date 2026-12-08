class_name XRRecenter
extends Node
## Player component: puts the headset at the XROrigin3D spawn point.
##
## The play space origin (Stage = guardian centre) can be metres away from where
## the player stands, which would place the body outside the room. On the first
## OpenXR session focus and on every system recenter, this re-centres the
## tracking space on the HMD and restores the spawn transform of the origin, so
## the player always starts where the scene puts them. Attach as a child of the player XROrigin3D.

const INTERFACE_NAME: StringName = &"OpenXR"

## The XROrigin3D to restore. Defaults to the parent node.
@export var origin: Node3D
## The XRToolsPlayerBody (CharacterBody3D) whose velocity is cleared on recenter.
@export var player_body: Node3D

var _spawn: Transform3D
var _centred_once: bool = false


func _ready() -> void:
	if origin == null:
		origin = get_parent() as Node3D
	if origin == null:
		push_warning("XRRecenter: no origin node")
		return
	_spawn = origin.global_transform
	var xr: XRInterface = XRServer.find_interface(INTERFACE_NAME)
	if xr == null:
		return
	if xr.has_signal(&"session_focussed"):
		xr.connect(&"session_focussed", _on_session_focussed)
	if xr.has_signal(&"pose_recentered"):
		xr.connect(&"pose_recentered", _on_recenter_requested)


## Re-centres tracking on the HMD and moves the origin back to its spawn point.
func recenter() -> void:
	XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, true)
	if origin != null:
		origin.global_transform = _spawn
	var body: CharacterBody3D = player_body as CharacterBody3D
	if body != null:
		body.velocity = Vector3.ZERO


func _on_session_focussed() -> void:
	# Only the first focus: later ones (system menu, headset off/on) keep position.
	if _centred_once:
		return
	_centred_once = true
	recenter()


func _on_recenter_requested() -> void:
	recenter()
