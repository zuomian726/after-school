extends "res://game/trails.gd"

const INVITES=[
 [22,0,"我外婆要清相册了。帮我把那年夏天的照片排回去？","Grandma’s clearing out the album. Can we put that summer back in order?","难怪最后一张只有两双鞋。我们把相机搁在地上，光顾着追校车了。","Two pairs of shoes! We put the camera down and chased the bus."],
 [18,1,"我有三次出手机会。帮我算算，怎么刚好把比分追平？","Three shots. Can you figure out how to tie the score?","我刚刚差点又自己投了。下回我把最后一球传给你。","I almost took it again. Next time you get the last shot."],
 [16,4,"垫球的顺序有点乱。你能站场边给我比个手势吗？","My rotation’s a mess. Can you show me the signals?","我老盯着球。抬头看你的时候，反而接到了。","I finally looked up at you. That’s when I got it."],
 [15,0,"有人把借书卡撕成了四片。我总觉得，上面是首诗。","Someone tore a library card into four pieces. I think it’s a poem.","这句我认识。外婆也会写诗？我得找她问问。","I know this line. Grandma wrote poetry? I have to ask."],
 [19,2,"公园那只花猫又带了小猫来。你帮我认认，哪只是上周那只？","The park cat brought kittens again. Which one was here last week?","左耳缺一小块的那只认得你。明天它还会来吧。","The one with the nicked ear remembers you. Think it’ll come back?"],
 [18,4,"今天能晚点走吗？我想试试不用喊就能传球。","Can you stay? I want to try passing without calling out.","刚才那个假动作，连我自己都信了。","Even I fell for that fake."],
 [31,1,"给小朋友的篮球课还剩一点预算。陪我去广场挑器材吧。","We have a little money left for the kids’ clinic. Help me pick gear?","居然刚好够。那颗小号球就归最矮的孩子了。","Exactly enough. Smallest kid gets the little ball."],
 [16,6,"我今天不想喊口令。要是用拍子呢？","My voice needs a break. What if we use a beat?","原来我安静的时候，大家也听得到我。","They can hear me even when I’m quiet."],
 [33,6,"游戏厅那台旧机器吃了我的币。来替我报个仇？","That arcade machine ate my token. Want to get even?","我保证刚刚只按错了一次。好吧，两次。","I missed one beat. Okay, two."],
 [10,4,"左脚老慢半拍。放学后替我数三步，就三步！","My left foot is late. Count three steps for me? Only three!","我没跟别人说过，数到三我就不怕了。","Don’t tell anyone. On three I stop being scared."],
 [24,7,"去外州的校车地图有点乱。陪我看看下一站？","The route out of state looks wrong. Check the next stop?","我把回程也画上了。出去看看，又不是不回来。","I drew the way back too. Going away isn’t forever."],
 [30,1,"烘焙店还剩三盘小面包。分给队友之前，帮我数一下？","Three trays of rolls. Count with me before the team gets here?","最边上那只烤焦了。留给我，我喜欢脆的。","The end one’s burnt. I like it crunchy."],
 [11,4,"训练表被我擦破了。你能按记忆把跑位演一遍吗？","I erased a hole in my playbook. Remember the routes?","你改的那一步更好。别告诉我爸我刚夸你了。","Your change works. Don’t tell Dad I said so."],
 [11,6,"我……想把暗号大声喊一遍。那会儿场边应该没别人。","I… want to call the signals aloud. Nobody else should be there.","这次连对面都听见了吧？其实也没那么难。","They heard me across the field, didn’t they? That was okay."],
 [9,1,"我想把生日的钱换成球场通票。帮我算个数？","Could you check my sums for the birthday court passes?","这下不用谁请客了。咱们轮着来。","Now nobody owes anybody. We can take turns."],
 [9,4,"就三次发球。你要是看得出方向，我请你喝果汁。","Three serves. Guess the direction and juice is on me.","好吧，我的肩膀太明显了。橙汁还是苹果汁？","Fine. My shoulder gives it away. Orange or apple?"],
 [33,7,"我发现游戏厅后面有条近路，你能把弯记住吗？","There’s a shortcut behind the arcade. Can you remember the turns?","学会这条路，赶末班车就不用跑啦。","Now you’ll never have to run for the late bus."],
 [19,5,"我把底片混在一起了。帮我配回去，千万别看背面。","My negatives got mixed up. Match them up without looking at the back?","你还是看到了啊。那张笑得最傻的就是我。","So you saw. The goofy smile is me."],
 [15,3,"校史展明天就开了。我把年份抄反了，别告诉学生会。","The exhibit opens tomorrow. I mixed up the dates. Don’t tell council.","我把涂改的地方留着了。偶尔出错也没什么。","I left the correction visible. So I made a mistake."],
 [31,6,"我录了四小节，少了个能接住后半段的人。来不来？","I have four bars. I need somebody to echo the back half. In?","这段我就不剪了。你笑那一下，刚好在拍子上。","I’m keeping that laugh. Right on the beat."],
 [32,5,"汉堡店有几张空座位，要不要陪我给啦啦队分桌？","Help me seat the cheer squad at the diner?","你给我也留了一把椅子。刚刚我是不是笑得太大声了？","You saved me a seat too. Did I laugh too loud?"],
 [12,5,"湖水今天有好几种蓝。来帮我挑两张色卡？","There are so many blues on the lake. Match some swatches?","是这一种。我以前房间的窗帘就是这个颜色。","That one. My old curtains were that color."],
 [33,2,"老街机只有半边屏还亮着。敢不敢凭记忆破个纪录？","Half the screen is dead. Think we can win from memory?","第一名的缩写我填了两个人的。别问怎么塞下的。","I got both our initials on the board. Don’t ask how."],
 [25,3,"这几张旧报纸有点不对。来帮我看看日期？","Something’s off with these clippings. Check the dates?","更正启事在第二天。差点就写错了，谢谢你。","The correction came the next day. Thanks for catching that."],
 [24,7,"我想不用导航走回家。你愿意在后面跟一段吗？","I want to find my way home without a map. Could you follow me?","不用送了。下一段我认得……明天也走这边吧。","I know the rest. Let’s come this way tomorrow too."]
]
const CARDS=[
 ["排回故事","Story strips"],["刚刚好的和","Exact sum"],["观察配对","Field pairs"],["时间的顺序","Timeline"],
 ["跑位暗号","Play signals"],["色卡配对","Match colors"],["回声节拍","Echo beat"],["记住路线","Remember the turns"]
]
const STRIPS=[
 [["天亮了","Dawn"],["校车进站","Bus pulls up"],["我上车","I get on"],["车门关上","Doors close"]],
 [["写好信","Write"],["贴邮票","Stamp"],["投进邮筒","Mail it"],["等回信","Wait for reply"]],
 [["刨个小坑","Dig a hole"],["埋下种子","Plant a seed"],["第一片叶","First leaf"],["花开了","First bloom"]],
 [["打开相机","Camera on"],["按下快门","Press shutter"],["冲洗胶卷","Develop film"],["贴进相册","Fill album"]]
]
var puzzle={}
var game_buttons=[]
var game_status:Label
var game_hint:Label
var sprint
var serial=0
var invited_by=-1

