extends RefCounted

const INK=Color("362039")
const DARK=Color("622d32")
const OAK=Color("a85233")
const EDGE=Color("df8544")
const LIGHT=Color("ffbd67")
const GOLD=Color("ffc546")
const SUN=Color("fff29c")
const PAPER=Color("fff2d2")
const RUST=Color("a93338")
const RED=Color("ec5444")
const PINK=Color("ff9c9f")
const PURPLE=Color("7a4381")
const TEAL=Color("1b6664")
const JADE=Color("40aaa0")
const SKY=Color("99dded")
const NAVY=Color("304461")
const BLUE=Color("5277a1")
const MOSS=Color("355c35")
const LEAF=Color("80b241")
const LIME=Color("d0db59")
const SHADOW=Color("34163358")
const PALETTE=preload("res://game/scenery_palette.gd")
var w:Node2D
var t:=0.0
var night:=0.0
var tone:=Color.WHITE
var wind:=0
var winter:=false
var accent:=TEAL
var trim:=JADE
var variant:=0
var outcome:=0
var late:=false
var active_hours:=true

func begin(canvas,base:Vector2,choice:int,story:Dictionary):
	w=canvas
	t=canvas.elapsed
	var sky:Vector4=canvas.scenery.climate
	night=sky.x
	tone=PALETTE.outdoor_modulate(sky) if not Book.inside else Color.WHITE.lerp(Color("c3c1de"),night*.75)
	winter=not Book.inside and (Book.today.weather==5 or Book.today.season==1)
	wind=roundi(sin(t*2.3)+.55*cos(t*3.7))
	variant=choice
	accent=RUST if choice==2 else TEAL
	trim=RED if choice==2 else JADE
	outcome=int(story.get("outcome",0))
	late=story.get("late",false)
	active_hours=Book.hero.time>=390 and Book.hero.time<1320
	canvas.draw_set_transform(base,0,Vector2(2,2))

func r(x:int,y:int,dx:int,dy:int,c:Color):
	w.draw_rect(Rect2(x,y,dx,dy),c*tone)

func box(x:int,y:int,dx:int,dy:int,c:Color):
	r(x,y,dx,dy,INK)
	r(x+1,y+1,dx-2,dy-2,c)

func line(x:int,y:int,x2:int,y2:int,c:Color,width:=1):
	w.draw_line(Vector2(x,y),Vector2(x2,y2),c*tone,width)

func shadow(x:int,y:int,span:int):
	r(x-span,y-2,span*2,4,SHADOW)
	r(x-span+5,y-3,span*2-10,6,SHADOW)

func timber(x:int,y:int,dx:int,dy:int):
	box(x,y,dx,dy,OAK)
	r(x+1,y+1,dx-2,1,EDGE)
	r(x+1,y+dy-2,dx-2,1,DARK)
	for i in range(x+3,x+dx-6,9):
		r(i,y+2,4,1,EDGE if i%2 else DARK)
	for i in [x+1,x+dx-3]:r(i,y+1,2,2,LIGHT)

func post(x:int,y:int,height:int):
	box(x,y,5,height,OAK)
	r(x+1,y+1,1,height-2,LIGHT)
	r(x+3,y+2,1,height-4,DARK)
	r(x+1,y+height-4,3,2,EDGE)

func plank_floor(x:int,y:int,span:int):
	for i in 3:timber(x+i*2,y-i*4,span-i*4,5)
	r(x,y+4,span,2,DARK)
	for k in range(x+7,x+span-2,12):r(k,y+1,1,3,DARK)

func glow(x:int,y:int,c:Color,reach:int):
	if night<.025:return
	for i in range(1,5):
		w.draw_circle(Vector2(x,y),reach*i*.25,Color(c,night*(.078-.012*i)))

func lamp(x:int,y:int):
	r(x-2,y-4,5,2,INK)
	box(x-3,y-2,7,8,DARK)
	r(x-2,y-1,5,5,GOLD)
	r(x,y-1,1,5,EDGE)
	w.draw_rect(Rect2(x-1,y,2,3),SUN)
	glow(x,y+1,LIGHT,17)

func garland(x:int,y:int,span:int):
	var prev:=Vector2(x,y)
	for i in 9:
		var at:=Vector2(x+roundi(span*i/8.0),y+roundi(4*sin(PI*i/8.0)))
		w.draw_line(prev,at,INK*tone,1)
		if i%2:
			var color:Color=[RED,JADE,GOLD,PINK][i>>1]
			r(at.x-3,at.y+1,7,3,color)
			r(at.x-2,at.y+4,5,2,color)
			r(at.x-1+wind,at.y+6,3,1,color)
		else:
			w.draw_rect(Rect2(at.x-1,at.y+1,3,2),SUN)
			glow(at.x,at.y+1,GOLD,7)
		prev=at

