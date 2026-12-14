extends "res://game/school_life.gd"

const TRAILS=[
 [
  ["窗台上的九月","September by the window"],
  [22,2,["翻到被折角的那一页","Turn to the folded page"],["照片里有两个人，一辆自行车。莉莉在背面写了『车到站时别回头』。","Two children, one bicycle. Lily wrote ‘Don’t look back when the bus stops.’"]],
  [24,1,["摸摸时刻表背后","Feel behind the timetable"],["一截被风吹薄的蓝色丝带，末端打了个水手结。湖岸有家修船的小屋。","A faded blue ribbon tied in a sailor’s knot. Who fixes boats by the lake?"]],
  [20,0,["对照绳结拉开夹层","Match the knot on the chest"],["里面有封写给七岁那年的信。『把我们的生日藏进密码里，等长大再拆。』","A letter to your seven-year-old selves. ‘My birthday is the code. Open when we’re older.’"]],
  ["童年的八音盒","Childhood music box"],["回莉莉家开书桌抽屉。","Try the desk at Lily’s house."]
 ],
 [
  ["轮子上的晚风","A breeze on wheels"],
  [33,2,["取出卡住的代币","Free the stuck token"],["背面刻着半个轮子。莱利说投币机和公园长椅下面的划痕一样。","Half a wheel. Riley has seen the same scratches on a park bench."]],
  [19,0,["沿着划痕描一遍","Trace the scratches"],["一张小地图！终点是一堆旧唱片，旁边画着两对轮子。","A tiny map! Two pairs of wheels and a pile of vinyl records."]],
  [25,0,["从唱片堆后取出木板","Look behind the records"],["『轮子我修好了。左脚踩这里，别怕。』莱利在板面画了个鞋印。","‘Wheels fixed. Left foot here. You’ve got this.’ Riley drew a footprint on the deck."]],
  ["枫木滑板","Maple skateboard"],["背包里可以切换滑板。","Equip the skateboard from your bag."]
 ],
 [
  ["外婆的厨房","Grandma’s kitchen"],
  [30,2,["找找烤箱侧面的字","Read the oven’s side"],["旁边挂着一只旧量杯，杯底画着三棵苹果树。","Three apple trees on the base of a measuring cup."]],
  [7,1,["掀开格子餐布","Lift the checked cloth"],["半张借书单粘在糖渍上，书名叫《妈妈不在家的下午》。","A library slip stuck to the sugar. ‘Afternoons Without Mom’."]],
  [15,0,["借出那本薄薄的书","Borrow the slim book"],["书页夹着一张给初学者的配方。只要一个苹果，剩下的交给时间。","A beginner’s recipe. One apple. Time does the rest."]],
  ["慢烤苹果配方","Slow apples"],["在家用烤箱做苹果脆片。","Make apple crisps in your oven."]
 ],
 [
  ["一条鱼的来信","A fish writes back"],
  [12,1,["摸摸船底的信封","Reach under the boat"],["纸上是一枚银色鱼鳞和两句谜语。『我的家藏在瀑布后。』","A silver scale. ‘My home hides behind falling water.’"]],
  [3,2,["拨开湿透的路标","Read the dripping sign"],["『我的朋友在木码头等了一个夏天。』","‘My friend waited a whole summer on the pier.’"]],
  [13,0,["系好旧鱼线","Mend the old line"],["一根竹竿靠在木箱旁。有人用红字写着『借你，用完靠回来』。","A bamboo rod marked ‘Borrow me. Put me back when done.’"]],
  ["竹钓竿","Bamboo rod"],["在湖边、码头或海滩垂钓。","Fish at the lake, pier or beach."]
 ],
 [
  ["灯塔以北","North of the lighthouse"],
  [5,1,["拼上残缺的星图","Fit the missing star"],["纸上写着『营地里没有路灯，抬头就能看见第七颗星』。","‘Camp has no streetlights. Look up for star seven.’"]],
  [2,2,["熄灯再看一眼","Look with the lights out"],["壁炉边的荧光箭头指着山顶，尽头画了一只巨大的眼睛。","A glowing arrow by the fire points to an eye on the peak."]],
  [0,0,["对准第七颗星","Focus on the seventh star"],["镜头尽头浮出一只狐狸。镜筒上绑着一只小星灯。","A fox comes into focus. A tiny lantern is tied to the scope."]],
  ["萤火星灯","Firefly lamp"],["入夜以后，脚边会有一点光。","A pool of light follows you after dark."]
 ]
]
const AnglerArt=preload("res://game/craft_pixels.gd")
const FISH=[
 ["柳溪小鲈","Willow perch"],["银尾鳟","Silvertail"],["镜湖鲤","Mirror carp"],
 ["红鳍鲷","Redfin"],["落日鲭","Sunset mackerel"],["月斑鱼","Moonspot"]
]
var reel=0.0
var fishing=false
var reel_meter:ProgressBar
var reel_goal=0
var reel_seconds=0.0
var reel_prompt:Label
var reel_combo:=0
var reel_score:=0
var reel_flash:=0.0
var reel_caught:=-1
var reel_slow:=false
var reel_was_near:=false
var reel_feedback:=""
var reel_view:Control

