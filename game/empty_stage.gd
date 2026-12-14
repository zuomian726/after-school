extends RefCounted

const Canvas=preload("res://game/craft_canvas.gd")
const NAMES=[19,21,18]
const LANES=[["吉他","Guitar"],["灯光","Lights"],["鼓点","Drums"]]
const KEYS=["A","S","D"]
const Pixel=Canvas.Pixel
const COLORS=[Pixel.GOLD,Pixel.BLUE,Pixel.RED]
const CHARTS=[
	[0,1,0,2, 0,1,2,1, 0,2,0,1, 2,1,0,2],
	[2,0,2,1, 2,0,1,0, 2,1,2,0, 0,1,2,0, 2,0,1,2]
]
const TUNE=[0,4,7,9,7,4,2,4,5,9,12,7,4,2,0,7,9,7,4,0]
const LEFT=10
const LANE=348
const TARGET=366
const ENTRY=232
const TRAVEL=3.0

var view
var help_level:=0
var mode:=0
var interval:=.6
var window:=.30
var timeline:=-4.0
var next_note:=0
var hits:=0
var perfect:=0
var errors:=0
var streak:=0
var best:=0
var paused:=false
var burst:=[0.0,0.0,0.0]
var message:=""
var message_age:=0.0
var success:=false
var lamps:=0
var chart:Array=[]

func start(app,done:Callable,back:Callable,bonus:int):
	help_level=clampi(bonus,0,2)
	view=Canvas.new()
	view.mount(app,self,Book.pick("校园音乐节  ·  空舞台","School music festival  ·  Empty stage"),done,back,2)
	retry()

func retry():
	if not view.live():return
	view.score=-1
	view.choice=0
	mode=0
	chart=[]
	timeline=-4
	next_note=0
	hits=0
	perfect=0
	errors=0
	streak=0
	best=0
	paused=false
	message=""
	message_age=0
	lamps=0
	burst=[0.0,0.0,0.0]
	view.info.text=Book.pick("选编曲开演。预备四拍后，彩色音符落到金线时点对应轨道或按 A / S / D。命中六成过关。","Choose an arrangement. After four beats, tap the lane or press A / S / D as each note reaches gold. Hit 60% to pass.")
	view.options([[Book.pick("1  原声小场 · 16 拍","1  Acoustic · 16 beats"),begin.bind(1),true],[Book.pick("2  热闹摇滚 · 20 拍","2  Rock · 20 beats"),begin.bind(2)]])

func begin(style:int):
	if not view.live() or view.score>=0 or mode!=0 or style not in [1,2]:return
	mode=style
	Music.arcade(view.stack,-1)
	chart=CHARTS[mode-1]
	interval=(.68 if mode==1 else .53)+help_level*.055
	window=.28+help_level*.055
	timeline=-4.0
	Music.note(0,4,-14)
	_controls()

func _controls():
	if paused:
		view.info.text=Book.pick("演出暂停。继续后从停下的那一拍接着弹。","Paused. Resume to continue from this beat.")
		view.options([[Book.pick("继续  P","Resume  P"),pause_game,true],[Book.pick("重新排练","Restart"),retry]])
		return
	view.info.text=Book.pick("音符中心碰到金线时，点轨道或按对应键。错轨和连乱按会丢拍。","Hit the gold line. Tap a lane or press its key. Wrong lanes and extra taps cost beats.")
	if help_level>0:view.info.text+=Book.pick("  队友已放慢节奏。","  Your band slowed the tempo.")
	var buttons=[]
	for lane in 3:
		buttons.append([KEYS[lane]+"   "+Book.word(LANES[lane]),strike.bind(lane),true])
	buttons.append([Book.pick("暂停  P","Pause  P"),pause_game])
	view.options(buttons)
	for i in 3:view.row.get_child(i).action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS

func pause_game():
	if not view.live() or mode==0 or view.score>=0:return
	paused=not paused
	_controls()

func key(code:int) -> bool:
	if mode==0:
		if code not in [KEY_1,KEY_2]:return false
		begin(code-KEY_1+1)
	elif code==KEY_P:pause_game()
	elif not paused and code in [KEY_A,KEY_S,KEY_D]:strike([KEY_A,KEY_S,KEY_D].find(code))
	else:return false
	return true

