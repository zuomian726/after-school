extends Control

const CHALK = Color("fff2cf")
const NIGHT = Color("191633")
const INK = Color("0d0c22")
const INDIGO = Color("39336b")
const SUN = Color("ffcf46")
const LEAF = Color("49dce5")
const FAINT = Color("554887")
const ROSE = Color("f75241")
const Ball=preload("res://game/film_paper.gd")
var task
var mode:="lesson"
var elapsed:=0.0
var points:=0
var combo:=0
var best:=0
var step:=0
var goal:=1
var progress:=0.0
var burst:=-1.0
var impact:=""
var success:=false
var formation:=0
var action:=-1
var sport:=0
var blocked:=false
var slow:=false
var last_beat:=-1
var blink:=-1
var lesson_page:Control

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents=true
	if mode=="lesson" and task!=null:
		# The lesson replaces its answer controls after each pick. Keep the beat
		# on the live sheet only, never in school records or a save.
		var panel=get_parent().get_parent() if get_parent() else null
		if panel is PanelContainer and panel.get_parent() and panel.get_parent().get_parent() is Control:
			lesson_page=panel.get_parent().get_parent()
			points=lesson_page.get_meta("beat_points",0)
			combo=lesson_page.get_meta("beat_combo",0)
			elapsed=lesson_page.get_meta("beat_clock",0.0)
			last_beat=lesson_page.get_meta("beat_last",-1)
		var pad:=Button.new()
		pad.name="BeatPad"
		pad.flat=true
		pad.focus_mode=Control.FOCUS_NONE
		pad.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		pad.accessibility_name=Book.pick("指针进入黄区时点按或按空格，获得节拍加分。","Tap or press Space in the gold zone for bonus points.")
		pad.tooltip_text=pad.accessibility_name
		for state in ["normal","hover","pressed","focus"]:pad.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		var key:=InputEventKey.new()
		key.keycode=KEY_SPACE
		pad.shortcut=Shortcut.new()
		pad.shortcut.events=[key]
		pad.pressed.connect(clap)
		add_child(pad)
		pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _exit_tree():
	if is_instance_valid(lesson_page):
		lesson_page.set_meta("beat_points",points)
		lesson_page.set_meta("beat_combo",combo)
		lesson_page.set_meta("beat_clock",elapsed)
		lesson_page.set_meta("beat_last",last_beat)

func setup_dash(steps:int,theme:int):
	mode="dash"
	goal=steps
	formation=theme
	custom_minimum_size=Vector2(0,126)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func setup_court(play:int,score:int,streak:int,game:int=-1):
	mode="court" if game<0 else "tv"
	formation=play
	sport=maxi(0,game)
	points=score
	combo=streak
	custom_minimum_size=Vector2(460,246) if game<0 else Vector2(0,130)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _process(delta:float):
	var frame:=floori(elapsed*30)
	elapsed+=delta
	burst-=delta
	progress=move_toward(progress,float(step)/goal,delta*2.8)
	if frame!=floori(elapsed*30):queue_redraw()

# Free timing bonus. It never costs a turn or changes the underlying task.
func _beat() -> float:
	return elapsed/(1.85 if slow else 1.10)

func on_beat() -> bool:
	return absf(fposmod(_beat(),1.0)-.5)<=.105

func strike(ok:bool,current:int=-1):
	if current>=0:step=current
	success=ok
	burst=.48
	if ok:
		combo+=1
		best=maxi(combo,best)
		var perfect:=on_beat()
		var gain:=(200 if perfect else 100)+mini(combo-1,9)*25
		points+=gain
		impact=(Book.pick("完美","PERFECT") if perfect else Book.pick("命中","HIT"))+" +%d"%gain
	else:
		combo=0
		impact=Book.pick("再来","RETRY")
	queue_redraw()

func clap():
	if blocked or last_beat==floori(_beat()):return
	last_beat=floori(_beat())
	strike(on_beat())
	if success:Music.cue(&"ball")
	else:Music.fx(2)


func setup(lesson):
	task = lesson
	custom_minimum_size = Vector2(278,166)
	goal=maxi(1,task.steps)
	step=task.moves.size()
	progress=maxf(0,float(step-1)/goal)
	burst=.52 if step else -1.0
	success=step>0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func block(x:float,y:float,w:float,h:float,ink:Color):
	draw_rect(Rect2(x,y,w,h),ink)