func trail_actions(parent:Node,site:int,prop:int):
	for trail in TRAILS.size():
		var step=hero.trails[trail]
		if step>=3:continue
		var entry=TRAILS[trail][step+1]
		if entry[0]!=site or entry[1]!=prop:continue
		action(parent,"✦  "+Book.word(entry[2]),trail_step.bind(trail,step),true)
	if site==22 and prop==1 and hero.trails[0]==3:
		action(parent,local("拧动抽屉密码盘","Try desk combination"),combination,true)
	if site in [12,13,34] and prop==2 and hero.trails[3]==3:action(parent,local("抛竿","Cast line"),cast_line)
	if site==7 and prop==1 and hero.orchard!=hero.day:
		action(parent,local("摘一个熟苹果","Pick one ripe apple"),func():
			hero.orchard=int(hero.day)
			Home.add(5)
			loot([5],local("刚摘的苹果特别脆。可以直接吃，也能带回家做派。","Eat it crisp or take it home to bake."),10))

func trail_step(trail:int,step:int):
	if hero.trails[trail]!=step:return
	hero.trails[trail]+=1
	var entry=TRAILS[trail]
	Book.advance(8)
	School.process_time()
	Book.save()
	Music.chime(3 if step<2 else 0)
	var stack=panel(Book.word(entry[0])+"    "+str(step+1)+" / 3",Callable(self,"hud"),875,371,true)
	text(stack,Book.word(entry[step+1][3]),24,INK,true)
	if step==2:
		if trail!=0:text(stack,"+  "+Book.word(entry[4]),23,RED)
		text(stack,Book.word(entry[5]),20,TEAL,true)
	action(stack,local("查看寻物笔记","Trail notes"),trail_notes)

func trail_notes():
	var stack=panel(local("寻物笔记","Treasure trails"),hints,985,647)
	for trail in TRAILS.size():
		var entry=TRAILS[trail]
		var step=hero.trails[trail]
		var done=step==3 and (trail!=0 or Home.has("lily"))
		var row=flow(stack)
		text(row,("✓ " if done else "◇ ")+Book.word(entry[0])+"   %d / 3"%step,22,RED).custom_minimum_size.x=365
		if not done:
			var site=entry[step+1][0] if step<3 else 22
			var prop=entry[step+1][1] if step<3 else 1
			action(row,Book.place(site)+"  /  "+Book.word(world.PROPS[world.ROOMS[site]][prop]),Callable(self,"change_area").bind(site))
		else:text(row,Book.word(entry[4]),20,TEAL)
		if step:text(stack,Book.word(entry[step][3] if step<3 or trail==0 else entry[5]),19,INK,true)
	if Home.has("lily"):action(stack,local("听一遍八音盒","Play music box"),func():Music.chime(0))
	if hero.trails[3]==3:
		text(stack,local("鱼类图鉴","Fish journal"),24,RED)
		for index in FISH.size():text(stack,(Book.word(FISH[index])+"  × "+str(hero.fish[index])) if hero.fish[index] else "…",20,TEAL)

