extends "res://game/ui.gd"

const Bonds=preload("res://game/bonds.gd")
const Moments=Bonds.Moments.MOMENTS
var remote_chat=false

func coupled(index:int) -> bool:
	return Bonds.active(index)

func _back_to(index:int) -> Callable:
	return Callable(self,"chat").bind(index,"",-1,remote_chat)

func _share(index:int,line:String,mood:int,by_phone:bool):
	Book.remember(index,line)
	Book.save()
	if hero.school.pending>=0:call("teacher")
	else:call("chat",index,line,mood,by_phone)

func confession(index:int):
	if not Bonds.can_confess(index):return
	var response=hero.chapter[index]>=3
	var stack=panel(Book.person(index),_back_to(index),994,376,true)
	var layout=HBoxContainer.new()
	stack.add_child(layout)
	photo(layout,Face.portrait(index,4),Vector2(204,204))
	var body=column(layout)
	text(body,Book.word(Moments[index][4]) if response else local("你把想说的话在心里过了三遍。现在就告诉对方吗？","You’ve rehearsed it three times. Ready to say it out loud?"),24,INK,true)
	var row=flow(body)
	action(row,local("我也喜欢你","I feel the same") if response else local("我喜欢你","I like you"),partner.bind(index,1),true)
	action(row,local("只做朋友","Just friends"),partner.bind(index,0))
	action(row,local("给我一周时间","Give me a week"),partner.bind(index,2))

func part_ways(index:int):
	if not coupled(index):return
	var stack=panel(Book.person(index),_back_to(index),810,326,true)
	text(stack,local("要结束恋爱吗？两个人的回忆都会留下，之后还可以谈谈，重新做朋友。","End the relationship? You’ll keep your memories and can talk about being friends again."),23,INK,true)
	action(stack,local("把分手的想法说清楚","Explain why you want to break up"),partner.bind(index,0))
	action(stack,local("我还想再想想","I need more time"),_back_to(index))

func partner(index:int,choice:int):
	if index not in range(25) or choice not in range(3) or hero.friendOnly or hero.platonic[index]:return
	if choice and not Bonds.can_confess(index):return
	var data=Bonds.stats(index)
	var reply=""
	var code=6+choice
	var feeling=[1,4,7][choice]
	if choice==0:
		if coupled(index):
			hero.partner=-1
			hero.datingSince=-1
			hero.coupleStep=0
			data.split=int(hero.day)
			data.confidence=0
			code=9
			feeling=2
			if _booked(index):_release_plan(index)
			if Bonds.walking(index):hero.circle.walk=[]
			reply=local("嗯。今天就走到这儿吧。想起我们一起做过的事，我还是会高兴的。","Okay. I’ll head home from here. I’m still glad we had that time together.")
		else:
			reply=Book.word(Moments[index][5])
		hero.platonic[index]=true
	elif choice==1:
		hero.partner=index
		hero.coupleStep=0
		hero.datingSince=int(hero.day)
		data.confidence=6
		reply=Book.word(Moments[index][4]) if hero.chapter[index]<3 else local("那我能牵一下你的手吗？……我今天出门的时候，还以为得把这句话憋到明年。","Can I hold your hand? This morning I thought it’d take me another year to ask.")
	else:
		hero.defer[index]=int(hero.day)+7
		reply=local("好。下周再说。明天见面可别躲着我啊。","Okay, next week. Just don’t hide from me tomorrow.")
	Bonds.clear_offer(index)
	Bonds.log_event(index,code,Book.area)
	_share(index,reply,feeling,remote_chat)

func _booked(index:int) -> bool:
	return hero.circle.meeting.size()==3 and hero.circle.meeting[0]==index

func plan_summary(stack):
	var slot=hero.circle.meeting
	if not slot:return
	var date=Book.calendar(slot[1])
	var row=flow(stack)
	var label="%d/%d  15:30 – 18:30   ·   %s   ·   %s"%[date.month,date.num,Book.person(slot[0]),Book.place(slot[2])]
	action(row,label,outing.bind(slot[0]),true)
	if Bonds.waiting_for(slot[0]):action(row,local("赴约","Meet"),Callable(self,"locate").bind(slot[0]))
	action(row,local("提前说一声，改天再约","Let them know you can’t make it"),cancel_meeting.bind(slot[0]))

func plan_meeting(index:int):
	var dest=Moments[index][0]
	if hero.circle.meeting or Book.Feelings.value(index)<3 or Bonds.stats(index).late>=0 or hero.day>=100000:return
	if not Book.opened(dest):
		call("change_area",dest)
		return
	hero.circle.meeting=[index,int(hero.day)+1,dest]
	Bonds.log_event(index,0,dest)
	_share(index,local("那就说好了，明天下午三点半。要是临时有事，给我发个消息就行。","Tomorrow, half past three. If something comes up, just text me.")+"  ·  "+Book.place(dest),11,true)

func _release_plan(index:int):
	Bonds.log_event(index,2,hero.circle.meeting[2])
	hero.circle.meeting=[]
	Bonds.clear_offer(index)
	world.schedule.moment=-1

