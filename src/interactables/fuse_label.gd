class_name FuseLabel
extends Label3D
## Shows the parent fuse's rating (meta `fuse_rating`) and its state (meta `fuse_blown`):
## a blown fuse gets the charred material and a red label. Driven by metadata because
## per-instance overrides of inherited child nodes do not apply at runtime.

const GOOD_LABEL_COLOR: Color = Color(1, 0.85, 0.3, 1)
const BLOWN_LABEL_COLOR: Color = Color(1, 0.25, 0.2, 1)

@export var mesh: MeshInstance3D
@export var good_material: Material
@export var blown_material: Material


func _ready() -> void:
	refresh_fuse_visual()


## Re-reads the parent's metadata. FuseBox calls it (propagate_call) after changing meta.
func refresh_fuse_visual() -> void:
	var fuse: Node = get_parent()
	if fuse == null:
		return
	var blown: bool = bool(fuse.get_meta(&"fuse_blown", false))
	if fuse.has_meta(&"fuse_rating"):
		text = String(fuse.get_meta(&"fuse_rating"))
		if blown:
			text += " X"
	modulate = BLOWN_LABEL_COLOR if blown else GOOD_LABEL_COLOR
	if mesh != null:
		mesh.material_override = blown_material if blown else good_material