func _diagram():
	var picks = task.moves
	var n = picks.size()
	match task.course:
		0:
			block(22,48,126,70,FAINT)
			block(29,42,118,68,CHALK)
			block(45,18,88,66,SUN)
			for i in 3: block(53,27+i*10,46+8*i,3,FAINT)
			draw_colored_polygon(PackedVector2Array([Vector2(29,42),Vector2(88,88),Vector2(147,42),Vector2(147,110),Vector2(29,110)]),Color("f47743"))
			draw_circle(Vector2(88,84),10,ROSE)
			for i in n:block(71+i*17,97,12,5,CHALK)
		1:
			for i in 3:
				var center = Vector2(32+i*54,70)
				draw_circle(center,23,FAINT)
				draw_circle(center,20,SUN if i<n else CHALK,false,3)
				if i<n:
					for j in picks[i]+1:
						block(center.x+(j%3)*9-11,center.y+(j/3)*9-11,5,5,SUN)
		2:
			for i in 2:
				var x = 44+i*82
				var growth = 3 + task.day%7
				if i: growth += 2 if task.day%4 in [1,2] else -2
				var y = 92 - (growth*6 if n else 23)
				block(x-3,y,6,94-y,LEAF)
				block(x-19,y+5,17,8,LEAF)
				block(x+2,y-3,16,9,SUN)
				block(x-24,91,48,9,SUN)
				block(x-18,100,36,19,ROSE)
				for j in 10:block(x-31,91-j*7,5,2,FAINT)
		3:
			for i in 3:
				var x = 12+i*45
				var y = 14+i*12
				block(x-3,y-3,60,85,FAINT)
				block(x,y,54,79,SUN if i<n else CHALK)
				block(x+5,y+7,42,7,FAINT)
				for j in 6:block(x+5,y+21+j*9,38 if j%2 else 33,3,FAINT)
		4:
			for i in 4:
				var y = 17+i*28
				block(9,y,148,2,FAINT)
				block(9,y+6,8,12,ROSE if i==task.day/2%4 else CHALK)
				if i<n:
					for j in picks[i]+1:block(24+j*42,y+7,38,11,SUN)
				elif i==n: block(24,y+7,7,11,LEAF)
			for i in 10:block(154-(i%2)*6,17+i*11,6,10,CHALK)
		5:
			var tint = Color(.12+picks.count(0)*.29,.12+picks.count(1)*.29,.12+picks.count(2)*.29)
			for i in 4:
				var x = 19 + i%2*54
				var y = 18 + i/2*53
				block(x,y,53,52,CHALK)
				block(x+3,y+3,47,46,tint)
				block(x+8,y+6,9,24,Color(1,1,1,.25))
			for i in 3:block(138,23+i*34,18,23,task.colors[i])
		6:
			for i in 5:block(8,42+i*13,155,2,FAINT)
			for i in task.steps:
				var x = 18+i*31
				if i>=n:
					block(x,110,14,4,SUN if i==n else FAINT)
					continue
				var y = 94-picks[i]*13
				draw_circle(Vector2(x+6,y),7,CHALK)
				block(x+10,y-33,3,34,CHALK)
		7:
			var east = 1+task.day%4
			var north = 5-east
			var origin = Vector2(24,116)
			for x in east+1:
				for y in north+1:
					var p = origin+Vector2(x,-y)*24
					block(p.x-4,p.y-4,9,9,SUN if x==east and y==north else FAINT)
			var cliff = Vector2(1+task.day/4%east,0) if task.day%2==0 else Vector2(0,-1-task.day/4%north)
			var rock = origin+cliff*24
			block(rock.x-7,rock.y-7,15,15,ROSE)
			for pick in picks:
				var next = origin+Vector2(24,0) if pick==0 else origin+Vector2(0,-24)
				draw_line(origin,next,CHALK,4)
				origin = next
			draw_circle(origin,7,LEAF)

