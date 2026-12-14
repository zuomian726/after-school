extends Control

# All input coordinates are local to this Control, including letterboxed
# phone displays. The upper strip and action buttons stay outside the court.
const INK=Color("191633")
const RED=Color("f75241")
const TEAL=Color("49dce5")
const PAPER=Color("fff1d1")
const PEARL=Color("fff9e2")
const GOLD=Color("ffcf46")
const MINT=Color("49dce5")
const PINK=Color("ff9991")
const SKY=Color("49dce5")
const DARK=Color("203457")
const TEAM=[GOLD,PEARL,MINT]
const UNIFORM=[Color("dd9035"),Color("f75241"),Color("137791"),Color("465082"),Color("535e93")]
const JERSEY=["5","10","1","3","8"]
const NAMES=["mason","me","ethan"]
var game
var font:Font
var buttons={}
var custom_ink={}
var finger=-1
var revision=0
var hair:Color
var skin:Color
var ponytail=false
var specs=false

func _ready():
	font=Book.body_font()
	accessibility_name=tr2("第十球 · 半场配合","Shot Ten · Half court")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_STOP
	var look=Book.hero.look
	shape_player(look)
	clip_contents=true

func shape_player(look:Dictionary):
	hair=Color(Book.db.hair[look.hair])
	skin=Color(Book.db.skin[look.skin])
	ponytail=look.get("long",false)
	specs=look.get("glasses",false)

func _process(delta:float):
	if not game.active or game.view!=self:return
	# Keep low frame rates from moving the release marker past a whole band.
	var remaining=minf(delta,.10)
	while remaining>.00001:
		var step=minf(remaining,1.0/60.0)
		game.tick(step)
		remaining-=step
	queue_redraw()

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game!=null and game.active and game.view==self:
		reset_input()
		game.keys.clear()
		game.destination=Vector2.INF
		game.lift(Vector2.ZERO,true)

func reset_input():
	finger=-1

func _input(event):
	if not game.active or game.view!=self:return
	# Godot emulates the mouse only for the first finger. Preserve the
	# movement finger when another thumb hits Dash, even in a letterbox.
	if event is InputEventScreenTouch and event.pressed and finger!=-1 and event.index!=finger and buttons.has("dash"):
		var dash_button=buttons.dash
		var here=dash_button.get_global_transform_with_canvas().affine_inverse()*event.position
		if Rect2(Vector2.ZERO,dash_button.size).has_point(here):
			get_viewport().set_input_as_handled()
			game.command("dash",game.session)
			return
	if not event is InputEventKey:return
	var viewport=get_viewport()
	var code=event.keycode if event.keycode else event.physical_keycode
	if game.key(code,event.pressed,event.echo):viewport.set_input_as_handled()

func _gui_input(event):
	if not game.active or game.view!=self:return
	if not (event is InputEventMouseButton or event is InputEventMouseMotion or event is InputEventScreenTouch or event is InputEventScreenDrag):return
	var p=event.position-Vector2(0,game.BOARD_Y)
	var touch=event is InputEventScreenTouch or event is InputEventScreenDrag
	var id=event.index if touch else -2
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		if finger!=id:return
		game.motion(p)
	elif event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT:return
	elif event.pressed:
		if finger!=-1 or p.y<0 or p.y>game.HEIGHT:return
		finger=id
		game.press(p)
	elif finger==id:
		finger=-1
		game.lift(p,event.canceled)
	else:return
	accept_event()

func tr2(zh:String,en:String) -> String:
	return game.t(zh,en)

func _clicked(id:String,version:int,stamp:int):
	if revision==version and game.view==self and is_inside_tree():
		game.command(id,stamp)

func _button(id:String,label:String,x:int,w:int,primary=false,y:int=558,h:int=65):
	var btn=game.host.action(self,label,_clicked.bind(id,revision,game.session),primary)
	btn.position=Vector2(x,y)
	btn.custom_minimum_size=Vector2(w,h)
	btn.size=Vector2(w,h)
	btn.name=id
	btn.accessibility_name=label
	btn.add_theme_font_size_override("font_size",20)
	buttons[id]=btn
	custom_ink[id]=null
	_tint(id,GOLD if primary else PAPER)
	btn.add_theme_color_override("font_color",INK)
	btn.add_theme_color_override("font_hover_color",INK)
	btn.add_theme_color_override("font_pressed_color",INK)

