extends Control

# The same moving photographs fit the album and the widescreen graduation reel.
const Paper=preload("res://game/film_paper.gd")
const Sets=preload("res://game/years_art.gd")
const NIGHT=Color("271c35")
const LIGHT=Color("fff0c2")
const AMBER=Color("ffc45b")
const FRAMES=Vector2(1280,544)
var frames:Array=[]
var index:=0
var age:=0.0
var duration:=5.0
var paused:=false
var finished:=false
var elapsed:=0.0
var app
var photo:Texture2D
var portrait:Texture2D
var scene:Dictionary
var caption:Label
var ribbon:Label
var pause_key:Button
var next_key:Button
var complete:Callable
var origin:=Vector2.ZERO
var zoom:=1.0

func picture(owner, item:Dictionary, span:Vector2):
	app=owner
	custom_minimum_size=span
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_load_frame(item)

func play(owner, shots:Array, back:Callable):
	app=owner
	complete=back
	frames=shots
	name="GraduationFilm"
	app.clear("menu",finish)
	app.ui.add_child(self)
	size=Vector2(1280,720)
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	ribbon=app.text(self,"",23,LIGHT)
	ribbon.position=Vector2(47,32)
	ribbon.size=Vector2(1170,40)
	ribbon.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	caption=app.text(self,"",24,LIGHT,true)
	caption.position=Vector2(46,555)
	caption.size=Vector2(1188,79)
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	pause_key=_button("",toggle_pause,46,230)
	_button(Book.pick("跳过短片","Skip film"),finish,1044,190)
	next_key=_button("",advance,807,215,true)
	_select(0)

func _button(label:String, action:Callable, x:int, width:int, primary:bool=false) -> Button:
	var b:Button=app.action(self,label,action,primary)
	b.position=Vector2(x,643)
	b.size=Vector2(width,55)
	return b

func _load_frame(item:Dictionary):
	scene=item
	photo=null
	portrait=null
	match scene.scene:
		"court":photo=load("res://art/court%d.png"%scene.sport)
		"ticket","gate":photo=load("res://art/gate.png")
		"photo":
			var area:int=scene.area
			photo=Book.atlas(load("res://art/atlas.png"),area%7,floori(area/7.0),7,5,3)
			if scene.who>=0:
				portrait=app.Face.portrait(scene.who,6 if scene.kind=="miss" else 1)
	age=0
	queue_redraw()

func _select(n:int):
	index=n
	_load_frame(frames[n])
	duration=clampf(2.2+scene.text.length()*(.048 if Book.locale else .105),4.6,8.5)
	ribbon.text="%02d / %02d    ·    "%[n+1,frames.size()]+scene.title
	if scene.note: ribbon.text+="    /    "+scene.note
	caption.text=scene.text
	pause_key.text=Book.pick("继续播放","Resume") if paused else Book.pick("暂停","Pause")
	next_key.text=Book.pick("看完了","Finish") if n==frames.size()-1 else Book.pick("下一幕","Next scene")
	Music.cue(&"bell" if scene.scene=="gate" else &"page")

func toggle_pause():
	if finished: return
	paused=not paused
	pause_key.text=Book.pick("继续播放","Resume") if paused else Book.pick("暂停","Pause")

func advance():
	if finished or not is_inside_tree():return
	if index+1>=frames.size():finish()
	else:_select(index+1)

func finish():
	if finished or not is_inside_tree(): return
	finished=true
	set_process(false)
	if complete.is_valid(): complete.call()

func _unhandled_key_input(event:InputEvent):
	if frames.is_empty() or finished or not event.pressed or event.echo: return
	var viewport:=get_viewport()
	match event.keycode:
		KEY_SPACE:toggle_pause()
		KEY_ENTER, KEY_RIGHT:advance()
		KEY_LEFT:_select(maxi(0,index-1))
		_:return
	viewport.set_input_as_handled()

func _process(delta:float):
	if finished or paused or scene.is_empty(): return
	elapsed+=delta
	if elapsed<1.0/30.0: return
	age+=elapsed
	elapsed=0
	if not frames.is_empty() and age>=duration:
		advance()
		return
	queue_redraw()

func _camera(pos:Vector2=Vector2.ZERO, factor:float=1.0, angle:float=0.0):
	draw_set_transform((origin+pos*zoom).round(),angle,Vector2.ONE*zoom*factor)

func _box(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(x,y,w,h),c)

func _spark(p:Vector2,c:Color):
	draw_rect(Rect2(p-Vector2(6,1),Vector2(13,3)),c)
	draw_rect(Rect2(p-Vector2(1,6),Vector2(3,13)),c)