func combination():
	if Home.has("lily"):
		Music.chime(0)
		info(Book.word(TRAILS[0][4]),local("八音盒又唱了一遍那年秋天的校歌。","The box plays the school song again."),Callable(self,"hud"))
		return
	var stack=panel(local("旧书桌  /  四位密码","Desk  /  four digits"),Callable(self,"hud"),796,391,true)
	text(stack,local("抽屉刻着「我的生日，月在前，日在后」。莉莉的生日记在手机的个人故事里。","‘My birthday, month then day.’ Check Lily’s story on your phone."),22,TEAL,true)
	var row=flow(stack)
	var digits=[0,0,0,0]
	for index in 4:
		var button=action(row,"0",Callable())
		button.custom_minimum_size=Vector2(92,69)
		button.pressed.connect(func():
			digits[index]=(digits[index]+1)%10
			button.text=str(digits[index]))
	var response=text(stack,"",20,RED)
	action(row,local("试试看","Try"),func():
		var story=db.stories[0]
		if digits[0]*10+digits[1]!=story[1] or digits[2]*10+digits[3]!=story[2]:
			response.text=local("咔哒。还差一点。","Click. Still locked.")
			Music.fx(3)
			return
		if Home.flag_once("lily"):
			hero.hearts[0]+=2
			hero.trust[0]+=1
			Book.remember(0,local("我们找回了童年的八音盒。","We found our old music box."))
		Book.save()
		Music.chime(0)
		chat(0,local("你还记得！我以为我们早就把它落在旧校车上了。来，听听……最后一个音还是跑调。","You remembered! I thought we left it on the bus. Listen… the last note is still flat."),11,true),true)

func cast_line():
	if hero.energy<4:
		info(local("先歇一下","Rest first"),local("抛竿至少需要 4 点体力。","Casting costs 4 energy."),Callable(self,"hud"))
		return
	var stack=panel(local("湖岸挑战  ·  看着浮标","Shore challenge  ·  Watch the float"),_leave_fishing,1080,660)
	fishing=true
	reel=0
	reel_seconds=0
	reel_goal=randi_range(47,85)
	reel_combo=0
	reel_score=0
	reel_flash=0
	reel_caught=-1
	reel_was_near=false
	reel_feedback=""
	reel_view=AnglerArt.Display.new(284,_draw_cast)
	reel_view.key=_fish_key
	reel_view.press=reel_in
	reel_view.mouse_filter=Control.MOUSE_FILTER_STOP
	stack.add_child(reel_view)
	reel_meter=ProgressBar.new()
	reel_meter.custom_minimum_size.y=8
	reel_meter.show_percentage=false
	reel_meter.add_theme_stylebox_override("fill",_fish_bar(AnglerArt.BLUE))
	reel_meter.add_theme_stylebox_override("background",_fish_bar(AnglerArt.INK))
	stack.add_child(reel_meter)
	reel_prompt=text(stack,local("等浮标进入红框。","Wait for the red frame."),21,TEAL)
	text(stack,local("红框内点水面或按空格收竿。可选：浮标过蓝星时按 A 引鱼，连续命中扩大红框。","Tap the water or press Space inside red. Optional: press A on each blue star to widen the catch zone."),18,INK,true)
	var buttons=HBoxContainer.new()
	buttons.add_theme_constant_override("separation",12)
	stack.add_child(buttons)
	_fish_button(buttons,local("收竿","Reel in"),reel_in,true)
	_fish_button(buttons,local("引鱼  A","Lure  A"),_lure)
	var speed=_fish_button(buttons,_speed_caption(),_switch_reel_speed)
	speed.name="ReelSpeed"
	if get("arcade")!=null:arcade.decorate(stack,0,0)
	Music.cue(&"drop")

func _fish_bar(tint:Color) -> StyleBoxFlat:
	var bar=StyleBoxFlat.new()
	bar.bg_color=tint
	return bar

func _fish_button(parent,caption:String,callback:Callable,primary:=false) -> Button:
	var b=action(parent,caption,callback,primary)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.focus_mode=Control.FOCUS_ALL
	b.custom_minimum_size.y=55
	AnglerArt.style(b,AnglerArt.RED if primary else AnglerArt.DEEP)
	return b

func _leave_fishing():
	fishing=false
	call("hud")

func _speed_caption() -> String:
	return local("恢复原速","Normal speed") if reel_slow else local("切到慢速","Slow down")

func _switch_reel_speed():
	if not fishing:return
	reel_slow=not reel_slow
	var button=panel_root.find_child("ReelSpeed",true,false)
	if button:button.text=_speed_caption()