func actions():
	revision+=1
	match game.phase:
		game.Phase.PLAN:accessibility_description=tr2("按 1、2、3 选人，上下键选排，回车上场。","Select with 1, 2, 3. Choose rows with up and down. Enter to play.")
		game.Phase.RUN:accessibility_description=tr2("点地面或用方向键依次跑过两个标记，Shift 冲刺。","Tap the floor or use arrows to reach both markers in order. Shift to dash.")
		game.Phase.SET:accessibility_description=tr2("低音传球按 E，高音投篮按空格。时机会循环。","Press E on the low note to pass, Space on the high note to shoot. The cue repeats.")
		game.Phase.FLIGHT:accessibility_description=tr2("传球","Pass") if game.last_action==1 else tr2("投篮","Shot")
		game.Phase.REVIEW:accessibility_description=game.comments()
	for button in buttons.values():
		remove_child(button)
		button.queue_free()
	buttons.clear()
	custom_ink.clear()
	_button("back",tr2("退出","Exit"),1021,127,false,0,49)
	match game.phase:
		game.Phase.PLAN:
			for i in 3:_button(NAMES[i],str(i+1)+"   "+game.player_name(i),i*187,175)
			_button("reset",tr2("清空  R","Clear  R"),600,161)
			_button("go",tr2("上场跑位   Enter","Take the floor   Enter"),776,374,true)
		game.Phase.RUN:
			_button("board",tr2("重画路线   R","Redraw   R"),0,242)
			_button("dash",tr2("冲刺  Shift","Dash  Shift"),795,355)
		game.Phase.SET:
			_button("board",tr2("重画路线   R","Redraw   R"),0,242)
			_button("pass",tr2("传给伊森   E","Pass to Ethan   E"),263,431)
			_button("shoot",tr2("自己投篮   空格","Shoot   Space"),711,439)
		game.Phase.REVIEW:
			_button("retry",tr2("重打这一球   R","Retry play   R"),0,304)
			if game.round_id<2:
				_button("next",tr2("画下一球   Enter","Plan next play   Enter"),726,424,true)
			else:
				_button("again",tr2("重打三球","Replay all three"),324,290)
				_button("submit",tr2("完成挑战   Enter","Finish   Enter"),726,424,true)
	refresh_buttons()

func _tint(id:String,color:Color):
	if custom_ink[id]==color:return
	custom_ink[id]=color
	var btn=buttons[id]
	for state in ["normal","hover","pressed"]:
		var fill=color if state=="normal" else color.lightened(.18) if state=="hover" else GOLD
		var style=game.host.skin(fill,INK)
		style.set_corner_radius_all(0)
		style.set_border_width_all(4)
		style.shadow_color=Color("50356a")
		style.shadow_offset=Vector2(0,5)
		btn.add_theme_stylebox_override(state,style)

func refresh_buttons():
	if game.phase==game.Phase.PLAN:
		for i in 3:
			_tint(NAMES[i],TEAM[i] if game.selected==i and i!=1 else SKY if game.selected==i else PAPER)
			buttons[NAMES[i]].text=("%d   "%(i+1))+game.player_name(i)+("   ✓" if game.lanes[i]>=0 else "")
			var lane=int(game.lanes[i])
			var rows=[tr2("上排","Top"),tr2("中排","Middle"),tr2("下排","Bottom")]
			var status=rows[lane] if lane>=0 else tr2("未设置","Not placed")
			buttons[NAMES[i]].accessibility_name=buttons[NAMES[i]].text+" "+status
			buttons[NAMES[i]].accessibility_description=tr2("掩护位置在","Screen row is ")+rows[game.GUARD[game.round_id]]
	elif game.phase==game.Phase.RUN:
		_tint("dash",GOLD if game.rest<=0 else Color("bcadce"))
	elif game.phase==game.Phase.SET:
		for i in [1,2]:
			var hit=game.phase==game.Phase.SET and game.in_window(i)
			_tint("pass" if i==1 else "shoot",(MINT if i==1 else GOLD) if hit else PAPER)

func box(x:float,y:float,w:float,h:float,paint:Color):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),paint)

func label(s:String,at:Vector2,span:float,color:Color,px:int=20,align:int=HORIZONTAL_ALIGNMENT_LEFT):
	var extent=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if extent>span:px=maxi(13,floori(px*span/extent))
	draw_string(font,at.round(),s,align,span,px,color)