func _leaves():
	for i in 22:
		var x:=fposmod(i*181+age*(32+i%6*9)+sin(age*1.8+i)*24,1320)-20
		var y:=fposmod(i*113+age*(45+i%3*9),564)-15
		_camera(Vector2(x,y),2+i%3,sin(i+age*2)*1.1)
		var tint:Color=[AMBER,Color("dc6136"),Color("ff9756")][i%3]
		_box(-3,-1,6,3,tint)
		_box(-1,-3,3,6,tint)
		_box(-1,0,1,5,Color("934442"))
	_camera()

func _school():
	var k:=.82+.035*sin(age*.55)
	var span:=photo.get_size()*k
	var p:Vector2=(FRAMES-span)*Vector2(.5,.38)
	draw_texture_rect(photo,Rect2(p,span),false)
	if scene.scene=="ticket":
		_box(0,0,1280,544,Color("301f3199"))
		_camera(Vector2(640,306+270*(1-smoothstep(0,1.05,age))),4.4,-.09+.026*sin(age))
		Paper._ticket(self,-31)
		_camera()
		for i in 7:_spark(Vector2(268+125*i,126+sin(i*9.0+age*2)*19),Color(LIGHT,.55+.45*sin(i+age*3)))
	else:
		_box(0,0,1280,544,Color("f487381c"))
		# Mortarboards are staggered, with gravity and a separately swinging tassel.
		if not frames.is_empty():
			for i in 7:
				var t:=clampf((age-.3-.17*i)/2.25,0,1)
				var y:=630-(375+i%3*59)*4*t*(1-t)
				if y>585:continue
				_camera(Vector2(70+i*184+t*58,y),3+i%2,(t-.5)*(1.6 if i%2 else -1.4))
				_box(-9,0,18,7,NIGHT)
				for j in range(-6,7):
					var w:=18-absi(j)*2
					_box(-w,j,w*2,1,Color("41304c") if j<4 else NIGHT)
				_box(-1,-1,3,3,AMBER)
				draw_line(Vector2.ZERO,Vector2(13,2),AMBER,1)
				var tip:=Vector2(13+sin(11*t)*4,13)
				draw_line(Vector2(13,2),tip,AMBER,1)
				draw_rect(Rect2(tip-Vector2(1,1),Vector2(3,4)),AMBER)
		_camera()
		_leaves()

func _lake():
	# Four-pixel dusk panorama. The reflection breaks apart with the ripples.
	_camera(Vector2.ZERO,4)
	for y in 82:
		_box(0,y,320,1,Color("6b628e").lerp(Color("ffb773"),y/81.0))
	for j in range(-15,16):
		var h:=roundi(sqrt(226-j*j))
		_box(210-h,56+j,2*h+1,1,LIGHT)
	for i in 14:
		var x:=floorf(fposmod(31*i-age*(1+i%3),355))-33
		_box(x,21+i*13%36,16+i%4*6,1,Color("ffdbac88"))
	for band in 2:
		for x in range(0,320,2):
			var top:=roundi(59+band*10+sin(x*.047+band)*6+cos(x*.113)*3)
			_box(x,top,2,82-top,Color("975878") if band==0 else Color("483e63"))
	for x in range(0,320,7):
		var h:=6+(x*7)%12
		for n in 4:
			_box(x-n,78-h+n*4,2+n*2,5,Color("353351"))
	for y in range(80,136):
		_box(0,y,320,1,Color("ad7984").lerp(Color("295473"),(y-80)/56.0))
		var dx:=roundi(sin(y*7.0+age*2)*8)
		if y%3!=0:_box(200+dx,y,12+(19*y)%23,1,Color("ffce858c"))
	for i in 86:
		_box(floorf(fposmod(i*43+age*4+i%3,329))-9,83+i*29%53,3+i%9,1,Color("ffe3b865"))
	for i in 8:
		_box(0,107+i*4,100-i*5,4,Color("402840"))
		_box(0,107+i*4,99-i*5,3,Color("956055"))
		_box(0,107+i*4,99-i*5,1,Color("e99660"))
	for x in [14,73]:
		_box(x,94,6,29,Color("40283e"))
		_box(x,94,6,2,AMBER)
		_box(x,96,2,24,Color("ac6453"))
	# A folded boat drifts past the pier, with a broken reflection.
	var boat:=roundf(152+33*sin(age*.32))
	var water:=roundf(110+1.4*sin(age*2.3))
	for i in 6:
		_box(boat-10+i,water+i,21-2*i,1,LIGHT if i<3 else AMBER)
		_box(boat-5+i,water-i,11-2*i,1,Color("ffe9b0"))
	_box(boat-8,water+7,19,1,Color("ffe9b076"))
	_camera()

