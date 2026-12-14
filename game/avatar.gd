extends Node2D

const TILE=Vector2(180,256)
const TINT=preload("res://game/avatar.gdshader")
# Both 1024 × 1536 sheets share these body axes. The art is not on equal thirds.
const CENTERS=[[181,510,838],[180,505,834],[180,503,834]]
# Leave eight source pixels above the profile row for the high ponytail.
const TOP=[0,514,1016]
const Trims=preload("res://game/avatar_trims.gd")
# Body axes in the three standing rows, one set for each new style.
const SALON_AXES=[
	[Vector3(181,181,181),Vector3(509,509,509),Vector3(837,837,834)],
	[Vector3(180,179,180),Vector3(509,511,511),Vector3(839,839,844)]
]
# Eye centres in source pixels relative to the body axis.
const FRONT_EYES=[
	[Vector4(-24,112,24,112),Vector4(-24,114,24,114),Vector4(-23,114,24,114),Vector4(-25,114,24,114)],
	[Vector4(-24,112,24,112),Vector4(-24,114,24,114),Vector4(-24,115,24,115),Vector4(-24,115,25,115)]
]
const RIGHT_EYES=[
	[Vector2(38,100),Vector2(37,102),Vector2(38,102),Vector2(38,103)],
	[Vector2(38,100),Vector2(37,99),Vector2(36,99),Vector2(30,100)]
]
const SHORT=preload("res://art/sam.png")
const LONG=preload("res://art/sam_long.png")
const SALON=[preload("res://art/salon_short.png"),preload("res://art/salon_long.png")]
const Collection=preload("res://game/avatar_collection.gd")
const EYES=[Color("723931"),Color("326c9f"),Color("3e7c55"),Color("d78427"),Color("9353cb"),Color("45c5c8")]
var sprite:Texture2D
var dye:ShaderMaterial
var ink=Color("392033")
var trims=Trims.new()
var clothes=preload("res://game/garment_art.gd").new()
var garment := 0
var pack := 0
var front_eyes:Vector4
var right_eye:Vector2
var coat:Color
var look:Dictionary
var outfit:int
var star:bool
var ink_layer:Node2D
var width:float
# Lookbook thumbnails draw one standing cell each into a shared strip.
var thumbnail:=false

func setup():
	dye=ShaderMaterial.new()
	dye.shader=TINT
	material=dye
	ink_layer=Node2D.new()
	add_child(ink_layer)
	ink_layer.draw.connect(accessories)

static func _town_set() -> bool:
	return int(Book.hero.get("town",{}).get("wear",-1))>=0

static func _garment() -> int:
	if Book.hero.house.outfit!=0 or _town_set():return 0
	return int(Book.hero.look.get("garment",0))

static func dress(target:ShaderMaterial,id:int,jacket:Color) -> Color:
	target.set_shader_parameter("garment",id)
	target.set_shader_parameter("hem",float(Collection.hem(id)))
	if id>=Collection.FIRST:
		var palette:=Collection.colors(id)
		jacket=palette[0]
		target.set_shader_parameter("lining",palette[1])
		target.set_shader_parameter("bottom",palette[2])
		target.set_shader_parameter("thread_color",palette[3])
	elif id>=1 and id<=5:
		target.set_shader_parameter("lining",Color("fff6e6"))
		target.set_shader_parameter("bottom",Color("344568"))
		target.set_shader_parameter("thread_color",Color("a8314c"))
		if id==4:jacket=Color("4376a3").lerp(jacket,.24)
	target.set_shader_parameter("tint_coat",jacket)
	return jacket