func center(s:String,x:float,y:float,w:float,color:Color,px:int=19):
	label(s,Vector2(x-w*.5,y),w,color,px,HORIZONTAL_ALIGNMENT_CENTER)

func tile(pos:Vector2,w:int,h:int,color:Color):
	var x=pos.x-w*.5
	var y=pos.y-h*.5
	box(x+4,y,w-8,h,color)
	box(x,y+4,w,h-8,color)

func dash(a:Vector2,b:Vector2,color:Color,offset:float=0.0):
	var d=a.direction_to(b)
	var length=a.distance_to(b)
	var i=offset
	while i<length:
		draw_line((a+d*i).round(),(a+d*minf(i+11,length)).round(),color,4)
		i+=20

func _draw():
	if game==null or not game.active or game.view!=self:return
	header()
	draw_set_transform(Vector2(0,game.BOARD_Y))
	if game.phase==game.Phase.PLAN:blueprint()
	else:gym()
	draw_set_transform(Vector2.ZERO)
	bottom()

func header():
	label(tr2("第十球","Shot Ten"),Vector2(2,34),145,GOLD,30)
	var stage=tr2("梅森的战术板","Mason's board")
	if game.phase in [game.Phase.RUN,game.Phase.SET]:stage=tr2("半场配合","Half court")
	elif game.phase==game.Phase.FLIGHT:stage=tr2("出手","In flight")
	elif game.phase==game.Phase.REVIEW:stage=tr2("复盘","Recap")
	label(stage,Vector2(158,29),233,TEAL,22)
	for i in 3:
		var color=GOLD if i==game.round_id else Color("d9bf95")
		if i<game.results.size():color=TEAL if game.results[i] else RED
		var x=462+i*89
		tile(Vector2(x,24),77,39,color)
		var mark=""
		if i<game.results.size():mark=" ✓" if game.results[i] else " ×"
		center(str(8+i)+mark,x,31,74,INK,21)
	label(tr2("命中  ","Made  ")+"%d / 3"%game.results.count(true),Vector2(731,33),163,PEARL,22)
	label("%04d PTS   ×%d"%[game.points_total(),game.combo()],Vector2(158,52),228,GOLD,17)
	if game.help:
		tile(Vector2(945,24),112,35,Color("cfebd3"))
		center(tr2("助力 +","Help +")+str(game.help),945,31,102,INK,18)

func blueprint():
	box(0,0,1152,388,INK)
	box(4,4,1144,380,Color("49dce5"))
	box(10,10,1132,368,DARK)
	for x in range(21,1142,28):box(x,11,1,366,Color("2b4369"))
	for y in range(19,378,28):box(10,y,1132,1,Color("2b4369"))
	for i in 50:
		var x=21+(i*83)%1088
		box(x,13+i*67%358,4+i%21,2,Color("d7fde710"))
	var faint=Color("e1efd533")
	draw_rect(Rect2(28,50,1096,308),faint,false,3)
	draw_arc(Vector2(28,204),117,-PI/2,PI/2,20,faint,3)
	draw_arc(Vector2(1094,204),162,PI/2,PI*1.5,32,faint,3)
	draw_rect(Rect2(923,140,201,128),faint,false,3)
	draw_circle(Vector2(923,204),63,faint,false,3)
	draw_circle(Vector2(1064,204),16,GOLD,false,4)
	box(1082,168,4,72,PEARL)
	box(1023,376,53,6,PEARL)
	box(1086,375,29,7,GOLD)
	var headings=[tr2("掩护","Screen"),tr2("出手","Release"),tr2("接应","Cut")]
	for i in 3:
		var x=game.COL[i]
		tile(Vector2(x,31),211,32,Color("191633"))
		center(game.player_name(i)+"  ·  "+headings[i],x,38,206,TEAM[i],19)
		if game.selected==i:box(x-68,48,136,3,TEAM[i])
		for j in 3:
			var p=game.slot(i,j)
			var hot=j==game.GUARD[game.round_id]
			var col=GOLD if hot and i==0 else PINK if hot else TEAM[i]
			if hot:
				tile(p,102,63,Color("6a5833") if i==0 else Color("593e41"))
				if i>0:
					for sign_x in [-1,1]:
						draw_line(p+Vector2(35*sign_x,-9),p+Vector2(46*sign_x,9),PINK,4)
						draw_line(p+Vector2(35*sign_x,9),p+Vector2(46*sign_x,-9),PINK,4)
				else:
					for sign_x in [-1,1]:box(p.x+sign_x*42-3,p.y-15,6,30,GOLD)
			var glow=game.drag==i and game._row(game.pointer.y)==j
			draw_circle(p,30+(3*sin(game.age*5) if game.selected==i else 0),col if glow or hot or game.selected==i else Color("6f9d92"),false,4 if glow else 2)
			draw_circle(p,5,col)
	# Draw the exact path that will be used on court.
	for id in [0,2,1]:
		if game.lanes[id]<0 and game.drag!=id:continue
		var start=game.START[id]
		var end=game.token(id)
		if id==1 and game.lanes[0]>=0 and game.lanes[1]>=0:
			var elbow=game.waypoint(0)
			dash(start,elbow,PEARL,fposmod(game.age*28,20))
			start=elbow
			draw_circle(start,9,GOLD)
		dash(start,end,TEAM[id],fposmod(game.age*28,20))
		draw_circle(game.START[id],12,TEAM[id],false,3)
	for i in 3:
		if i!=game.drag:chip(i)
	if game.drag>=0:chip(game.drag)
	center(tr2("起点","Start"),109,38,140,Color("c2ded3"),18)
	center(tr2("篮筐","Hoop"),1063,263,95,GOLD,17)

