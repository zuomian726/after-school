extends "res://game/social.gd"

const KIN=[["爸爸","Dad"],["妈妈","Mom"],["妹妹","Sister"]]
const OBJECT_TEXT=[
 ["被角一直鼓着。翻身时，床底就有金属轻轻碰到木头的声音。","Something clinks against the wood when you turn over."],
 ["抽屉底下写着一行小字。『以后搬家，一定别忘了带走这一格。』","A pencil scrawl says, ‘Next time we move, don’t forget this drawer.’"],
 ["一根红线串起了全家旅行的照片，最后一个图钉下空着一小块。","A thread connects the family trips. There’s a gap below the last pin."],
 ["锁扣上刻着球衣号码。锁眼很小，附近的木板被磨得发亮。","A jersey number is engraved on the tiny lock. The wood beside it shines."],
 ["风从窗缝里钻进来，木头上有一片小小的红影子。","Air slips through the window. Something red flutters against the wood."],
 ["窗台边有个空花盆。底下垫着一张手写的浇水表。","An empty pot sits on a hand-drawn watering chart."],
 ["那本蓝皮书比别的书厚了一截。翻开时，飘出一股肉桂味。","The blue book is unusually thick. It smells like cinnamon."],
 ["衣架下面整齐地摆着鞋。镜子旁贴着妹妹画的全家福。","Shoes line the floor below the hangers. Your sister’s drawing is taped beside the mirror."],
 ["唱片的 B 面刻着爸爸高中的毕业年份。","Dad’s graduation year is scratched into side B."],
 ["木楼梯又响了。","The stairs creak."],
 ["冰箱上贴着妈妈的字条。『下面一格留给你。记得拿牛奶！』","Mom’s note says, ‘Bottom shelf is yours. Don’t forget the milk!’"],
 ["烤盘上还有一点黄油。你记得妈妈做派时，总要多烤一块。","Butter on the tray. Mom always made one extra slice."],
 ["最矮的椅子垫了两本电话簿。妹妹说这样就跟你一样高了。","Your sister put two phone books on her chair to be as tall as you."],
 ["石头上刻着三个人的名字。旁边有一道细缝。","Three names in the stone. A hairline seam runs beside them."],
 ["坐垫缝里露出纸的一角，好像有人故意没藏好。","A corner of paper sticks out. Someone wanted it found."],
 ["最底下那个按键上贴了朵花。按下去，空空的磁带仓弹了出来。","A flower sticker marks the eject button. The empty deck clicks open."],
 ["听到碗响，角落里探出一颗小脑袋。","A little head peeks out at the clink of the bowl."],
 ["阳光从楼上漏下来。","Sun spills down the stairs."],
 ["水壶挂在杯子后面。把手上系着一个黄色蝴蝶结。","The watering can behind the mugs has a yellow bow on its handle."]
]

func home_floor(level:int):
	hero.house.floor=level
	Book.pos=Vector2(1148,405) if level else Vector2(994,523)
	world.direction=3
	Music.fx(2)
	call("show_world")
	Book.save()

func loot(items:Array,line:String,minutes:int=3):
	Book.advance(minutes)
	School.process_time()
	Book.save()
	world.queue_redraw()
	Music.chime(0)
	var stack=panel(local("收进背包","Tucked away"),Callable(self,"hud"),780,372,true)
	var group=HBoxContainer.new()
	group.add_theme_constant_override("separation",22)
	stack.add_child(group)
	var pictures=HBoxContainer.new()
	group.add_child(pictures)
	var body=column(group)
	for item in items:
		var frame=photo(pictures,Home.icon(item),Vector2(147,158))
		frame.pivot_offset=Vector2(73,79)
		frame.scale=Vector2(.55,.55)
		frame.create_tween().tween_property(frame,"scale",Vector2.ONE,.46).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		text(body,"+  "+Home.name_of(item),24,TEAL)
	text(body,line,21,INK,true)
	var row=flow(stack)
	action(row,local("继续探索","Keep looking"),Callable(self,"hud"),true)
	action(row,local("查看收藏","Collection"),collection)

func take_find(flag:String,item:int,line:String):
	if not Home.gain(flag,item):return
	loot([item],line)

func pocket_choice(parent:Node,caption:String,flag:String,item:int,detail:String):
	if not Home.has(flag):action(parent,caption,take_find.bind(flag,item,detail),true)

