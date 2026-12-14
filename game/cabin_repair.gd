extends RefCounted

const Canvas=preload("res://game/craft_canvas.gd")
const Pixel=Canvas.Pixel
const WOOD=Color("915139")
const OAK=Color("ce8352")
const TRIM=Color("64364a")
const PINE=Color("235454")
const WATER=Color("45878a")
const WALL=Vector2(188,115)
const STEP=Vector2(102,74)
const RACK=Vector2(13,319)
const SLOT=Vector2(174,0)

var view
var help_level:=0
var places:Array=[]
var undo_stack:Array=[]
var selected:=-1
var tries:=0
var moves:=0
var inspected:=false
var finishing:=false
var finish:Array=[]
var rating:=0
var flash:=0.0
var last:=-1
var round_id:=0
var combo:=0
var points:=0
var chain_time:=0.0
var trail_from:=Vector2.ZERO

func start(app,done:Callable,back:Callable,bonus:int):
	help_level=clampi(bonus,0,2)
	view=Canvas.new()
	view.mount(app,self,Book.pick("湖边木屋  ·  莉莉与奥利弗","Lakeside cabin  ·  Lily & Oliver"),done,back,1)
	retry()

func retry():
	if not view.live():return
	round_id+=1
	points=0
	combo=0
	chain_time=0
	view.score=-1
	view.choice=0
	var rng=RandomNumberGenerator.new()
	rng.seed=271+int(Book.hero.day)*83+round_id*487
	places=[-1,-1,-1,-1,-1,-1,0,1,2,3,4,5]
	for i in range(11,6,-1):
		var j=rng.randi_range(6,i)
		_swap(i,j)
	for i in help_level:
		var piece: int=[0,5][i]
		_swap(piece,places.find(piece))
	selected=-1
	tries=3+help_level
	moves=0
	rating=0
	flash=0
	last=-1
	inspected=false
	finishing=false
	finish=[]
	undo_stack=[]
	view.options([[Book.pick("撤回一步","Undo"),undo],[Book.pick("重新拼","Restart"),retry],[Book.pick("对照照片  ↵","Check photo  ↵"),inspect,true]])
	view.info.text=Book.pick("先选木板，再点墙格。点两块可交换。按右图拼好后对照照片。键盘用 1–6 和 A–F。","Pick a plank, then its wall slot. Tap two pieces to swap. Match the photo and check. Keys 1–6 and A–F.")
	if help_level>0:view.info.text+=Book.pick("  莉莉已拼好 %d 块。","  Lily fitted %d.")%help_level

func _swap(a:int,b:int):
	var prev=places[a]
	places[a]=places[b]
	places[b]=prev

func tick(delta:float):
	flash=maxf(0,flash-delta)
	chain_time=maxf(0,chain_time-delta)
	if chain_time<=0:combo=0

func key(code:int) -> bool:
	if finishing:
		if code not in [KEY_1,KEY_2]:return false
		decorate(code-KEY_1+1)
	elif code in [KEY_ENTER,KEY_KP_ENTER]:inspect()
	elif code in [KEY_BACKSPACE,KEY_Z]:undo()
	elif code>=KEY_A and code<=KEY_F:pick(code-KEY_A)
	elif code>=KEY_1 and code<=KEY_6:pick(6+code-KEY_1)
	else:return false
	return true

func tap(pos:Vector2):
	if finishing:return
	for i in 6:
		if Rect2(_origin(i),STEP).has_point(pos):
			pick(i)
			return
		if Rect2(RACK+SLOT*i,Vector2(170,102)).has_point(pos):
			pick(i+6)
			return

func _origin(slot:int) -> Vector2:
	return WALL+Vector2(slot%3,floori(slot/3.0))*STEP

func _center(i:int) -> Vector2:
	return RACK+SLOT*(i-6)+Vector2(83,49) if i>=6 else _origin(i)+Vector2(51,36)

