extends RefCounted

# The showroom and the optional world hook share a tiny, nearest-pixel drawing grid.
const INK=Color("382538")
const RIM=Color("d5decb")
const MINT=Color("3ab8a2")
const CHERRY=Color("c54348")
const PAINT=Color("e95a4f")
const RUBY=Color("82253a")
const GLASS=Color("71a6b5")
const LIGHT=Color("fff3b8")

static func preview(parent,id:int):
	var stand=Control.new()
	stand.custom_minimum_size=Vector2(150,73)
	stand.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(stand)
	stand.draw.connect(_sample.bind(stand,id))

static func _sample(c,id:int):
	c.draw_set_transform(Vector2(75,65),0,Vector2(2.7,2.7))
	_p(c,-22,-1,44,2,Color("bd805e"))
	if id==2:_bike(c,null,0.0)
	else:_car(c,null,0.0,false)
	c.draw_set_transform(Vector2.ZERO)

# Returns true only if the complete player, shadow and marker were drawn.
static func draw_ride(world,id:int) -> bool:
	if Book.inside or id not in [2,3]:return false
	var point=Book.pos.round()
	var tall=roundf(world.actor_height(point))
	var side=world.direction>=2
	var facing=-1 if world.direction==3 else 1
	var phase=world.elapsed*10.0 if world.moving else 0.0
	var frame=3 if fmod(world.elapsed,4)<.13 else 0
	var units=tall/(38.0 if id==2 else 26.0)
	world.draw_shadow(point,Vector2(units*(18 if id==2 else 24),tall*.055),Color("38132b63"))
	world.draw_set_transform(point,0,Vector2(facing*units,units))
	if id==2 and side:
		_bike(world,world.hero_texture(frame,2),phase)
	elif id==2:
		_bike_end(world,world.hero_texture(frame,world.direction),phase,world.direction==1)
	elif side:
		_car(world,world.hero_texture(frame,2),phase,Book.hero.time>=1110)
	else:
		_front(world,world.hero_texture(frame,world.direction),world.direction==1)
	world.draw_set_transform(Vector2.ZERO)
	world.nameplate(point-Vector2(0,tall+12),"▼",true)
	return true

static func _p(c,x,y,w,h,color):
	c.draw_rect(Rect2(x,y,w,h),color)

static func _bar(c,from:Vector2,to:Vector2,width:float,color):
	c.draw_line(from,to,color,width)

static func _wheel(c,x:int,y:int,r:int,spin:float,spokes:bool):
	var hub=Vector2(x,y)
	c.draw_circle(hub,r,INK)
	c.draw_circle(hub,r-1 if spokes else r-2,RIM)
	if spokes:
		c.draw_circle(hub,r-1.5,Color("728797"))
		for i in 3:
			var bar=Vector2.from_angle(spin+i*PI/3)*(r-1)
			_bar(c,hub-bar,hub+bar,.55,RIM)
	c.draw_circle(hub,1,INK)
	if not spokes:_p(c,x-1+roundi(cos(spin)),y-1+roundi(sin(spin)),1,1,Color.WHITE)

static func _bike(c,rider,phase:float):
	_wheel(c,-12,-6,6,phase,true)
	_wheel(c,12,-6,6,phase,true)
	var crank=Vector2(0,-5)
	var seat=Vector2(-4,-15)
	var stem=Vector2(9,-14)
	for link in [[seat,crank],[Vector2(-12,-6),seat],[Vector2(-12,-6),crank],[crank,stem],[seat,stem],[Vector2(12,-6),Vector2(8,-18)]]:
		_bar(c,link[0],link[1],2.1,INK)
		_bar(c,link[0],link[1],1.1,MINT)
	_p(c,-8,-16,7,2,INK)
	_p(c,6,-19,6,2,INK)
	_p(c,10,-17,4,2,LIGHT)
	c.draw_circle(crank,2.4,INK)
	var pedal=crank+Vector2.from_angle(phase)*3.5
	_bar(c,crank,pedal,1,RIM)
	_p(c,pedal.x-2,pedal.y,5,1,INK)
	if rider==null:return
	var knee=Vector2(3+cos(phase),-10+sin(phase)*2).round()
	_bar(c,seat,knee,4,INK)
	_bar(c,knee,pedal,3.5,INK)
	_p(c,pedal.x-1,pedal.y-2,5,2,LIGHT)
	c.draw_texture_rect_region(rider,Rect2(-16,-38,25,24),Rect2(0,0,180,171))
	_bar(c,Vector2(0,-22),Vector2(7,-18),3,INK)
	_bar(c,Vector2(0,-22),Vector2(7,-18),1.5,Color(Book.db.skin[Book.hero.look.skin]))

