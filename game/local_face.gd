extends RefCounted

const Sprites = preload("res://game/sprites.gd")
const Points = preload("res://game/local_face_points.gd")
const SHADER = preload("res://game/local_face.gdshader")
const STATE = &"_local_face_motion"
const FPS = 30.0

# In People.MOODS order. Upper lid coverage (left, right), light, cheek tint.
const POSES = [
	Vector4(0,0,0,0),          # 平静
	Vector4(.10,.10,.44,.18),  # 开心
	Vector4(.38,.38,0,.03),    # 难过
	Vector4(0,0,.67,0),        # 吃惊
	Vector4(.51,.46,.13,.50),  # 害羞
	Vector4(.35,.35,0,.14),    # 生气
	Vector4(.23,.13,.19,.04),  # 担心
	Vector4(.43,.19,.05,0),    # 思考
	Vector4(.72,.69,0,0),      # 困倦
	Vector4(.15,.32,.33,.09),  # 得意
	Vector4(.17,.53,.11,.32),  # 尴尬
	Vector4(0,0,.98,.22),      # 期待
]

# Called before draw_texture_rect in Face._draw. No extra Control, timers or
# game state. Returning false leaves the existing fallback available.
static func apply(face) -> bool:
	var index: int = face.who
	var state: Dictionary = face.get_meta(STATE) if face.has_meta(STATE) else {}
	if index < 25 or index >= 85 or not face.image is AtlasTexture:
		_release(face,state)
		return false
	var image: AtlasTexture = face.image
	var fresh: bool = state.is_empty() or state.index != index or state.image != image.get_instance_id()
	if fresh:
		_release(face,state)
		if face.material != null or face.use_parent_material or not _matches(image,index):
			return false
		var mat := _material(index)
		state = {"index":index, "image":image.get_instance_id(), "filter":face.texture_filter,
			"mat":mat, "mood":-1, "start":0.0, "frame":-1}
		face.set_meta(STATE,state)
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		face.material = mat
	elif face.material != state.mat:
		_release(face,state)
		return false
	var mood := clampi(face.mood,0,11)
	var age: float = face.age
	if mood != state.mood or age < state.start:
		state.start = age
		state.frame = -1
		state.mood = mood
		state.mat.set_shader_parameter("mood",mood)
	var frame := floori((age-state.start)*FPS)
	if frame != state.frame:
		state.frame = frame
		_animate(state.mat,index,mood,frame/FPS)
	return true

static func _release(face,state: Dictionary) -> void:
	if state.is_empty():
		return
	if face.material == state.mat:
		face.material = null
	face.texture_filter = state.filter
	face.remove_meta(STATE)

static func _matches(image: AtlasTexture,index: int) -> bool:
	var path := "res://art/peers.png" if Sprites.student(index) else "res://art/locals.png"
	if image.atlas == null or image.atlas.resource_path != path or image.atlas.get_size() != Vector2(1374,1145):
		return false
	var crop := Sprites.region(index)
	crop.size.y = roundf(crop.size.y*.68)
	return image.region == crop

static func _material(index: int) -> ShaderMaterial:
	var peer := Sprites.student(index)
	var slot := Sprites.slot(index)
	var row: Array = (Points.PEERS if peer else Points.LOCALS)[slot]
	var data := Sprites.metrics(index)
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("origin",Vector2(data[4],data[5]))
	mat.set_shader_parameter("left_eye",Vector4(row[0],row[1],row[2],row[3]))
	mat.set_shader_parameter("right_eye",Vector4(row[4],row[5],row[6],row[7]))
	mat.set_shader_parameter("lips",Vector4(row[8],row[9],row[10],row[11]))
	mat.set_shader_parameter("whiskers",not peer and slot in Points.BEARDED)
	var tones: Array = Points.TONES[slot+(30 if peer else 0)]
	mat.set_shader_parameter("skin",Color(tones[0]))
	mat.set_shader_parameter("jaw",Color(tones[1]))
	return mat

# A faster downstroke, a short hold, then a slower release.
static func _blink(t: float) -> float:
	return smoothstep(0.0,.072,t)*(1.0-smoothstep(.14,.255,t))

static func _animate(mat: ShaderMaterial,index: int,mood: int,t: float) -> void:
	var pose: Vector4 = POSES[mood]
	var beat := (index*37)%61 / 61.0
	var phase := t*(2.7+beat*.63)+beat*TAU
	var cycle := 3.37+beat*1.83
	var tick := fposmod(t-1.32-beat*1.45,cycle)
	var blink := _blink(tick)
	if mood in [6,10] or index%7 == 0:
		blink = maxf(blink,_blink(tick-.33))
	var gaze := Vector2.ZERO
	match mood:
		1:
			blink = maxf(blink,_blink(fposmod(t,4.8)*.56-.21))
		4:
			gaze = Vector2(-1,1)
		6:
			gaze.x = signf(sin(phase*1.33))
		7:
			gaze = Vector2(1,-1)
		8:
			blink = maxf(blink,_blink(fposmod(t,3.65)*.17-.08))
			pose.x += .084*sin(phase)
			pose.y += .084*sin(phase)
		9:
			pose.y = maxf(pose.y,_blink(fposmod(t,5.25)*.5-.18))
		10:
			gaze.x = -1
	pose.x = maxf(blink,pose.x)
	pose.y = maxf(blink,pose.y)
	pose.z *= .83+.17*sin(phase*1.5)
	pose.w *= .9+.1*cos(phase)
	# Short speaking gesture on a new line or changed mood, then rest.
	var speech := 0.0
	if t < 1.52:
		var syllable := t*(15.0+beat*3.0)
		speech = maxf(0,sin(syllable))*(.77+.23*cos(syllable*.46))*(1.0-smoothstep(1.05,1.52,t))
	mat.set_shader_parameter("eyes",pose)
	mat.set_shader_parameter("gesture",Vector4(gaze.x,gaze.y,speech,fposmod(t*.56,1.0)))
