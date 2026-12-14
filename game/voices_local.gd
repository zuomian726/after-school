extends RefCounted

const SharedSocial=preload("res://game/together_social.gd")
const Transfer=preload("res://game/transfer.gd")
const Attitude=Transfer.Disposition
const VoiceStyle=preload("res://game/voice_style.gd")
const Context=preload("res://game/voices_context.gd")
const Town=preload("res://game/voices_town.gd")
const Resident=preload("res://game/resident.gd")

# Each character reads only their own saved exchange. Keep the old transcript
# format so earlier saves and the Mac dialogue context work without migration.
static func _said(index:int) -> Array:
	var lines=Book.hero.recollections[index].split("\n",false)
	var prefix=Book.hero.name+"："
	var result=[]
	for n in range(lines.size()-2,-1,-2):
		if lines[n].begins_with(prefix):result.append(lines[n].trim_prefix(prefix))
	return result

static func _has(line:String,terms:String) -> bool:
	for term in terms.split("|"):
		if line.contains(term):return true
	return false

static func _like(line:String) -> String:
	var lower=line.to_lower()
	if _has(lower,"?|？|吗|什么|还记得|remember|what |if i |do i |不喜欢"):return ""
	for marker in ["我最喜欢","我很喜欢","我喜欢","我超爱","i really like ","i like ","i love ","my favorite is "]:
		var start=lower.find(marker)
		if start<0:continue
		var item=line.substr(start+marker.length()).strip_edges()
		for stop in ["。","，",",","！","!",".","、","；"," but ","不过"]:item=item.get_slice(stop,0)
		if item.to_lower() not in ["你","你了","you","你呀","你啊",""]:return item.left(36)
	return ""

static func _memory(said:Array) -> String:
	for message in said:
		var item=_like(message)
		if item:return item
	return ""

static func _recall(voices,index:int,said:Array,likes:bool) -> Array:
	var item=_memory(said)
	if item:
		return [Book.pick("你跟我说过喜欢%s。我没记错吧？","You told me you liked %s. Still a favorite?")%item,1]
	if not likes:
		for old in said:
			if not _has(old.to_lower(),"记得|remember|？|?"):
				return [Book.pick("你上次说「%s」。后来怎么样了？","You said “%s” the other day. How did that go?")%old.left(52),7]
		var recent=voices.recall(index)
		if recent:return [Book.pick("聊到「%s」那回，你说过「%s」。","When we talked about %s, you said “%s.”")%[recent[-1].subject,recent[-1].player],1]
	return [Book.pick("我怕猜错。再给我一点提示，行吗？","I’d hate to guess wrong. Give me a hint?"),10]

static func _comfort(index:int) -> String:
	if index<25:return Context._phrase(index,5)
	return Book.word(COMFORT[(index-25)%12])

const COMFORT=[
	["手里忙点小事会好些吗？我修花枝，你帮我留着落下来的花瓣。","Would it help to keep your hands busy? I’ll trim the stems. Save the petals for me."],
	["有时候我也想在终点站多坐一会儿。慢慢讲，我听着。","Sometimes I sit a while at the last stop too. Take your time. I’m listening."],
	["要说话就说。今天我保证不拿手指比嘘。","Go ahead and talk. I promise I won’t shush you."],
	["今天就算只聊一杯热牛奶的工夫也好。怎么了？","Even if it’s just for as long as a cup of warm milk lasts, I’ve got time. What happened?"],
	["今天先放下那一头吧。东西太沉了，就该两个人抬。","You can put your end down. Some things really do take two people to carry."],
	["面团揉累了也得歇。咱俩陪它一起歇会儿。","Even dough needs a rest after all that kneading. Let’s give it some company."],
	["我把鼓棒收起来了。今天你说，我听。","Sticks down. You get the mic today. I’ll listen."],
	["我刚来的时候也有过说不出话的日子。你慢慢来。","When I first got here, some days I couldn’t find a single word. Take your time."],
	["陪你走一圈吧。今天谁也别按秒表。","How about walking a lap together? Nobody touches the stopwatch."],
	["不用在我这儿演没事。台词忘了也没关系。","You can drop the brave face with me. No lines to remember."],
	["我不拍。你不用笑，真的。想从哪儿讲起？","Camera’s away. You don’t owe me a smile. Where should we start?"],
	["我把清单翻过去了。眼下就一件事，听你说。","I turned my checklist over. Only thing on it now is listening to you."]
]