func chip(id:int):
	var p=game.token(id)
	var chosen=game.selected==id
	if chosen:draw_circle(p,35,TEAM[id],false,3)
	draw_circle(p+Vector2(0,4),30,Color("0a2626"))
	draw_circle(p,29,INK)
	draw_circle(p,26,TEAM[id])
	center(str(id+1),p.x,p.y+8,49,INK,24)
	if game.lanes[id]<0 and game.drag!=id:
		center(game.player_name(id),p.x,p.y+52,133,TEAM[id],18)

func _stands():
	box(0,0,1152,60,INK)
	box(4,4,1144,39,Color("4d405a"))
	for i in 32:
		var x=17+i*36
		var y=20+int(2*sin(game.age*2+i*1.2))
		if game.phase==game.Phase.FLIGHT and game.made and game.ball_time>=game.shot_duration():
			y-=absi(int(9*sin(i+game.age*10)))
		var face=[Color("e99f68"),Color("ffd1a0"),Color("ae7055")][i%3]
		box(x-9,y-10,18,15,INK)
		box(x-7,y-6,14,13,face)
		box(x-4,y-1,2,3,INK)
		box(x+3,y-1,2,3,INK)
		box(x-12,y+8,24,19,[Color("bf5258"),Color("417c80"),Color("db964d"),Color("8b6992")][i%4])
		if i%4==1:box(x-11,y-10,24,4,GOLD)
	box(4,40,1144,17,Color("392769"))
	box(4,40,1144,4,Color("ffc078"))
	for x in [154,501,848]:
		box(x,3,149,48,Color("bc3449"))
		box(x,4,4,47,GOLD)
		box(x+145,4,4,47,GOLD)
		center("MAPLEWOOD",x+75,32,133,PAPER,18)

func floorboards():
	box(0,0,1152,388,INK)
	_stands()
	box(5,55,1142,328,Color("974740"))
	box(18,61,1116,316,Color("ba7245"))
	for row in 16:
		var left=19
		while left<1134:
			var w=mini(1134-left,98+(row*37+left*17)%107)
			var tint=[Color("eaa057"),Color("e49753"),Color("f2ad61"),Color("ec9c50")][(row+left)%4]
			box(left,62+row*19,w-2,18,tint)
			if w>35:box(left+7,64+row*19,w-26,2,Color("ffe28755"))
			left+=w
	box(19,366,1114,10,Color("d58b47"))
	box(830,144,293,131,Color("b95043"))
	var line=Color("ffebba")
	draw_rect(Rect2(34,68,1089,294),line,false,4)
	draw_arc(Vector2(36,215),127,-PI*.5,PI*.5,36,line,4)
	draw_arc(Vector2(1044,214),289,PI-.53,PI+.53,40,line,4)
	draw_rect(Rect2(830,144,293,131),line,false,4)
	draw_circle(Vector2(830,210),65,line,false,4)
	draw_arc(Vector2(1062,214),65,PI*.5,PI*1.5,28,line,4)
	for x in [881,933,985,1037]:
		box(x,137,6,10,line)
		box(x,272,6,10,line)
	for x in [173,544,927]:
		draw_colored_polygon(PackedVector2Array([Vector2(x,57),Vector2(x+112,57),Vector2(x-8,374),Vector2(x-120,374)]),Color("fffcba1d"))

