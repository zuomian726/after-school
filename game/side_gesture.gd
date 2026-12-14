extends RefCounted

# 与 life.ACTIVITIES 一致。原画保留近侧手，远侧的手和道具先于人物绘制。
enum { READ, WRITE, WAVE, MUSIC, BALL, REST, DRINK, LIST, CALL, STRETCH, JOG, SNACK }
const INK=Color("402438")
const PAPER=Color("fff1c9")
const GOLD=Color("ffd166")
const TEAL=Color("41948d")
const RED=Color("c94d43")
const LINE=Color("ba8a71")
const COVERS=[Color("4f7f93"),Color("bb473f"),Color("4b8664"),Color("755687")]
const Sprites=preload("res://game/sprites.gd")

# 局部坐标以脚底为原点，站高 112 格。只对动画关键点取整，随世界透视缩放。
func draw(world,index:int,actor:Dictionary,point:Vector2,height:float,lift:float,pose:Array):
	var act:int=actor.act
	if actor.walk or actor.gait.weight>0 or actor.gait.facing==0:return
	# 家人图集已自带杯子、信纸等，避免再叠一套手持物。
	if index>=85 and act not in [WAVE,CALL,STRETCH,MUSIC] and not (index==85 and act==DRINK):return
	if act in [REST,JOG]:return
	var rear:bool=actor.gait.facing==1
	var side:float=-1.0 if actor.gait.facing==3 or (rear and index%4==2) else 1.0
	var time:float=world.elapsed*(.93+.025*(index%7))+index*1.713
	var breath:=roundi(sin(time*2.4))
	var skin:Color=Color(world.FACE_COLORS[index]) if index<25 else Sprites.tone(index) if index<85 else PAPER
	var edge:float=(pose[2]-pose[4] if side>0 else pose[4])*.89*112.0/pose[3]
	world.draw_set_transform(point,0,Vector2(side*height,height+lift)/112.0)
	match act:
		READ,WRITE,LIST:
			_stationery(world,act,index,rear,time,breath,skin)
		DRINK,SNACK:
			if index==85:
				if not rear:_steam(world,time)
			else:_refreshment(world,act,rear,time,skin)
		BALL:
			_dribble(world,rear,time,skin)
		MUSIC:
			if not actor.sign:_music(world,ceili(edge),time)
		WAVE,CALL,STRETCH:
			if act==STRETCH or actor.beat<1.5 or world.life.caller==index:
				_accent(world,ceili(edge),time,act==STRETCH)
	world.draw_set_transform(Vector2.ZERO)

static func _box(w,x:int,y:int,b:int,h:int,c:Color):
	w.draw_rect(Rect2(x,y,b,h),c)

static func _stroke(w,a:Vector2,b:Vector2,width:int,tint:Color):
	w.draw_line(a,b,INK,width+2)
	w.draw_line(a,b,tint,width)

# 侧面从躯干内起笔，轮廓自然截掉上臂。背面保留图集两侧已有的手。
static func _reach(w,grip:Vector2,skin:Color):
	var elbow:=Vector2(14,-34)
	_stroke(w,Vector2(6,-46),elbow,7,skin.darkened(.18))
	_stroke(w,elbow,grip,6,skin)
	_box(w,11,-37,7,6,skin)
	_box(w,12,-32,5,1,skin.darkened(.24))

static func _grip(w,x:int,y:int,skin:Color):
	_box(w,x-4,y-3,8,6,INK)
	_box(w,x-3,y-4,6,8,INK)
	_box(w,x-3,y-2,6,4,skin)
	_box(w,x-2,y-3,4,6,skin)
	_box(w,x-2,y+2,4,1,skin.darkened(.24))
	_box(w,x-2,y-2,3,1,skin.lightened(.23))

func _stationery(w,act:int,index:int,rear:bool,t:float,bob:int,skin:Color):
	var x:=24 if rear else 25
	var y:=(-35 if rear else -43)+bob
	var cover:Color=COVERS[index%4]
	if not rear:_reach(w,Vector2(x-2,y+8),skin)
	if act==READ:
		# 前后封皮、书脊、纸页和翻起的一角。
		_box(w,x-13,y-8,25,17,INK)
		_box(w,x-12,y-7,23,15,cover)
		_box(w,x-11,y-9,21,15,INK)
		_box(w,x-10,y-8,19,13,PAPER)
		_box(w,x-2,y-8,2,14,LINE)
		_box(w,x+9,y-5,2,9,LINE)
		_box(w,x-1,y+4,2,7,RED)
		for row in 3:
			_box(w,x+1,y-5+row*3,6-row,1,LINE)
			_box(w,x-9,y-5+row*3,6,1,LINE)
		var fold:=roundi(9*smoothstep(.68,.97,fposmod(t*.43,1.0)))
		if fold>0:
			_box(w,x+9-fold,y-8,fold,13,Color("e9ce99"))
			_box(w,x+8-fold,y-9,2,13,Color("fff9df"))
	else:
		var checklist:=act==LIST
		_box(w,x-9,y-11,18,23,INK)
		_box(w,x-8,y-10,16,21,TEAL if checklist else cover)
		_box(w,x-7,y-9,14,18,PAPER)
		if checklist:
			_box(w,x-4,y-12,8,4,INK)
			_box(w,x-3,y-11,6,2,GOLD)
		else:
			for ring in 4:_box(w,x-7+4*ring,y-12,2,4,INK)
		var progress:=fposmod(t*(.73 if checklist else 1.35),3.0)
		var line:=floori(progress)
		for row in 3:
			var base:=y-5+row*5
			if checklist:
				_box(w,x-6,base-1,3,3,TEAL if row<=line else LINE)
				_box(w,x-2,base,7,1,LINE)
			elif row<=line:
				_box(w,x-5,base,10 if row<line else 2+floori(8*(progress-line)),1,LINE)
		if not checklist:
			var tip:=Vector2(x-4+floori(8*(progress-line)),y-5+line*5)
			var end:=tip+Vector2(8,-12)
			_stroke(w,tip,end,2,GOLD)
			_box(w,end.x-1,end.y-2,3,3,RED)
			_box(w,tip.x-1,tip.y,2,2,INK)
			if not rear:
				var finger:=tip+Vector2(3,-4)
				_stroke(w,Vector2(x-4,y+8),finger,5,skin)
				_grip(w,finger.x,finger.y,skin)
	if not rear and act!=WRITE:_grip(w,x-3,y+6,skin)

