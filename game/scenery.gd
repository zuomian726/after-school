extends RefCounted

# World: var scenery = preload("res://game/scenery.gd").new()
# In World._draw(), REPLACE draw_texture_rect_region(backdrop,...) with
# scenery.draw(self), before draw_house() and the actors. UI.fade() calls
# before_change(world) after load_area(), before the first new frame.
const Palette = preload("res://game/scenery_palette.gd")
const Details = preload("res://game/scenery_details.gd")
const SIZE = Vector2(1280,720)
const SHEETS = ["campus","streets","places","rooms","attic","kitchen","classroom"]
const Passages=preload("res://game/passages.gd")
const DOOR_LIGHT = preload("res://game/door_light.gdshader")

var details = Details.new()
var active:Sprite2D
var retiring:Sprite2D
var shader:Shader
var transition:Tween
var area := -1
var room := -1
var sheet := -1
var section := -1
var day := -1
var air := false
var terrain := Vector4.ZERO
var climate := Vector4.ZERO
var weather := -1
var season := -1
var owner_id:Dictionary

static func frame(world) -> Rect2:
	return world.source

static func arrival_light(host:Control,foot:Vector2):
	var previous=host.get_node_or_null("DoorTransition")
	if previous:
		host.remove_child(previous)
		previous.queue_free()
	var veil=ColorRect.new()
	veil.size=SIZE
	# A touch may also emit a mouse click. The second half of the
	# same gesture must not activate a travel sign behind the door.
	veil.mouse_filter=Control.MOUSE_FILTER_STOP
	veil.name="DoorTransition"
	veil.z_index=8
	veil.material=ShaderMaterial.new()
	veil.material.shader=DOOR_LIGHT
	veil.material.set_shader_parameter("opening",0.0)
	veil.material.set_shader_parameter("foot",(foot-Vector2(0,55))/SIZE)
	host.add_child(veil)
	var opening=veil.create_tween()
	opening.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	opening.tween_property(veil.material,"shader_parameter/opening",1.0,.30).from(0.0)
	opening.tween_callback(veil.queue_free)

static func heading(from:int, to:int) -> Vector2:
	var step := to-from
	if absi(step) == 1 and floori(from/7.0) == floori(to/7.0):
		return Vector2(signi(step),0)
	if absi(step) == 7:return Vector2(0,signi(step))
	return Vector2.ZERO

# Optional in main.change_area(), BEFORE Book.enter: pass the existing
# spawn as fallback. Keep the cross-street coordinate, avoiding the picnic
# table / noticeboard at the edges of campus and immediate reverse exits.
static func arrival(to:int, fallback:Vector2) -> Vector2:
	if Book.inside:return fallback
	var dir := heading(Book.area,to)
	if dir.x != 0:
		var lane := clampf(Book.pos.y,Passages.street_top(to)+14,624)
		if to == 17:
			lane = minf(lane,392)
			return Vector2(85 if dir.x>0 else 1195,lane)
		return Vector2(83 if dir.x>0 else 1197,lane)
	if dir.y != 0:
		var lane := clampf(Book.pos.x,576,704)
		return Vector2(lane,(326 if to==17 else Passages.street_top(to)+38) if dir.y>0 else 592)
	return fallback

func _plane(world) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_filter_clip_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.material = ShaderMaterial.new()
	sprite.material.shader = shader
	sprite.hide()
	world.add_child(sprite)
	return sprite

func _stop():
	if transition and transition.is_valid():transition.kill()
	if is_instance_valid(retiring):
		retiring.hide()
		retiring.texture = null

func reset():
	_stop()
	if is_instance_valid(active):
		active.hide()
		active.texture = null
	area = -1
	owner_id = {}

func _load_climate():
	day = Book.hero.day
	season = Book.today.season
	weather = Book.today.weather
	terrain = Palette.surface(day,Book.today)
	active.material.set_shader_parameter("season",season)
	active.material.set_shader_parameter("ground",terrain)