func basket():
	box(1100,109,19,128,INK)
	box(1104,110,7,112,Color("96b9bd"))
	box(1089,210,39,42,RED)
	box(1089,212,6,38,Color("cf5263"))
	box(1071,74,23,95,INK)
	box(1074,78,15,85,PEARL)
	box(1076,115,7,31,RED)
	box(1065,150,21,6,INK)
	var stretch=0.0
	if game.phase==game.Phase.FLIGHT and game.made:
		stretch=maxf(0,1-absf(game.ball_time-game.shot_duration()-.11)*7)
	for i in 6:
		var x=1023+i*9
		var y=183+stretch*13
		var shift=stretch*9
		draw_line(Vector2(x,154),Vector2(1031+i*6+shift,y),PEARL,3)
		if i<5:draw_line(Vector2(x+9,154),Vector2(1031+i*6+shift,y),PEARL,2)
	box(1030+stretch*9,181+stretch*13,33,3,PEARL)
	box(1017,148,57,10,INK)
	box(1019,149,53,6,Color("fb5328"))
	box(1020,149,47,2,GOLD)

func _ring(p:Vector2,index:int):
	var current=game.gate==index
	var passed=game.gate>index
	var col=MINT if passed else GOLD if current else PEARL
	var radius=33+(4*sin(game.age*6) if current else 0)
	draw_circle(p,radius+2,Color("51273b92"))
	draw_circle(p,radius,INK,false,6)
	draw_circle(p,radius,col,false,4)
	center("✓" if passed else str(index+1),p.x,p.y+9,61,col,24)

func routes():
	var first=game.waypoint(0)
	var second=game.waypoint(1)
	dash(game.START[1],first,Color("fff8ccbd"),fposmod(game.age*30,20))
	dash(first,second,Color("fff8ccbd"),fposmod(game.age*30,20))
	if game.phase==game.Phase.RUN:
		_ring(first,0)
		_ring(second,1)
		var next=game.waypoint(game.gate)
		var vector=game.runner.direction_to(next)
		var lead=game.runner+vector*45
		if game.runner.distance_to(next)>110:
			for i in [1,-1]:draw_line(lead,lead-vector*13+vector.orthogonal()*8*i,TEAL,5)
		if game.destination!=Vector2.INF:
			draw_circle(game.destination,13,TEAL,false,3)
	elif game.phase==game.Phase.SET:
		var assist=game.in_window(1)
		var shoot=game.in_window(2)
		if assist:dash(game.runner-Vector2(0,26),game.ethan-Vector2(0,26),TEAL,fposmod(game.age*70,20))
		if shoot:draw_circle(game.RIM,44+sin(game.age*11)*3,GOLD,false,5)
		draw_circle(game.ethan,35,MINT if assist else Color("174d45ac"),false,5)
		draw_circle(game.runner,36,GOLD if shoot else Color("97344eac"),false,5)

func _stripe(a:Vector2,b:Vector2,c:Color,w:float):
	draw_line(a.round(),b.round(),INK,w+4)
	draw_line(a.round(),b.round(),c,w)
	box(b.x-w*.5,b.y-w*.5,w,w,c)

func _jump(id:int) -> float:
	if game.phase!=game.Phase.FLIGHT:return 0
	var start=.42 if id==2 and game.last_action==1 and game.made else 0.0
	if (id==1 and game.last_action==2) or (id==2 and start>0) or id==3:
		return 17*sin(PI*clampf((game.ball_time-start)/.51,0,1))
	return 0