func open_challenge(kind:int,who:int=-1):
	serial+=1
	var session=serial
	puzzle={"points":0,"combo":0,"kind":kind,"who":who,"moves":0,"answer":[],"picked":[],"cards":[],"busy":false,"won":false,"sum":0}
	var title=Book.word(CARDS[kind])
	var stack=panel((Book.person(who) if who>=0 else Book.word(School.COURSES[kind]))+"    /    "+title,Callable(self,"hud"),1136,680)
	sprint=SeminarArt.new()
	stack.add_child(sprint)
	var inner=column(stack)
	game_hint=text(inner,"",22,arcade.INK,true)
	var grid=GridContainer.new()
	grid.columns=4
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",9)
	inner.add_child(grid)
	game_buttons=[]
	var count=4
	if kind in [0,3]:
		game_hint.text=local("按事情发生的先后，依次点选四张纸条。","Tap all four pieces in chronological order.")
		puzzle.cards=range(4)
		puzzle.cards.shuffle()
		puzzle.answer=range(4)
		puzzle.base=randi_range(1870,1980)
		puzzle.variant=(hero.day+hero.study)%STRIPS.size()
	elif kind==1:
		count=8
		puzzle.cards=range(1,13)
		puzzle.cards.shuffle()
		puzzle.cards.resize(8)
		puzzle.sum=puzzle.cards[0]+puzzle.cards[1]+puzzle.cards[2]
		puzzle.cards.shuffle()
		game_hint.text=local("挑出三张数字卡，刚好加到 %d。","Choose three numbers that add to %d.")%puzzle.sum
	elif kind in [2,5]:
		count=8
		puzzle.cards=[0,1,2,3,0,1,2,3]
		puzzle.cards.shuffle()
		game_hint.text=local("翻开两张相同的卡。记住刚才的位置，找齐四对。","Flip two matching cards. Find all four pairs.")
	else:
		for step in 4+mini(2,Book.today.grade):puzzle.answer.append(randi_range(0,3))
		puzzle.cards=range(4)
		game_hint.text=local("记住亮起的顺序，然后依次重复。","Remember the lights, then repeat the sequence.")
	sprint.setup_dash(puzzle.answer.size() if puzzle.answer else 3 if kind==1 else 4,kind)
	for index in count:
		var button=action(grid,card_label(index),choose_card.bind(index,session))
		button.custom_minimum_size=Vector2(240,67)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		town.hotkey(button,KEY_1+index)
		button.custom_minimum_size.y=67
		button.accessibility_name=Book.pick("按键 %d   ","Key %d   ")%(index+1)+button.text
		if kind in [4,7]:
			var arrow=InputEventKey.new()
			arrow.keycode=[KEY_LEFT,KEY_UP,KEY_DOWN,KEY_RIGHT][index]
			button.shortcut.events=[button.shortcut.events[0],arrow]
		var number=text(button,str(index+1),16,arcade.INK)
		number.position=Vector2(11,6)
		game_buttons.append(button)
	game_status=text(stack,local("答错可重试。","Retry freely."),20,TEAL,true)
	text(stack,local("点卡片或按数字键。指针经过黄区时答对，额外加 100 分。不限时。","Tap or use number keys. Answer in the gold zone for 100 extra points. No time limit."),18,arcade.INK,true)
	var options=flow(stack)
	if kind in [4,6,7]:action(options,local("再看一次","Replay"),pattern.bind(session))
	var pace=action(options,local("慢速","Slow beat"),Callable())
	pace.pressed.connect(func():
		if not game_active(session):return
		sprint.slow=not sprint.slow
		pace.text=local("正常速度","Normal beat") if sprint.slow else local("慢速","Slow beat"))
	action(options,local("换一题","Shuffle"),open_challenge.bind(kind,who))
	action(options,local("先去别处","Leave"),Callable(self,"hud"))
	arcade.decorate(stack,-1 if kind==6 else kind,0)
	if kind in [4,6,7]:pattern(session)