func tap(p:Vector2):
	if p.y<213 or p.x<LEFT or p.x>=LEFT+3*LANE or mode==0:return
	strike(floori((p.x-LEFT)/LANE))

func tick(delta:float):
	if paused or mode==0 or view.score>=0:return
	var before:=floori(timeline)
	timeline+=delta/interval
	message_age=maxf(0,message_age-delta)
	for j in 3:burst[j]=maxf(0,burst[j]-delta*3.25)
	var now:=floori(timeline)
	if now>before and now<chart.size():
		if now<0:Music.note(0,3,-16.0)
		else:
			# 伴奏跟谱面使用同一个拍钟，按键负责前景旋律。
			if now%4==0:Music.note(-5,4,-17)
			elif mode==2:Music.note(2,3,-22)
			else:Music.note(TUNE[now]-12,0,-23)
	while next_note<chart.size() and timeline>next_note+window:
		_judge(false,Book.pick("晚了","Late"))
		next_note+=1
	if next_note==chart.size() and timeline>=chart.size()-.35:_finish()

func _judge(ok:bool,caption:String):
	success=ok
	message=caption
	message_age=.42
	if ok:
		hits+=1
		streak+=1
		best=maxi(best,streak)
	else:streak=0

func strike(lane:int):
	if not view.live() or paused or mode==0 or view.score>=0 or lane not in [0,1,2] or next_note>=chart.size():return
	if timeline< -window:return
	var diff:=timeline-next_note
	if absf(diff)>window:
		errors+=1
		_judge(false,Book.pick("抢拍","Early") if diff<0 else Book.pick("慢半拍","Late"))
		return
	var note:=next_note
	next_note+=1
	if chart[note]!=lane:
		_judge(false,Book.pick("错轨","Wrong lane"))
		Music.note(-12,1,-18)
		return
	var exact:=absf(diff)<window*.52
	if exact:perfect+=1
	_judge(true,Book.pick("正中！","Perfect!") if exact else Book.pick("合拍","On beat"))
	burst[lane]=1.0
	if lane==1:lamps=(lamps+1)%3
	Music.note(TUNE[note]+(0 if mode==1 else 5),[0 if mode==1 else 1,2,4][lane],-10.5)
	if exact:Music.fx(1)

func _finish():
	var net:=maxi(0,hits-errors)
	var rate:=float(net)/chart.size()
	var score:=3 if rate>=.9 and perfect*2>=chart.size() else 2 if rate>=.75 else 1 if rate>=.6 else 0
	var msg=Book.pick("有效 %d/%d 拍  ·  正中 %d  ·  最长连击 %d","Net %d/%d beats  ·  Perfect %d  ·  Best combo %d")%[net,chart.size(),perfect,best]
	if not score:msg+=Book.pick("  再排练一次吧。","  Try another rehearsal.")
	view.result(score,mode,msg)

func paint(c):
	var rock:=mode==2
	var t:float=c.clock if mode==0 or c.score>=0 else timeline*interval
	var pulse:=1.0-fposmod(timeline if mode and c.score<0 else t*1.6,1.0)
	_stage(c,t,rock,pulse)
	c.box(0,205,1064,225,Canvas.INK)
	if mode==0:
		_intro(c,t)
		return
	if c.score>=0:
		var style=Book.pick("原声小场","Acoustic set") if mode==1 else Book.pick("热闹摇滚","Rock show")
		c.label(style,0,258,1064,25,Canvas.SUN)
		for i in 3:
			var x=438+94*i
			var color=Canvas.SUN if i<c.score else Color("69526a")
			c.star(x,310+3*sin(t*3+i),22,color)
			c.disc(x,310+3*sin(t*3+i),10,color)
		var end=Book.pick("索菲娅数着掌声，卢卡斯又弹了一遍尾奏。","Sophia counts the claps. Lucas plays the outro again.") if c.score else Book.pick("米娅把灯调暗了。再听一次开头的四拍吧。","Mia dims the lights. Listen for the four opening beats.")
		c.label(end,0,389,1064,21,Canvas.CREAM)
		return
	for lane in 3:_track(c,lane)
	var net=maxi(0,hits-errors)
	c.box(0,0,1064,34,Pixel.INK)
	c.label(Book.pick("有效 %d / %d","Net %d / %d")%[net,chart.size()],8,24,232,19,Canvas.CREAM)
	c.label("%05d  ·  %d HIT"%[net*100+perfect*30+best*10,streak],808,24,250,19,Canvas.SUN)
	if timeline< -window:
		c.label(Book.pick("预备  %d","Count in  %d")%ceili(-timeline),263,25,538,21,Canvas.SUN)
	elif message_age>0:c.label(message,263,25,538,21,Canvas.MINT if success else Canvas.ROSE)
	else:c.label(Book.pick("过关目标  %d 拍","Goal  %d beats")%ceili(chart.size()*.6),263,24,538,18,Canvas.CREAM)
	var progress:=clampf((timeline+1)/chart.size(),0,1)
	c.box(0,205,1064*progress,4,Canvas.MINT)
	if paused:
		c.box(0,0,1064,430,Color("1b1426bd"))
		c.label(Book.pick("暂停","Paused"),0,232,1064,37,Canvas.CREAM)

