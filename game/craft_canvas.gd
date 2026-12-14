extends Control

# 面板离树时立即停止时钟和输入。长期持有的游戏只保留当前这一局。
const Pixel=preload("res://game/craft_pixels.gd")
const WIDTH=1064
const HEIGHT=430
const INK=Pixel.INK
const CREAM=Pixel.PAPER
const SUN=Pixel.GOLD
const MINT=Pixel.BLUE
const ROSE=Pixel.RED
var host
var game
var report:Callable
var cancel:Callable
var info:Label
var row:HBoxContainer
var clock:=0.0
var active:=true
var score:=-1
var choice:=0
var zoom:float:
	get:return minf(size.x/float(WIDTH),size.y/float(HEIGHT))
var stack
var theme_id:=0

func mount(app,controller,title:String,done:Callable,back:Callable,theme_index:int):
	host=app
	game=controller
	report=done
	cancel=back
	theme_id=theme_index
	stack=app.panel(title,leave,1120,674)
	stack.add_theme_constant_override("separation",8)
	# ScrollContainer 的内容按最小高度布局。用完整画板分配绘制与触控区域。
	custom_minimum_size=Vector2(WIDTH,HEIGHT)
	size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	clip_contents=true
	size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	stack.add_child(self)
	info=app.text(stack,"",19,app.TEAL,true)
	info.custom_minimum_size.y=52
	info.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	stack.add_child(row)

func live() -> bool:
	return active and is_inside_tree() and game.view==self

func leave():
	if not live():return
	active=false
	if cancel.is_valid():cancel.call()

func claim():
	if not live() or score<0:return
	active=false
	if report.is_valid():report.call(score,choice)

func result(points:int,style:int,message:String):
	if not live() or score>=0:return
	score=clampi(points,0,3)
	choice=style
	info.text=message
	if score>0:Music.chime(1 if score==3 else 2)
	else:Music.fx(2)
	options([[Book.pick("再试一次","Retry"),game.retry],[Book.pick("完成","Finish") if score>0 else Book.pick("接受这次结果","Keep this result"),claim,true]])

func options(items:Array):
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	for item in items:
		var btn=host.action(row,item[0],item[1],item.size()>2 and item[2])
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size.y=52
		btn.add_theme_font_size_override("font_size",20)
		btn.focus_mode=Control.FOCUS_ALL
		Pixel.style(btn,Pixel.RED if item.size()>2 and item[2] else Pixel.DEEP)
	host.arcade.decorate(stack,theme_id,0)

func _process(delta:float):
	if not live():return
	clock+=delta
	if score<0:game.tick(delta)
	queue_redraw()

func _unhandled_key_input(event:InputEvent):
	if not live() or not event.pressed or event.echo or event.keycode==KEY_ESCAPE:return
	var viewport=get_viewport()
	var key:int=event.keycode
	if score>=0:
		if key==KEY_R:game.retry()
		elif key in [KEY_ENTER,KEY_KP_ENTER]:claim()
		else:return
	elif not game.key(key):return
	viewport.set_input_as_handled()

func _gui_input(event:InputEvent):
	if not live() or score>=0:return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton):return
	if event is InputEventMouseButton and (event.button_index!=MOUSE_BUTTON_LEFT or event.device==InputEvent.DEVICE_ID_EMULATION):return
	if not event.pressed or zoom<=0:return
	var pos:Vector2=event.position/zoom
	if not Rect2(0,0,WIDTH,HEIGHT).has_point(pos):return
	accept_event()
	game.tap(pos)

func _draw():
	if not live():return
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*zoom)
	game.paint(self)
	draw_set_transform(Vector2.ZERO)

func box(x:float,y:float,w:float,h:float,tint:Color):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),tint)

func stroke(a:Vector2,b:Vector2,tint:Color,thick:=3.0):
	draw_line(a.round(),b.round(),tint,thick)

func label(s:String,x:float,y:float,width:float,px:=18,color:=CREAM):
	draw_string(Book.body_font(),Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

func star(x:float,y:float,r:float,c:Color):
	box(x-r,y-1,r*2+1,3,c)
	box(x-1,y-r,3,r*2+1,c)
	box(x-2,y-2,5,5,c)

func disc(x:float,y:float,r:int,color:Color):
	for i in range(-r,r,2):
		var dx:=roundi(sqrt(maxi(0,r*r-i*i)))
		if dx:box(x-dx,y+i,dx*2,2,color)

func person(id:int,x:float,feet:float,power:float,mirror:=false):
	Pixel.actor(self,id,Vector2(x,feet),4,clock,power,mirror,zoom)