func pick(slot:int):
	if not view.live() or view.score>=0 or finishing or slot<0 or slot>=12:return
	if selected<0:
		if places[slot]<0:
			view.info.text=Book.pick("先点一块有图案的木板。","Choose a painted plank first.")
			return
		selected=slot
		Music.fx(1)
		view.info.text=Book.pick("点 A–F 放到墙上，或点另一块交换。再点一次取消。","Pick A–F to fit, another plank to swap, or the same plank to cancel.")
		return
	if selected!=slot:
		trail_from=_center(selected)
		undo_stack.append([selected,slot,points])
		var old_count:=correct()
		_swap(selected,slot)
		moves+=1
		last=slot
		flash=.39
		var gain:=correct()-old_count
		if gain>0:
			combo+=gain
			chain_time=4.0
			points+=100*gain+25*(combo-1)
		else:
			combo=0
			points=0 if correct()==0 else mini(points,100*correct())
		Music.note(-7+slot%6,2,-12.0)
		view.info.text=Book.pick("奥利弗把照片扶正了。看看船头、山尖和水里的倒影。","Oliver straightens the photo. Check the bow, the peak and the reflections.")
		if not places.slice(0,6).has(-1):
			view.info.text=Book.pick("六格已满。点「对照照片」检查，也可以继续交换。","All six slots filled. Check the photo or keep swapping.")
	selected=-1

func undo():
	if not view.live() or finishing or view.score>=0:return
	selected=-1
	if undo_stack.is_empty():return
	var move=undo_stack.pop_back()
	_swap(move[0],move[1])
	moves-=1
	points=move[2]
	combo=0
	flash=0
	view.info.text=Book.pick("刚才那步撤回了。","Last move undone.")

func correct() -> int:
	var count:=0
	for i in 6:
		if places[i]==i:count+=1
	return count

func inspect():
	if not view.live() or finishing or view.score>=0:return
	selected=-1
	if places.slice(0,6).has(-1):
		view.info.text=Book.pick("木墙还有空格。装齐六块再检查，不扣次数。","Fill all six slots first. No checks used.")
		return
	inspected=true
	if correct()!=6:
		tries-=1
		Music.note(-10,1,-16)
		view.info.text=Book.pick("莉莉用薄荷绿标出对的位置。把红框里的木板换一换。","Lily marked correct planks in mint. Swap the ones marked red.")
		if tries>0:return
	else:
		rating=3 if tries==3+help_level and moves<=7 else 2 if tries>=2 else 1
		Music.cue(&"shutter")
	finishing=true
	if rating==0:
		view.info.text=Book.pick("光线太暗，今天没能拼完。收好原板，还是留下新草图？","Too dark to finish. Store the old planks or leave a new sketch?")
		view.options([[Book.pick("1  收好原板","1  Store planks"),decorate.bind(1)],[Book.pick("2  留新草图","2  Leave a sketch"),decorate.bind(2)],[Book.pick("重新拼","Retry"),retry]])
	else:
		view.info.text=Book.pick("三列木板依次收尾。上蜡保留旧画，刻星添新图。用得更多的手艺决定木屋的样子。","Finish three columns in turn. Wax preserves the scene. Stars add new art. Your majority decides the style.")
		view.options([[Book.pick("1  上蜡 · 留原样","1  Wax · Preserve"),decorate.bind(1)],[Book.pick("2  刻星 · 新创作","2  Carve · Reimagine"),decorate.bind(2),true]])

func decorate(style:int):
	if not view.live() or not finishing or view.score>=0 or style not in [1,2]:return
	if rating==0:
		view.result(0,style,Book.pick("天黑了。奥利弗把照片夹回相册。","Night falls. Oliver slips the photo back into his album."))
		return
	last=finish.size()
	trail_from=Vector2(94 if style==1 else 589,230)
	flash=.39
	combo+=1
	points+=150
	chain_time=4.0
	finish.append(style)
	Music.note(2+finish.size()*3,0 if style==1 else 2,-12)
	if finish.size()<3:
		view.info.text=Book.pick("收尾 %d/3  ·  为金边这一列选上蜡或刻星。","Finished %d/3  ·  Wax or carve the gold column.")%finish.size()
		return
	var choice=2 if finish.count(2)>=2 else 1
	var words=Book.pick("莉莉轻轻摸着旧画。和照片里一模一样。","Lily traces the old painting. Just like the photograph.") if choice==1 else Book.pick("奥利弗又拍了一张。旧湖面上多了一片我们刻的星光。","Oliver takes another photo. Our stars shine over the old lake.")
	view.result(rating,choice,words)