func room_line(index:int) -> String:
	if index==0 and Home.has("key"):return local("床下只剩一只落单的袜子。今晚应该能睡个好觉了。","Just one odd sock under there now. You’ll sleep better tonight.")
	if index==3 and Home.has("chest"):return local("箱底留着球衣的折痕，还有晒过太阳的味道。","The folds of the jersey left an impression in the lining.")
	if index==2 and Home.has("chest") and not Home.has("tape"):return local("合照背面的半张球票，刚好拼得上相框里露出来的另一半。","The ticket on your snapshot matches the torn edge behind the frame.")
	if index==4 and Home.has("leaf"):return local("远处的湖面像一张揉皱又摊平的锡纸。","The lake shines like crumpled foil.")
	if index==5:
		return Book.word([OBJECT_TEXT[5],["两瓣新芽钻了出来。","Two new leaves."],["花苞微微朝窗口歪着。","The bud leans towards the light."],["向日葵开了！最外圈的花瓣被阳光照得透亮。","It bloomed! Sun shines through the petals."]][hero.house.plant])
	if index==6 and Home.has("recipe"):return local("书脊的凹槽里压着一枚枫叶的形状。","There’s a maple-shaped hollow in the spine.")
	if index==10 and Home.today("fridge"):return local("今天那一格空了。妈妈明早会再补满。","Empty for today. Mom will restock tomorrow.")
	if index==11 and Home.has("recipe"):return local("苹果 × 1 ＋ 牛奶 × 1 → 肉桂苹果派 × 2。烤好需要 30 分钟。","1 apple + 1 milk makes two slices in 30 minutes.")
	if index==14 and Home.has("boat"):return local("窝进毯子里，能听到墙后水管咕噜咕噜的声音。","From under the blanket you hear the pipes gurgling.")
	if index==13 and Home.has("tin"):return local("原来这里刚好放得下我们一家人的夏天。","This place held an entire summer.")
	if index==15 and Home.has("heard"):return local("倒带时能听见倒着笑的声音。","The laugh plays backwards as you rewind.")
	return Book.word(OBJECT_TEXT[index])