func _fish_key(code:int) -> bool:
	if not fishing:return false
	if code==KEY_A:_lure()
	elif code==KEY_SPACE:reel_in()
	else:return false
	return true

func _bait_mark(i:int) -> float:
	return reel_goal*(.22+i*.22)

func _lure():
	if not fishing or reel_combo>=3:return
	reel_flash=.35
	if absf(reel-_bait_mark(reel_combo))<=5.5:
		reel_combo+=1
		reel_score+=100*reel_combo
		reel_feedback=local("鱼群靠近！","Fish closing in!")
		Music.note([0,4,7][reel_combo-1],0,-12)
	else:
		reel_feedback=local("等浮标碰到下一颗蓝星。","Wait for the next blue star.")
		Music.fx(2)

func reel_tick(delta:float):
	if not fishing:return
	if not is_instance_valid(reel_meter) or not reel_meter.is_inside_tree():
		fishing=false
		return
	reel_flash=maxf(0.0,reel_flash-delta)
	reel_seconds+=delta*(.50 if reel_slow else 1.0)
	reel=(1.0-cos(reel_seconds*2.3))*50
	reel_meter.value=reel
	var near=absf(reel-reel_goal)<=13+reel_combo*2
	if near and not reel_was_near:Music.cue(&"drop")
	reel_was_near=near
	reel_prompt.text=local("咬钩了！现在收竿！","A bite! Reel in now!") if near else reel_feedback if reel_flash>0 else local("等浮标进入红框。","Wait for the red frame.")

func reel_in():
	if not fishing or not is_instance_valid(reel_meter) or not reel_meter.is_inside_tree():return
	fishing=false
	hero.energy-=4
	Book.advance(15)
	School.process_time()
	var line=local("一圈涟漪。鱼吐了个泡泡，又游开了。","One ripple. A bubble. Gone.")
	if absf(reel-reel_goal)<=13+reel_combo*2:
		var fish=(3 if Book.area==34 else 0)+(2 if hero.time>1090 else 1 if Book.today.weather in [2,3] or Book.area==13 else 0)
		hero.fish[fish]+=1
		hero.money+=4+fish
		reel_caught=fish
		reel_score+=500+maxi(0,130-roundi(absf(reel-reel_goal)*10))
		line=Book.word(FISH[fish])+local("  ·  图鉴记录 %d 次，渔协奖励 $%d","  ·  Recorded %d times. Anglers’ award $%d")%[hero.fish[fish],4+fish]
		Music.chime(0)
	Book.save()
	var stack=panel(Book.place(Book.area),Callable(self,"hud"),1080,624)
	reel_view=AnglerArt.Display.new(284,_draw_cast)
	stack.add_child(reel_view)
	text(stack,line,22,TEAL,true)
	var buttons=HBoxContainer.new()
	buttons.add_theme_constant_override("separation",12)
	stack.add_child(buttons)
	_fish_button(buttons,local("再抛一竿","Cast again"),cast_line,true).disabled=hero.energy<4 or hero.school.pending>=0 or hero.time>=1439
	_fish_button(buttons,local("收好鱼竿","Pack up"),Callable(self,"hud"))
	if get("arcade")!=null:arcade.decorate(stack,0,reel_combo)

