extends RefCounted

const Faces = preload("res://game/kin_faces.gd")
const TURN = preload("res://game/kin_turn.gdshader")
const SIDE = ^"KinTurnSide"
const BACK = ^"KinTurnBack"

var _side: Texture2D
var _back: Texture2D

func setup(world: Node, side_texture: Texture2D, back_texture: Texture2D) -> void:
	var look := Faces._look()
	_side = _prepare(world, SIDE, side_texture, look)
	_back = _prepare(world, BACK, back_texture, look)

func atlas(back: bool) -> Texture2D:
	return _back if back else _side

# Keep the original sheet dimensions and pivot coordinates. The world owns
# both layers, so returning home can reuse them without a per-frame callback.
static func _prepare(world: Node, path: NodePath, source: Texture2D, look: Vector2i) -> Texture2D:
	if not source or not is_instance_valid(world) or not world.is_inside_tree():
		return source
	var layer := world.get_node_or_null(path) as SubViewport
	if not layer:
		layer = SubViewport.new()
		layer.name = path.get_name(0)
		layer.disable_3d = true
		layer.gui_disable_input = true
		layer.transparent_bg = true
		layer.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		layer.render_target_update_mode = SubViewport.UPDATE_DISABLED
		world.add_child(layer)
		var sprite := Sprite2D.new()
		sprite.centered = false
		var dye := ShaderMaterial.new()
		dye.shader = TURN
		dye.set_shader_parameter(&"back_view", path == BACK)
		sprite.material = dye
		layer.add_child(sprite)

	var sheet := layer.get_child(0) as Sprite2D
	var span := Vector2i(source.get_size())
	if sheet.texture != source or layer.size != span or layer.get_meta(&"look", Vector2i(-1,-1)) != look:
		layer.size = span
		sheet.texture = source
		Faces._palette(sheet.material, look)
		layer.set_meta(&"look", look)
		layer.render_target_update_mode = SubViewport.UPDATE_ONCE
	return layer.get_texture()