func flower(x:int,y:int,n:int,h:int):
	var bend:=wind if n%2 else -wind
	var top:=y-h
	line(x,y,x+bend,top,MOSS,2)
	r(x-4,top+4,4,2,LEAF)
	r(x+1,top+6,4,2,LIME)
	var c:Color=[PINK,GOLD,RED,PAPER][n%4]
	r(x+bend-3,top-1,7,3,c)
	r(x+bend-1,top-3,3,7,c)
	r(x+bend-1,top-1,2,2,DARK)
	r(x+bend,top-1,1,1,SUN)

func pot(x:int,y:int,n:int,bloom:=true):
	box(x-5,y-9,11,9,OAK)
	r(x-3,y-6,3,5,EDGE)
	box(x-7,y-10,15,4,RED)
	r(x-5,y-9,8,1,LIGHT)
	if bloom:
		for i in 3:flower(x-4+i*4,y-10,n+i,6+(i%2)*5)
	else:
		r(x-4,y-11,9,2,DARK)
		r(x-1,y-16,2,6,MOSS)
		r(x-4,y-16,4,2,LEAF)
		r(x+1,y-18,4,3,LIME)

func ladder(x:int,y:int,height:int):
	for i in range(5,height-1,7):
		r(x-6,y-i,13,3,INK)
		r(x-6,y-i,13,1,LIGHT)
	for side in [-8,6]:
		box(x+side,y-height,4,height,DARK)
		r(x+side+1,y-height+1,1,height-3,EDGE)
		r(x+side+1,y-5,2,3,GOLD)

func ball(x:int,y:int):
	r(x-4,y-6,9,13,INK)
	r(x-6,y-4,13,9,INK)
	r(x-4,y-4,9,9,OAK)
	r(x-5,y-3,11,7,EDGE)
	r(x-3,y-5,7,9,EDGE)
	r(x-5,y,11,1,DARK)
	r(x-1,y-5,1,11,DARK)
	for side in [-1,1]:
		r(x+3*side,y-3,1,7,DARK)
		r(x+2*side,y-5,1,2,DARK)
		r(x+2*side,y+4,1,2,DARK)
	r(x,y-4,2,2,LIGHT)

func note(x:int,y:int,c:Color):
	r(x,y,1,7,c)
	r(x,y,5,2,c)
	r(x+4,y,1,5,c)
	r(x-3,y+5,4,3,c)
	r(x+1,y+4,4,2,c)

func plaque(x:int,y:int,wide:int,cloth:Color):
	box(x,y,wide,13,DARK)
	r(x+1,y+1,wide-2,11,cloth)
	r(x+2,y+2,wide-4,1,LIGHT)
	for u in [x+2,x+wide-4]:r(u,y+6,2,2,GOLD)

func comic(x:int,y:int,strip:int):
	# A drawn panel: lake horizon, an actual changing subject, balloon and ink.
	box(x,y,19,22,PAPER)
	r(x+2,y+2,15,17,NAVY if strip==4 else SKY)
	r(x+2,y+12,15,7,TEAL)
	r(x+4,y+15,6,1,JADE)
	r(x+11,y+17,5,1,JADE)
	match strip:
		0:
			r(x+4,y+9,11,6,OAK)
			for i in 5:r(x+3+i,y+9-i,13-i*2,1,RUST)
			r(x+8,y+11,3,4,INK)
		1:
			for u in [x+6,x+12]:
				r(u-2,y+6,5,6,INK)
				r(u-1,y+8,4,3,LIGHT)
				r(u-2,y+11,5,5,RED if u==x+6 else BLUE)
		2:
			r(x+3,y+13,13,2,OAK)
			r(x+8,y+5,1,9,DARK)
			for i in 6:r(x+9,y+6+i,i+1,1,PAPER)
		3:
			for u in [x+5,x+12]:
				r(u,y+6,3,10,MOSS)
				r(u-2,y+6,7,5,LEAF)
			r(x+6,y+10,8,3,EDGE)
			r(x+9,y+9,2,2,GOLD)
		4:
			r(x+6,y+5,6,6,GOLD)
			r(x+8,y+4,6,5,NAVY)
			r(x+4,y+15,10,1,LIGHT)
	r(x+10,y+3,6,3,PAPER)
	r(x+11,y+6,1,1,PAPER)
	r(x+11,y+4,3,1,INK)