func cancel_meeting(index:int):
	if not _booked(index):return
	_release_plan(index)
	_share(index,local("收到。幸好你跟我说了，我正好把借的书还回去。下次再约！","Got it. Thanks for telling me. I’ll return those books instead. Another day!"),1,true)

func talk_it_over(index:int,choice:int):
	var data=Bonds.stats(index)
	var line=""
	if data.late>=0 and choice in [0,1]:
		data.late=-1
		data.resolved+=1
		hero.trust[index]+=1
		if choice:hero.respect[index]+=1
		Bonds.log_event(index,4,Book.area)
		line=local("看见你发的消息，我就放心了。下回咱们出门前互相问一声，好不好？","I’m glad you’re okay. Let’s text before we leave next time?") if choice else local("其实我有点生气。谢谢你愿意听我说完。现在……陪我走走？","I was pretty upset. Thank you for hearing me out. Could we walk a little?")
	elif choice==2 and data.split>=0 and not data.reunited and data.late<0:
		data.reunited=1
		Bonds.log_event(index,10,Book.area)
		line=Book.word(Moments[index][5])
	else:return
	Bonds.clear_offer(index)
	_share(index,line,7 if choice!=2 else 1,remote_chat)

func outing(index:int):
	var data=Bonds.stats(index)
	var spot=Moments[index]
	var stack=panel(Book.person(index)+"   ·   "+(local("约会","Date") if coupled(index) else local("朋友之间","Friends")),_back_to(index),995,573)
	if data.late>=0:
		text(stack,Bonds.follow_up(index)[0],23,INK,true)
		action(stack,local("对不起，让你白等了。那天你还好吗？","I’m sorry I kept you waiting. How were you?"),talk_it_over.bind(index,0),true)
		action(stack,local("是我忘记联系你了。出门前我们对一下时间吧。","I forgot to call. Let’s check in before we head out."),talk_it_over.bind(index,1))
		return
	if data.split>=0 and not data.reunited:
		text(stack,Bonds.follow_up(index)[0],22,INK,true)
		action(stack,local("好，一起去等车吧","Let’s walk to the stop"),talk_it_over.bind(index,2))
		return
	if Bonds.waiting_for(index):
		var dest=hero.circle.meeting[2]
		if Book.area==dest and not Book.inside:action(stack,Book.word(spot[1]),hangout.bind(index,-1,true),true)
		else:action(stack,local("赶去赴约","On my way")+" · "+Book.place(dest),Callable(self,"locate").bind(index),true)
		plan_summary(stack)
		return
	if Book.Feelings.value(index)<3:return
	var heading=HBoxContainer.new()
	heading.add_theme_constant_override("separation",22)
	stack.add_child(heading)
	photo(heading,Face.portrait(index,4 if coupled(index) else 1),Vector2(155,155))
	var body=column(heading)
	text(body,Book.place(spot[0])+"   ·   "+Book.word(spot[1]),24,RED)
	if not hero.circle.meeting:
		action(body,local("约好明天下午 15:30 见","Meet tomorrow at 15:30") if Book.opened(spot[0]) else local("查看地点开放条件","Check location requirements"),plan_meeting.bind(index),true)
	else:plan_summary(body)
	if data.gift:text(body,local("留作纪念   ","Keepsake   ")+Book.word(spot[2]),19,TEAL)
	if not free_to_go(index):
		text(stack,local("先把今天的约定留给彼此。明天也有时间。","Save the rest of today for your plans. There’s always tomorrow."),20,TEAL,true)
		return
	if _can_festival():
		action(stack,local("一起参加","Go together")+" · "+db.events[Book.today.event][3+lang],hangout.bind(index,12),true)
	var row=flow(stack)
	for kind in [-1,0,1,2,3,7,5,11,9,10]:
		if not _available(index,kind):continue
		var dest=_destination(index,kind)
		var title=Book.word(spot[1] if kind==-1 else Bonds.ACTIVITIES[kind])
		action(row,title+("  ◆" if not Book.opened(dest) else ""),hangout.bind(index,kind),kind in [-1,5])
	text(stack,local("现在出发会占用 45 分钟。一起上学需要 15 分钟。上课时间离开也会记缺席。","Outings take 45 minutes. Walking to school takes 15. You can miss class while away."),18,TEAL,true)

func _can_festival() -> bool:
	return Book.today.event>=0 and db.events[Book.today.event][2]!=23 and not festivals._used(hero.day) and hero.time<=1290

func free_to_go(index:int) -> bool:
	return Book.Feelings.value(index)>=3 and hero.dateDay!=hero.day and hero.time<=1380 and (not hero.circle.meeting or hero.circle.meeting[1]!=hero.day)

func _available(index:int,kind:int) -> bool:
	if kind==7:return Book.today.school and hero.time<=480
	if kind==5:return Bonds.anniversary(index)
	if kind==11:return hero.club>=0
	if kind in [9,10]:return Book.today.grade==4 and (coupled(index) or hero.chapter[index]>=5)
	if kind==12:return _can_festival()
	return kind in [-1,0,1,2,3]