func _athlete(id:int,p:Vector2):
	var phase=game.steps[id] if id<3 else game.live*9+id*2
	var moving=game.running[id] if id<3 else game.phase==game.Phase.RUN
	var step=sin(phase) if moving else 0.0
	var jump=_jump(id)
	var bob=absi(int(step*3)) if moving else roundi(sin(game.age*2.6+id)*1.25)
	var kit=UNIFORM[id]
	var face=[Color("f6ac79"),skin,Color("b96d4e"),Color("f6c987"),Color("aa6b56")][id]
	var locks=[Color("653933"),hair,Color("402736"),Color("583038"),Color("27233a")][id]
	var turn=1 if id in [0,1] else -1
	var scale_body=.86+clampf((p.y-80)/270,.0,1.0)*.19
	draw_set_transform(p.round()+Vector2(0,game.BOARD_Y),0,Vector2(scale_body*turn,scale_body))
	tile(Vector2(0,1),54,12,Color("5825367a"))
	var lean=3 if moving else 0
	var lift=roundf(jump)+bob
	for d in [-1,1]:
		var foot_x=roundf(7*d+step*d*13)
		var foot_y=-4-lift-maxf(0,-d*step*8)
		var knee=Vector2(7*d+step*d*6+3,-15-lift)
		_stripe(Vector2(d*6,-27-lift),knee,face,8)
		_stripe(knee,Vector2(foot_x,foot_y),PEARL,6)
		box(foot_x-6,foot_y-3,17,8,INK)
		box(foot_x-4,foot_y-3,13,5,kit.lightened(.26))
	var pose=Vector2(lean,-lift)
	var reach=(id==2 and game.phase==game.Phase.SET and game.in_window(1)) or jump>1
	for d in [-1,1]:
		var hand=Vector2(20*d,-29+step*d*9)
		if id==0 and not moving:hand=Vector2(14*d,-35)
		if id==1 and game.phase in [game.Phase.RUN,game.Phase.SET] and d==1:
			hand=Vector2(24,-22-10*absf(sin(game.dribble*PI)))
		if reach or id>=3:hand=Vector2(23*d,-65 if reach else -46+sin(game.live*5+d)*7)
		if id==1 and game.phase==game.Phase.FLIGHT and game.last_action==1:hand=Vector2(23,-43+4*d)
		var elbow=Vector2(20*d,(hand.y-42)*.5+5)
		_stripe(pose+Vector2(d*12,-43),pose+elbow,face,7)
		_stripe(pose+elbow,pose+hand,face,6)
		box(pose.x+hand.x-4,pose.y+hand.y-4,9,9,face)
	var x=pose.x
	var y=pose.y
	box(x-16,y-52,32,33,INK)
	box(x-14,y-50,28,29,kit)
	box(x-13,y-50,5,23,kit.lightened(.19))
	box(x-14,y-27,28,3,PEARL)
	box(x-2,y-24,4,6,INK)
	center(JERSEY[id] if turn==1 else "",x,y-31,26,PEARL,14)
	if turn==-1:
		box(x-9,y-42,18,4,PEARL)
		box(x-5,y-37,10,3,PEARL)
	if id==1 and ponytail:
		box(x-24,y-70,15,28,INK)
		box(x-21,y-65,10,19,locks)
		box(x-24,y-64,9,4,GOLD)
	box(x-16,y-76,34,24,INK)
	box(x-12,y-80,25,32,INK)
	box(x-12,y-70,28,17,face)
	box(x-8,y-53,19,4,face)
	box(x-16,y-64,8,9,face.darkened(.08))
	box(x-13,y-76,28,10,locks)
	box(x-9,y-79,17,4,locks)
	box(x-14,y-72,8,13,locks)
	box(x-10,y-75,12,3,locks.lightened(.23))
	if id==2:
		box(x-15,y-80,9,8,locks)
		box(x+4,y-82,9,10,locks)
		box(x-14,y-69,31,4,PAPER)
	elif id==0:
		box(x-1,y-70,11,7,locks)
		box(x+7,y-72,10,6,locks)
	var blink=fposmod(game.age+id*.68,3.21)<.13
	for eye in [0,10]:
		box(x+eye,y-62,4,2 if blink else 5,INK)
		if id==1 and specs:draw_rect(Rect2(x+eye-3,y-65,10,10),INK,false,2)
	box(x+5,y-54,6,2,INK)
	draw_set_transform(Vector2(0,game.BOARD_Y))
	if id<3:
		var name_y=p.y-88*scale_body-jump
		if name_y<13:name_y=p.y+19
		var w=81 if id!=1 else 61
		tile(Vector2(p.x,name_y),w,24,INK)
		center(game.player_name(id),p.x,name_y+6,w-6,TEAM[id],16)

func ball(p:Vector2):
	var x=roundf(p.x)
	var y=roundf(p.y)
	tile(Vector2(x,y),25,25,INK)
	tile(Vector2(x,y),21,21,Color("f27725"))
	box(x-10,y-1,20,3,INK)
	var shift=roundf(sin(game.age*8)*5)
	box(x+shift-1,y-10,3,20,INK)
	box(x-7,y-7,5,3,GOLD)
	box(x+3,y+5,5,3,Color("c74b27"))