func card_label(index:int,reveal:bool=false) -> String:
	var value=puzzle.cards[index]
	match puzzle.kind:
		0:return Book.word(STRIPS[puzzle.variant][value])
		1:return str(value)
		2:return local(["松果","羽毛","叶子","花瓣"][value],["Pinecone","Feather","Leaf","Petal"][value]) if reveal else "?"
		3:return str(puzzle.base+value*7+value*value)
		5:return local(["暖黄","砖红","湖蓝","翠绿"][value],["Gold","Red","Blue","Green"][value]) if reveal else "?"
		6:return ["Do","Mi","Sol","La"][value]
		_:return ["←","↑","↓","→"][value]

func game_active(session:int) -> bool:
	return serial==session and is_instance_valid(game_status) and game_status.is_inside_tree()

func play_note(index:int):
	if Music.effects:Music.note([0,4,7,9][index],0,-9)

func pattern(session:int):
	if not game_active(session) or puzzle.busy or puzzle.won:return
	puzzle.busy=true
	puzzle.picked.clear()
	sprint.combo=0
	sprint.step=0
	game_status.text=local("仔细看……","Watch…")
	await get_tree().create_timer(.45).timeout
	for value in puzzle.answer:
		if not game_active(session):return
		sprint.blink=value
		game_status.text=local("跟拍示范   ·   ","Watch   ·   ")+str(value+1)+"    "+card_label(value)
		game_buttons[value].modulate=arcade.SKY
		play_note(value)
		await get_tree().create_timer(.68 if sprint.slow else .39).timeout
		if not game_active(session):return
		sprint.blink=-1
		game_buttons[value].modulate=Color.WHITE
		await get_tree().create_timer(.19).timeout
	if not game_active(session):return
	puzzle.busy=false
	game_status.text=local("轮到你了！","Your turn!")

