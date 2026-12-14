extends Control

const INK=Color("191633")
const LIGHT=Color("fff3d0")
const GOLD=Color("ffcf46")
const SKY=Color("49dce5")
const POP=Color("f75241")
var who:int
var mode_id:int
var reaction:int
var portrait:Texture2D
var clock:=0.0
var frame:=0

func setup(person:int,mode:int,answer:int):
	who=person
	mode_id=mode
	reaction=answer
	custom_minimum_size=Vector2(348,258)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	portrait=Book.atlas(load("res://art/cast.png"),who%5,floori(who/5.0),5,5,3)

func _process(dt:float):
	clock+=dt
	if int(clock*12)!=frame:
		frame=int(clock*12)
		queue_redraw()

func _box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(3,3))
	var tint=[SKY,GOLD,POP][mode_id]
	_box(0,0,116,86,INK)
	_box(2,2,112,82,tint)
	_box(3,3,110,80,INK)
	for i in 11:
		_box(5,5+i*5,106,5,Color("282450").lerp(Color("704581"),i*.09))
	# Grandstand lights, a pinboard or equalizer columns behind the speaker.
	for i in 8:
		var x=8+(i%4)*6+(78 if i>=4 else 0)
		_box(x,7,4,2,LIGHT if (frame/3+i)%4==0 else tint)
		var height=3+roundi(2*sin(frame*.43+i*2))
		for j in (height if mode_id==0 else 4):
			_box(x,55-j*4,4,3,tint if j==height-1 else Color("ad79a2"))
	if mode_id==2:
		_box(9,16,21,13,LIGHT)
		_box(14,20,11,7,INK)
		_box(16,22,7,4,LIGHT)
		_box(13,27,13,2,POP)
		for i in 4:_box(15+3*i,29,1,5,LIGHT)
		var t=(frame%30)/29.0
		var bx=roundi(20+19*t)
		var by=roundi(39+16*t-70*t*(1-t))
		_box(bx-1,by,7,5,POP)
		_box(bx,by-1,5,7,POP)
		_box(bx,by+1,5,1,INK)
	elif mode_id==1:
		_box(10,18,20,14,GOLD)
		for i in 9:_box(11+i,18+i,18-i*2,1,LIGHT)
		_box(17,24,5,4,POP)
	else:
		for i in 2:
			var y=22+roundi(sin(frame*.32+i)*3)-i*4
			_box(12+i*10,y+7,5,4,LIGHT)
			_box(16+i*10,y,1,9,LIGHT)
			_box(17+i*10,y,4,2,LIGHT)
	_box(5,60,106,21,Color("312854"))
	for i in 5:_box(5,60+i*i,106,1,Color("805488"))
	for i in 13:_box(8+8*i,79,5,1,tint)
	_box(33,72,50,3,INK)
	var bounce=roundi(sin(frame*.32)*(2 if reaction==0 else 1))
	var lean=roundi(sin(frame*.55)) if reaction==2 else 0
	draw_texture_rect(portrait,Rect2(24+lean,7+bounce,68,68),false)
	var icon=["..###..",".#...#.",".....#.","...##..","...#...",".......","...#..."]
	if reaction==0:icon=[".##.##.","#######","#######","#######",".#####.","..###..","...#..."]
	if reaction==1:icon=[".......",".......",".......","#..#..#",".......",".......","......."]
	if reaction==2:icon=["..###..","..###..","..###..","...#...",".......","..###..","..###.."]
	_box(84,13+bounce,22,20,LIGHT)
	_box(87,33+bounce,5,3,LIGHT)
	for j in 7:
		for i in 7:
			if icon[j][i]=="#":_box(88+i*2,16+j*2+bounce,2,2,POP if reaction==0 else INK)
	draw_set_transform(Vector2.ZERO)
