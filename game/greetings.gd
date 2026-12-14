extends RefCounted

const Transfer=preload("res://game/transfer.gd")
const People=preload("res://game/people.gd")
const Bonds=preload("res://game/bonds.gd")
# Each line pairs with the student's own opening and follow-up in town.json.
const PERSONAL=[
 ["那棵树！","Our tree!","要去叫醒那条龙吗？","Shall we wake the dragon?"],
 ["差一个！","One short!","第十球，重来。还给你数","Try again. I’ll count."],
 ["帮我拧一下","A hand?","给我吧。胳膊还好吗？","Here. How’s your arm?"],
 ["缺一个词…","One word…","我屏住呼吸想想","Let me hold my breath."],
 ["嘘，看下面","Shh, look!","蹲下来，等它自己过来","Crouch and wait."],
 ["你瞧鞋底","My shoes…","走，我们去磨磨鞋底","Let’s wear them out."],
 ["敢来吗？","Game on?","比就比，先说赌什么","You’re on. What’s the bet?"],
 ["少了什么？","Missing…","你今天吃过午饭了吗？","Did you eat lunch?"],
 ["球会说话！","It talks!","球里是不是藏了音箱？","Is there a speaker in it?"],
 ["就差一点！","So close!","我帮你望风","I’ll keep watch."],
 ["猜猜看","Guess!","你坐在中线上吃的？","Right on the line?"],
 ["试吃吗？","Taste one?","等等，你往什么里放黄油？","Butter in what?"],
 ["还剩十二分","12 minutes…","那就一起浪费十二分钟吧","Let’s waste twelve minutes."],
 ["听见了吗？","Hear me?","在最后一排也听得清","Even from the back."],
 ["选一条吧","Pick one","蓝色的，谢谢你","Blue, thanks."],
 ["喂，过来","Hey, you","那我就安静等五秒","I’ll wait five seconds."],
 ["听，咔哒","Click!","另一只脚能打拍子吗？","Tap with the other foot?"],
 ["别动！","Hold still!","你按快门了吗？","Did you take it?"],
 ["替我保密？","A secret?","空的那晚准备干什么？","What’s that night for?"],
 ["再走两步","Two steps!","照他的节奏再走两步","Step in time."],
 ["你也会来？","Coming too?","我到了怎么找你？","How do I find you there?"],
 ["借我个颜色","A color?","把袖口移到阳光里","Hold out your sleeve."],
 ["隐藏选项！","Secret menu!","我好像看见那个选项了","I think I see that option."],
 ["采访一下！","Interview?","记者先回答","Reporter goes first."],
 ["认得路吗？","Know the way?","我陪你走到路口吧","I’ll walk that far with you."]
]
const RECAP=[
 ["第十球终于进了。咳，谢谢你传球。","Ten! Thanks for the pass.","最后一球你空着，对吧？","You were open, weren’t you?"],
 ["手还在抖，开心的。","My hands are still shaking. The happy kind.","陪我再垫十分钟？","Ten more minutes of digs?"],
 ["终场哨声和风声押韵。","The wind rhymed with the whistle.","我只写了半行。咱们走回去吧。","Half a line today. Let’s walk home."],
 ["连场边那只猫都站起来了。","Even the cat stood up.","有点难受。陪我站一会儿就好。","That stung. Stay a minute?"],
 ["替补席上那块木板，被我拍松了。","I cheered a plank loose.","我画了最后三秒的跑位。换我上会怎样？","I drew the last play. What if I had gone in?"],
 ["抢到那个篮板时，我满脑子都是柠檬水！","That rebound! All I could think of was lemonade!","走，我请你喝一杯。下一场你请。","Drinks on me. Next game’s on you."],
 ["清单最后一项，全队放半天假。","Last on the list. Half a day off.","先收网，再复盘。你帮我拿那头？","Net down first, then film. Grab that end?"],
 ["我都想好赢了说什么了。一激动，忘了。","I had a victory speech. Forgot every word.","今天不逗你了。我自己也有点想哭。","No jokes today. I could cry too."],
 ["我得再跑一圈，不然停不下来！","One more lap or I’ll never calm down!","我早跑了半步。就半步。明天从这儿练起。","Half a step early. That’s tomorrow’s drill."],
 ["这回我可真的过中线了。","This time I did cross the line.","想听听你的想法。先别管教练怎么说。","Tell me what you saw before we hear from coach."],
 ["我偷偷烤了庆功饼干。总算不用藏了。","I baked victory cookies. No more hiding them.","饼干还是分给大家吧。我烤了两盘。","Let’s hand out the cookies anyway. I made two trays."],
 ["计划里没写怎么庆祝，教教我？","I forgot to schedule a celebration. Help?","我想把战术本合上五分钟。你帮我看时间。","Five minutes with the playbook shut. Time me?"],
 ["他们刚才喊的是我的名字吗？真的？","Were they chanting my name? Really?","我听见你喊我了。下次我会喊回去。","I heard you call me. Next time I’ll call back."],
 ["给你留了条干毛巾。蓝色的。","Saved a dry towel for you. Blue.","我把备用球拍拿来了。想再打两个吗？","I brought a spare racket. A few more?"],
 ["勉强及格。好啦，最后那个落点，漂亮。","Barely passable. Fine. That last spot was perfect.","别急着怪自己。我的失误也记上。","Don’t take all the blame. Count my errors too."]
]

