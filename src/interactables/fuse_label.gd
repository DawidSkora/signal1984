class_name FuseLabel
extends Label3D
## Shows the parent fuse's rating (meta `fuse_rating`), so a fuse instance only needs
## its metadata set and the printed label can never disagree with the real rating.


func _ready() -> void:
	var fuse: Node = get_parent()
	if fuse != null and fuse.has_meta(&"fuse_rating"):
		text = String(fuse.get_meta(&"fuse_rating"))