func paper(x:int,y:int):
	box(x,y,13,15,PAPER)
	r(x+2,y+2,8,2,RED)
	for k in 3:r(x+2,y+6+k*2,8-k,1,BLUE)
	r(x+4,y-1,4,2,GOLD)

func score(x:int,y:int,num:int):
	# Painted flip-card numerals survive the smallest viewport scale.
	var mask:int=[63,6,91,79,102,109,125,7,127,111][num]
	box(x,y,10,14,NAVY)
	for i in 7:
		if mask&(1<<i):
			var d:Rect2i=[Rect2i(2,1,6,2),Rect2i(6,2,2,5),Rect2i(6,7,2,5),
				Rect2i(2,11,6,2),Rect2i(2,7,2,5),Rect2i(2,2,2,5),Rect2i(2,6,6,2)][i]
			r(x+d.position.x,y+d.position.y,d.size.x,d.size.y,SUN)

func stool(x:int,y:int):
	for side in [-7,4]:r(x+side,y-10,3,10,DARK)
	timber(x-9,y-12,18,5)

func child(x:int,y:int,style:int,act:String,seat:=false):
	# Small background figures stay below life.gd's interactive cast.
	# Fixed phase offsets let two students move independently.
	var phase:=t*(3.2+style*.17)+style*1.73
	var lift:=roundi(sin(phase)*2)
	var skin:Color=[Color("ffbe89"),Color("c88059"),Color("efad72"),Color("ffe0b0")][style%4]
	var hair:Color=[DARK,INK,Color("77392c"),Color("513148")][style%4]
	var cloth:Color=[RED,JADE,BLUE,PURPLE][style%4]
	var hip:=y-(12 if seat else 16)
	var top:=hip-15+roundi(.8*sin(phase))
	shadow(x,y,10)
	for s in [-1,1]:
		var foot:int=x+s*(6 if seat else 4)
		r(foot-3,hip,6,y-hip,INK)
		r(foot-2,hip,3,y-hip-2,BLUE if style%2 else NAVY)
		r(foot-4,y-4,8,4,INK)
		r(foot-3,y-2,6,1,PAPER)
	box(x-8,top,17,hip-top+2,cloth)
	r(x-6,top+3,3,hip-top-4,cloth.lightened(.22))
	r(x-7,hip-2,15,2,NAVY)
	r(x-3,top+1,7,3,PAPER)
	r(x,top+4,1,6,PAPER)
	var head:=top-13
	box(x-8,head,17,14,hair)
	r(x-6,head+4,13,9,skin)
	r(x-5,head+13,11,1,INK)
	r(x-7,head-1,14,4,hair)
	r(x-5,head-3,9,3,hair)
	r(x-4,head-1,6,1,hair.lightened(.23))
	r(x-7,head+3,5,3,hair)
	r(x+4,head+3,3,2,hair)
	if style%2:
		r(x-11,head+2,5,9,hair)
		r(x-10,head+2,4,2,GOLD)
	else:
		r(x-8,head+1,16,2,cloth)
		r(x+1,head+3,10,2,cloth)
	for u in [-3,3]:r(x+u,head+7,2,1 if fposmod(phase,12.0)<.32 else 3,INK)
	r(x,head+11,2,1,RUST)
	for s in [-1,1]:
		var hand:=Vector2i(x+s*10,hip-1+lift)
		match act:
			"wave":hand.y=top-5+lift if s==1 else hip
			"play":hand=Vector2i(x+s*6,hip-5+s*lift)
			"read":hand=Vector2i(x+s*7,hip-5)
			"shoot":hand=Vector2i(x+s*10,top+4-roundi(19*smoothstep(.0,.28,fposmod(t/2.7,1.0))*(1.0-smoothstep(.4,.75,fposmod(t/2.7,1.0)))))
			"sing":hand=Vector2i(x+s*10,top+lift if s<0 else top+7+lift)
		line(x+s*6,top+4,hand.x,hand.y,INK,6)
		line(x+s*6,top+4,hand.x,hand.y,cloth,4)
		box(hand.x-2,hand.y-2,5,5,skin)
	if act=="read":
		box(x-7,hip-10,15,10,PAPER)
		r(x,hip-9,1,8,DARK)
		for dx in [-5,2]:r(x+dx,hip-7,4,4,trim)
	if act=="sing":
		line(x-11,top+4,x-6,top-2,NAVY,2)
		box(x-8,top-5,6,5,SKY)
