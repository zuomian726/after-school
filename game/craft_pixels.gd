extends RefCounted

# 像素按整数坐标拼接。角色以鞋底为锚点，冲刺时身体、两只手和脚分开运动。
const INK=Color("191633")
const BLUE=Color("49dce5")
const GOLD=Color("ffcf46")
const RED=Color("f75241")
const PAPER=Color("fff3ce")
const DEEP=Color("302859")
const LILAC=Color("795bb2")

class Display extends Control:
	var render:Callable
	var press:Callable
	var key:Callable
	var time:=0.0
	func _init(height:int,draw_call:Callable):
		custom_minimum_size.y=height
		render=draw_call
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		clip_contents=true
		size_flags_horizontal=Control.SIZE_EXPAND_FILL
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(delta:float):
		time+=delta
		queue_redraw()
	func _draw():
		if render.is_valid():render.call(self)
	func _unhandled_key_input(event:InputEvent):
		if not key.is_valid() or not is_visible_in_tree() or not event.pressed or event.echo:return
		var vp=get_viewport()
		if key.call(event.keycode):vp.set_input_as_handled()
	func _gui_input(event:InputEvent):
		if not press.is_valid() or not (event is InputEventScreenTouch or event is InputEventMouseButton):return
		if event is InputEventMouseButton and (event.device==InputEvent.DEVICE_ID_EMULATION or event.button_index!=MOUSE_BUTTON_LEFT):return
		if event.pressed:
			accept_event()
			press.call()

static func box(c,x:float,y:float,w:float,h:float,color:Color):
	c.draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),color)