# 爸爸侧身原画的杯沿位于脚底上方约 65 格。
func _steam(w,t:float):
	for n in 2:
		var cycle:=fposmod(t*.72+n*.5,1.0)
		var x:=16+roundi(1.5*sin(t*4+n))
		var y:=-66-roundi(9*cycle)
		_box(w,x,y,2,3,Color(1,.96,.84,.88*(1-cycle)))

func _refreshment(w,act:int,rear:bool,t:float,skin:Color):
	# 杯子移向嘴边时向内收，背面由头发和肩膀遮住杯沿。
	var sip:=smoothstep(.12,.86,.5+.5*sin(t*2.1))
	var x:=roundi(24-2*sip) if rear else roundi(25-3*sip)
	var y:=roundi((-32 if rear else -36)-sip*(4 if rear else 17 if act==DRINK else 23))
	if rear:
		# 从背后只能看见杯把或包装靠手的那一小截，吸管伸向身前。
		_box(w,x-12,y+1,10,6,INK)
		_box(w,x-11,y+2,8,4,TEAL if act==DRINK else RED)
	if not rear:_reach(w,Vector2(x-2,y+3),skin)
	if act==DRINK:
		_box(w,x-6,y-6,12,14,INK)
		_box(w,x-5,y-5,10,12,TEAL)
		_box(w,x-5,y-1,10,4,PAPER)
		_box(w,x-4,y-4,2,3,Color("a9eddb"))
		_box(w,x-7,y-8,14,4,INK)
		_box(w,x-6,y-7,12,2,PAPER)
		_stroke(w,Vector2(x-2,y-7),Vector2(x-10 if rear else x-5,y-18 if rear else y-12),1,RED)
	else:
		_box(w,x-7,y-4,14,9,INK)
		_box(w,x-5,y-6,10,13,INK)
		_box(w,x-6,y-3,12,7,Color("d97839"))
		_box(w,x-4,y-5,8,10,GOLD)
		_box(w,x-3,y-3,3,1,PAPER)
		_box(w,x+1,y-1,2,2,Color("8d452e"))
		_box(w,x-3,y+2,2,2,Color("8d452e"))
		_box(w,x-5,y+4,11,4,RED)
	if not rear:_grip(w,x-4,y+4,skin)

func _dribble(w,rear:bool,t:float,skin:Color):
	# 抛物线在地面换向。球顶到手掌时落下，阴影随球离地收窄。
	var phase:=fposmod(t*1.78,1.0)*2-1
	var rise:=1-phase*phase
	var x:=23 if rear else 28
	var y:=-9-roundi(rise*(11 if rear else 19))
	var shadow:=10-roundi(rise*4)
	_box(w,x-shadow,-1,shadow*2,3,Color("32152958"))
	if not rear:
		var hand_y:=-32-roundi(6*rise)
		_reach(w,Vector2(x-3,hand_y),skin)
		_grip(w,x-2,hand_y,skin)
	_box(w,x-9,y-5,18,10,INK)
	_box(w,x-7,y-7,14,14,INK)
	_box(w,x-5,y-9,10,18,INK)
	_box(w,x-8,y-4,16,8,Color("bd502d"))
	_box(w,x-6,y-6,12,12,Color("df692f"))
	_box(w,x-4,y-8,8,16,Color("f18b39"))
	_box(w,x-8,y,16,1,INK)
	var seam:=roundi(3*sin(t*7))
	_box(w,x+seam,y-7,1,14,INK)
	for s in [-1,1]:
		_box(w,x+s*5,y-3,1,6,INK)
		for d in [-1,1]:_box(w,x+s*4,y+d*4,1,2,INK)
	_box(w,x-4,y-5,3,2,Color("ffd686"))

func _music(w,edge:int,t:float):
	var beat:=fposmod(t*.75,1.0)
	if beat>.84:return
	var x:=edge+2+roundi(beat*6)
	var y:=-66-roundi(beat*14)
	_box(w,x-3,y-2,6,5,INK)
	_box(w,x+1,y-10,2,11,INK)
	_box(w,x+2,y-10,5,3,INK)
	_box(w,x-2,y-1,4,3,GOLD)
	_box(w,x+3,y-9,3,1,GOLD)

func _accent(w,edge:int,t:float,stretch:bool):
	var x:=edge+2
	var y:=-61 if stretch else -76
	for i in 3:
		var r:=Vector2(1,(i-1)*.65).normalized()
		var base:=Vector2(x,y)+r*2
		_stroke(w,base.round(),(base+r*(6+2*sin(t*8-i))).round(),2,GOLD)