# 木板按同一套 32 × 22 网格描绘，照片、工作台和墙面缩放后保持相同构图。
func _piece(c,id:int,x:int,y:int,u:int):
	c.box(x,y,32*u,22*u,Canvas.INK)
	c.box(x+u,y+u,30*u,20*u,Color("f8ca83") if id<3 else Color("458b94"))
	var silk=Color("ffe4a7")
	if id<3:
		c.box(x+u,y+12*u,30*u,8*u,Color("eb9666"))
		c.box(x+u,y+18*u,30*u,3*u,PINE)
	else:
		for i in 5:
			c.box(x+(2+(id*7+i*11)%21)*u,y+(3+i*4)*u,7*u,u,Color("7bc3b3"))
	match id:
		0:
			c.disc(x+17*u,y+9*u,6*u,silk)
			c.box(x+4*u,y+6*u,9*u,2*u,Color("fff2cb"))
			for i in 4:c.box(x+u,y+(13+i*2)*u,(5+i*4)*u,2*u,PINE)
		1:
			for i in 8:
				c.box(x+(15-i*2)*u,y+(3+i*2)*u,(2+i*4)*u,2*u,silk if i<3 else Color("58707d"))
			for i in 5:c.box(x+(16+i*2)*u,y+(9+i*2)*u,3*u,2*u,Color("34455d"))
		2:
			for tree in [8,17,24]:
				var top=3 if tree==17 else 7
				for i in 6:c.box(x+(tree-i)*u,y+(top+i*2)*u,(2+2*i)*u,3*u,PINE)
				c.box(x+tree*u,y+14*u,2*u,6*u,TRIM)
		3:
			c.box(x+14*u,y+2*u,u,14*u,TRIM)
			for i in 5:c.box(x+16*u,y+(3+i*2)*u,(2+i*2)*u,2*u,silk)
			c.box(x+5*u,y+14*u,22*u,2*u,Color("a32e3e"))
			c.box(x+8*u,y+16*u,16*u,2*u,TRIM)
		4:
			for i in 5:
				var w=14-i*2
				c.box(x+(8+i*2)*u,y+(3+i*3)*u,w*u,u,Canvas.SUN)
			c.box(x+3*u,y+17*u,10*u,2*u,PINE)
			c.box(x+6*u,y+15*u,4*u,2*u,Canvas.ROSE)
		5:
			for post in [10,25]:
				c.box(x+post*u,y+5*u,3*u,15*u,TRIM)
				c.box(x+post*u,y+5*u,3*u,2*u,silk)
			c.box(x+6*u,y+10*u,25*u,4*u,WOOD)
			c.box(x+6*u,y+10*u,25*u,u,OAK)
	for end in [2,29]:c.box(x+end*u,y+2*u,u,u,TRIM)

func _lake(c,t:float):
	for i in 7:c.box(0,31*i,690,32,Color("4b4294").lerp(Color("ff9654"),i/6.0))
	c.disc(588,94,33,Color("ffe0a1"))
	for i in 14:
		var x=i*54-21
		var high=39+(i*31)%72
		for j in 6:c.box(x-j*7,203-high+j*14,12+j*14,25,PINE)
	c.box(0,189,690,95,WATER)
	for i in 26:
		c.box(6+(i*119)%643+4*sin(t*1.8+i),194+i%11*7,12+i%5*5,3,Color("99cec1") if i%3 else Canvas.SUN)
	c.box(0,272,690,37,TRIM)
	for i in 34:c.box(i*21,275,19,27,WOOD if i%3 else OAK)
	c.box(138,89,410,193,TRIM)
	for i in 10:c.box(145,94+i*18,396,15,OAK if i%2 else WOOD)
	c.box(164,101,354,177,TRIM)
	for i in 12:
		c.box(292-i*17,16+i*7,96+i*34,11,Canvas.INK)
		c.box(297-i*17,16+i*7,86+i*34,7,Color("984355") if i%2 else Color("b5564a"))
	c.box(321,46,38,37,TRIM)
	c.box(326,51,28,27,Canvas.SUN)
	c.box(338,50,4,29,WOOD)
	c.box(325,62,31,4,WOOD)
	c.person(0,75,290,flash*2.5)
	c.person(17,607,290,flash*2.5,true)
	c.box(560,233,44,24,Canvas.INK)
	c.box(564,237,36,15,Pixel.LILAC)
	c.box(580,219,9,17,Pixel.INK)
	c.box(587,228,11,7,Canvas.INK)
	c.disc(580,244,8,Color("6d99ab"))
	c.disc(580,244,5,Canvas.INK)
	if finishing and rating>0 and fposmod(t,3.5)<.12:c.star(587,233,11,Canvas.CREAM)
	for i in 8:
		var a=fposmod(i*1.4+t*.6,5.0)
		c.star(24+(i*83)%655+6*sin(a),251-a*13,2+int(sin(t*3+i)),Canvas.SUN)