func house_object(index:int):
	if index in [9,17]:
		home_floor(1 if index==9 else 0)
		return
	if index not in Home.spots():return
	if index not in hero.house.opened:hero.house.opened.append(index)
	var stack=panel(Home.scene_name()+"    /    "+Book.word(Home.LABELS[index]),Callable(self,"hud"),948,346,true)
	text(stack,room_line(index),23,INK,true)
	var row=flow(stack)
	var family_book=get("kinship")
	match index:
		0:
			pocket_choice(row,local("趴下看看","Look underneath"),"key",0,local("红绳被床脚勾住了。铜钥匙上刻了一个小小的 9。","The string snagged on the bed. A tiny 9 is etched on the key."))
			action(row,local("午睡半小时","Nap 30 min"),rest_home.bind("nap",30,18)).disabled=Home.today("nap")
			action(row,local("睡到明天","Sleep until tomorrow"),Callable(self,"sleep_until").bind(int(hero.day)+1))
		1:
			if 23 not in hero.found:action(row,local("拉开抽屉","Open drawer"),drawer,true)
			if Home.has("leaf") and not Home.has("bookmark"):action(row,local("做枫叶书签","Press a bookmark"),bookmark,true)
			if Book.today.grade<4:
				action(row,local("写作业 · 40 分钟","Homework · 40 min"),homework).disabled=hero.agenda.homework==hero.day
			action(row,local("关灯","Lights off") if hero.house.light else local("开灯","Lights on"),lights)
			action(row,local("邀请同学","Invite a friend"),invite)
		2:
			if Home.has("chest"):pocket_choice(row,local("取下最后一个图钉","Lift the last pin"),"tape",3,local("相框后面藏着一盘磁带。侧面贴着收音机上那种小花。","Behind the frame is a cassette with the same flower sticker as the radio."))
			action(row,local("布置照片墙","Arrange wall"),decorate)
			action(row,local("相册","Album"),album)
			action(row,local("纪念册","Yearbook"),Callable(self,"yearbook"))
		3:
			if Home.has("key") and not Home.has("chest"):action(row,local("转动铜钥匙","Turn brass key"),unlock_chest,true)
			elif not Home.has("key"):text(stack,local("轻轻推了一下，床底下也跟着响了一声。","A nudge. Something rattles under the bed."),20,TEAL,true)
			else:action(row,local("看看旧物","Look at keepsakes"),collection)
		4:
			pocket_choice(row,local("伸手接住","Catch it"),"leaf",10,local("一片枫叶刚好落进掌心。书桌上有两张吸水纸。","A leaf lands in your palm. There’s blotting paper on your desk."))
			if not Home.today("window"):action(row,local("看看湖面","Watch the lake"),rest_home.bind("window",10,5))
			if Home.has("camera"):action(row,local("拍照","Take photo"),take_photo.bind(-1))
		5:
			if not Home.has("seed"):text(stack,local("花盆里插着一根旧搅拌棒，上面画着烤箱。","A wooden stirrer in the pot has a tiny oven drawn on it."),20,TEAL,true)
			elif hero.house.plant<3:
				if Home.today("water"):text(stack,local("土还是湿的，明天再来吧。","Still damp. Check again tomorrow."),20,TEAL)
				elif not hero.house.water:text(stack,local("先去楼下水池灌满水壶。","Fill the can at the sink downstairs."),20,TEAL)
				else:action(row,local("播种浇水","Plant and water") if hero.house.plant==0 else local("浇水","Water"),grow,true)
			else:action(row,local("布置照片墙","Arrange wall"),decorate)
		6:
			pocket_choice(row,local("翻开蓝皮书","Open blue book"),"recipe",4,local("食谱的署名是外婆。最后一行写着『苹果不要切太厚』。","Grandma signed the recipe. ‘Don’t cut the apples too thick.’"))
			if Home.has("bookmark"):pocket_choice(row,local("把书签放进凹槽","Fit the bookmark"),"camera",14,local("书脊弹开了。咔嚓！相机里竟然还有胶卷。","The spine springs open. There’s film in this camera!"))
			action(row,local("读一章 · 15 分钟","Read · 15 min"),rest_home.bind("books",15,5)).disabled=Home.today("books")
		7:action(row,local("试穿","Try outfits"),wardrobe,true)
		8:action(row,local("停下唱片","Stop record") if hero.house.vinyl else local("放一首老歌","Play side B"),vinyl,true)
		10:
			if not Home.today("fridge"):action(row,local("拿走今天那份","Pack today’s share"),fridge,true)
		11:
			if Home.has("recipe"):action(row,local("烤苹果派","Bake pie"),bake,true).disabled=Home.count(5)<1 or Home.count(12)<1 or hero.time>1409
			else:text(stack,local("书架上好像有本蓝色的食谱。","Wasn’t there a blue cookbook upstairs?"),20,TEAL)
			if hero.trails[2]==3:
				action(row,local("烤苹果脆片","Bake apple crisps"),func():
					Home.add(5,-1)
					hero.energy=mini(100,hero.energy+24)
					call("elapse",15)).disabled=Home.count(5)<1
		12:
			if hero.time<665 and not Home.today("breakfast"):action(row,local("一起吃早饭","Family breakfast"),breakfast,true)
			for who in 3:action(row,Book.word(KIN[who]),Callable(self,"family").bind(who))
			if family_book:action(row,local("家庭日历","Family calendar"),family_book.open)
			if Home.count(6)>0 and not Home.has("mom"):action(row,local("给妈妈留一块","Save a slice for Mom"),Callable(self,"family").bind(1),true)
		13:
			if Home.has("dad") and Home.has("mom") and Home.has("sister"):
				pocket_choice(row,local("推开搁板","Slide mantel aside"),"tin",15,local("盒子里有三张手写的车票。目的地都写着「家」。","Three hand-drawn tickets. Each destination reads ‘Home’."))
			if Home.has("tin"):action(row,local("读家里的信","Read family letter"),family_letter,true)
			action(row,local("烤一会儿火","Warm up"),rest_home.bind("fire",15,9)).disabled=Home.today("fire")
		14:
			pocket_choice(row,local("掀开靠垫","Lift cushion"),"boat",9,local("船帆上写着莉莉的名字。带去枫木湖试试吧。","Lily’s name on the sail. Take it to Maple Lake."))
			if family_book:family_book.sofa(row)
			action(row,local("邀请同学","Invite a friend"),invite)
			action(row,local("躺一会儿","Rest"),rest_home.bind("sofa",20,12)).disabled=Home.today("sofa")
		15:
			if Home.has("tape"):action(row,local("播放蓝色磁带","Play blue cassette"),tape,true)
			action(row,local("关掉音乐","Turn off music") if hero.house.vinyl else local("调到音乐台","Tune to music"),vinyl)
		16:
			action(row,local("添满食盆","Fill bowl"),feed,true).disabled=Home.today("bowl")
			action(row,local("摸摸小狗","Pet dog") if hero.pet else local("挠挠小猫","Pet cat"),rest_home.bind("pet",8,4)).disabled=Home.today("pet")
			if family_book:family_book.pet_time(row)
		18:action(row,local("装满水壶","Fill watering can"),fill_can,true).disabled=hero.house.water
	Book.save()

func rest_home(key:String,minutes:int,energy:int):
	if Home.today(key):return
	Home.stamp(key)
	hero.mood=mini(100,hero.mood+7)
	hero.energy=mini(100,hero.energy+energy)
	call("elapse",minutes)

