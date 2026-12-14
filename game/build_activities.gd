extends RefCounted

const Rush=preload("res://game/build_rush.gd")
var run=Rush.fresh()
var lane
const P=preload("res://game/build_projects.gd")
const PetArt=preload("res://game/pet_art.gd")
var site
var app
var h:Dictionary:
	get:return Book.hero
var b:Dictionary:
	get:return site.build

func show(module,body:Node,i:int):
	site=module
	app=module.app
	match i:
		0,5:_court(body,i)
		1,2:_friends(body,i)
		3:_board(body)
		4:_stall(body)
		6:_hall(body)
		7:_shelter(body)

func _ready_for(i:int) -> bool:
	if not site.at(i,2):return false
	var last=b.days[i]
	if last<0:return true
	if i==3:return floori(last/7.0)<floori(h.day/7.0)
	if i==6:return Book.calendar(last).year<Book.today.year
	return last<h.day

func _return_later(body:Node,i:int) -> bool:
	if _ready_for(i):return false
	app.text(body,Book.pick("今天已经一起活动过了，明天再来吧。","You spent time together here today. Come back tomorrow."),20,app.TEAL,true)
	return true

func _reward(i:int,skill:int,minutes:int,message:String):
	b.days[i]=int(h.day)
	site.guide().gain(skill,1)
	site.save_result(i,minutes,message)

# Play the full basketball game. Only the normal match settlement charges
# energy and time. Leaving early never earns the local daily skill point.
func _court(body:Node,i:int):
	var early=i==5 and h.time<1080
	if early:
		app.text(body,Book.pick("灯在 18:00 亮起。先去做点别的，或在场边等开灯。","The lights come on at 18:00. Come back then or wait courtside."),20,app.TEAL,true)
		site.offer(body,5,Book.pick("等到 18:00","Wait until 18:00"),_wait,ceili(1080-h.time))
		return
	if _ready_for(i):
		app.text(body,Book.pick("今天首次打完全场，运动 +1。退场不计成绩。","Finish a session for Sport +1 today. Leaving early doesn’t count."),19,app.TEAL,true)
	if i==0:site.offer(body,i,Book.pick("自由训练","Free practice"),_play.bind(i,0),45,10)
	site.offer(body,i,Book.pick("私人友谊赛","Private game") if i==0 else Book.pick("灯下篮球赛","Night game"),_play.bind(i,1),75,10)

func _wait():
	if not site.at(5,2) or h.time>=1080 or site.reason(ceili(1080-h.time),0):return
	if app.town.finish(1080-h.time):site.show_site(5)

func _play(i:int,mode:int):
	if i not in [0,5] or not site.at(i,2) or mode not in [0,1]:return
	if i==5 and (h.time<1080 or mode!=1):return
	if site.reason(75 if mode else 45,10):return
	app.play(0,mode)
	for child in app.ui.get_children():
		if child.has_signal("complete"):
			child.connect("complete",_played.bind(i,h,int(h.day)),CONNECT_ONE_SHOT)
			break

func _played(_score:int,_total:int,i:int,owner:Dictionary,day:int):
	if not is_same(owner,h) or day!=h.day or not _ready_for(i):return
	b.days[i]=day
	site.guide().gain(1,1)
	if not Book.save():app.info(Book.pick("存档失败","Save failed"),Book.pick("运动成长暂存于本次游戏。","Your skill gain is in memory only."),app.hud)

func _friends(body:Node,i:int):
	if _return_later(body,i):return
	app.text(body,Book.pick("选个朋友，一起给花浇水，再去长椅坐坐。","Choose a friend to water the flowers with, then sit on the bench.") if i==1 else Book.pick("选一个领队，叫上木屋的朋友一起聚会。","Choose a host and bring your cabin friends together."),20,app.TEAL,true)
	var links=app.flow(body)
	for who in 25:
		if not h.met[who] and who!=P.HOSTS[i]:continue
		site.button(links,Book.person(who),_invite.bind(i,who),who==P.HOSTS[i])

func _invite(i:int,who:int):
	if not _ready_for(i) or who not in range(25):return
	var body=app.panel(Book.word(P.USES[i]),site.open.bind(i),975,546)
	var row=app.town.row(body)
	app.photo(row,app.Face.portrait(who,7),Vector2(138,143))
	var question=Book.pick("那朵最小的花今天也开了。你最近有没有一件想慢慢做好的事？","The tiniest flower opened today. Is there something you’d like to take your time with?")
	if i==2:question=Book.pick("灯串接好了，大家都到齐了。今天的聚会怎么玩？","Lights are up, everyone’s here. What shall we do?")
	app.text(row,Book.person(who)+"   ·   "+question,22,app.INK,true)
	var actions=[["聊聊最近的烦恼","Talk about a worry"],["交换小小的心愿","Trade wishes"]] if i==1 else [["用灯影讲故事","Tell shadow stories"],["摊开星图找北斗","Find the Big Dipper"]]
	for choice in 2:
		site.offer(body,i,Book.word(actions[choice]),_visit.bind(i,who,choice),20 if i==1 else 35)

	app.arcade.decorate(body,i)