func _arc(a:Vector2,b:Vector2,u:float,arc:float) -> Vector2:
	var t=clampf(u,0,1)
	var pos=a.lerp(b,t)
	pos.y-=4*t*(1.0-t)*minf(arc,minf(a.y,b.y)*.85)
	return pos

func _flight(t:float) -> Vector2:
	var from=game.runner+Vector2(23,-40)
	var rim=game.RIM if game.made else game.RIM+Vector2(-33,0)
	var total=game.shot_duration()
	if game.last_action==1:
		var catch_at=game.ethan+Vector2(-20,-40) if game.made else game.marker+Vector2(-9,-46)
		if t<.42:return _arc(from,catch_at,t/.42,25)
		if not game.made:return catch_at
		from=catch_at
		t-=.42
		total-=.42
	if t<total:return _arc(from,rim,t/total,120)
	var after=t-total
	if game.made:return rim+Vector2(0,after*185+after*after*196)
	return rim+Vector2(-299*after,830*after*after-224*after)

func burst(at:Vector2,progress:float):
	for i in 12:
		var ray=Vector2.RIGHT.rotated(i*TAU/12)
		for p in 5:
			var pt=at+ray*(10+progress*58+p*4)
			box(pt.x-3,pt.y-3,8,8,INK)
			box(pt.x-1,pt.y-1,5,5,GOLD if i%2 else MINT)

func gym():
	floorboards()
	routes()
	basket()
	if game.phase==game.Phase.RUN and game.dash>0:
		var travel=game.runner.direction_to(game.destination) if game.destination!=Vector2.INF else game.runner.direction_to(game.waypoint(game.gate))
		for k in [3,2,1]:
			var ghost=(game.runner-travel*18*k).round()
			tile(ghost-Vector2(0,57),28,25,Color("49dce580"))
			tile(ghost-Vector2(0,29),23,29,Color("f7524166"))
		for n in 7:
			var length=30+int(game.age*160+n*21)%53
			var pos=game.runner-Vector2(0,11+n*8)-travel*23
			draw_line(pos.round(),(pos-length*travel).round(),GOLD if n%2 else TEAL,4)
	if game.sparks>0:
		burst(game.waypoint(game.gate-1),1-game.sparks/.31)
	var people=[game.mason,game.runner,game.ethan,game.defense,game.marker]
	var order=[0,1,2,3,4]
	order.sort_custom(func(a,b):return people[a].y<people[b].y)
	for i in order:_athlete(i,people[i])
	if game.phase in [game.Phase.RUN,game.Phase.SET]:
		ball(game.runner+Vector2(26,-12-26*absf(sin(game.dribble*PI))))
	else:
		var time=game.ball_time
		if game.phase==game.Phase.FLIGHT:
			for i in range(4,0,-1):
				var p=_flight(maxf(0,time-.033*i))
				draw_circle(p,8-i,Color("ffe6a58a"))
		ball(_flight(time))
		if game.made and time>game.shot_duration():
			if game.phase==game.Phase.FLIGHT:burst(game.RIM,(time-game.shot_duration())*2)
			for i in 12:
				var a=i*TAU/12
				var spark=game.RIM+Vector2(cos(a),sin(a))*(39+64*(time-game.shot_duration()))
				box(spark.x,spark.y,6,6,MINT if i%2 else GOLD)
		if game.phase==game.Phase.REVIEW:
			var fill=TEAL if game.made else RED
			tile(Vector2(582,114),312,58,INK)
			tile(Vector2(582,110),306,54,fill)
			var score=tr2("命中！","Basket!") if game.made else tr2("被断球","Intercepted") if game.last_action==1 else tr2("弹框而出","Off the rim")
			center(score,582,120,280,INK if game.made else PEARL,27)
			if game.made:
				tile(Vector2(582,161),267,38,INK)
				center("+%d    %d COMBO"%[game.records.back(),game.combo()],582,169,252,GOLD,22)