func paint(c):
	var t:float=c.clock
	c.box(0,0,1064,430,Canvas.INK)
	_lake(c,t)
	c.box(688,0,376,309,Pixel.INK)
	c.box(718,14,316,191,Pixel.RED)
	c.box(714,10,316,191,Canvas.CREAM)
	c.box(822,5,97,17,Color("edc889"))
	c.label(Book.pick("奥利弗的旧照片","Oliver’s old photo"),718,50,307,20,TRIM)
	for i in 6:_piece(c,i,770+(i%3)*68,62+floori(i/3.0)*48,2)
	c.label(Book.pick("木屋南墙  ·  夏末","South wall  ·  Late summer"),720,184,303,16,WOOD)
	var summary=Book.pick("装好 %d/6  ·  检查剩 %d 次","Fitted %d/6  ·  %d checks left")%[6-places.slice(0,6).count(-1),tries]
	if finishing:summary=Book.pick("收尾  %d/3","Finishing  %d/3")%finish.size() if rating>0 else Book.pick("天色太暗了","Too dark to work")
	if c.score>=0:summary=Book.pick("修复评分  %d/3","Repair score  %d/3")%c.score
	c.label(summary,690,239,371,21,Canvas.SUN)
	var helper=Book.pick("选中金边木板，再点目标格","Gold frame = selected plank")
	if finishing:helper=Book.pick("上蜡 %d   ·   刻星 %d","Wax %d   ·   Stars %d")%[finish.count(1),finish.count(2)] if rating else Book.pick("可以重新挑战","You can try again")
	elif inspected:helper=Book.pick("对齐 %d/6","Aligned %d/6")%correct()
	c.label(helper,689,275,370,18,Canvas.CREAM)
	for i in 12:
		var rack=i>=6
		var p:Vector2=RACK+SLOT*(i-6) if rack else _origin(i)
		var color=TRIM
		if inspected and not rack:color=Canvas.MINT if places[i]==i else Canvas.ROSE
		if selected==i or (finishing and rating>0 and not rack and i%3==finish.size()):color=Canvas.SUN
		c.box(p.x,p.y,167 if rack else 102,100 if rack else 73,color)
		c.box(p.x+3,p.y+3,161 if rack else 96,94 if rack else 67,Pixel.DEEP if rack else Canvas.INK)
		if places[i]>=0:_piece(c,places[i],p.x+(35 if rack else 3),p.y+(17 if rack else 3),3)
		if rack:
			c.label(str(i-5),p.x+1,p.y+55,34,19,Canvas.SUN)
		else:
			if not finishing:
				c.box(p.x+4,p.y+4,22,23,Canvas.INK)
				c.label(String.chr(65+i),p.x+4,p.y+22,22,16,Canvas.CREAM)
			if i%3<finish.size():
				if finish[i%3]==2:c.star(p.x+72,p.y+21,10,Canvas.CREAM)
				else:c.box(p.x+6,p.y+7,89,4,Color("fff5c7af"))
		if i==selected:
			var pos:=_center(i)
			c.star(pos.x+35,pos.y-24,roundi(8+3*sin(t*11)),Canvas.SUN)
	c.box(6,4,236,36,Pixel.INK)
	c.label("%05d  ·  %d HIT"%[points,combo],6,29,236,20,Pixel.GOLD)
	c.box(6,38,roundi(236*chain_time/4.0),4,Pixel.BLUE)
	if last>=0 and flash>0:
		var pos:=_center(last)
		var f:=flash/.39
		for n in 4:
			var dot:=pos.lerp(trail_from,clampf((f-.58)*1.8+n*.065,0,1))
			c.box(dot.x-8,dot.y-4,16,8,Color(Pixel.GOLD,.8-n*.16))
		Pixel.burst(c,pos,f,Pixel.BLUE if combo>1 else Pixel.GOLD,62)
