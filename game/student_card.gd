extends Control

const Pet=preload("res://game/pet_art.gd")
const Avatar=preload("res://game/avatar.gd")
const TURN=[0,2,1,3]
var choices:Array[Button]=[]
var length_buttons:Array[Button]=[]
var length_chosen=false
var face_rows=[]
var body_rows=[]
var toggle_button:Button
var close_up=false

func toggle_face():
	close_up=not close_up
	for line in face_rows:line.visible=close_up
	for line in body_rows:line.visible=not close_up
	toggle_button.text=Book.pick("全身","Full body") if close_up else Book.pick("捏脸","Edit face")
	angle=0
	turn_until=0
	queue_redraw()
var dyes:Array[ShaderMaterial]=[]
var previews:Array[TextureRect]=[]
var preview_gender:=-1
var preview_style:=-1
var preview_outfit:=-1
var pets=Pet.new()
var world
var angle=0
var timer=0.0
var turn_until=0.0
var turn=preload("res://game/gait.gd").new()
var last_tick=-1

func setup(map):
	world=map
	custom_minimum_size=Vector2(252,318)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func add_choice(button:Button,gender:int):
	choices.append(button)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.custom_minimum_size=Vector2(200,68)
	button.add_theme_font_size_override("font_size",24)
	button.draw.connect(_choice_trim.bind(button,gender))
	var portrait=TextureRect.new()
	var crop=AtlasTexture.new()
	crop.atlas=Avatar.LONG if gender==0 else Avatar.SHORT
	crop.region=Rect2(73,0,216,216)
	crop.filter_clip=true
	portrait.texture=crop
	previews.append(portrait)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	portrait.position=Vector2(16,6)
	portrait.size=Vector2(56,56)
	var dye=ShaderMaterial.new()
	dye.shader=Avatar.TINT
	dyes.append(dye)
	portrait.material=dye
	button.add_child(portrait)
	refresh_colors()

func refresh_colors():
	var look:Dictionary=Book.hero.look
	preview_gender=int(Book.hero.gender)
	preview_style=int(look.style)
	preview_outfit=int(look.get("garment",0))
	for i in dyes.size():
		var crop:=previews[i].texture as AtlasTexture
		Avatar.apply_colors(dyes[i],i,i==0,Color(Book.db.coats[look.coat]))
		if i==preview_gender and world:
			# This is already dyed, including trims, glasses and the hat.
			# Sampling the underlying atlas avoids tinting the face twice.
			var frame:AtlasTexture=world.hero_texture(0,0)
			previews[i].material=null
			crop.atlas=frame.atlas
			crop.region=Rect2(frame.region.position+Vector2(36,1),Vector2(108,108))
		else:
			previews[i].material=dyes[i]
			crop.atlas=Avatar.LONG if i==0 and preview_style==0 else Avatar.SHORT
			crop.region=Rect2(73,0,216,216)

func _choice_trim(button:Button,gender:int):
	var selected=Book.hero.gender==gender
	var trim=Color("ffda84") if selected else Color("cb976f")
	var ink=Color("235954") if selected else Color("86513f")
	# Small paper portrait and a check visible even when hovering the active card.
	button.draw_rect(Rect2(14,5,60,58),trim)
	button.draw_rect(Rect2(16,7,56,54),Color("ffefce"))
	var center=Vector2(roundf(button.size.x)-35,34)
	button.draw_circle(center,13,ink)
	button.draw_circle(center,10,trim if selected else Color("fff9e7"))
	if selected:
		button.draw_polyline(PackedVector2Array([center+Vector2(-6,0),center+Vector2(-2,4),center+Vector2(6,-5)]),ink,3)

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		angle=(angle+1)%4
		turn_until=timer+.48
		Music.fx()
		accept_event()
		queue_redraw()

func _process(delta):
	if preview_gender!=Book.hero.gender or preview_style!=Book.hero.look.style or preview_outfit!=Book.hero.look.get("garment",0):
		refresh_colors()
	timer+=delta
	var tick=int(timer*12)
	if timer<turn_until:
		var progress=1.0-(turn_until-timer)/.48
		turn.heading=[Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.LEFT][angle]
		turn.phase=.5*progress+(.5 if angle%2 else 0.0)
		turn.weight=sin(progress*PI)*.86
		turn.stride=.45
		tick=int(timer*48)
	elif turn.weight>0:
		turn.reset()
		last_tick=-1
	if tick!=last_tick:
		last_tick=tick
		queue_redraw()

func _draw():
	if not world:return
	var mid=roundf(size.x/2)
	var ink=Color("492736")
	var trim=Color("d79559")
	var paper=Color("ffefd2")
	draw_rect(Rect2(Vector2.ZERO,size),ink)
	draw_rect(Rect2(Vector2(3,3),size-Vector2(6,6)),trim)
	draw_rect(Rect2(Vector2(6,6),size-Vector2(12,12)),Color("fff8dc"))
	var width=size.x-18
	draw_rect(Rect2(9,9,width,34),Color("8f2639"))
	draw_string(Book.body_font(),Vector2(10,33),"M A P L E W O O D",HORIZONTAL_ALIGNMENT_CENTER,width,18,paper)
	for y in 11:
		draw_rect(Rect2(9,46+y*23,width,23),Color("b2d6cc").lerp(Color("ffefc9"),y*.11))
	for side in [-1,1]:
		var x=mid+side*(mid-28)
		for j in 3:
			draw_rect(Rect2(x+side*j*4,157+j*4,5,20-8*j),Color("427168"))
		for j in 5:
			var left=x-side*(15+(j*31)%51)
			var top=51+int(fposmod(timer*22+j*83+side*19,205))
			draw_rect(Rect2(left,top,8,4),Color("e5a24b"))
			draw_rect(Rect2(left+2,top-2,4,8),Color("db7b45"))
	draw_rect(Rect2(9,265,width,44),Color("bd885c"))
	for i in 3:
		draw_rect(Rect2(9,267+i*14,width,11),Color("e6b676"))
		for j in 3:draw_rect(Rect2(12+100*j+(i%2)*45,267+i*14,2,11),Color("bd885c"))
	draw_set_transform(Vector2(mid,289),0,Vector2(1,.16))
	draw_circle(Vector2.ZERO,60,Color("6f362765"))
	draw_set_transform(Vector2.ZERO)
	if close_up:
		var face:AtlasTexture=world.hero_texture(0,TURN[angle])
		draw_texture_rect_region(face.atlas,Rect2(mid-111,48,222,240),Rect2(face.region.position+Vector2(40,0),Vector2(100,108)))
		for i in 4:draw_rect(Rect2(mid+13*i-23,298,8,5),ink if angle==i else paper)
		return
	world.walk_art.player(self,world,Vector2(mid,282),234,TURN[angle],turn,timer)
	var pet=pets.frame(Book.hero.pet==1,int(timer*4)%4,-1,fmod(timer+.9,4.2)<.14,false,timer<turn_until,false,0)
	draw_texture_rect(pet,Rect2(size.x-96,224,89,76),false)
	for i in 4:draw_rect(Rect2(mid+13*i-23,298,8,5),ink if angle==i else paper)