func _destination(index:int,kind:int) -> int:
	match kind:
		-1:return Moments[index][0]
		11:return db.venues[hero.club]
		12:return db.events[Book.today.event][2]
		_:return [12,15,18,23,19,19,16,17,23,23,31][kind]

func hangout(index:int,kind:int,planned:bool=false):
	var data=Bonds.stats(index)
	if data.late>=0 or data.split>=0 and not data.reunited:return
	if planned:
		if not Bonds.waiting_for(index) or kind!=-1 or Book.inside or Book.area!=hero.circle.meeting[2]:return
		hero.circle.meeting=[]
		Bonds.log_event(index,1,Book.area)
	elif not free_to_go(index) or not _available(index,kind):return
	var dest=_destination(index,kind)
	if not Book.opened(dest):
		call("change_area",dest)
		return
	var indoors=kind in [3,9]
	if Book.area!=dest or Book.inside!=indoors or hero.classroom>=0:
		wayfinder.go(dest,-1 if indoors else -2,-1,hangout.bind(index,kind,planned))
		return
	Bonds.clear_offer(index)
	hero.invitations[str(index)]=int(hero.day)
	Book.advance(15 if kind==7 else 5 if kind==12 else 45)
	School.process_time()
	Bonds.join(index,45)
	world.schedule.moment=-1
	if kind==12:
		call("show_world")
		Book.save()
		if hero.school.pending<0:festivals._render(index)
		return
	var romantic=coupled(index)
	hero.dateDay=int(hero.day)
	hero.dates[index]+=1
	hero.hearts[index]+=1
	hero.bond[index]+=1
	data.last=int(hero.day)
	data.last_kind=kind
	if romantic:
		data.dates+=1
		data.confidence=mini(10,data.confidence+1)
		hero.coupleStep=mini(5,hero.coupleStep+1)
	else:data.friends+=1
	Bonds.log_event(index,5,dest)
	var line=Book.word(Moments[index][3])
	match kind:
		-1:
			if not data.gift:
				data.gift=1
				Bonds.log_event(index,11,dest)
				line+="\n"+local("收下了","Kept the ")+Book.word(Moments[index][2])
		0:line=local("别伸手！它好不容易才绕过那块石头。你看，它也知道往哪儿走。","Wait! It finally made it past the rock. Look, it found its own way.")
		1:
			hero.study+=1
			hero.trust[index]+=1
			line=local("我占了靠窗那张桌子。你讲第三题，我帮你改作文，成交？","I got the window table. Walk me through question three and I’ll read your essay. Deal?")
		2,11:
			var team=0 if kind==2 else hero.club
			hero.skills[team]+=1
			hero.rival[index]+=1
			line=local("再来一轮吧。每次你要认真起来，都会先往左边看一眼。","One more round? You always glance to the left when you get serious.")
		3:
			data.family=1
			hero.family[1]+=1
			line=local("你妹妹刚才偷偷问我，明天还来不来。我能说来吗？","Your sister just asked if I’d come again tomorrow. Can I say yes?")
		5:
			data.anniversary=int(hero.day)
			line=local("我把那天的车票裱起来了。等到明年，咱们把今天的也贴上去吧。","I framed the bus ticket from that day. Let’s add today’s next year.")
		7:
			data.routines+=1
			line=local("过马路的时候你还在背单词。早知道，我就一路给你抽背了。","You were mouthing vocabulary all the way across the road. I could have quizzed you!")
		9,10:
			data.future=kind-8
			Bonds.log_event(index,12,dest)
			line=local("周日晚上，我会记得把那段时间空出来。","I’ll keep Sunday evenings free for us.") if kind==9 else local("攒着车票，放假就回来。咱们还在这里碰头。","I’ll save up for the train. Same place when school’s out.")
	Book.remember(index,Book.word(Moments[index][1] if kind==-1 else Bonds.ACTIVITIES[kind]))
	call("show_world")
	_share(index,line,4 if romantic else 11,false)

func shared_history(stack,index:int):
	var data=Bonds.stats(index)
	text(stack,local("朋友出游 %d 次   ·   一起过节 %d 次","Hangouts %d   ·   Festivals %d")%[data.friends,data.companions],20,TEAL)
	if coupled(index):
		var date=Book.calendar(maxi(0,hero.datingSince))
		text(stack,local("从 %d/%d 在一起，约会 %d 次   ·   心动 %d/10","Together since %d/%d · %d dates · Romance %d/10")%[date.month,date.num,data.dates,data.confidence],21,RED,true)
	if data.gift:text(stack,local("纪念品   ","Keepsake   ")+Book.word(Moments[index][2]),20,TEAL)
	if data.future:text(stack,Book.word(Bonds.ACTIVITIES[8+data.future]),20,TEAL)
	for event in hero.circle.log.slice(-36):
		if event[1]!=index or hero.friendOnly and event[2] in [7,8,9]:continue
		var date=Book.calendar(event[0])
		text(stack,"%d / %d   ·   %s   ·   %s"%[date.month,date.num,Book.word(Bonds.LOG[event[2]]),Book.place(event[3])],19,INK,true)