func _dash_hit(ok:bool,progress:int):
	sprint.strike(ok,progress)
	puzzle.points=sprint.points
	puzzle.combo=sprint.combo
	var strip=panel_root.find_child("Streak",true,false)
	if strip:strip.streak=sprint.combo
	if not ok:Music.fx(2)

func choose_card(index:int,session:int):
	if not game_active(session) or puzzle.busy or puzzle.won:return
	var value=puzzle.cards[index]
	var kind=puzzle.kind
	puzzle.moves+=1
	if kind in [4,6,7]:
		play_note(value)
		if value!=puzzle.answer[puzzle.picked.size()]:
			puzzle.picked.clear()
			_dash_hit(false,0)
			game_status.text=local("差一点。从头来过，或者再看一次。","Nearly. Start again, or watch once more.")
			return
		puzzle.picked.append(value)
		_dash_hit(true,puzzle.picked.size())
		game_status.text="%d / %d"%[puzzle.picked.size(),puzzle.answer.size()]
		game_buttons[index].modulate=arcade.SKY
		game_buttons[index].create_tween().tween_property(game_buttons[index],"modulate",Color.WHITE,.18)
		if puzzle.picked.size()==puzzle.answer.size():solve()
		return
	if index in puzzle.picked:return
	if kind in [0,3] and value!=puzzle.picked.size():
		_dash_hit(false,puzzle.picked.size())
		game_status.text=local("时间对不上。看看有没有更早的一张。","Look for an earlier one.")
		return
	game_buttons[index].modulate=arcade.SUN
	puzzle.picked.append(index)
	if kind in [0,3]:
		_dash_hit(true,puzzle.picked.size())
		game_status.text=" → ".join(puzzle.picked.map(func(choice):return card_label(choice)))
		if puzzle.picked.size()==4:solve()
	elif kind==1:
		var total=0
		for choice in puzzle.picked:total+=puzzle.cards[choice]
		game_status.text="%d / %d"%[total,puzzle.sum]
		sprint.step=puzzle.picked.size()
		if puzzle.picked.size()==3:
			if total==puzzle.sum:
				_dash_hit(true,3)
				solve()
			else:
				_dash_hit(false,0)
				game_status.text+=local("   还差 %d，再选一次。","   Off by %d. Try again.")%absi(total-puzzle.sum)
				for choice in puzzle.picked:game_buttons[choice].modulate=Color.WHITE
				puzzle.picked.clear()
	else:
		game_buttons[index].text=card_label(index,true)
		game_buttons[index].accessibility_name=str(index+1)+"   "+game_buttons[index].text
		if kind==5:game_buttons[index].modulate=Color(["ffcc54","ff8c86","80bffe","7ddfae"][value])
		if puzzle.picked.size()%2==0:
			var earlier=puzzle.picked[-2]
			if puzzle.cards[earlier]!=value:
				_dash_hit(false,floori(puzzle.picked.size()/2.0)-1)
				puzzle.busy=true
				await get_tree().create_timer(1.1 if sprint.slow else .68).timeout
				if not game_active(session):return
				for undo in 2:
					var back=puzzle.picked.pop_back()
					game_buttons[back].text="?"
					game_buttons[back].accessibility_name=str(back+1)+"   ?"
					game_buttons[back].modulate=Color.WHITE
				puzzle.busy=false
			else:_dash_hit(true,floori(puzzle.picked.size()/2.0))
			game_status.text="%d / 4"%floori(puzzle.picked.size()/2.0)
			if puzzle.picked.size()==8:solve()