func _visit(i:int,who:int,choice:int):
	if i not in [1,2] or choice not in [0,1] or who not in range(25) or not _ready_for(i):return
	if who!=P.HOSTS[i] and not h.met[who]:return
	var minutes=20 if i==1 else 35
	if not site.charge(minutes,0):return
	var message
	var skill
	if i==1:
		message=Book.pick("你说了好久。对方一直听着，把长椅上晒暖的一半让给了你。","You talked for a long time. Your friend listened and gave you the warm half of the bench.") if choice==0 else Book.pick("你们在花盆底下压了两张心愿纸条，约好花谢时再读。","Two wishes went under the pot. You’ll read them when the last petals fall.")
		skill=4
		h.trust[who]+=1
	else:
		message=Book.pick("三双手在木墙上变出了一只长着鹿角的兔子。","Three pairs of hands made a rabbit with antlers on the cabin wall.") if choice==0 else Book.pick("你们把七颗星描在窗上。以后即使阴天也能找着北。","You traced seven stars on the window. Now even on cloudy nights you can find north.")
		skill=3 if choice==0 else 5
		site.friend(17 if who==0 else 0,message)
	site.friend(who,message)
	h.mood=mini(100,h.mood+10)
	_reward(i,skill,minutes,Book.person(who)+"   ·   "+message+Book.pick("  亲近了些，心情 +10。","  Closer friends. Mood +10."))

func _issue() -> int:
	return floori(h.day/7.0)%P.NEWS.size()

func _board(body:Node,miss=false):
	var entry=P.NEWS[_issue()]
	var week=floori(h.day/7.0)+1
	app.text(body,Book.pick("艾玛的走廊周报    第 %d 期","Emma’s Hallway Weekly    Issue %d")%week,22,app.RED,true)
	app.text(body,Book.pick("采访笔记   ","Notes   ")+Book.word(entry[0]),20,app.INK,true)
	if not _ready_for(3):
		app.text(body,Book.pick("已刊登   ","In print   ")+Book.word(entry[1])+Book.pick("    ·    未证实   ","    ·    Unverified   ")+Book.word(entry[2]),21,app.TEAL,true)
		return
	app.text(body,Book.pick("这条是传闻。对照笔记再选一次。","That’s a rumor. Check the notes and try again.") if miss else Book.pick("哪条能登上本周头条？另一条放进待核实栏。","Pick a headline. The other tip stays in the unverified column."),19,app.TEAL,true)
	for n in 2:
		var choice=(week+n)%2
		site.offer(body,3,Book.word(entry[choice+1]),_publish.bind(choice),15)

func _publish(choice:int):
	if not _ready_for(3):return
	if choice!=0:
		var body=app.panel(Book.word(P.TITLES[3]),site.open.bind(3),924,466)
		_board(body,true)
		app.arcade.decorate(body,3)
		return
	if not site.charge(15,0):return
	var message=Book.pick("和艾玛核实了消息。头条是《%s》。","Checked the facts with Emma. Our headline was “%s”.")%Book.word(P.NEWS[_issue()][1])
	site.friend(23,message)
	h.trust[23]+=1
	_reward(3,0,15,message+Book.pick("  观察 +1，信任 +1。","  Observation +1, trust +1."))

# A pop-up shift shares the paid-day flag with the six established jobs.
# Its receipts stay here because the old work log only accepts job IDs 0–5.
func _shift_block() -> String:
	if h.work==h.day:return Book.pick("今天已经领过工资。","Already paid today.")
	if Book.today.school and h.time<900:return Book.pick("放学后再来。","Come after school.")
	var slot=h.town.booking
	if slot and slot[1]==h.day and h.time<slot[2]+31:return Book.pick("先处理今天的排班。","You have a shift booked today.")
	if h.time<540 or h.time+45>1260:return Book.pick("排班时间 09:00–21:00。","Shifts run 09:00–21:00.")
	if h.town.earned>1000000000-17:return Book.pick("工资记录已满。","Wage log full.")
	return site.reason(45,7)