func drawer():
	if 23 not in hero.found:
		hero.found.append(23)
		if hero.found.size()%5==0:hero.money+=10
	Home.flag_once("letter")
	Book.save()
	info(local("搬家前的信","Letter from home"),local("『未来的我，想家的时候就打开那个小木箱。如果记不住钥匙在哪儿，躺在床上翻个身。』末尾是一串歪斜的星星。","‘Dear future me, if you’re ever homesick, open the chest. Forgot the key? Roll over in bed.’ A row of crooked stars follows."),Callable(self,"hud"))

func homework():
	if hero.agenda.homework==hero.day:return
	hero.agenda.homework=hero.day
	hero.study+=1
	hero.school.advice+=1
	call("elapse",40)

func bookmark():
	if not Home.has("leaf") or not Home.flag_once("bookmark"):return
	Music.fx(1)
	Book.save()
	info(local("薄如蝉翼","Paper thin"),local("压好的叶子正好能嵌进蓝皮书书脊。","The pressed leaf fits the hollow in the blue book."),Callable(self,"hud"))

func unlock_chest():
	if not Home.has("key") or not Home.flag_once("chest"):return
	Home.gain("photo",1)
	Home.gain("jersey",2)
	loot([1,2],local("球衣口袋里有一张合照。照片背面只剩半张球票，另一半呢？","A photo in the jersey pocket. Where’s the other half of the ticket?"))

func lights():
	hero.house.light=not hero.house.light
	Music.fx()
	call("elapse",0)

func vinyl():
	hero.house.vinyl=not hero.house.vinyl
	Music.scene(6 if hero.house.vinyl else 5)
	call("elapse",0)

func fill_can():
	hero.house.water=true
	Music.chime(3)
	Book.save()
	info(local("水壶装满了","Watering can filled"),local("壶底写着「窗台专用」。花盆就在阁楼床边。","‘For the windowsill.’ The pot is by the bed upstairs."),Callable(self,"hud"))

func grow():
	if not hero.house.water or Home.today("water") or hero.house.plant>=3:return
	if hero.house.plant==0:
		if Home.count(7)<1:return
		Home.add(7,-1)
	hero.house.water=false
	Home.stamp("water")
	hero.house.plant+=1
	if hero.house.plant==3:
		Home.gain("bloom",8)
		loot([8],local("一朵留在窗边，另一朵可以送给你惦记的人。","One bloom stays here. Give the other to someone special."))
	else:
		Music.chime(3)
		call("elapse",5)

func fridge():
	if Home.today("fridge"):return
	Home.stamp("fridge")
	Home.add(5)
	Home.add(12)
	loot([5,12],local("苹果洗好了。牛奶瓶上画着一个歪歪扭扭的笑脸。","A washed apple and a milk bottle with a lopsided smile."))

func bake():
	if not Home.has("recipe") or Home.count(5)<1 or Home.count(12)<1 or hero.time>1409:return
	Home.add(5,-1)
	Home.add(12,-1)
	Home.add(6,2)
	Home.flag_once("pie")
	Music.chime(1)
	loot([6],local("烤好了两块。要不要去餐桌那边，给妈妈尝一块？","Two slices. Maybe bring one to Mom at the table?"),30)

func breakfast():
	if Home.today("breakfast"):return
	Home.stamp("breakfast")
	hero.mood=mini(100,hero.mood+9)
	hero.energy=100
	Home.add(13)
	loot([13],local("妹妹从盘子里拿走最小的那块，把巧克力最多的塞进了你的口袋。","Your sister takes the smallest cookie. The one with extra chips goes in your pocket."),15)

func feed():
	if Home.today("bowl"):return
	world.companion.feeding=6
	world.companion.joy=3
	Home.stamp("bowl")
	hero.pets_day=hero.day
	hero.mood=mini(100,hero.mood+8)
	if Home.gain("pin",11):
		loot([11],local("一颗别针从食盆下面滚出来，正是妹妹找了很久的那颗。衣柜旁有镜子。","A pin rolls out from under the bowl. There’s a mirror by the wardrobe."))
	else:call("elapse",5)

func play_pet():
	world.companion.joy=3.5
	Music.chime(3)
	if not Home.today("pet"):
		hero.pets_day=hero.day
		rest_home("pet",5,4)
	else:world.queue_redraw()