func _intro(c,t:float):
	for lane in 3:
		var x=LEFT+lane*LANE
		c.box(x+4,219,340,109,Color("503253"))
		c.box(x+4,219,340,5,COLORS[lane])
		c.label(Book.person(NAMES[lane]),x,264,LANE,23,Canvas.CREAM)
		c.label(KEYS[lane]+"  ·  "+Book.word(LANES[lane]),x,303,LANE,22,COLORS[lane])
	c.label(Book.pick("原声用暖灯与轻拍。摇滚的速度更快，灯光跟着鼓点换色。","Warm lamps and a gentle pulse for acoustic. Faster beats and shifting lights for rock."),0,373,1064,20,Canvas.SUN)
	for i in 9:c.box(440+i*22,401,10,5+roundi(9*absf(sin(t*3+i))),COLORS[i%3])

func _track(c,lane:int):
	var x:=LEFT+lane*LANE
	var color:Color=COLORS[lane]
	var flash:float=burst[lane]
	c.box(x+4,213,340,211,Pixel.DEEP.lerp(color,.25*flash))
	for i in 4:
		var y:=ENTRY+(i+fposmod(timeline,1.0))*(TARGET-ENTRY)/TRAVEL
		if y<TARGET:c.box(x+9,y,330,2,Color("73516d"))
	c.box(x+4,TARGET-window*(TARGET-ENTRY)/TRAVEL,340,2*window*(TARGET-ENTRY)/TRAVEL,Color("ffde7a42"))
	c.box(x+7,TARGET-2,334,4,Canvas.SUN)
	for i in range(next_note,mini(next_note+5,chart.size())):
		if chart[i]!=lane:continue
		var left:=i-timeline
		if left>TRAVEL:continue
		var y:=roundi(TARGET-left*(TARGET-ENTRY)/TRAVEL)
		c.box(x+75,y-12,198,24,Canvas.INK)
		c.box(x+79,y-9,190,18,color)
		c.box(x+82,y-8,184,3,Canvas.CREAM)
		c.box(x+169,y-5,10,10,Canvas.INK)
		if absf(left)<=window:
			c.star(x+60,y,9,Canvas.SUN)
			c.star(x+288,y,9,Canvas.SUN)
	if flash>0:
		Pixel.burst(c,Vector2(x+174,TARGET),flash,color,86)
		for s in 6:
			var angle=s*TAU/6
			c.star(x+174+(1-flash)*76*cos(angle),TARGET-10+(1-flash)*34*sin(angle),4,color)
	c.label(KEYS[lane]+"   "+Book.word(LANES[lane]),x,414,LANE,20,color)