func _tick(t:float):
	climate = Palette.daylight(Book.today.month,Book.today.num,Book.hero.time,weather)
	active.material.set_shader_parameter("sky",climate)
	var bank := Vector2(floorf(fposmod(t*21.0+day*139.0+531.0,2670.0))-560.0,350.0 if weather==1 else 0.0)
	active.material.set_shader_parameter("drift",bank)

func _retire(dir:Vector2, focus:Vector2):
	retiring.show_behind_parent = false
	retiring.material.set_shader_parameter("travel",dir)
	retiring.material.set_shader_parameter("origin",focus/SIZE)
	var duration := 0.33 if dir != Vector2.ZERO else 0.27
	transition = retiring.create_tween()
	transition.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property(retiring.material,"shader_parameter/reveal",1.0,duration).from(0.0)
	transition.parallel().tween_property(retiring,"position",-dir*96.0,duration)
	transition.tween_callback(func():
		retiring.hide()
		retiring.texture = null)

# No capture, await, viewport copy, global fade, or deferred gameplay action.
# Returning true tells UI.fade that this scene already has its own transition.
func before_change(world) -> bool:
	if not world.backdrop:return false
	if not is_instance_valid(active):
		shader = Shader.new()
		shader.code = Palette.CODE
		active = _plane(world)
		retiring = _plane(world)
	var next_sheet := SHEETS.find(world.sheet_id)
	var next_room:int = world.room if next_sheet == 3 else -1
	var next_section:int = Book.hero.classroom
	var same_day:bool = is_same(owner_id,Book.hero) and day == Book.hero.day and area >= 0
	if same_day and area == Book.area and sheet == next_sheet and room == next_room and section == next_section:
		return true

	_stop()
	var dir := Vector2.ZERO
	var focus := Book.pos - Vector2(0,70)
	if same_day:
		if sheet < 3 and next_sheet < 3:
			dir = heading(area,Book.area)
			if dir.x != 0:world.direction = 2 if dir.x > 0 else 3
			elif dir.y != 0:world.direction = 0 if dir.y > 0 else 1
		if area==Book.area and (sheet>=3 or next_sheet>=3):
			# Room switches replace both actors and scenery under one short
			# reveal. No screen readback and no deferred state changes.
			# Keep the transition alive while hud() rebuilds Interface.
			arrival_light(world.get_parent(),Book.pos)
		elif not world.avenue.crossing:
			var previous := active
			active = retiring
			retiring = previous
			_retire(dir,focus.clamp(Vector2(64,64),SIZE-Vector2(64,64)))

	owner_id = Book.hero
	area = Book.area
	room = next_room
	sheet = next_sheet
	section = next_section
	air = sheet < 3 or room in [5,6,7,14]
	active.texture = world.backdrop
	active.region_rect = frame(world)
	active.scale = SIZE / active.region_rect.size
	active.position = Vector2.ZERO
	active.show_behind_parent = true
	active.material.set_shader_parameter("pixel_scale",active.scale)
	active.material.set_shader_parameter("sheet",sheet)
	active.material.set_shader_parameter("place",room if room>=0 else area)
	active.material.set_shader_parameter("open_air",air)
	active.material.set_shader_parameter("reveal",0.0)
	_load_climate()
	_tick(world.elapsed)
	details.prepare(sheet,room,area,active.region_rect)
	active.show()
	return same_day

func draw(world):
	if not world.backdrop:return
	# A few activities call load_area without calling fade (e.g. home visits).
	if area != Book.area or not is_same(owner_id,Book.hero) or sheet != SHEETS.find(world.sheet_id) or section != Book.hero.classroom:
		before_change(world)
	if day != Book.hero.day or season != Book.today.season or weather != Book.today.weather:
		_load_climate()
	_tick(world.elapsed)
	details.draw(world,air,climate,terrain)