func tape():
	if not Home.has("tape"):return
	Home.flag_once("heard")
	Book.remember(85,local("那盘磁带里有你的第一声啼哭。","Your first cry is on the tape."))
	Book.save()
	Music.chime(4)
	var body=panel(local("最后一节  /  A 面","Final quarter  /  Side A"),Callable(self,"hud"),899,326,true)
	var line=text(body,local("「请九号到场边……」哨声断了。走廊里有人一路跑着，气喘吁吁地笑。几秒钟的安静，然后，是一声小婴儿的啼哭。","‘Number nine, come to the side…’ A whistle cuts out. Footsteps, running. Breathless laughter. Silence, then a newborn’s cry."),24,INK,true)
	line.visible_ratio=0
	line.create_tween().tween_property(line,"visible_ratio",1.0,3.1)
	action(body,local("拿着球衣去问爸爸","Ask Dad about the jersey"),Callable(self,"family").bind(0))

func family_letter():
	Music.scene(3)
	if Home.flag_once("show"):
		for index in 3:hero.family[index]+=2
	Book.save()
	var body=panel(local("致下一次搬家的我们","For the next time we move"),Callable(self,"show_world"),928,508)
	for index in 3:
		var row=HBoxContainer.new()
		body.add_child(row)
		photo(row,staff_portrait(index+12),Vector2(106,106))
		text(row,Book.word([["  爸爸   那场决赛我没赶上。可你抓住了我的手指。我没错过。","  Dad   I missed the game. I was there when your hand closed around my finger."],["  妈妈   苹果切薄一点，派就能多分一个人。记得留把椅子。","  Mom   Thin slices make room for one more. Keep a chair free."],["  妹妹   我有三张单程票。你用掉一张，我就再画一张。","  Sis   Three tickets home. Use one and I’ll draw you another."]][index]),21,INK,true)

func staff_portrait(index:int) -> Texture2D:
	return Book.atlas(load("res://art/staff.png"),index%4,floori(index/4.0),4,4,3)

func collection():
	var stack=panel(local("随身小物","Keepsakes")+"  /  "+local("家里的发现","Finds from home"),Callable(self,"hud"),1010,647)
	var tabs=flow(stack)
	action(tabs,local("线索本","Clues"),hints)
	action(tabs,local("相册","Album"),album)
	action(tabs,local("背包","Bag"),Callable(self,"bag"))
	var grid=GridContainer.new()
	grid.columns=4
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",14)
	stack.add_child(grid)
	for item in Home.ITEMS.size():
		if Home.count(item)<=0:continue
		var card=action(grid,"",item_details.bind(item))
		card.custom_minimum_size=Vector2(220,149)
		var image=photo(card,Home.icon(item),Vector2(97,97))
		image.position=Vector2(61,6)
		image.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var caption=text(card,Home.name_of(item)+" × "+str(Home.count(item)),17,TEAL)
		caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		caption.position=Vector2(0,109)
		caption.size=Vector2(220,30)

func item_details(item:int):
	var stack=panel(Home.name_of(item),collection,790,422)
	var content=HBoxContainer.new()
	stack.add_child(content)
	photo(content,Home.icon(item),Vector2(208,200))
	var side=column(content)
	text(side,Home.ITEMS[item][2+lang],23,INK,true)
	var gains={5:8,6:30,12:10,13:15}
	if gains.has(item):
		var amount=gains[item]
		action(side,local("享用  ·  体力 +","Eat  ·  Energy +")+str(amount),func():
			if Home.count(item)<1:return
			Home.add(item,-1)
			hero.energy=mini(100,hero.energy+amount)
			Music.fx(1)
			call("elapse",3))
	if item==9 and not Home.has("lake"):action(side,local("去枫木湖","Maple Lake"),Callable(self,"change_area").bind(12))
	elif item==14:action(side,local("看相册","Album"),album)
	elif item==15:action(side,local("读信","Read letter"),family_letter)
	else:action(side,local("找找线索","Clues"),hints)

func hints():
	var stack=panel(local("铅笔记下的线索","Pencil notes"),collection,870,516)
	action(stack,local("镇上的寻物笔记","Town treasure trails"),Callable(self,"trail_notes"))
	var clues=Home.unfurl()
	text(stack,local("家里的小秘密   %d / 3","Family stories   %d / 3")%[int(Home.has("dad"))+int(Home.has("mom"))+int(Home.has("sister"))],24,TEAL)
	for entry in clues:text(stack,"◇   "+Book.word(entry),22,INK,true)
	if clues.is_empty():text(stack,local("这本手账已经写满了。","The notebook is full."),22,TEAL)
	if not Home.at_home():action(stack,local("回家","Go home"),Callable(self,"change_area").bind(23))