static func topic(line:String) -> int:
	var q=line.to_lower().replace("’","'")
	if _has(q,"我听着|我在听|慢慢说|说给我听|i'm listening|i am listening|take your time"):return 1
	if _has(q,"帮忙|帮你|需要我|help you|need help|give you a hand"):return 2
	return 0

# Use the same stops as the phone. Skip the synthetic “on the way” row.
static func next_stop(schedule,index:int) -> Array:
	for entry in schedule.itinerary(index):
		if entry[0]>Book.hero.time:return entry
	return []

static func _anecdote(index:int,q:String,previous:String,level:int) -> Array:
	var ask=_has(q,"过得怎么样|今天好吗|今天怎么样|今天咋样|今天如何|今天过得|今天过的|今天还好|今天有趣|今天有啥|今天有什么|最近过得|how was your day|how's your day|how is your day|how did your day|anything new|how are you today")
	var more=_has(q,"然后呢|后来呢|然后怎么样|后来怎么样|接着说|接下来呢|结果呢|and then|what happened next|tell me more|go on")
	if not ask and not more:return []
	if index>=25:
		if ask and previous!=Book.word(Town.TODAY[index-25]):return [Book.word(Town.TODAY[index-25]),1]
		return []
	var row=VoiceStyle.STUDENTS[index]
	var intro=Book.word(row[1])
	var close=level==Transfer.FRIEND or level==Transfer.OFF and (Book.hero.trust[index]>=2 or Book.hero.partner==index)
	if previous==intro:
		if Transfer.Disposition.wary(index) and Book.hero.trust[index]>=2:
			return Transfer.opinion(index)
		return [Book.word(row[3] if close else row[2]),1 if close else Transfer.reserved(index)]
	if ask:
		if Book.hero.recollections[index].contains(intro):
			return [Context._phrase(index,Book.today.season),7]
		return [intro,row[4]]
	return []