func _draw_cast(c):
	var w:float=c.size.x
	var t:float=c.time
	var span:float=w-268
	var x:float=208+span*reel*.01
	var y:=roundf(149+4*sin(t*5))
	var near:bool=fishing and absf(reel-reel_goal)<=13+2*reel_combo
	var caught:=not fishing and reel_caught>=0
	var force:=1.0 if caught else reel_flash/.35
	AnglerArt.box(c,0,0,w,284,AnglerArt.INK)
	for i in 8:AnglerArt.box(c,0,41+i*12,w,12,AnglerArt.DEEP.lerp(Color("db655e"),i/8.0))
	for i in 7:
		var width=roundi(sqrt(100-(i-3)*(i-3)*8)*7)
		AnglerArt.box(c,w-129-width*.5,65+i*10,width,10,AnglerArt.GOLD)
	for j in 18:
		for k in 5:AnglerArt.box(c,j*63-5*k,87+j%4*7+8*k,14+10*k,16,AnglerArt.INK)
	AnglerArt.box(c,0,132,w,85,Color("295486"))
	for i in 43:
		AnglerArt.box(c,fposmod(i*73+t*18,w),136+(i*17)%74,15+(i%4)*7,3,AnglerArt.BLUE if i%4 else AnglerArt.GOLD)
	AnglerArt.box(c,0,181,190,36,AnglerArt.INK)
	for i in 9:AnglerArt.box(c,i*21,183,18,16,Color("c77542"))
	AnglerArt.actor(c,-1,Vector2(88,180),4,t,force)
	var hook:=Vector2(x,y)
	if caught:hook=Vector2(292,103+sin(t*5)*10)
	var rod:=Vector2(228-34*force,54-17*force)
	c.draw_line(Vector2(113,138),rod,AnglerArt.INK,9)
	c.draw_line(Vector2(113,138),rod,AnglerArt.GOLD,4)
	c.draw_line(rod,hook,AnglerArt.PAPER,2)
	if fishing:
		AnglerArt.box(c,x-6,y-24,12,28,AnglerArt.INK)
		AnglerArt.box(c,x-4,y-21,8,13,AnglerArt.RED)
		AnglerArt.box(c,x-4,y-9,8,10,AnglerArt.PAPER)
		for i in 3:
			var radius=8+fposmod(t*22+i*13,38)
			c.draw_arc(Vector2(x,y+4),radius,.35,2.79,12,AnglerArt.BLUE,2)
	var at:Vector2=hook+Vector2(30,7) if caught else Vector2(208+reel_goal*span*.01+24*cos(t*2),178+sin(t*4)*6)
	if fishing or caught:
		_pixel_fish(c,at,t,caught)
		if caught or near:AnglerArt.burst(c,at,.62+.36*sin(t*6),AnglerArt.GOLD,56)
	AnglerArt.words(c,"%05d  ·  %d HIT"%[reel_score,reel_combo],0,29,240,21,AnglerArt.GOLD)
	if fishing:
		AnglerArt.words(c,local("咬钩！","BITE!") if near else local("看准浮标","Watch the float"),248,29,w-264,21,AnglerArt.GOLD if near else AnglerArt.PAPER)
		AnglerArt.box(c,208,236,span,23,AnglerArt.DEEP)
		var r=(13+2*reel_combo)*span*.01
		var center=208+reel_goal*span*.01
		AnglerArt.box(c,center-r,229,2*r,37,AnglerArt.RED)
		AnglerArt.box(c,center-3,226,6,43,AnglerArt.PAPER)
		for i in 3:AnglerArt.star(c,Vector2(208+span*_bait_mark(i)*.01,247),11 if i==reel_combo else 6,AnglerArt.BLUE if i>=reel_combo else AnglerArt.GOLD)
		AnglerArt.box(c,x-7,220,14,54,AnglerArt.INK)
		AnglerArt.box(c,x-4,223,8,48,AnglerArt.GOLD)
		AnglerArt.words(c,local("引鱼 %d/3","Lure %d/3")%reel_combo,0,255,193,20,AnglerArt.BLUE)
	else:
		AnglerArt.words(c,Book.word(FISH[reel_caught]) if caught else local("溜走了！","Got away!"),0,259,w,26,AnglerArt.GOLD)

func _pixel_fish(c,p:Vector2,t:float,caught:bool):
	var tint=AnglerArt.GOLD if caught else AnglerArt.BLUE
	var wag=roundi(5*sin(t*12))
	AnglerArt.box(c,p.x+20,p.y-12+wag,16,24,AnglerArt.INK)
	AnglerArt.box(c,p.x+22,p.y-8+wag,11,16,AnglerArt.RED)
	AnglerArt.box(c,p.x-25,p.y-9,51,18,AnglerArt.INK)
	AnglerArt.box(c,p.x-17,p.y-14,35,28,AnglerArt.INK)
	AnglerArt.box(c,p.x-21,p.y-6,44,12,tint)
	AnglerArt.box(c,p.x-14,p.y-11,28,22,tint)
	AnglerArt.box(c,p.x-14,p.y+6,25,4,AnglerArt.PAPER)
	AnglerArt.box(c,p.x-13,p.y-5,6,6,AnglerArt.INK)
	AnglerArt.box(c,p.x+5,p.y,9,5,AnglerArt.RED)