static func match_line(index:int,won:bool) -> String:
	return RECAP[index-1][(0 if won else 2)+Book.locale]

const TOPICS={
 "planned":["在这里！","Over here!","你来啦！我刚还在猜，你会从哪条路过来。","There you are! I was guessing which way you’d come.","走吧","Let’s go","","",11],
 "amends":["能说说那天吗？","Can we talk?","我等了很久。你一直没来，我不知道该不该再等等。","I waited a long time. I didn’t know if I should stay.","聊聊那天","Talk it over","","",6],
 "won":["昨天那一球！","That play!","","","击掌","High five!","啪！这一下比终场哨还响。","That was louder than the whistle.",9],
 "lost":["能陪我一下吗？","A minute?","","","我陪你","I’m here.","谢谢。刚输的时候，我连球包都不想打开。现在倒想再试一次。","Thanks. I couldn’t open my kit bag yesterday. Now I want to try again.",2],
 "note":["看到纸条了？","Found it?","等等！柜门里面那张纸条，你看见了吧？我可不想一个人去湖边挖树根。","Wait! You saw my note, right? I’m not digging around those roots alone.","看到了。龙还住在那儿吗？","Is the dragon still there?","嘘，小声点。小时候你画的那扇门还在呢。我带铲子，你带手电？","Shh. That door you drew is still there. I’ll bring a shovel. Got a flashlight?",11],
 "gift":["昨天的礼物…","Your gift…","昨天收到的礼物，我想了好久该怎么回礼。想来想去，还是想当面说声谢谢。","I spent ages thinking of something to give back. Actually, I wanted to say thanks in person.","那下次陪我走一段吧","Walk with me next time?","好啊。下次走远一点的那条路。","Yes. Let’s take the long way.",4],
 "promise":["咱们的约定…","Remember?","我正要去找你呢。上次说的事，今天能陪我去吗？","There you are. Could we do that thing we talked about today?","一起过去","Go together","","",11],
 "birthday":["分你一块！","Have a slice!","今天的蛋糕上写错了我的名字。可草莓多给了两颗……这算赚了吧？","They misspelled my name on my cake. But I got two extra strawberries. Worth it?","生日快乐！","Happy birthday!","你记得！来，最大那颗给你。","You remembered! Take the biggest one.",3],
 "class":["悄悄问一句…","Psst…","你记到第几行了？刚刚我低头捡了支笔，抬头就多了半块黑板。","Which line are you on? I picked up my pen and missed half a blackboard.","把笔记推过去","Slide my notes over","救命，原来老师画的是箭头。我一直以为那是条鱼。","Oh! It’s an arrow. I’ve been copying a fish.",7],
 "lunch":["留了个位！","Saved a seat!","这儿还有个空位。靠窗，能看见体育老师偷偷给松鼠喂花生。","Window seat. You can see our PE teacher sneaking peanuts to the squirrels.","挨着坐下","Sit together","快看！那只尾巴秃了一截的，是昨天那只。","See the one with the scruffy tail? That’s yesterday’s visitor.",1],
 "weather":["往这边来！","Over here!","你半边肩膀都湿啦。过来一点，我的伞可大了。","Your shoulder’s soaked. Scoot over. This umbrella’s huge.","一起躲雨","Share the umbrella","再往这边挪一点。刚才那滴从伞骨漏下来的水就当没看见。","A little closer. Let’s pretend that rib doesn’t leak.",6],
 "festival":["一起去逛逛？","Join me?","快看节目单背面！谁把咱们两个画上去了？连鞋带松了都画出来了。","Look on the back of the program! Someone sketched us. Even the untied shoelace.","把节目单收好","Keep the program","等毕业的时候再拿出来看。到时候看谁先认出自己。","Let’s see who recognizes themselves first at graduation.",1],
 "anniversary":["还记得今天吗？","What day is it?","去年的今天，我回家走错了两次路。光顾着笑了。","A year ago today I took two wrong turns going home. Couldn’t stop smiling.","周年快乐","Happy anniversary","这次走错了也没关系。我们可以慢慢走回来。","We can still get lost. We’ll just walk back together.",4],
 "confess":["能单独聊聊吗？","Just us?","这句话在手机上打了又删。我还是想看着你说。","I keep typing this and erasing it. Can I tell you in person?","我在听","I’m listening","","",4],
 "invite":["放学有空吗？","Free later?","","","去赴约","Meet up","","",11],
 "local":["打听件事","A moment?","","","","","","",7],
 "news":["有好消息！","Good news!","","","","","","",9],
 "personal":["","","","","","","","",1]
}

