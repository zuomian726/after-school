extends Node2D

const Weather = preload("res://game/scenery_weather.gd")
const Palette = preload("res://game/scenery_palette.gd")

var mode = "title":
	set(value):
		if mode == value:return
		mode = value
		queue_redraw()
@onready var world:Node2D = get_node_or_null("../World")
var elapsed := 0.0
var phase := 0.0

func _ready():
	# VisitRoom paints into its own Control outside World. Append to the
	# backing draw after setup, below the animated cast and all controls.
	var interface := get_node_or_null("../Interface")
	if interface:interface.child_entered_tree.connect(_watch_room)

func _watch_room(view:Node):
	if view.name=="VisitRoom":_bind_room.call_deferred(view)

func _bind_room(view):
	if not is_instance_valid(view) or not view.is_inside_tree():return
	view.draw.connect(_guest_light.bind(view))
	view.queue_redraw()

func _guest_light(view):
	var date:Dictionary = Book.today
	var sky := Palette.daylight(date.month,date.num,Book.hero.time,date.weather)
	var mirror:bool = view.session.art.mirror
	var night := sky.x
	# The original visit art has a light violet overlay after 20:00.
	var shade := 0.21*night+0.065*sky.w-(0.075 if Book.hero.time>=1200 else 0.0)
	var room := Rect2(0,60,1280,588)
	view.draw_rect(room,Color(0.14,0.15,0.34,maxf(0.0,shade)))
	view.draw_rect(room,Color(1.0,0.56,0.25,0.09*sky.z+0.045*sky.y))
	var tint := Color("a7deff").lerp(Color("ffcf96"),sky.y).lerp(Color("ff9565"),sky.z)
	tint = tint.lerp(Color("233c78"),night)
	for x in [130,162]:
		for y in [35,47]:
			var left:int = (320-x-28 if mirror else x)*4
			view.draw_rect(Rect2(left,y*4,112,36 if y==35 else 60),Color(tint,0.23+0.15*night))
	var lamp := Vector2(108 if mirror else 1172,272)
	for i in range(1,7):
		view.draw_circle(lamp,18*i,Color(1.0,0.75,0.3,0.042*night))

func _process(delta):
	if mode=="off":return
	elapsed += delta
	phase += delta
	if phase>=1.0/30.0:
		phase = fmod(phase,1.0/30.0)
		queue_redraw()

func _world():
	if Book.inside:return
	var sky := Palette.daylight(Book.today.month,Book.today.num,Book.hero.time,Book.today.weather)
	var shift := to_local(world.to_global(Vector2.ZERO)) if world else Vector2.ZERO
	if world and world.scenery.area==Book.area:sky = world.scenery.climate
	# The main palette, precipitation, snow and reflections sit behind actors.
	# Only a few near particles and the earned lantern pass in front of them.
	if sky.x>0.05 and Book.hero.trails[4]==3:
		var light := Book.pos+shift-Vector2(0,39)
		for radius in range(15,140,9):
			draw_circle(light,radius,Color(1,0.75,0.29,sky.x*(0.025+0.004*sin(elapsed*4))))
	Weather.particles(self,elapsed,true,sky.x,shift)

func _draw():
	if mode=="off":return
	if mode=="world":
		_world()
		return
	if mode=="tin":
		for index in 48:
			var center := Vector2(fmod(index*187,1280),130+index*37%93)
			draw_rect(Rect2(center,Vector2(4+index%8,2)),Color(1,0.95,0.65,0.45+0.45*sin(elapsed*4+index)))
		return
	var cover:bool = mode in ["title","gate"]
	if cover:
		for index in 6:
			var point := Vector2(fmod(680+elapsed*40+index*31,1550)-90,87+sin(index*1.7)*26+cos(elapsed+index)*6).round()
			var wing := roundf(sin(elapsed*7+index)*5)
			draw_polyline(PackedVector2Array([point+Vector2(-8,wing),point,point+Vector2(8,wing)]),Color("43344b"),2)
		for radius in range(12,55,4):
			draw_circle(Vector2(1040,278),radius,Color(1,0.79,0.24,0.023+0.012*sin(elapsed*2)))
	for index in (34 if cover else 17):
		var top := fmod(index*337+elapsed*(32+index%6*9),810)-45
		var drift := elapsed*1.5+index*2.4
		var left := fposmod(97*index+sin(drift)*40+top*0.45,1320)-20
		Weather.leaf(self,Vector2(left,top).round(),Weather.AMBER[index%4],0,cos(drift),cover and index%3!=0)