static func reply(voices,index:int,question:String,previous:String,activity:Dictionary) -> Array:
	var h=Book.hero
	var q=question.to_lower().replace("’","'")
	if Attitude.objection(q):return Attitude.boundary_reply(index)
	if Attitude.asks_partner(q):return Attitude.partner_reply(index)
	if Attitude.asks_about_peer(q):
		var other=Attitude.peer(index,question)
		if other:return Attitude.peer_reply(other)
	if Attitude.direct_question(q):return Transfer.opinion(index)
	var enemy=Attitude.enemy(index)
	if enemy:
		if _has(q,"抱歉|对不起|sorry|apologize"):return Transfer.reaction(index,Transfer.SORRY)
		if _has(q,"喜欢你|爱你|约会|love you|like you|date me"):return [Book.pick("我讨厌你。别再问了。","I dislike you. Don’t ask again."),5]
		if _has(q,"难过|难受|不开心|伤心|心情不好|sad|upset|rough day|lonely"):return [Book.pick("我不想听。找别人吧。","I’m not up for this. Ask someone else."),5]
		if not _has(q,"在哪|哪里|下一站|接下来去哪|待会去哪|在干什么|在做什么|where are|what are you doing|where to next|what's next"):
			return Transfer.distance(index)
	if Book.Feelings.partner(index)>=0 and _has(q,"喜欢你|爱你|约会|love you|like you|date me") and not _has(q,"喜欢你的|like your|love your"):
		return Attitude.partner_reply(index)
	var shared=SharedSocial.ask(index,q,previous)
	if shared:return shared
	var personal=voices._personal(index)
	var said=_said(index)
	var student=index<25
	var today=Context._phrase(index,Book.today.season) if student else Book.word(Town.TODAY[index-25])
	var variant=(index+h.day+said.size())%3
	if index==0 and h.props.get("feathers",0)>0 and _has(q,"白鸟|红线|车票|枫叶|white bird|red thread|ticket|maple leaf"):
		return [Book.pick("你还认得那个暗号？三条短线，代表放学一起走。我每年都换一片叶子，想着……万一你回来了呢。","You still know our code? Three lines meant walk home together. I left a fresh leaf every year. Just in case you came back."),4]
	var level=Transfer.stage(index)
	var gesture=Transfer.intent(q) if level!=Transfer.OFF else Transfer.SMALL
	if gesture!=Transfer.SMALL:
		var reaction=Transfer.reaction(index,gesture,previous)
		if reaction:return reaction
	if _has(q,"我叫什么|我是谁|what is my name|what's my name|remember my name|who am i"):
		if level==Transfer.GUARDED:return [Book.pick("%s。刚转来的，对吧？","%s. Just transferred, right?")%h.name,7]
		return [Book.pick("当然是%s。怎么，想让我给你起个外号？","%s, of course. Should I think up a nickname?")%h.name,1]
	if _has(q,"记得|记住了|我喜欢什么|我最喜欢什么|说过什么|remember|what do i like|what did i|what's my favorite|what is my favorite"):
		return _recall(voices,index,said,_has(q,"喜欢|favorite|like"))
	if _has(q,"你是谁|你叫什么|介绍自己|your name|who are you"):
		if level==Transfer.GUARDED:return [Book.person(index)+Book.pick("。",". ")+Transfer.phrase(index,1),Transfer.reserved(index)]
		return [Book.person(index)+Book.pick("。"," here. ")+today,1]
	if _has(q,"迷路|不认识路|不太认识路|怎么走|怎么去|在哪儿上课|教室在哪|储物柜在哪|找不到教室|找不到路|lost my way|i'm lost|where's class|where is the classroom|how do i get|where are the lockers"):
		if Book.area==17 and Book.hero.classroom>=0:
			return [Book.pick("你找到教室啦。右边的门出去是走廊，蓝色柜子就在那儿。","You found the classroom! Take the right door back to the hall for the blue lockers."),1]
		if Book.area==17 and Book.inside:
			return [Book.pick("蓝柜子在左边，去教室走右手那扇木门。上次我也差点进错班。","Lockers on the left, classrooms through the wooden door on the right. I nearly walked into the wrong class once."),1]
		if Book.area==17:
			return [Book.pick("看见左上角那面小狐狸旗了吗？旁边就是校门。进门往左看，蓝柜子上有号码。","See the fox banner up on the left? Take the door next to it. The numbered blue lockers are inside on the left."),1]
		return [Book.pick("先打开地图，找中间的枫木高中。到学校后，狐狸旗旁边就是正门。","Look for Maplewood High in the middle of the map. The main doors are beside the fox banner."),1]
	var schedule=voices.app.world.schedule
	if _has(q,"接下来去哪|待会去哪|一会去哪|之后去哪|下一站|待会儿去哪|一会儿去哪|待会要做|接下来要做|接下来干|where to next|where are you going next|what's next|what are you doing next"):
		var stop=next_stop(schedule,index)
		if stop:return [Book.pick("我得在 %s 到%s，%s。","I need to be at %s by %s. %s.")%([Book.clock(stop[0]),Book.place(stop[1]),stop[2]] if Book.locale==0 else [Book.place(stop[1]),Book.clock(stop[0]),stop[2]]),7]
		return [Book.pick("今天的事忙完了。该歇会儿了。","All done for today. Time to wind down."),8]
	if _has(q,"在哪|哪里|干嘛|在做什么|在忙|在干什么|where are|what are you doing|up to|are you busy"):
		var detail=schedule.description(index)
		var place=Book.place(activity.area)
		if place in detail or activity.task==12:return [detail,0]
		if Book.locale==0:return ["我在%s，%s。"%[place,detail],0]
		return ["I’m at %s. %s."%[place,detail],0]
	if voices.app.School.is_student(index) and _has(q,"哪个班|几班|your class|your homeroom"):
		return [Book.pick("我在%s班。又找不到教室啦？","I’m in %s. Lost again?")%voices.app.School.CLASSES[voices.app.School.group(index)],1]
	if _has(q,"心情不好|不开心|难受|难过|孤单|孤独|累|压力|烦|紧张|焦虑|害怕|伤心|想哭|失落|考砸|sad|lonely|tired|rough day|bad day|scared|stressed|anxious|nervous|upset|unhappy"):
		if Transfer.Disposition.wary(index):
			return [Book.pick("我听见了。你先找个信得过的人陪你吧，咱们的事以后再谈。","I hear you. Find someone you trust to sit with you. Our issue can wait."),0]
		if previous==_comfort(index):return [Book.pick("最让你不好受的是哪一段？","Which part was the hardest?"),6]
		return [_comfort(index),6]
	if not Transfer.unsettled(index) and not Attitude.wary(index):
		var value=Book.Feelings.value(index)
		if q.trim_suffix("！").trim_suffix("!").trim_suffix("。") in ["你好","早上好","在吗","嗨","聊聊","hello","hey","hi","good morning"]:
			if value<=-2:return Transfer.distance(index)
			if value>=3:
				var warm=Book.pick("终于等到你了！","There you are! ") if value>=7 else Book.pick("见到你真好。","Good to see you. ")
				return [warm+today,11 if value>=7 else 1]
		if value<=-3 and _has(q,"谢谢|再见|晚安|喜欢你|爱你|约会|thanks|thank you|bye|good night|love you|like you|date me"):
			return [Book.pick("嗯。我想一个人待会儿。","Right. I’d like some space."),10]
	if Transfer.unsettled(index):
		return Transfer.reaction(index,gesture,previous)
	var moment=_anecdote(index,q,previous,level)
	if moment:return moment
	if Transfer.Disposition.wary(index):return Transfer.opinion(index)
	if level in [Transfer.GUARDED,Transfer.OPENING]:
		if _has(q,"再见|晚安|拜拜|bye|good night|see you"):return [Book.pick("嗯，回见。","Sure. See you."),0]
		if _has(q,"谢谢|thank"):return [Book.pick("没事。","Sure."),0]
		if _has(q,"喜欢你|爱你|约会|love you|like you|date me|秘密|secret"):return [Book.pick("咱们还没那么熟吧。","I barely know you yet."),6]
		if level==Transfer.GUARDED and not (student and voices.app._booked(index)):
			var guarded=Transfer.reaction(index,gesture,previous)
			if guarded:return guarded
	if _has(q,"喜欢你|爱你|约会|love you|like you|date me") and not _has(q,"喜欢你的|like your|love your"):
		if student and voices.app.coupled(index):return [Book.pick("再说一遍？这次我保证不躲开你的眼睛。","Say that again? I’ll try to look you in the eye this time."),4]
		return [Book.pick("跟你做朋友我挺开心的。咱们慢慢聊吧。","I’m glad we’re friends. Let’s take our time."),1]
	if _has(q,"再见|晚安|回头见|拜拜|good night|goodnight|bye|see you"):
		return [Book.pick("回头见，%s。下次接着聊！","See you, %s. Let’s pick this up next time!")%h.name,1]
	if _has(q,"谢谢|thank"):
		return [Book.pick("你也听我说了那么久啊。咱俩扯平了。","You’ve listened to me go on for ages too. We’re even."),1]
	if student and _has(q,"你的生日|你生日|your birthday"):
		var birthday=Book.db.stories[index]
		return [Book.pick("%d月%d日。你该不会已经在挑礼物了吧？","It’s %d/%d. Are you shopping already?")%[birthday[1],birthday[2]],3]
	if _has(q,"放学|有空|一起去|一起玩|出去玩|hang out|after school|free later"):
		if student and voices.app._booked(index):
			return [Book.pick("咱俩约好的，下午三点半在%s。","We’re meeting at %s at 3:30, remember?")%Book.place(h.circle.meeting[2]),11]
		if student:return [Book.pick("我常去%s。你想在那儿做点什么？","I like going to %s. What would you want to do there?")%Book.place(Book.db.hangouts[index]),7]
		return [today,1]
	if _has(q,"你喜欢|你的爱好|your hobby|your favorite|what do you like|兴趣"):
		return [Book.pick("我最近满脑子都是「%s」。","Lately I can’t stop thinking about %s. ")%personal[0]+personal[1],11]
	var item=_like(question)
	if item:
		var last=_memory(said)
		if last and last!=item:return [Book.pick("上回是%s，这回是%s。要是只能挑一样呢？","First %s, now %s. If you had to pick just one?")%[last,item],3]
		return [[Book.pick("%s啊。你是从什么时候开始喜欢的？","%s! When did you first get into that?"),Book.pick("那下次碰见%s，我大概会先想到你。","Next time I come across %s, I’ll think of you."),Book.pick("喜欢%s？讲讲吧，我想听你的版本。","What got you hooked on %s? I want your version.")][variant]%item,1]
	if _has(q,"开心|太好了|赢了|过了考试|好消息|happy|great news|i won|excited"):
		return [Book.pick("听得我也想笑了！快说，最开心的那一秒发生了什么？","Now I’m grinning too! What was the best part?"),11]
	if topic(q)==1:
		if student and h.growth[index]>=5:return [Context._phrase(index,6),7]
		return [personal[1],7]
	if topic(q)==2:
		if not student:return [Resident.line(index,1 if h.favors[index-25]==2 else 0),7]
		return [Book.db.voices[index][2+Book.locale],7]
	if _has(q,"学校|上课|午饭|作业|school|class|lunch|homework") and student:
		return [Book.word(Context.SCHOOL[index]).get_slice("|",1 if _has(q,"午饭|lunch") else 0),7]
	if _has(q,"天气|季节|最近|今天|怎么样|你好|早上好|在吗|嗨|hello|how are|how's|today|weather") or q in ["hi","hey","hi!","hey!"]:
		if today in previous:return [personal[1],11]
		var liked=_memory(said)
		if liked and variant==1:return [today+Book.pick("对了，你最近还喜欢%s吗？"," By the way, still into %s?")%liked,1]
		return [Book.pick("%s，","Hey %s! ")%h.name+today,1]
	if personal[1] in previous:
		if _has(q,"你呢|你觉得|你选|you think|how about you|your turn") or q==personal[8].to_lower():return [personal[9],1]
		return [Book.pick("「%s」？这个答案我倒没想到。你怎么想到的？","“%s”? That one didn’t cross my mind. What made you think of it?")%question.left(42),3]
	if _has(q,"然后呢|后来呢|接着说|还有呢|tell me more|what happened|go on"):
		if not student and h.favors[index-25]==2:return [Resident.line(index,1),9]
		if student and voices._story_known(index):return [voices._question(index,voices.STORY)[1],7]
		return [personal[1],7]
	if q in ["好","好啊","行","可以","嗯","对","ok","okay","yes","sure","yeah"]:
		return [personal[1] if previous!=personal[1] else today,11]
	if q in ["不","不行","算了","不了","no","nope","no thanks"]:
		return [Book.pick("好，那就先搁着。你想聊点别的吗？","Sure, we’ll leave it there. Something else on your mind?"),0]
	if _has(q,"?|？|为什么|怎么|what |why |how "):
		return [[Book.pick("这个我还真没想过。换成你，你会怎么答？","I haven’t thought that one through. What would you say?"),Book.pick("让我想想。你是碰到什么事才来问我的吗？","Let me think. Did something happen that made you ask?"),Book.pick("我有点拿不准。能再给我个例子吗？","I’m on the fence. Could you give me an example?")][variant],7]
	if variant==0 and said:return [Book.pick("这和你刚才说的「%s」有关吗？","Does this tie in with what you said about “%s”?")%said[0].left(34),7]
	if variant==1:return [Book.pick("说到「%s」，我有点好奇，你最在意的是哪一部分？","About “%s”… which part matters most to you?")%question.left(36),7]
	return [Book.pick("我也想跟你说件事。","Can I run something by you too? ")+personal[1],11]