func guidance() -> String:
	if -1 in game.lanes:
		return tr2("梅森  「数学课那张图还在。把我放进金格掩护，你和伊森分开跑，绕开红叉。」","Mason  “I've got our graph from math. Put me on gold to screen. Split up and avoid the red Xs.”")
	if not game.screened():return tr2("梅森  「金格是防守人的路线。我站那儿，能多挡他一会儿。」","Mason  “Gold is the defender's lane. Move me there and I'll buy us more time.”")
	if not game.spread():return tr2("伊森  「咱俩挤在一起了。换两条路，空当能大点。」","Ethan  “We're in the same lane. Split up and we'll have a longer opening.”")
	if not game.free_lane(1):return tr2("伊森  「我这边有人盯。把我挪开，或者你来投。」","Ethan  “I'm covered. Move me to a free lane or take the shot yourself.”")
	if not game.free_lane(2):return tr2("梅森  「你这边有人。试试换个出手位，也可以传给伊森。」","Mason  “You're marked. Try a different release spot, or pass to Ethan.”")
	return tr2("挡拆就位  ·  两边都有空当。上场后按 1 → 2 跑位，再决定谁出手。","Screen set. Both lanes are open. Run through 1 then 2 and decide who takes the shot.")

func meter():
	var x=18
	var span=1116
	box(x,497,span,41,Color("4b386a"))
	for action in [1,2]:
		var radius=game.window_size(action)*span
		var middle=x+game.WINDOW[action]*span
		var color=MINT if action==1 else GOLD
		box(middle-radius,501,2*radius,33,color)
		if game.in_window(action):box(middle-radius,539,2*radius,4,TEAL if action==1 else RED)
		center(tr2("传球 E","Pass E") if action==1 else tr2("投篮 空格","Shoot Space"),middle,524,radius*2-5,INK,18)
	var at=x+game.needle()*span
	box(at-6,490,12,55,INK)
	box(at-3,489,6,57,Color.WHITE)

func bottom():
	var headline=""
	var sub=""
	match game.phase:
		game.Phase.PLAN:
			headline=guidance()
			sub=tr2("拖动队员或点对应列的圆圈  ·  1 / 2 / 3 选人，↑ ↓ 定位，回车上场","Drag a player or tap a circle in their column.  1 / 2 / 3 select   ·   ↑ ↓ place   ·   Enter to play")
		game.Phase.RUN:
			var left=clampf(game.relay_time/(1.72+.35*game.help),0,1)
			center(tr2("连过两圈，扩大出手时机","Link the rings for a wider release window"),520,583,499,GOLD,18)
			if game.rest>0:
				box(808,630,327,5,Color("534377"))
				box(808,630,327*(1-game.rest/.95),5,TEAL)
			box(303,599,435,10,Color("593c61"))
			box(303,599,435*(left if game.gate else 1.0),10,MINT)
			headline=tr2("带球跑进金色圆圈  %d / 2","Dribble into the gold ring  %d / 2")%(game.gate+1)
			sub=tr2("点地面或拖动来跑位，也可使用 WASD / 方向键。到第二圈站稳，再按时机出球。","Tap or drag on court, or move with WASD / arrows. Plant your feet in ring 2 to time the release.")
		game.Phase.SET:
			var msg=tr2("白线进入蓝色按传球，进入金色按投篮。错过可等下一圈。","Pass on blue or shoot on gold. You can wait for the next sweep.")
			if game.round_id==2:msg=tr2("第十球由你决定。白线进蓝区传给伊森，进金区自己投。","Your call on shot ten. Pass on blue or take your own shot on gold.")
			if game.linked:msg=tr2("快攻！ ","FAST BREAK! ")+msg
			center(msg,576,482,1134,TEAL,21)
			meter()
			return
		game.Phase.FLIGHT:
			headline=tr2("球传向伊森……","Pass to Ethan…") if game.last_action==1 else tr2("你起跳出手……","You rise for the shot…")
			sub=tr2("梅森侧过身，给篮下留出一条路。","Mason turns to clear the lane.")
		game.Phase.REVIEW:
			headline=game.comments()
			if game.round_id==2:
				var play=tr2("传给伊森","Pass to Ethan") if game.last_action==1 else tr2("自己投篮","Take the shot")
				sub=tr2("第十球  ·  ","Shot ten  ·  ")+play+tr2("     完成后记录本次结果。","     Finish to keep this result.")
			else:sub=tr2("下一球防守会换边。重打只替换这一球的结果。","The defense shifts next play. Retrying replaces only this attempt.")
	if game.age<game.tip_until:headline=game.note
	center(headline,576,486,1142,GOLD if game.age<game.tip_until else PEARL,22)
	center(sub,576,527,1142,TEAL,19)