func decorate():
	var stack=panel(local("照片墙  ·  最多三件","Photo wall · three keepsakes"),Callable(self,"hud"))
	var row=flow(stack)
	for item in [1,2,3,8,9,10,11,15]:
		if Home.count(item)<=0 and item not in hero.house.displays:continue
		var shown=item in hero.house.displays
		action(row,("✓ " if shown else "")+Home.name_of(item),func():
			if item in hero.house.displays:
				hero.house.displays.erase(item)
				world.display_icons.erase(item)
			elif hero.house.displays.size()<3:
				hero.house.displays.append(item)
				world.display_icons[item]=Home.icon(item)
			world.queue_redraw()
			Book.save()
			decorate(),shown).disabled=not shown and hero.house.displays.size()>=3
	if row.get_child_count()==0:text(stack,local("收集到合照、树叶或其他纪念品，就可以贴在这里。","Pin snapshots, leaves and other mementos here."),21,TEAL,true)
	action(stack,local("看看布置","See the room"),Callable(self,"hud"))

func wardrobe():
	var stack=panel(local("穿哪一套？","What to wear?"),Callable(self,"hud"),864,615)
	var row=HBoxContainer.new()
	stack.add_child(row)
	photo(row,world.hero_texture(0,0),Vector2(255,314))
	var side=column(row)
	action(side,local("衣服、书包和鞋","Clothes, bags & shoes"),town.market.boutique,true)
	for index in 4:
		action(side,local(["日常服","九号球衣","节日毛衣","舞会礼服"][index],["Everyday","No. 9 jersey","Holiday knit","Formal"][index]),func():
			if index==0:_remove_uniform()
			hero.house.outfit=index
			Book.save()
			wardrobe(),hero.house.outfit==index).disabled=index==1 and not Home.has("jersey")
	if Home.has("pin"):action(side,local("银星别针","Star pin"),func():
		hero.house.pin=not hero.house.pin
		Book.save()
		wardrobe(),hero.house.pin)
	var colors=flow(stack)
	for index in db.coats.size():
		var button=action(colors,"◆",func():
			_remove_uniform()
			hero.look.coat=index
			hero.house.outfit=0
			Book.save()
			wardrobe())
		button.add_theme_color_override("font_color",Color(db.coats[index]))

func _remove_uniform():
	var current=hero.town
	if current.wear<0:return
	hero.look.coat=current.casual[0]
	hero.look.extra=current.casual[1]
	current.wear=-1
	current.casual=[]

func invite():
	var stack=panel(local("来家里坐坐","Come over"),Callable(self,"hud"))
	if Book.today.school and hero.time>=495 and hero.time<900 or hero.time>=1260 or hero.time<480:
		text(stack,local("上课的时候大家都走不开。上午八点以后、晚上九点以前，挑个空闲时间吧。","Try outside school hours, between 8 am and 9 pm."),21,TEAL,true)
		return
	if hero.house.visitors.size() and hero.house.visitors[1]==hero.day:
		text(stack,Book.person(hero.house.visitors[0])+local("今天已经来过了。"," has already visited today."))
		return
	text(stack,local("认识以后，好感达到 2 就可以约来家里。","Invite friends you’ve met with at least 2 hearts."),21,TEAL,true)
	for index in 25:
		if hero.met[index] and Book.Feelings.value(index)>=2:
			var row=flow(stack)
			text(row,Book.person(index)).custom_minimum_size.x=180
			action(row,local("一起打游戏","Play games"),visit.bind(index,false))
			action(row,local("一起复习","Study together"),visit.bind(index,true))

func visit(index:int,study:bool):
	# Friends study and play in the bedroom even when invited downstairs.
	if not Home.at_home() or hero.house.floor:
		wayfinder.bedroom(Vector2(676,538),local("回卧室","Bedroom"),visit.bind(index,study))
		return
	hero.house.visitors=[index,int(hero.day)]
	world.schedule.moment=-1
	hero.bond[index]+=1
	hero.hearts[index]+=1
	if study:
		hero.study+=1
		hero.school.advice+=1
	else:hero.mood=mini(100,hero.mood+12)
	Book.remember(index,local("一起在家复习。","Studied together at home.") if study else local("在家打双人游戏。","Played games at home."))
	Book.advance(45)
	School.process_time()
	world.load_area()
	Book.save()
	chat(index,local("等会儿，最后这道题……你别告诉我，我差一点就想到了。","Wait, this last problem… don’t tell me, I almost have it.") if study else local("我才发现，你家这个手柄的跳跃键得按两下。再来一局！","Your jump button needs two taps! Rematch?"),7 if study else 9)

func lake_boat():
	if Book.area!=12 or not Home.has("boat") or not Home.flag_once("lake"):return
	hero.met[0]=true
	hero.trust[0]+=1
	hero.hearts[0]+=1
	Book.remember(0,local("我们在枫木湖放走一艘纸船。这次我们跑得比它慢。","We raced a paper boat down Maple Lake. This time it won."))
	Book.advance(15)
	School.process_time()
	Book.save()
	chat(0,local("你看，船底！『船长』两个字还写反了。你妹妹怕你忘记这条路，让我陪你再走一遍。","Look underneath! ‘Captain’ is still backwards. Your sister asked me to walk this way with you in case you forgot."),3)