static func words(c,text:String,x:float,y:float,width:float,px:int,color:Color):
	c.draw_string(Book.body_font(),Vector2(roundf(x),roundf(y)),text,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

static func star(c,p:Vector2,r:int,color:Color):
	box(c,p.x-r,p.y-1,2*r+1,3,color)
	box(c,p.x-1,p.y-r,3,2*r+1,color)
	box(c,p.x-2,p.y-2,5,5,color)

static func burst(c,origin:Vector2,force:float,tint:Color=GOLD,radius:=48):
	if force<=0:return
	var a=clampf(force,0,1)
	for n in 9:
		var d=Vector2.from_angle(n*TAU/9.0+.27)
		var end=origin+d*(.38+.62*(1-a))*(radius-6*(n%3))
		var p=Color(tint if n%2 else PAPER,minf(1,a*2))
		c.draw_line((end-d*11*a).round(),end.round(),p,3)
		if n%3==0:star(c,end,roundi(a*5)+1,p)

static func _arm(c,x:int,y:int,x2:int,y2:int,cloth:Color,skin:Color):
	# 阶梯式轮廓可在左右翻转时保持相同线宽。
	for layer in 2:
		var pad=1-layer
		for i in 5:
			var at=Vector2(x,y).lerp(Vector2(x2,y2),i*.25).round()
			box(c,at.x-1-pad,at.y-1-pad,3+pad*2,3+pad*2,INK if not layer else cloth if i<3 else skin)
	box(c,x2-1,y2-1,2,1,skin.lightened(.25))

static func actor(c,id:int,feet:Vector2,s:int,time:float,power:float=0.0,mirror:=false,scale_factor:=1.0):
	var hair=Color("532f48")
	var skin=Color("ffc795")
	var coat=BLUE
	var long_cut=false
	var glasses=false
	match id:
		0:
			hair=Color("d95229")
			coat=RED
			long_cut=true
		17:
			glasses=true
			coat=Color("9768a8")
		18:
			coat=Color("ff889c")
			hair=Color("45265c")
			long_cut=true
		19:
			coat=Color("7157b2")
			hair=Color("33244d")
		21:
			coat=BLUE
			hair=Color("aa479c")
			long_cut=true
		_:
			var look=Book.hero.look
			coat=Color(Book.db.coats[look.coat])
			hair=Color(Book.db.hair[look.hair])
			skin=Color(Book.db.skin[look.skin])
			long_cut=look.long
			glasses=look.glasses
	var bounce=roundi(sin(time*5+id))
	var reach=roundi(5*power)
	var dx=roundi(reach*.45)
	var lift=roundi(power*3)
	c.draw_set_transform((feet*scale_factor).round(),0,Vector2(-s if mirror else s,s)*scale_factor)
	box(c,-9,-1,18,2,Color("100d2680"))
	if reach>=2:
		for j in 3:box(c,-14-reach-j*2,-18+j*5,5+reach*2,1,GOLD if j==1 else BLUE)
	# 弓步与后脚离地
	for d in [-1,1]:
		var shoe=d*(4+dx)
		var y=-lift-(dx if d<0 else 0)
		box(c,shoe-3,y-8,6,8,INK)
		box(c,shoe-2,y-7,4,4,DEEP)
		box(c,shoe-3,y-4,8,4,INK)
		box(c,shoe-2,y-3,6,2,RED)
		box(c,shoe-2,y-2,6,1,PAPER)
	var cy=-lift+bounce
	if long_cut:
		box(c,dx-11,cy-25,19,15,INK)
		box(c,dx-10,cy-24,17,13,hair)
		box(c,dx-12,cy-19,3,6,hair.darkened(.18))
	_arm(c,dx-4,cy-13,-8-dx,cy-9+dx,coat.darkened(.16),skin)
	box(c,dx-6,cy-16,12,11,INK)
	box(c,dx-5,cy-15,10,8,coat)
	box(c,dx-4,cy-12,2,5,coat.lightened(.22))
	box(c,dx-5,cy-8,10,1,PAPER)
	box(c,dx+1,cy-12,1,4,INK)
	_arm(c,dx+4,cy-13,dx+7+reach,cy-10-reach,coat,skin)
	# 大头、粗眉、发束、发卡和镜框
	var x=dx
	var y=cy-30
	box(c,x-7,y,14,17,INK)
	box(c,x-9,y+2,18,13,INK)
	box(c,x-10,y+5,20,7,INK)
	box(c,x-7,y+5,15,9,skin)
	box(c,x-5,y+13,11,3,skin)
	box(c,x-8,y+3,16,4,hair)
	box(c,x-6,y+1,12,5,hair)
	box(c,x-9,y+6,4,5,hair)
	box(c,x-6,y+6,3,3,hair)
	box(c,x-3,y+5,4,3,hair)
	box(c,x+2,y+4,2,3,hair)
	box(c,x-5,y+2,5,1,hair.lightened(.38))
	box(c,x-7,y+4,3,1,hair.lightened(.25))
	if id==0:
		box(c,x-7,y+4,5,1,GOLD)
		box(c,x-5,y+2,1,5,GOLD)
	elif id==21:
		box(c,x-9,y+1,4,4,hair)
		box(c,x-8,y+5,5,1,PAPER)
	elif id==19 or id==17:
		box(c,x+3,y-1,4,4,INK)
		box(c,x+4,y,2,3,hair)
	for j in 2:
		var eye=x-2+j*7
		if glasses:
			box(c,eye-2,y+8,6,5,INK)
			box(c,eye-1,y+9,4,3,PAPER)
		else:box(c,eye-1,y+9,4,3,PAPER)
		box(c,eye,y+9,2,3,INK)
		box(c,eye-1,y+8,4,1,INK)
		if reach>1:box(c,eye+2-3*j,y+9,2,1,INK)
	if glasses:box(c,x+2,y+9,2,1,INK)
	box(c,x-1,y+13,5,1 if reach<2 else 3,INK)
	if reach>=2:box(c,x,y+14,3,1,RED)
	c.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_factor)

static func style(button:Button,fill:Color,selected:=false):
	var light=fill.get_luminance()>.32
	for state in ["normal","hover","pressed","focus"]:
		var tile=StyleBoxFlat.new()
		tile.set_corner_radius_all(0)
		tile.set_border_width_all(3)
		tile.border_width_bottom=5
		tile.bg_color=fill if state=="normal" else fill.lightened(.14)
		tile.border_color=GOLD if state=="focus" else PAPER if state=="hover" or selected else INK
		if state=="focus":tile.draw_center=false
		tile.set_content_margin_all(4)
		button.add_theme_stylebox_override(state,tile)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(key,INK if light else PAPER)
