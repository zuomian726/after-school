extends RefCounted

const Features = preload("res://game/kin_faces_features.gd")
const PORTRAIT = preload("res://game/kin_faces.gdshader")
const BODY = preload("res://game/kin_faces_body.gdshader")
const STAFF_PATH = "res://art/staff.png"
const FAMILY_PATH = "res://art/family.png"
const VIEW = "KinFacesFamily"
const CLOCK = &"kin_faces_clock"
const PROFILE = &"kin_faces_actor"
const STEPS = 24.0

# People.MOODS order. Resting near/far lids, moving light, warm cheeks.
const POSES = [
	Vector4(0,0,.12,0), Vector4(.08,.08,.46,.15), Vector4(.32,.30,0,0),
	Vector4(0,0,.94,.04), Vector4(.47,.43,.16,.40), Vector4(.48,.55,0,0),
	Vector4(.14,.25,.13,0), Vector4(.25,.40,.06,0), Vector4(.72,.68,0,0),
	Vector4(.06,.16,.38,.12), Vector4(.38,.22,.21,.28), Vector4(0,0,1,.19)
]

var app

func setup(owner):
	app = owner

# Same IDs and trim as household.staff_portrait. Existing photo() calls can
# alternatively use attach(view, line, mood) on the returned TextureRect.
func photo(parent: Node, index: int, span: Vector2, line: String = "", mood: int = -1) -> TextureRect:
	var id := clampi(index,0,15)
	var view: TextureRect = app.photo(parent,app.staff_portrait(id),span)
	if not view.has_meta(PROFILE) or not line.is_empty() or mood >= 0:
		attach(view,line,mood)
	return view

static func emotion(line: String, fallback: int = 0) -> int:
	return Features.feeling(line,fallback)

# Missing or out-of-range appearance data from a web/old save uses the
# enrollment palette defaults. Never keep a reference to a previous hero.
static func _look() -> Vector2i:
	var look = Book.hero.get("look",{})
	if not look is Dictionary: return Vector2i(0,1)
	var h = look.get("hair",0)
	var s = look.get("skin",1)
	if typeof(h) not in [TYPE_INT,TYPE_FLOAT] or h < 0 or h >= Book.db.hair.size(): h = 0
	if typeof(s) not in [TYPE_INT,TYPE_FLOAT] or s < 0 or s >= Book.db.skin.size(): s = 1
	return Vector2i(int(h),int(s))

static func _palette(mat: ShaderMaterial, look: Vector2i):
	mat.set_shader_parameter("tint_hair", Color(Book.db.hair[look.x]))
	mat.set_shader_parameter("tint_skin", Color(Book.db.skin[look.y]))

static func attach(view: TextureRect, line: String = "", mood: int = -1) -> TextureRect:
	# Safe to call from a shared photo helper. Non-staff atlases are untouched.
	var tile := view.texture as AtlasTexture
	if tile and tile.has_meta(&"npc_portrait_pose"):
		preload("res://game/npc_portrait.gd").attach(view,tile)
		return view
	if not tile or not tile.atlas or tile.atlas.resource_path != STAFF_PATH: return view
	var uv := tile.region.get_center() / tile.atlas.get_size()
	var id := floori(uv.x * 4.0) + floori(uv.y * 4.0) * 4
	if id < 0 or id >= 16: return view
	if view.get_meta(PROFILE,-1) != id:
		var mat := ShaderMaterial.new()
		mat.shader = PORTRAIT
		Features.bind_face(mat,id)
		view.material = mat
		view.set_meta(PROFILE,id)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		view.tree_exiting.connect(_stop.bind(view),CONNECT_ONE_SHOT)
	react(view,line,mood)
	return view

static func _stop(view: TextureRect):
	if view.has_meta(CLOCK):
		var old: Tween = view.get_meta(CLOCK)
		if old.is_valid(): old.kill()
		view.remove_meta(CLOCK)

static func react(view: TextureRect, line: String = "", mood: int = -1):
	var id: int = view.get_meta(PROFILE,-1)
	if id == -1: return
	_stop(view)
	var mat := view.material as ShaderMaterial
	if not mat or mat.shader != PORTRAIT: return
	var fallback := 1 if id in [12,13,14] and not line.is_empty() else 0
	var feeling := clampi(mood,0,11) if mood >= 0 else emotion(line,fallback)
	var duration := 0.0 if line.is_empty() else clampf(line.length() * (.095 if Book.locale == 0 else .046),1.05,4.85)
	if id >= 12 and id <= 14: _palette(mat,_look())
	mat.set_shader_parameter("mood", feeling)
	var clock := view.create_tween().set_loops()
	view.set_meta(CLOCK,clock)
	var state := {"previous":-1, "speaking":duration}
	var tick := _tick.bind(view,mat,id,feeling,state)
	tick.call(0.0)
	clock.tween_method(tick,0.0,120.0,120.0)

static func _blink(t: float, id: int, mood: int) -> float:
	var cycle := 3.12 + fposmod(id*1.13,1.56)
	var phase := fposmod(t + 0.42 + fposmod(id*.57,1.95),cycle)
	var distance := absf(phase-.14)
	if mood in [3,6,10] or (floori(t/cycle)+id)%4 == 2:
		distance = minf(distance,absf(phase-.44))
	return 1.0 - smoothstep(.044,.121,distance)