func _court():
	draw_texture_rect(photo,Rect2(0,-32,1280,608),false)
	_box(0,0,1280,544,Color("4023353c"))
	var t:=fposmod(age,3.6)/3.6
	var x:=lerpf(164,1100,t)
	var bounce:=1.0-pow(2*fposmod(3*t,1)-1,2)
	var y:=436-bounce*(310-150*t)
	draw_set_transform(origin+Vector2(x,475)*zoom,0,Vector2(45-17*bounce,10)*zoom)
	draw_circle(Vector2.ZERO,1,Color("24182e88"))
	_camera(Vector2(x,y),3.5,t*TAU*2)
	Paper._ball(self,0,0,scene.sport)
	_camera()

func _stage():
	_camera(Vector2(0,52),8)
	Sets._stage(self,80,minf(1.0,age*.46),scene.choice)
	_camera()
	for i in 16:
		var p:=Vector2(80*i+sin(age+i)*14,200+sin(i*4.6+age*1.7)*69)
		_spark(p.round(),Color(LIGHT,.45+.4*sin(i+age*3)))
	for row in 3:
		for i in 17:
			var x:=i*84-row%2*42
			var y:=380+row*63
			_box(x+3,y,74,67,NIGHT)
			_box(x+8,y+5,64,59,Color("88374a").darkened(row*.17))
			_box(x+10,y+5,60,4,Color("cb694e").darkened(row*.2))

func _snapshot():
	var drift:=sin(age*.55)*14
	draw_texture_rect(photo,Rect2(-44+drift,-180,1368,980),false)
	_box(0,0,1280,544,Color("341d35a8"))
	_camera(Vector2(640 if not portrait else 502,292+5*sin(age)),1,-.045)
	_box(-278,-196,566,424,NIGHT)
	_box(-286,-205,566,424,LIGHT)
	draw_texture_rect(photo,Rect2(-271,-190,536,367),false)
	_box(-69,-220,132,38,Color("e2ba6ec9"))
	_box(-66,-218,126,3,Color("fff0cb99"))
	if portrait:
		_camera(Vector2(920,321+4*cos(age)),1,.08)
		_box(-149,-165,317,358,NIGHT)
		_box(-156,-173,317,358,Color("fff6da"))
		_box(-141,-158,286,286,Color("edb477"))
		var extent:=portrait.get_size()
		extent*=286/maxf(extent.x,extent.y)
		draw_texture_rect(portrait,Rect2(Vector2(2,-15)-extent*.5,extent),false)
		_box(-68,-190,138,36,Color("c4d4bce6"))
		_box(-120,151,166,4,Color("cb9572"))
		_box(96,145,15,14,Color("ab3941"))
	_camera()
	_leaves()

func _draw():
	if scene.is_empty():return
	var full:=not frames.is_empty()
	zoom=1.0 if full else minf((size.x-16)/1280.0,(size.y-16)/544.0)
	if zoom<=0:return
	origin=Vector2.ZERO if full else ((size-FRAMES*zoom)*.5).round()
	draw_rect(Rect2(Vector2.ZERO,size),NIGHT)
	_camera()
	match scene.scene:
		"ticket","gate":_school()
		"lake":_lake()
		"stage":_stage()
		"court":_court()
		_:_snapshot()
	draw_set_transform(Vector2.ZERO)
	if not full:
		var cut:=ceilf(origin.y)
		_box(0,0,size.x,cut,NIGHT)
		_box(0,size.y-cut,size.x,cut,NIGHT)
		for i in range(14,int(size.x)-12,24):
			for y in [cut*.5,size.y-cut*.5]:_box(i,roundf(y)-3,11,6,LIGHT)
		return
	var fade:=1-smoothstep(0,.25,minf(age,duration-age))
	_box(0,0,1280,544,Color(NIGHT,fade))
	_box(0,544,1280,176,NIGHT)
	_box(28,20,minf(1220,ribbon.get_theme_default_font().get_string_size(ribbon.text,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+45),57,Color("261931e8"))
	_box(28,20,5,57,AMBER)
	_box(0,544,1280,5,Color("764154"))
	_box(0,544,1280*(index+age/duration)/frames.size(),5,AMBER)
	for n in range(1,frames.size()):_box(floorf(1280.0*n/frames.size()),544,3,5,NIGHT)