func _label(at:Vector2, line:String, pt:int, color:Color, width:float=-1, align:HorizontalAlignment=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(get_theme_default_font(),at,line,align,width,pt,color)

func _chip(x:float,y:float,w:int,h:int,color:Color):
	block(x-2,y-2,w+4,h+4,INK)
	block(x,y,w,h,color)

# Each frame uses joint positions for a high knee, a planted foot and the flying stride.
func _kid(at:Vector2,tint:Color,scale_px:float,face:int=1,leap:float=0.0):
	var run:=floori(elapsed*11)%4
	var stride:int=[3,1,-3,-1][run]
	var lift:=roundf(leap*7)
	var pos:=at.round()-Vector2(0,lift+run%2)
	draw_set_transform(pos,0,Vector2(scale_px*face,scale_px))
	var skin:=Color("ffb675")
	var dark:=Color("272247")
	for side in [-1,1]:
		var foot:int=side*stride
		var knee:float=side*stride*.5
		var dy:=-3 if side*stride<0 or leap>.1 else 0
		draw_line(Vector2(0,-6),Vector2(knee*2,-4+dy),INK,5)
		draw_line(Vector2(knee*2,-4+dy),Vector2(foot*2,-1+dy),INK,4)
		block(foot*2-2,dy-2,5,3,INK)
		block(foot*2-1,dy-2,4,2,CHALK)
		block(foot*2-1,dy-2,2,1,tint)
	block(-5,-12,11,9,INK)
	block(-4,-11,9,6,tint)
	block(-4,-7,9,1,CHALK)
	block(-5,-5,10,2,dark)
	for side in [-1,1]:
		var hand:=Vector2(side*7,-9+side*stride)
		if leap>.1 and side==1:hand=Vector2(8,-16)
		draw_line(Vector2(side*3,-10),hand,INK,5)
		draw_line(Vector2(side*3,-10),hand,tint,3)
		block(hand.x-2,hand.y-2,5,5,INK)
		block(hand.x-1,hand.y-1,3,3,skin)
	block(-5,-21,11,11,INK)
	block(-3,-23,8,2,INK)
	block(-6,-19,2,5,INK)
	block(-4,-20,9,6,dark)
	block(-2,-18,8,7,INK)
	block(-1,-17,6,5,skin)
	block(-3,-16,2,3,skin)
	block(1,-16,4,2,CHALK)
	block(3,-16,2,2,INK)
	block(2,-13,3,1,INK)
	block(-4,-19,10,2,tint)
	block(-6,-18,3,2,tint)
	block(-10,-18+run%2,5,1,tint)
	block(-9,-16-run%2,4,1,tint)
	block(-2,-22,3,1,FAINT)
	draw_set_transform(Vector2.ZERO)

func _burst(p:Vector2, radius:float):
	if burst<=0:return
	var f:=1-clampf(burst/.48,0,1)
	for i in 10:
		var v:=Vector2.from_angle(i*TAU/10+.15)
		var at:Vector2=(p+v*(.35+f)*radius).round()
		var col:=SUN if success else ROSE
		draw_line(at,(at+v*(1-f)*radius*.47).round(),col,3)
		if i%2:continue
		var r:=roundf(6*(1-f))+1
		block(at.x-r,at.y-1,r*2,3,CHALK)
		block(at.x-1,at.y-r,3,r*2,CHALK)

func _meter(x:float,y:float,width:float):
	block(x,y,width,12,INK)
	block(x+3,y+3,width-6,6,FAINT)
	block(x+roundf(width*.395),y+1,roundf(width*.21),10,SUN)
	for side in [-1,1]:
		block(x+width*.5+side*width*.105,y-2,3,16,CHALK)
	var px:=x+roundf(width*fposmod(_beat(),1))
	_chip(px-3,y-3,6,18,LEAF if on_beat() else CHALK)

func _score():
	_label(Vector2(16,25),"%06d"%points,20,SUN)
	_label(Vector2(132,25),Book.pick("连击 ×%d","COMBO ×%d")%combo,18,LEAF)
	if burst>0:_label(Vector2(size.x-190,25-roundf(3*(.48-burst))),impact,18,CHALK if success else ROSE,172,HORIZONTAL_ALIGNMENT_RIGHT)

func _track():
	var w:=size.x
	for i in range(0,ceili(w)+58,58):
		var x:=i-floorf(fposmod(elapsed*24,58))
		var h:=14+(i*3)%27
		block(x,97-h,52,h,INDIGO)
		for j in 4:block(x+6+j*11,101-h,6,4,FAINT)
	for i in 13:
		var x:=fposmod(i*127-elapsed*(78+i*13),w)
		block(x,39+(i*31)%54,12+i*2,2,Color(LEAF,.35))
	block(0,95,w,4,LEAF)
	block(0,99,w,27,INDIGO)
	for x in range(0,ceili(w)+66,66):block(x-floorf(fposmod(elapsed*175,66)),104,42,3,FAINT)
	var hero_x:=roundf(62+progress*(w-159))
	for i in 5:
		for j in 2:block(w-69+j*9,51+i*9,9,9,CHALK if (i+j)%2 else INK)
	var jump:=sin(clampf(burst/.48,0,1)*PI) if success else 0.0
	for i in 4:block(hero_x-49-i*6,60+i*8,26+i*3,3,SUN if jump>.1 else LEAF)
	_kid(Vector2(hero_x,97),SUN,2.4,1,jump)
	_burst(Vector2(hero_x+20,65),36)
	if mode=="tv":
		var px:=w*.54+sin(elapsed*2.4)*w*.26
		draw_set_transform(Vector2(px,78-absf(cos(elapsed*2.4))*39),elapsed*3,Vector2(1.55,1.55))
		Ball._ball(self,0,0,sport)
		draw_set_transform(Vector2.ZERO)
		_kid(Vector2(w-115,94),ROSE,2.1,-1,absf(sin(elapsed*2.4)))
	else:
		_label(Vector2(w*.5-70,26),"%d / %d"%[step,goal],19,CHALK,140,HORIZONTAL_ALIGNMENT_CENTER)
		if blink>=0:
			_chip(w*.5-49,40,98,45,SUN)
			_label(Vector2(w*.5-48,74),str(blink+1),29,NIGHT,96,HORIZONTAL_ALIGNMENT_CENTER)
	_score()
	_meter(20,112,w-40)

func _court():
	var mid:=size.x*.5
	block(6,34,size.x-12,181,INDIGO)
	for y in range(36,215,15):block(7,y,size.x-14,2,FAINT)
	block(mid-70,35,140,89,Color("24446d"))
	draw_rect(Rect2(mid-70,35,140,89),CHALK,false,3)
	draw_arc(Vector2(mid,44),158,.08,PI-.08,32,CHALK,3)
	_chip(mid-35,38,70,6,CHALK)
	_chip(mid-19,49,38,6,ROSE)
	for i in 5:block(mid-14+i*7,55,3,12,CHALK)
	var start:=Vector2(mid,146 if formation==2 else 209)
	var target:=Vector2(67,134)
	var run:=clampf(1-burst/.48,0,1) if action>=0 else 0.0
	var player:=start
	if action==1:player=start.lerp(Vector2(mid,105),run)
	var defenders:Array=[[Vector2(mid-47,167),Vector2(mid+47,167)],[Vector2(94,107),Vector2(mid+117,147)],[Vector2(94,107),Vector2(mid+3,92)]][formation]
	for d in defenders:
		var pos:Vector2=d+Vector2(6*sin(elapsed*5),0)
		_kid(pos,ROSE,1.9,-1 if pos.x>mid else 1)
	_kid(target,LEAF,2,1,.65 if formation==0 else 0.0)
	_kid(player,SUN,2.25,-1,run if action==2 else 0.0)
	var ball:=player+Vector2(-24,-12-absf(sin(elapsed*6))*20)
	if action==0:ball=(start+Vector2(-22,-24)).lerp(target-Vector2(0,31),run)
	if action==2:ball=(start+Vector2(-22,-36)).lerp(Vector2(mid,53),run)-Vector2(0,150*run*(1-run))
	for i in 3:block(ball.x+6+i*5,ball.y+i*3,8,2,SUN)
	draw_set_transform(ball,elapsed*4,Vector2(.87,.87))
	Ball._ball(self,0,0,0)
	draw_set_transform(Vector2.ZERO)
	_burst(ball,32)
	_score()
	_meter(16,224,size.x-32)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),NIGHT)
	if mode=="court":
		_court()
	elif mode=="dash" or mode=="tv":
		_track()
	elif task!=null:
		var offset:=Vector2(floorf((size.x-278)*.5),floorf((size.y-166)*.5))
		draw_set_transform(offset+Vector2(18,0),0,Vector2.ONE)
		_diagram()
		draw_set_transform(Vector2.ZERO)
		var pos:=offset+Vector2(roundf(17+progress*172),161)
		block(offset.x+9,offset.y+159,190,4,FAINT)
		block(offset.x+9,offset.y+159,pos.x-offset.x-8,4,LEAF)
		for i in goal+1:block(offset.x+15+roundf(172.0*i/goal),offset.y+155,4,8,SUN)
		_kid(pos,SUN,1.25,1,.75 if burst>0 else .0)
		_burst(pos-Vector2(0,18),21)
		draw_set_transform(offset)
		block(202,5,71,156,INDIGO)
		_label(Vector2(203,24),"%04d"%(step*100+points),16,SUN,69,HORIZONTAL_ALIGNMENT_CENTER)
		_label(Vector2(203,46),"×%d"%combo,16,LEAF,69,HORIZONTAL_ALIGNMENT_CENTER)
		block(206,54,63,61,INK)
		block(209,78,57,13,SUN)
		block(209,76,57,2,CHALK)
		block(209,91,57,2,CHALK)
		var bar:=roundf(55+fposmod(_beat(),1)*58)
		_chip(214,bar-2,47,4,LEAF if on_beat() else CHALK)
		_label(Vector2(203,134),Book.pick("点按","TAP"),15,CHALK,69,HORIZONTAL_ALIGNMENT_CENTER)
		_label(Vector2(203,153),Book.pick("空格","SPACE"),14,SUN,69,HORIZONTAL_ALIGNMENT_CENTER)
		draw_set_transform(Vector2.ZERO)
		if impact:_burst(offset+Vector2(237,84),22)
	draw_rect(Rect2(Vector2.ZERO,size).grow(-2),INK,false,4)