func family_secret(index:int) -> String:
	if index==0 and Home.has("heard") and Home.flag_once("dad"):
		return local("你听见了？那是你出生那天。我把录音机塞给队友，跑去了医院。后来他又带着它赶了过来……所以两种声音都在。","You heard it? I left the recorder with a teammate and ran to the hospital. He brought it over later. That’s how your first cry ended up on our game tape.")
	if index==1 and Home.count(6)>0 and Home.flag_once("mom"):
		Home.add(6,-1)
		Home.gain("seed",7)
		return local("等等，先别收盘子。这个边烤得跟外婆的一模一样。她每年都把向日葵种在窗边……来，这包种子给你。","Leave the plate a minute. That crust tastes just like Grandma’s. She grew sunflowers by the window every year. Here, take these seeds.")
	if index==2 and Home.has("lake") and Home.flag_once("sister"):
		return local("是我折的！你回来以后一直在找以前的东西……所以我想，能不能也藏一件现在的？","I made it! You keep looking for things from before. I thought, what if I hid something from now?")
	return ""

func family_dialog(index:int,line:String,secret:bool):
	var feeling=KinFaces.emotion(line,11 if secret else 1)
	world.life.react(85+index,feeling)
	hero.invitations[str(85+index)]=int(hero.day)
	world.queue_redraw()
	var family_book=get("kinship")
	var who=Book.word(KIN[index])
	var stack=panel(who,Callable(self,"hud"),1120,528 if family_book else 480,true)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",24)
	stack.add_child(row)
	var left=column(row)
	left.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var portrait=photo(left,staff_portrait(12+index),Vector2(209,219),line)
	KinFaces.react(portrait,line,feeling)
	var mood=text(left,Book.word(People.MOODS[feeling]),19,TEAL)
	mood.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var side=column(row)
	if secret:
		Music.chime(3)
		Book.remember(85+index,line)
		text(side,line,22,INK,true)
		if index==1:text(side,"+  "+Home.name_of(7),20,TEAL)
		action(left,local("记进线索本","Notebook"),hints)
	var said=text(side,"",18,TEAL)
	said.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	said.hide()
	var answer=text(side,line,23,INK,true)
	answer.visible=not secret
	hearts_view.link(left,85+index,Callable(self,"hud"))
	if hero.daily.ready:
		var span=Book.Daily.slot(index+85)
		if span:text(side,Book.clock(span[0])+"   ·   "+Book.Daily.title(index+85),18,TEAL,true)
	var choices=flow(side)
	var submit=_family_reply.bind(index,portrait,mood,said,answer,choices)
	var field=MessageInput.mount(self,side,submit,local("想对%s说什么？","Say something to %s…")%who)
	var prompts=[
		[["你第一次上场紧张吗？","Nervous at your first game?"],["今天上班怎么样？","How was work?"]],
		[["店里还剩什么面包？","Any bread left?"],["我来帮你吧。","Let me help."]],
		[["放学陪你练球？","Practice after school?"],["你又藏了什么？","What did you hide?"]]]
	for pair in prompts[index]:
		action(choices,Book.word(pair),submit.bind(Book.word(pair)))
	if _use_relay:
		text(side,local("联网 AI 会收到本次消息和对话背景。请勿输入隐私。","Online AI receives this message and scene context. Avoid private details."),16,TEAL,true)
		field.placeholder_text=local("也可以自己写，回车发送。","Or write your own reply.")
	if family_book:family_book.conversation(side,index,secret)
	action(left,local("回到家里","Back home"),Callable(self,"hud"))
	Book.save()

var _family_pending:Dictionary={}