static func topic(index:int,task:int) -> String:
	var h=Book.hero
	if Transfer.Disposition.enemy(index):return "personal" if index<25 else "local"
	if index>=25:return "news" if h.favors[index-25]==2 else "local"
	if Bonds.waiting_for(index):return "planned"
	if Bonds.stats(index).late>=0:return "amends"
	var story=Book.db.stories[index]
	if index==0 and h.guide==1:return "note"
	if Book.today.month==story[1] and Book.today.num==story[2]:return "birthday"
	if Bonds.anniversary(index):return "anniversary"
	if h.chapter[index]==2:return "promise"
	if h.day>0 and h.gifted[index]==h.day-1:return "gift"
	if index in range(1,16) and h.day>0:
		for sport in 5:
			if index in Book.db.teams[sport].players and h.matchDay[sport]==h.day-1:return "won" if h.results[sport]==1 else "lost"
	if Transfer.stage(index)==Transfer.GUARDED:return "personal"
	if Transfer.stage(index)==Transfer.OPENING and not (h.time>=900 and h.time<=1290 and h.field.done[index]!=h.day):return "personal"
	if task==10:return "festival"
	if task==2:return "class"
	if task==3:return "lunch"
	if Book.Feelings.partner(index)==-2 and not h.friendOnly and h.partner==-1 and not h.platonic[index] and h.chapter[index]>=3 and Book.Feelings.value(index)>=6 and h.defer[index]<=h.day and h.time>=900:return "confess"
	if h.time>=900 and h.time<=1290 and h.field.done[index]!=h.day:return "invite"
	if not Book.inside and Book.today.weather in [2,3]:return "weather"
	return "personal"

static func title(index:int,kind:String) -> String:
	if kind in ["personal","local"] and Transfer.Disposition.wary(index):
		return Book.pick("有话直说","Let’s be clear")
	if kind in ["personal","note","local"] and Transfer.stage(index) in [Transfer.GUARDED,Transfer.OPENING]:
		return Book.pick("看到纸条了？","Found the note?") if kind=="note" else Book.pick("等一下…","A second…")
	if kind=="personal":return Book.word(PERSONAL[index])
	if kind=="invite" and not Book.today.school:return Book.pick("一起出去吗？","Come along?")
	return Book.word(TOPICS[kind])

static func exchange(index:int,kind:String,invites:Array) -> Array:
	if kind in ["personal","local","news"] and Transfer.Disposition.enemy(index):
		return [Transfer.distance(index)[0],Book.pick("知道了","Understood"),Book.pick("那就到这儿。","That’s it, then."),5]
	if kind in ["personal","note","local"] and Transfer.stage(index) in [Transfer.GUARDED,Transfer.OPENING]:
		var greeting=Transfer.opening(index)
		if greeting:
			var head=Book.pick("柜门里的纸条，看见了吧？","Saw the locker note? ") if kind=="note" else ""
			if Transfer.Disposition.wary(index):
				var words=Transfer.opinion(index)
				return [head+greeting[0],Book.pick("说清楚点","Explain"),words[0],words[1]]
			var response=Transfer.phrase(index,2)
			if response==greeting[0]:response=Transfer.phrase(index,3)
			return [head+greeting[0],Book.pick("我听着，不着急","Take your time"),response,greeting[1]]
	var entry=TOPICS[kind]
	var lang=Book.locale
	var line=entry[2+lang]
	var option=entry[4+lang]
	var reply=entry[6+lang]
	if kind=="personal":
		line=Book.db.voices[index][2+lang]
		option=PERSONAL[index][2+lang]
		reply=Book.db.voices[index][4+lang]
	elif kind=="invite":line=invites[index][2+lang]
	elif kind in ["won","lost"]:line=match_line(index,kind=="won")
	elif kind in ["local","news"]:line=People.Resident.line(index,1 if kind=="news" else 0)
	return [line,option,reply,entry[8]]