func _stall(body:Node):
	app.text(body,Book.pick("今日新品 · 购买后立即使用","Today’s specials · Use immediately"),20,app.RED,true)
	var links=app.flow(body)
	for id in 3:
		var item=P.GOODS[id]
		var effect=Book.pick(["体力","心情","学业"][id],["Energy","Mood","Study"][id])
		var label="%s  $%d  ·  %s +%d"%[Book.word(item),item[2],effect,item[3+id]]
		var why=_shop_block(id)
		var btn=site.button(links,label,_buy.bind(id))
		btn.disabled=why!=""
		btn.tooltip_text=why
	var caption=Book.pick("临时店员 · 底薪 $8，每单 +$3。今天只能上一班。已接待 %d 人，最佳 %d/3。","Pop-up clerk · $8 plus $3 per correct order. One paid shift a day. Served %d, best %d/3.")%[b.sales,b.best]
	if h.time<540 or h.time+5>1260:caption=Book.pick("小铺已关门，营业时间 09:00–21:00。","Closed. Open 09:00–21:00.")
	app.text(body,caption,19,app.TEAL,true)
	site.offer(body,4,Book.pick("接三张订单","Serve three guests"),_order.bind(0,0),45,7,0,_shift_block())

func _shop_block(id:int) -> String:
	if h.time<540 or h.time+5>1260:return Book.pick("已打烊","Closed")
	if id==0 and h.energy>=100 or id==1 and h.mood>=100:return Book.pick("已满","Full")
	return site.reason(5,0,P.GOODS[id][2])

func _buy(id:int):
	if not site.at(4,2) or id not in range(3) or _shop_block(id):return
	var item=P.GOODS[id]
	if not site.charge(5,0,item[2]):return
	h.energy=mini(100,h.energy+item[3])
	h.mood=mini(100,h.mood+item[4])
	h.study+=item[5]
	site.save_result(4,5,Book.pick("已使用 ","Used ")+Book.word(item)+"  −$%d"%item[2])

func _guest(n:int) -> int:
	return P.CUSTOMERS[(int(h.day)+n*3)%P.CUSTOMERS.size()]

func _request(n:int) -> int:
	return (int(h.day)+n*2+b.style[4])%3

func _order(n:int,score:int):
	if not site.at(4,2) or _shift_block():return
	var body=app.panel(Book.pick("快闪小铺","Pop-up shop")+"    %d / 3    ★ %d"%[n+1,score],site.open.bind(4),1024,592)
	var row=app.town.row(body)
	var who=_guest(n)
	app.photo(row,app.Face.portrait(who,1),Vector2(146,146))
	app.text(row,Book.person(who)+"   ·   "+Book.word(P.REQUESTS[_request(n)]),22,app.INK,true)
	lane=Rush.add(body,7,run)
	var choices=app.flow(body)
	for id in 3:
		site.button(choices,"%d  "%(id+1)+Book.word(P.GOODS[id]),_deliver.bind(n,score,id),false,KEY_1+id)
	app.text(body,Book.pick("选出顾客想要的商品。三人都接待完才结算。","Choose what the customer needs. Finish all three orders for pay."),18,app.TEAL,true)

	app.arcade.decorate(body,4,run.combo)

func _deliver(n:int,score:int,id:int):
	if not site.at(4,2) or n not in range(3) or score<0 or score>n or id not in range(3) or _shift_block():return
	if is_instance_valid(lane):lane.finish(id==_request(n))
	score+=int(id==_request(n))
	if n<2:
		_order(n+1,score)
		return
	if not site.charge(45,7):return
	var wage=8+score*3
	var saved=mini(1000000000-h.town.savings,floori(wage/4.0)) if h.town.auto_save else 0
	h.work=int(h.day)
	h.money+=wage-saved
	h.town.earned+=wage
	h.town.savings+=saved
	h.town.rep=mini(100,h.town.rep+maxi(0,score-1))
	b.sales+=3
	b.best=maxi(b.best,score)
	for j in 3:
		var who=_guest(j)
		h.familiarity[who-25]+=1
		Book.remember(who,Book.pick("在街角的小铺点了","Ordered at the pop-up stall · ")+Book.word(P.GOODS[_request(j)]))
	_reward(4,4,45,Book.pick("完成 %d/3 单，工资 $%d，存入 $%d。沟通 +1。","Correct orders %d/3. Pay $%d, saved $%d. Communication +1.")%[score,wage,saved]+"   ★ %d   COMBO ×%d"%[run.score,run.peak])

func _hall(body:Node):
	var title=Book.word(P.PROGRAMS[(Book.today.year-2026)%P.PROGRAMS.size()])
	app.text(body,"%d   ·   "%Book.today.year+title,23,app.RED,true)
	if _ready_for(6):
		app.text(body,Book.pick("灯光组招募志愿者。按今年的彩排单依次点亮三盏灯。","Volunteer with the crew. Follow this year’s lighting cues in order."),19,app.INK,true)
		site.offer(body,6,Book.pick("灯光彩排","Rehearse cues"),_lights.bind(0),20,2)
	else:app.text(body,Book.pick("今年的灯光彩排已经完成。","You ran this year’s lighting cues."),19,app.TEAL,true)
	site.offer(body,6,Book.pick("登台演出","Perform on stage"),site.guide().encore,45,0,0,Book.pick("今天时间不够了。","Too late today.") if h.time>=1394 else "")

