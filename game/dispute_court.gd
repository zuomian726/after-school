extends Control

# 256 × 66 逻辑像素。蓝、红双方共用一套左右镜像的逐格动作。
const INK=Color("392438")
const GOLD=Color("ffcf66")
const CREAM=Color("fff1d1")
const BLUE=Color("268a99")
const RED=Color("c94b51")
const ZONES=[0.48,0.71,0.32]
var step=0
var done=false
var clock=0.0
var flash=0.0
var hit=false
var mark=0.0
var complexions=[Color("f6b47b"),Color("dc8b5b")]
var hair=[INK,INK]
var lengths=[false,false]
var health=100

func personalize(w,who:int):
	var look=Book.hero.look
	complexions[0]=Color(Book.db.skin[look.skin])
	complexions[1]=Color(w.FACE_COLORS[who]) if who<25 else w.Sprites.tone(who)
	hair[0]=Color(Book.db.hair[look.hair])
	var cast=["bd512f","382838","e7b155","734238","30283d","c86a31","372338","803b2a","442856","b76b33","472437","5b3633","dc9c57","432433","623432","8c353a","6d2e43","b56d34","33203c","462342","a84655","291e37","5d353c","912c40","403e50"]
	hair[1]=Color(cast[who]) if who<25 else Color(cast[who%25])
	lengths=[look.long,who in [0,2,4,7,10,15,18,20,21,23]]
	health=Book.hero.dispute.hp

func _init():
	custom_minimum_size=Vector2(1024,264)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _process(delta):
	if flash>0:flash=maxf(0,flash-delta)
	elif not done and step<3:clock+=delta
	else:return
	queue_redraw()

func cursor() -> float:
	return pingpong(clock*(0.72+0.15*step),1.0)

func radius() -> float:
	return 0.15-step*0.025

func push() -> bool:
	mark=cursor()
	hit=absf(mark-ZONES[step])<=radius()
	step+=1
	clock=0
	flash=0.47
	queue_redraw()
	return hit

func _block(x,y,w,h,color):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),color)

func _kid(x:int,side:int,shirt:Color,shove:bool,beat:int):
	var move=beat if shove else -beat
	var bob=1 if clock>0 and fmod(clock,0.6)>.3 else 0
	draw_set_transform(Vector2((x+side*move)*4,4*(43-bob)),0,Vector2(side*4,4))
	_block(-9,0,19,2,Color("a6645b"))
	for foot in [-6,2]:
		_block(foot,-7,5,8,INK)
		_block(foot,-2,6,2,CREAM)
	_block(-7,-18,15,13,INK)
	_block(-6,-17,13,10,shirt)
	_block(-5,-10,11,1,CREAM)
	_block(-9,-29,18,13,INK)
	_block(-6,-32,13,3,INK)
	var slot=int(side<0)
	var tone=complexions[slot]
	var shade=hair[slot]
	if lengths[slot]:
		_block(-11,-26,5,15,INK)
		_block(-10,-24,4,12,shade)
		_block(-12,-23,3,2,GOLD)
	_block(-8,-28,9,10,shade)
	_block(-5,-31,11,6,shade)
	_block(-5,-30,8,2,shade.lightened(.27))
	_block(-3,-26,11,9,tone)
	_block(-5,-23,2,4,tone)
	_block(-3,-26,4,2,shade)
	_block(6,-26,2,2,shade)
	_block(1,-21,2,1,tone.darkened(.2))
	_block(4,-24,2,4,INK)
	_block(2,-25,3,1,INK)
	var reach=9+maxi(0,move)
	_block(0,-15,reach+3,6,INK)
	_block(1,-14,reach-3,4,shirt)
	_block(reach-2,-14,4,4,CREAM)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(4,4))
	_block(0,0,256,66,INK)
	_block(1,1,254,38,Color("ffcf91"))
	for x in range(2,250,21):
		_block(x,9,19,25,Color("db8160"))
		_block(x+2,11,15,17,Color("834555"))
		_block(x+3,12,13,6,Color("f7b56b"))
		_block(x+3,20,13,6,Color("efa269"))
		_block(x+9,12,1,15,Color("834555"))
	_block(1,32,254,7,Color("507561"))
	_block(1,39,254,10,Color("df936b"))
	_block(1,45,254,1,CREAM)
	# 血条与游戏主界面共用五格刻度。数字保留在操作区。
	_block(5,3,58,5,INK)
	_block(6,4,56,3,Color("7a4250"))
	_block(6,4,roundi(health*.56),3,RED)
	_block(6,4,roundi(health*.56),1,Color("ff8880"))
	for i in range(1,5):_block(6+11*i,4,1,3,INK)
	for i in 3:
		var played=i<step
		_block(232+i*7,3,5,5,INK)
		_block(233+i*7,4,3,3,GOLD if played else CREAM)
	var beat=roundi(sin(PI*flash/0.47)*6)
	_kid(108,1,BLUE,hit,beat)
	_kid(148,-1,RED,not hit,beat)
	draw_set_transform(Vector2.ZERO,0,Vector2(4,4))
	if beat>1:
		var x=128+(beat if hit else -beat)
		_block(x-6,29,13,3,GOLD)
		_block(x-1,23,3,15,CREAM)
		for offset in [-6,5]:_block(x+offset,24,2,2,CREAM)
	var frozen=flash>0 or done or step==3
	var index=step-1 if frozen else step
	var half=roundi(230*(0.15-index*0.025))
	var center=13+roundi(230*ZONES[index])
	_block(12,54,232,7,Color("85546a"))
	_block(center-half,53,half*2+1,9,GOLD)
	_block(center,53,1,9,INK)
	var pointer=13+roundi(230*(mark if frozen else cursor()))
	_block(pointer-2,51,5,13,INK)
	_block(pointer-1,51,3,13,CREAM)