func _stage(c,t:float,rock:bool,pulse:float):
	var wood=Color("9e5146")
	var sky=Color("251745") if rock else Color("542e53")
	var frame=Pixel.INK
	c.box(0,0,1064,205,sky)
	for i in 26:
		var x=i*42
		c.box(x,0,10,176,Color("342041") if rock else Color("703958"))
		if i%2:c.star(x+12,50+(i*29)%79,3,Color("965b76"))
	for side in [0,1]:
		for i in 6:
			var x=i*12 if not side else 1052-i*12
			c.box(x,0,12,175-i*14,Color("98334d") if i%2 else Color("74284a"))
	# 后方灯架、吊灯和三束同步追光。
	for i in 18:
		var x=i*62+5
		var y=41+(i%6)*(5-i%6)
		c.stroke(Vector2(x,y),Vector2(x+62,41+((i+1)%6)*(5-(i+1)%6)),frame,3)
		if i%3!=0:
			c.box(x-4,y,9,12,COLORS[(i+lamps)%3] if rock else Canvas.SUN)
			c.box(x-3,y+1,4,6,Canvas.CREAM)
	for lane in 3:
		var x=LEFT+LANE*lane+174
		var light:Color=COLORS[(lane+lamps)%3] if rock else [Color("ffd77b"),Color("f6a780"),Color("ffe298")][lane]
		var top=roundf(x+sin(t*(2.7 if rock else .92)+lane*2)*(87 if rock else 33))
		var spread=81+burst[lane]*39
		c.draw_colored_polygon(PackedVector2Array([Vector2(top-13,38),Vector2(top+13,38),Vector2(x+spread,172),Vector2(x-spread,172)]),Color(light,.14+.12*pulse+.19*burst[lane]))
		c.box(top-16,29,32,11,frame)
		c.box(top-12,37,24,6,light)
	c.box(0,166,1064,39,frame)
	for i in 34:
		c.box(i*32,167,30,15,wood if not rock else Color("544082"))
		c.box(i*32,168,30,3,Color("e69a6d") if not rock else Color("c586da"))
	for x in [64,943]:
		c.box(x,104,58,72,frame)
		c.box(x+4,108,50,64,Color("41354e"))
		for y in [121,150]:
			c.disc(x+29,y,12 if y==121 else 17,Canvas.INK)
			c.disc(x+29,y,roundi(5+pulse*3),Color("8b6273"))
	for lane in 3:
		var x=LEFT+LANE*lane+174
		var bounce=roundf((2 if not rock else 4)*sin(t*4+lane)+burst[lane]*6)
		var force:float=burst[lane] if c.score<0 else .62*pulse
		if force>.2:
			for j in 4:c.box(x-68-j*9,119+j*9,38*force,4,COLORS[lane])
		c.person(NAMES[lane],x,174-bounce,force,lane==2)
		Pixel.burst(c,Vector2(x+62,112),force,COLORS[lane],50)
		if lane==0:
			var body=Pixel.RED if rock else Color("e5a051")
			c.disc(x-12,140-bounce,20,frame)
			c.disc(x-12,140-bounce,17,body)
			c.disc(x+4,133-bounce,11,body)
			c.stroke(Vector2(x-10,140-bounce),Vector2(x+56,112-bounce),frame,8)
			c.stroke(Vector2(x-10,140-bounce),Vector2(x+56,112-bounce),Canvas.SUN,2)
			c.disc(x-9,140-bounce,6,frame)
			c.box(x+48,106-bounce,14,9,body)
		elif lane==1:
			c.box(x-52,140,104,33,frame)
			for j in 9:
				var h=6+roundi(14*absf(sin(t*5+j))+burst[lane]*3)
				c.box(x-43+j*10,167-h,6,h,COLORS[(j+lamps)%3])
		else:
			c.disc(x,154,26,frame)
			c.disc(x,154,22,Color("b74657"))
			c.star(x,154,10,Canvas.SUN)
			for s in [-1,1]:
				var y=121+roundi(4*burst[2]*s)
				c.box(x+44*s,y,4,168-y,frame)
				c.box(x+44*s-17,y,37,5,Canvas.SUN)
				c.stroke(Vector2(x+13*s,138),Vector2(x+36*s,y-11+burst[2]*15),Canvas.CREAM,3)
	for i in 39:
		var x=5+i*28
		var y=198-absf(sin(t*3+i))*(10 if rock else 5)
		c.disc(x,y,10,frame)
		if rock or streak>=4:
			c.stroke(Vector2(x+8,y+3),Vector2(x+14,y-10-pulse*7),frame,5)
			if i%3==1:c.box(x+12,y-20-pulse*7,5,12,COLORS[i%3])
	if c.score>0:
		for i in 28:c.box((i*157)%1060,38+fposmod(i*31+t*(24+i%9),150),5,8,COLORS[i%3])