static func _tick(t: float, view: TextureRect, mat: ShaderMaterial, id: int, mood: int, state: Dictionary):
	var frame := floori(t * STEPS)
	if frame == state.previous: return
	if frame < state.previous: state.speaking = 0.0
	state.previous = frame
	if not view.is_visible_in_tree(): return
	var age := float(frame) / STEPS
	var pose: Vector4 = POSES[mood]
	var blink := _blink(age,id,mood)
	var near_lid := maxf(pose.x,blink)
	var far_lid := maxf(pose.y,blink)
	var beat := age * (1.8+id%5*.11) + id*.76
	var shift := sin(beat)*1.25
	var nod := 0.0
	var intro := 1.0 - smoothstep(.18,.78,age)
	var accent := .83+.17*sin(age*4.9+id)
	match mood:
		1,11:
			nod = -3.2 * absf(sin(age*6.2)) * intro
			if mood == 1 and age > .21 and age < .43:
				near_lid = 1.0
				far_lid = 1.0
		2,6:
			nod = 1.8 + .9 * sin(beat*.78)
			shift *= .45
		3: nod = -4.0 * sin(age*5.4) * intro
		4,7: shift += 1.45 * sin(beat*.83)
		5: shift = 1.55 * sin(age*23.0) * intro
		8:
			nod = 1.8 + 1.3*sin(beat*.7)
			var drowsy := smoothstep(.30,.78,sin(beat*.7))
			near_lid = maxf(near_lid,drowsy)
			far_lid = maxf(far_lid,drowsy)
		9:
			far_lid = maxf(far_lid,1.0-smoothstep(.09,.16,absf(age-.41)))
			nod = -1.6 * intro
		10:
			nod = 1.4
			shift *= 1.41
	var speech := 0.0
	if age < state.speaking:
		# Short rests separate groups of syllables. Idle portraits stay quiet.
		var syllable := floorf(age*10.0)
		speech = clampf(.42 + .39*sin(syllable*2.31) + .24*sin(syllable*.75),0.0,1.0)
		if fposmod(age,1.24) > 1.02: speech = 0
		nod += speech*.88
	var scale := clampf(view.custom_minimum_size.x/200.0,.48,1.2)
	var breath := sin(beat)*1.39
	mat.set_shader_parameter("expression",Vector4(near_lid,far_lid,speech,pose.z*accent))
	mat.set_shader_parameter("gesture",Vector4(roundf(shift*scale),roundf((nod+breath)*scale),fposmod(age*.76,1.0),pose.w*accent))

# Direct material for a Sprite2D / TextureRect that uses the family sheet.
static func family_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = BODY
	_palette(mat,_look())
	return mat

# World.make_family() can simply assign family_art = KinFaces.family_texture(self).
# Redraw only on palette changes and the edges of existing Life reactions.
# Keep the original 1536 × 1024 regions, including the sister's shorter crop.
static func family_texture(host: Node) -> Texture2D:
	var source: Texture2D = load(FAMILY_PATH)
	if not host.is_inside_tree(): return source
	var layer := host.get_node_or_null(VIEW) as SubViewport
	var look := _look()
	if not layer:
		layer = SubViewport.new()
		layer.name = VIEW
		layer.size = Vector2i(source.get_size())
		layer.disable_3d = true
		layer.transparent_bg = true
		layer.render_target_update_mode = SubViewport.UPDATE_DISABLED
		layer.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		host.add_child(layer)
		var sprites := TextureRect.new()
		sprites.texture = source
		sprites.size = source.get_size()
		sprites.material = family_material()
		sprites.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(sprites)
		if host is CanvasItem and host.has_method("relatives"):
			var sync := _sync_body.bind(host)
			if not host.draw.is_connected(sync): host.draw.connect(sync)
	if layer.get_meta(&"look",Vector2i(-1,-1)) != look:
		_palette(layer.get_child(0).material,look)
		layer.set_meta(&"look",look)
		layer.render_target_update_mode = SubViewport.UPDATE_ONCE
	return layer.get_texture()

# The host owns this signal and the viewport. There is no second actor clock.
# Store one of the 12 mood IDs per actor, adding 12 during a blink.
static func _sync_body(host: CanvasItem):
	if Book.area != 23 or not Book.inside or not Book.hero.house.floor: return
	var layer := host.get_node_or_null(VIEW) as SubViewport
	if not layer: return
	var people: Dictionary = host.life.actors
	var state := Vector3i.ZERO
	for i in 3:
		if not people.has(85+i): continue
		var person: Dictionary = people[85+i]
		var mood := clampi(person.mood,0,11) if person.sign else 0
		state[i] = mood + (12 if person.blink else 0)
	if state == layer.get_meta(&"faces",Vector3i.ZERO): return
	layer.set_meta(&"faces",state)
	layer.get_child(0).material.set_shader_parameter("faces",state)
	layer.render_target_update_mode = SubViewport.UPDATE_ONCE