func _family_reply(message:String,index:int,portrait:TextureRect,mood:Label,said:Label,answer:Label,choices:Control):
	if not is_instance_valid(answer) or not answer.is_inside_tree():return
	var field=answer.get_parent().find_child("Message",true,false)
	if not field or not field.editable:return
	Book.Feelings.spoken(85+index,message)
	var reply=preload("res://game/voices_family.gd").exchange(index,message,answer.text,not answer.visible)
	var saved=Book.save()
	said.text=(local("我说　","You  ") if saved else local("未保存 · 我说　","Not saved · You  "))+message
	said.show()
	var turn={"member":index,"question":message,"state":hero,"locale":lang,"answer":answer,"mood":mood,"portrait":portrait,
		"field":field,"choices":choices,"reply":reply}
	if _use_relay:
		var identity=["Dad. Ex-school athlete, office worker. Shows concern through small practical acts, dry humor.",
			"Mom. Runs a bakery. Notices small things, speaks directly, warm but tired on busy days.",
			"Younger sister. Elementary school. Playfully teases the older sibling she admires."][index]
		var data={"name":Book.word(KIN[index]),"identity":identity,"time":Book.dateline(),"place":Book.place(Book.area),
			"language":local("简体中文","English"),"last_line":answer.text,"expected_response":reply[0]}
		data.memories=hero.notes.get(str(85+index),[]).slice(-3)
		if Relay.request(85+index,message,data):
			_family_pending=turn
			MessageInput.busy(field,true)
			for button in choices.get_children():button.disabled=true
			mood.text=local("正在回复…","Typing…")
			return
	_show_family_answer(turn,"")

func _receive_family(index:int,line:String,question:String):
	if index<85 or _family_pending.is_empty():return
	var turn=_family_pending
	if index!=85+turn.member or question!=turn.question:return
	_family_pending={}
	if is_same(hero,turn.state) and turn.locale==lang:
		_show_family_answer(turn,line.strip_edges() if _use_relay else "")

func _show_family_answer(turn:Dictionary,line:String):
	var answer=turn.answer
	if not is_instance_valid(answer) or not answer.is_inside_tree():return
	var index=turn.member
	var portrait=turn.portrait
	var mood=turn.mood
	var reply=turn.reply
	MessageInput.busy(turn.field,false)
	for button in turn.choices.get_children():button.disabled=false
	answer.text=line if line else reply[0]
	answer.show()
	# The calendar sometimes opens with this same chapter memory.
	for note in answer.get_parent().get_children():
		if note is Label and note.get_index()>answer.get_index() and note.text==answer.text:note.hide()
	mood.text=Book.word(People.MOODS[reply[1]])+(" · AI" if line else local(" · 本地"," · Local"))
	KinFaces.react(portrait,answer.text,reply[1])
	world.life.react(85+index,reply[1])
	world.queue_redraw()

func take_photo(index:int=-1):
	if not Home.has("camera") or hero.house.photos.size()>=12:return
	clear("capture")
	var entry=[Book.area,int(hero.day),int(hero.time),index,Book.inside]
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var exposure=get_viewport().get_texture().get_image()
		exposure.resize(320,180,Image.INTERPOLATE_NEAREST)
		exposure.convert(Image.FORMAT_RGB8)
		entry.append(Marshalls.raw_to_base64(exposure.get_data()))
	Book.Together.daily(3)
	hero.house.photos.append(entry)
	if index>=0:Book.remember(index,local("我们在这里合影了。","We took a photo at ")+Book.place(Book.area))
	Music.cue(&"shutter")
	Book.save()
	album()
	curtain.color=Color.WHITE
	curtain.create_tween().tween_property(curtain,"color:a",0.0,.36)

func album():
	var stack=panel(local("相册","Album")+"   %d / 12"%hero.house.photos.size(),Callable(self,"hud"),1110,643)
	if not Home.has("camera"):
		text(stack,local("还没找到相机。阁楼的蓝皮书里有一个枫叶形状的凹槽。","No camera yet. Look for a maple leaf in the attic’s blue book."),22,TEAL,true)
		return
	action(stack,local("拍下眼前的景色","Capture this scene"),take_photo.bind(-1),true).disabled=hero.house.photos.size()>=12
	var grid=GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",20)
	stack.add_child(grid)
	for number in range(hero.house.photos.size()-1,-1,-1):
		var entry=hero.house.photos[number]
		var picture=column(grid)
		var date=Book.calendar(entry[1])
		if entry.size()==6:
			var raw=Marshalls.base64_to_raw(entry[5])
			if raw.size()==172800:
				photo(picture,ImageTexture.create_from_image(Image.create_from_data(320,180,false,Image.FORMAT_RGB8,raw)),Vector2(320,180))
		text(picture,"%d/%d  %s  %s"%[date.month,date.num,Book.clock(entry[2]),Book.place(entry[0])],18,TEAL)
		if entry[3]>=0:text(picture,Book.person(entry[3]),18,RED)
		action(picture,local("整理","Manage"),manage_photo.bind(number))

func manage_photo(number:int):
	var stack=panel(local("取出这张照片？","Remove photo?"),album,675,310)
	text(stack,local("相册会空出一页。取出的照片无法找回。","This frees a page. Removed photos cannot be recovered."),21,INK,true)
	action(stack,local("确认取出","Remove permanently"),func():
		hero.house.photos.remove_at(number)
		Book.save()
		album())