static func _bike_end(c,rider,phase:float,rear:bool):
	for side in [-1,1]:
		var y=-7+roundi(side*3*sin(phase))
		_bar(c,Vector2(side*3,-17),Vector2(side*4,y),4,INK)
		_p(c,side*4-2,y,4,2,LIGHT)
		_p(c,side*4-2,y+2,4,1,INK)
	_p(c,-1.5,-13,3,13,INK)
	_p(c,-.5,-12,1,9,RIM)
	_p(c,-2,-16,4,7,MINT)
	c.draw_texture_rect_region(rider,Rect2(-12.5,-38,25,24),Rect2(0,0,180,171))
	if not rear:_p(c,-9,-18,18,2,INK)
	_p(c,-2,-16,4,2,RUBY if rear else LIGHT)

static func _car(c,rider,phase:float,night:bool):
	_p(c,-21,-15,34,12,INK)
	_p(c,-19,-18,31,7,INK)
	_p(c,-15,-22,22,7,INK)
	_p(c,-17,-20,26,5,INK)
	_p(c,-16,-18,26,6,GLASS)
	_p(c,-14,-20,20,3,GLASS)
	_p(c,-15,-21,22,1,PAINT)
	_p(c,-12,-19,6,1,Color("b9e6db"))
	_p(c,-5,-21,2,10,INK)
	if rider!=null:c.draw_texture_rect_region(rider,Rect2(-2,-20,11,9),Rect2(0,0,180,133))
	_p(c,9,-13,13,10,INK)
	_p(c,-20,-13,29,8,CHERRY)
	_p(c,-20,-12,40,6,PAINT)
	_p(c,-20,-7,41,3,RUBY)
	_p(c,-19,-11,37,1,Color("ff9260"))
	_p(c,-20,-12,3,4,RUBY)
	_p(c,-20,-11,2,2,Color("ffce76"))
	_p(c,18,-11,3,3,LIGHT)
	_p(c,-3,-10,4,1,INK)
	_p(c,-22,-6,6,2,RIM)
	_p(c,17,-6,6,2,RIM)
	if night:_p(c,21,-11,9,3,Color("ffe69980"))
	for x in [-13,13]:_wheel(c,x,-4,5,phase,false)

static func _front(c,rider,rear:bool):
	for x in [-13,8]:_p(c,x,-8,5,8,INK)
	_p(c,-15,-17,30,14,INK)
	_p(c,-13,-21,26,6,INK)
	_p(c,-10,-24,20,4,INK)
	_p(c,-10,-23,20,2,PAINT)
	_p(c,-11,-20,22,7,GLASS)
	_p(c,-10,-19,7,1,Color("cbeadc"))
	if not rear:c.draw_texture_rect_region(rider,Rect2(-1,-20,10,8),Rect2(0,0,180,132))
	_p(c,-14,-13,28,9,CHERRY)
	_p(c,-12,-13,24,4,PAINT)
	_p(c,-12,-12,24,1,Color("ff9565"))
	for x in [-13,8]:_p(c,x,-9,5,3,RUBY if rear else LIGHT)
	_p(c,-5,-9,10,4,INK)
	_p(c,-13,-5,26,1,RIM)
	_p(c,-3,-8,6,2,LIGHT)