func solve():
	if puzzle.won:return
	puzzle.won=true
	var kind=puzzle.kind
	var who=puzzle.who
	Music.chime(0)
	if who<0:
		if hero.field.lessons[kind]!=hero.day:
			hero.field.lessons[kind]=int(hero.day)
			School.credit(kind,false)
			hero.school.advice+=1
			hero.mood=mini(100,hero.mood+5)
		var row=INVITES
		var possible=[]
		for index in row.size():
			if row[index][1]==kind and Book.opened(row[index][0]):possible.append(index)
		if possible.size():
			var contact=possible[(int(hero.day)+kind)%possible.size()]
			if contact not in hero.field.invites:hero.field.invites.append(contact)
		Book.save()
		var stack=panel(Book.word(CARDS[kind])+"   ✓",Callable(self,"hud"),945,412,true)
		text(stack,Book.pick("得分 %06d    ·    最高连击 ×%d","SCORE %06d    ·    BEST COMBO ×%d")%[sprint.points,sprint.best],24,arcade.INK)
		text(stack,local("课堂挑战完成。心情 +5，学期辅导加分 +1（总计最多 4 分）。","Challenge complete. Mood +5 and term bonus +1 (up to 4)."),21,TEAL,true)
		if possible.size():
			var contact=possible[(int(hero.day)+kind)%possible.size()]
			text(stack,Book.person(contact)+"    "+row[contact][2+lang],21,INK,true)
		var links=flow(stack)
		action(links,local("放学邀约","Invitations"),after_school)
		action(links,local("继续上课","Next lesson"),Callable(self,"classes"),true)
		arcade.decorate(stack,kind,sprint.best)
		return
	if hero.field.done[who]==hero.day:return
	hero.field.done[who]=int(hero.day)
	hero.field.invites.erase(who)
	hero.field.total+=1
	hero.met[who]=true
	hero.hearts[who]+=1
	Book.Feelings.spent(who,8,Book.Feelings.TEAM)
	Book.Together.daily(4)
	hero.trust[who]+=1
	hero.bond[who]+=1
	hero.mood=mini(100,hero.mood+6)
	hero.money+=3
	Book.advance(35)
	var result=INVITES[who][4+lang]
	Book.remember(who,Book.place(Book.area)+"   ·   "+result)
	Book.save()
	chat(who,result,9,true)

func opportunities() -> Array:
	var result=hero.field.invites.duplicate()
	for offset in 25:
		var index=(int(hero.day)*7+Book.today.grade*3+offset)%25
		if index not in result and Book.opened(INVITES[index][0]):result.append(index)
		if result.size()>=hero.field.invites.size()+3:break
	return result

func after_school():
	var stack=panel(local("放学邀约","Invitations")+"   ·   "+str(hero.field.total),Callable(self,"hud"),1087,640)
	action(stack,local("放学后，算我一个！","Count me in!"),together.hub,true)
	var later=Book.today.school and hero.time<900
	var late=hero.time>1290
	text(stack,local("上课日 15:00 后，休息日全天。21:30 前到场，每项约 35 分钟。","School days after 3 pm, days off any time. Arrive by 9:30 pm. Each takes 35 min."),19,TEAL,true)
	if later:action(stack,local("回到课堂","Go to class"),Callable(self,"classes"))
	for index in opportunities():
		var entry=INVITES[index]
		var row=HBoxContainer.new()
		row.add_theme_constant_override("separation",23)
		stack.add_child(row)
		photo(row,Face.portrait(index,11 if index in hero.field.invites else 0),Vector2(120,120))
		var side=column(row)
		text(side,Book.person(index)+"   ·   "+Book.place(entry[0])+"   /   "+Book.word(CARDS[entry[1]]),21,RED)
		text(side,entry[2+lang],20,INK,true)
		var ops=flow(side)
		if hero.field.done[index]==hero.day:text(ops,local("今天一起完成了！","Done together today!"),20,TEAL)
		else:
			if index not in hero.field.invites:action(ops,local("记下邀约","Keep invite"),keep_invite.bind(index))
			if not later and not late:action(ops,local("去赴约","Meet up") if Book.area!=entry[0] else local("开始挑战","Start"),meet_up.bind(index),true)

	arcade.decorate(stack,1,hero.field.total)

func keep_invite(index:int):
	if index not in hero.field.invites and hero.field.done[index]!=hero.day:hero.field.invites.append(index)
	Book.save()
	after_school()

func meet_up(index:int):
	var entry=INVITES[index]
	if (Book.today.school and hero.time<900) or hero.time>1290 or hero.field.done[index]==hero.day:return
	if not Book.opened(entry[0]):
		call("change_area",entry[0])
		return
	if index not in hero.field.invites:hero.field.invites.append(index)
	if Book.area!=entry[0]:call("change_area",entry[0])
	Book.save()
	open_challenge(entry[1],index)