static func apply_colors(target:ShaderMaterial,gender:int,long_hair:bool,jacket:Color) -> Color:
	var style=Book.hero.look
	# The enrollment portraits and the world atlas use the same source
	# registration. A different cut also moves the eyes and hairline mask.
	var length_id:=int(long_hair)
	var cut_id:=int(style.style)
	if cut_id:
		target.set_shader_parameter("salon",SALON[length_id])
		target.set_shader_parameter("axes",SALON_AXES[length_id][cut_id-1])
	target.set_shader_parameter("style_id",cut_id)
	target.set_shader_parameter("front_eyes",FRONT_EYES[length_id][cut_id])
	target.set_shader_parameter("right_eye",RIGHT_EYES[length_id][cut_id])
	target.set_shader_parameter("shoes",int(style.get("shoes",0)))
	target.set_shader_parameter("is_long",long_hair)
	target.set_shader_parameter("cut",gender)
	target.set_shader_parameter("tint_hair",Color(Book.db.hair[style.hair]))
	target.set_shader_parameter("tint_skin",Color(Book.db.skin[style.skin]))
	target.set_shader_parameter("tint_iris",EYES[style.eyes])
	target.set_shader_parameter("brows",int(style.get("brows",0)))
	target.set_shader_parameter("mouth",int(style.get("mouth",0)))
	return dress(target,_garment(),jacket)

func change():
	look=Book.hero.look.duplicate()
	outfit=Book.hero.house.outfit
	garment=_garment()
	pack=int(look.get("pack",0))
	star=Book.hero.house.pin
	coat=Color(Book.db.coats[look.coat]) if not outfit else [Color.WHITE,Color("9c303c"),Color("315988"),Color("514267")][outfit]
	# The standing salon columns supply heads, never the walking limbs.
	var style:=int(look.style)
	var length_id:=int(look.long)
	sprite=LONG if look.long and style==0 else SHORT
	front_eyes=FRONT_EYES[length_id][style]
	right_eye=RIGHT_EYES[length_id][style]
	dye.set_shader_parameter("cap",look.extra==3)
	var gender=int(Book.hero.get("gender",0))
	# The original untrimmed silhouette remains available to legacy saves.
	width=[1.0,.90,1.10][int(look.build)]*[.966,1.04,1.0][gender]
	coat=apply_colors(dye,gender,look.long,coat)
	queue_redraw()
	ink_layer.queue_redraw()

func _draw():
	for side in (1 if thumbnail else 4):
		for frame in (1 if thumbnail else 4):
			var pose=frame%3
			var heading=mini(side,2)
			# Two otherwise unused profile cells supply the independent
			# sleeve/leg and the unbroken drape for the walking rig.
			var layers=side==2 and pose!=0 and garment!=0 and garment!=6
			if layers:pose=0
			var center=TILE*Vector2(frame+.5,side)
			var crop=Rect2(CENTERS[heading][pose]-132,TOP[heading],264,496)
			draw_set_transform(center,0,Vector2(-width if side==3 else width,1))
			# The fourth atlas frame requests the eyelid pass underneath the lenses.
			var flag:=Color(1,0,1) if frame==3 else Color.WHITE
			if layers:flag=Color(1,1,0) if frame==1 else Color(0,1,1)
			draw_texture_rect_region(sprite,Rect2(-66,1,132,248),crop,flag)
	draw_set_transform(Vector2.ZERO)

func disk(point:Vector2,radius:float,color:Color):
	ink_layer.draw_circle(point,radius,ink)
	ink_layer.draw_circle(point,radius-1.5,color)

func accessories():
	for side in (1 if thumbnail else 4):
		for frame in (1 if thumbnail else 4):
			var center=TILE*Vector2(frame+.5,side)
			if side==2 and frame in [1,2] and garment!=0 and garment!=6:continue
			var lenses:=front_eyes*.5+Vector4(0,1,0,1)
			if side>=2:
				lenses=Vector4(right_eye.x*.5,right_eye.y*.5+5,0,0)
			var stretch:float=-width if side==3 else width
			ink_layer.draw_set_transform(center,0,Vector2(stretch,1))
			clothes.paint(ink_layer,garment,pack,coat,side,look.long,frame%3)
			trims.paint(ink_layer,center,stretch,side,look,coat,lenses,frame==3)
			if star and side==0:
				var point=Vector2(16,106)
				ink_layer.draw_circle(point,6,ink)
				for angle in 5:ink_layer.draw_line(point,point+Vector2(0,-6).rotated(angle*TAU/5),Color("ffdf7f"),3)
			if outfit==1 and side==1 and pack==0:ink_layer.draw_string(ThemeDB.fallback_font,Vector2(-9,123),"9",HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color.WHITE)
			if outfit==3 and side==0:
				for direction in [-1,1]:disk(Vector2(direction*4,88),5,Color("a8273a"))
	ink_layer.draw_set_transform(Vector2.ZERO)