func _cue(n:int) -> int:
	var year=Book.today.year-2026
	return (year+n*(1+floori(year/3.0)%2))%3

func _lights(n:int,miss=false):
	if not _ready_for(6) or n not in range(3):return
	var body=app.panel(Book.pick("礼堂灯光","Stage lights")+"    %d / 3"%(n+1),site.open.bind(6),960,524)
	var colors=Book.pick("琥珀|湖蓝|蔷薇","Amber|Blue|Rose").split("|")
	var cues=PackedStringArray()
	for j in 3:cues.append(("✓ " if j<n else "")+colors[_cue(j)])
	app.text(body,"    →    ".join(cues),25,app.RED,true)
	if miss:app.text(body,Book.pick("还没到这盏灯，照着顺序再试试。","That light comes later. Follow the cues."),20,app.TEAL,true)
	lane=Rush.add(body,8,run)
	var choices=app.flow(body)
	for j in 3:
		var btn=site.button(choices,"%d   "%(j+1)+colors[j],_light.bind(n,j),false,KEY_1+j)
		btn.add_theme_color_override("font_color",[Color("935007"),Color("255a93"),Color("9b264a")][j])

	app.arcade.decorate(body,6,run.combo)

func _light(n:int,id:int):
	if not _ready_for(6) or n not in range(3):return
	if is_instance_valid(lane):lane.finish(id==_cue(n))
	if id!=_cue(n):_lights(n,true)
	elif n<2:_lights(n+1)
	elif site.charge(20,2):
		h.mood=mini(100,h.mood+8)
		site.friend(18,Book.pick("灯光跟上了最后一个音符。","The lights caught the final note."))
		_reward(6,3,20,Book.pick("最后一个音符落下，舞台恰好暗了。创造 +1，心情 +8。","The stage goes dark on the final note. Creativity +1, mood +8.")+"   ★ %d   COMBO ×%d"%[run.score,run.peak])

func _shelter(body:Node):
	var row=app.town.row(body)
	var pet=b.adopt if b.adopt>=0 else 1-int(h.pet)
	var art=PetArt.new()
	var image=art.frame(bool(pet),2,-1,false,false,b.adopt>=0,false,1 if b.care>=3 else 0)
	app.photo(row,image,Vector2(132,114)).texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var side=app.column(row)
	var animal=Book.pick("小狗","Puppy") if pet else Book.pick("小猫","Kitten")
	if b.adopt<0:
		app.text(side,animal+Book.pick("等到了领养日。给它取个名字，带它回家。原来的伙伴也会留下，可在这里切换陪伴。"," is ready for adoption. Pick a name and take it home. Your first pet stays too. Switch companions here."),20,app.INK,true)
		var why=site.reason(15,0)
		app.text(side,why if why else Book.pick("办理领养需 15 分钟。","Adoption takes 15 minutes."),18,app.TEAL,true)
		var choices=app.flow(side)
		for n in 3:
			site.button(choices,Book.word(P.PET_NAMES[n]),_adopt.bind(n)).disabled=not why.is_empty()
		return
	var name=Book.word(P.PET_NAMES[b.name])
	app.text(side,"%s   ·   %s   ·   "%[animal,name]+Book.pick("已陪伴 %d 天","%d days of care")%b.care,21,app.RED,true)
	var label=Book.pick("让原来的伙伴陪我","Switch to first pet") if h.pet==pet else Book.pick("让%s陪我","Bring %s along")%name
	site.button(app.flow(side),label,_switch_pet)
	if not _return_later(body,7):
		site.offer(body,7,Book.pick("一起捡球","Play fetch") if pet else Book.pick("一起玩毛线球","Play with yarn"),_care,15,2)

func _adopt(name:int):
	if not site.at(7,2) or b.adopt>=0 or name not in range(3) or not site.charge(15,0):return
	b.adopt=1-int(h.pet)
	b.name=name
	h.pet=b.adopt
	var line=Book.pick("给新伙伴取名叫","Our new friend is called ")+Book.word(P.PET_NAMES[name])
	site.friend(4,line)
	site.save_result(7,15,line)

func _switch_pet():
	if not site.at(7,2) or b.adopt<0:return
	h.pet=1-int(h.pet)
	site.save_result(7,0,Book.pick("回家就能看到它了。","Your companion is waiting at home."))

func _care():
	if not _ready_for(7) or b.adopt<0 or not site.charge(15,2):return
	b.care+=1
	h.mood=mini(100,h.mood+12)
	_reward(7,4,15,Book.word(P.PET_NAMES[b.name])+Book.pick("把球送回你脚边。心情 +12，沟通 +1。"," brought the ball back. Mood +12, communication +1."))
