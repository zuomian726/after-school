extends RefCounted

# 只按人物和共同经历判断。沿用 props 的整型日戳，预览、重开窗口或读档不结算。
const OFF=-1
const NEUTRAL=0
const KIND=1
const COLD=2
const MEAN=3
const RESPECT=4
const HURT=5
const LABELS=[["观望","Undecided"],["对你有好感","Likes you"],["讨厌你","Dislikes you"],["故意刁难","Playing dirty"],["认可你","Respects you"],["有芥蒂","Hurt"]]
const SUPPORT=[0,2,6,11,14,21,24]
const RIVALS=[10,15]
const TROUBLE=[8,12,18]
const INCIDENT={
	0:["mood",4,"莉莉把攒了很久的空白车票塞给你，背面画着回家的路。","Lily gives you the ticket she saved, with the way home drawn on the back."],
	2:["energy",4,"克洛伊把自己的休息时间让给你，替你收完了练习用的球。","Chloe spends her break collecting the practice balls for you."],
	6:["mood",5,"佐伊把占座的包挪开，把自己的位置让给你，自己站着。","Zoe moves the bags, gives you her seat and stands."],
	11:["energy",6,"洛根把自己那份草莓蛋糕掰给你一半，草莓也归你。","Logan splits his cake with you. You get the strawberry."],
	14:["energy",3,"亨利帮你拎了一路书，自己少练了几分钟球。","Henry misses part of practice to carry your books."],
	21:["mood",4,"米娅撕下画册里最喜欢的一页，折成一张欢迎卡给你。","Mia folds her favorite sketch into a welcome card for you."],
	24:["energy",4,"亚历克斯绕了远路，替你把一摞书送回去。","Alex takes the long way around to return a stack of books for you."],
	8:["mood",-4,"杰登趁你转身，故意把写着你外号的纸条贴在你背后。有人笑出了声。","Jayden sticks a mocking nickname on your back while you turn away. Someone laughs."],
	12:["energy",-4,"卡特故意抄错了训练场号。你多跑了一趟，回来时他正独占场地。","Carter deliberately writes down the wrong court. You make an extra trip while he practices alone."],
	18:["mood",-5,"索菲娅当着你的面，把你的借用申请压到整叠表格最底下。","Sophia looks you in the eye as she moves your request to the bottom of the pile."]
}
const INCIDENT_REPLY={
	8:["那张外号纸条？我贴的。逗他们笑比跟你做朋友有意思。","The nickname? I put it there. Making them laugh beats making friends with you."],
	12:["场号是我改的。你去错一趟，我就能多练一轮。","I changed the court number. Your wasted trip bought me another round."],
	18:["我把你的申请压到最下面了。学生会要用场地，谁让你先借到了？","I buried your request. Council needs the space. Too bad you got there first."]
}
const REPAIR={
	8:["好，我撕掉。我会当着他们的面说是我贴的。这回让他们笑我吧。","I’ll tear it off and tell everyone I put it there. They can laugh at me this time."],
	12:["我把场号改回来了。下一轮我让出场地。要我服你，放学来把那套跑位还原给我看。","I fixed the number. You get my next slot. Want my respect? Rebuild the play with me after school."],
	18:["申请放回原位了。我得留下来重排顺序。校史展那张年表，你愿意跟我当面核对吗？","I put it back. I’ll stay late to reorder the forms. Will you check the history display with me?"]
}
const TURN={
	1:["这回你肯跟我配合了。上回你抢那一球，我还记得。","You played with me this time. I still remember the shot you took."],
	5:["你把战术本的事说清楚了。我肯把下一页给你看。","You cleared up the playbook leak. I’ll show you the next page."],
	8:["纸条是我贴的，笑话我自己讲清楚了。今天轮到我替你挡一句。","I owned up to the note. Today I’ll stick up for you."],
	10:["你肯听我自己选路，我也不替你下结论了。","You let me pick my route. I’ll stop making assumptions about you."],
	12:["那套跑位你真能还原。以后场地一人一半，我按真时间写。","You really can reconstruct the play. Half the court each. I’ll post the real times."],
	15:["我看走眼了。你肯下场跟我比，凭这一点，我认你。","I misjudged you. You showed up to compete. That earns my respect."],
	18:["我这次把改动都署了名。要追责就找我，别再让别人替我背锅。","I signed every change this time. If there’s a complaint, I’ll answer for it myself."]
}

static func active(index:int) -> bool:
	return index>=0 and index<25 and Book.hero.get("transfer_day",-1)==0

static func initial(index:int) -> int:
	if index in SUPPORT:return KIND
	if index in RIVALS:return COLD
	if index in TROUBLE:return MEAN
	return NEUTRAL

static func occurred(index:int) -> bool:
	return Book.hero.props.has("incident_%d"%index)

static func challenged(index:int) -> bool:
	return Book.hero.props.has("boundary_%d"%index)

static func _story(i:int) -> Dictionary:
	var all_stories=Book.hero.get("together",{}).get("stories",[])
	return all_stories[i] if i<all_stories.size() else {}

static func kind(index:int) -> int:
	if not active(index):return OFF
	var h=Book.hero
	var bond=h.circle.people.get(str(index),{})
	var logbook=h.get("transfer_memory",{})
	var record=logbook.get(str(index),{}) if logbook is Dictionary else {}
	if bond.get("late",-1)>=0 or (record is Dictionary and record.get("hurt",false)):return HURT
	if index==5 and _story(0).get("leaked",false):
		return RESPECT if _story(0).get("healed",false) else COLD
	if index==1 and _story(0).get("outcome",0)==3:
		for entry in h.together.album:
			if entry[1]==0 and entry[2]==0 and entry[3]==3 and h.field.done[1]>entry[0]:return RESPECT
		return COLD
	var original=initial(index)
	if original not in [COLD,MEAN]:return original
	# Existing close ties survive the update. A pile of gifts never counts as proof.
	if h.partner==index or bond.get("friends",0)>0 or h.chapter[index]>=2:return RESPECT
	if index==18 and (_story(2).get("played",false) or _story(2).get("late",false)):return RESPECT
	if index==8 and challenged(index):return RESPECT
	if h.field.done[index]>=0 and h.field.done[index]<=h.day:
		if original==COLD or not occurred(index) or challenged(index):return RESPECT
	return original

static func enemy(index:int) -> bool:
	return Book.Feelings.value(index)<=-5

static func wary(index:int) -> bool:
	return enemy(index) or kind(index) in [COLD,MEAN,HURT]

# 心数只影响表达。事件、道歉和守约有各自的条件，不能靠刷高心数跳过。
static func label(index:int) -> String:
	var k=kind(index)
	var value=Book.Feelings.value(index)
	if value<=-5:return Book.pick("敌人 · 最讨厌你","Enemy · Can’t stand you") if value==-10 else Book.pick("敌人","Enemy")
	if k==HURT:return Book.word(LABELS[HURT])
	if k in [COLD,MEAN] and value>0:return Book.pick("有所改观，仍有分歧","Warming, still at odds")
	if k not in [COLD,MEAN]:
		if value<=-3:return Book.pick("讨厌你","Dislikes you")
		if value<0:return Book.pick("有些疏远","Distant")
		if value==10:return Book.pick("格外珍惜","Deep affection")
		if value>=6:return Book.pick("很亲近","Close")
		if value>=3:return Book.pick("喜欢相处","Enjoys your company")
		if k in [NEUTRAL,OFF] and value>0:return Book.pick("有好感","Warm")
	if k==MEAN and challenged(index):return Book.pick("暂时停手","Backed off")
	if k==NEUTRAL and (Book.hero.chapter[index]>=2 or Book.hero.field.done[index]>=0 or Book.hero.partner==index):
		return Book.pick("熟悉","Familiar")
	return Book.word(LABELS[k]) if k>=0 else ""

static func change_line(index:int) -> String:
	if kind(index)!=RESPECT or not TURN.has(index):return ""
	if index in TROUBLE and not occurred(index) and not (index==18 and _story(2).get("played",false)):
		return Book.pick("一起做过事，我知道你靠得住。","We’ve worked together. I know I can count on you.")
	return Book.word(TURN[index])

static func objection(line:String) -> bool:
	var q=line.to_lower().replace("’","'")
	for term in ["别这样","别再这样","住手","别欺负","不要这样","不要再这样","别再欺负","还给我","撕掉","拿掉","放回去","放回原位","改回来","更正","你得道歉","向我道歉","不公平","别拿我开玩笑","stop it","stop that","stop doing that","leave me alone","cut it out","take it off","put it back","fix it","not fair","you owe me an apology","apologize to me"]:
		if term in q:return true
	return q.strip_edges() in ["停","够了","stop","stop!","enough"]

static func direct_question(line:String) -> bool:
	var q=line.to_lower()
	for term in ["好感度","喜欢我","我们是敌人","我们是朋友","are we enemies","对我什么感觉","对我的感觉","你恨我","你烦我","how do you feel about me","are we friends","your opinion of me","讨厌我","喜欢我吗","怎么看我","对我有意见","针对我","故意的","使坏","为什么骗我","你对我有好感","你对我的印象","你怎么看待我","do you like me","hate me","dislike me","think of me","picking on me","on purpose","why did you lie"]:
		if term in q:return true
	return false

static func can_object(index:int) -> bool:
	return kind(index)==MEAN and occurred(index) and not challenged(index)

static func reason(index:int) -> String:
	if index==1 and kind(index)==COLD:return Book.pick("我讨厌你抢走最后一球。放学跟我练三次出手，我再看你肯不肯传。","I hated you taking that last shot. Do the three-shot drill with me after school. We’ll see if you pass.")
	if index==5 and kind(index)==COLD:return Book.pick("你把战术说出去了。我不想收礼，我要你把话说清楚。","You leaked my play. Keep the gift. Set the record straight.")
	if (index in RIVALS or index in TROUBLE) and kind(index)==RESPECT:return change_line(index)
	if index==10:return Book.pick("我讨厌你。教练说你一来就能替我定位置。连走哪条路也要你替我选吗？","I don’t like you. Coach says you get to pick my position. Want to pick my route home too?")
	if index==15:return Book.pick("我就是讨厌你。别人排了一个月，你一来就有试训位。放学来接我三次发球，敢吗？","I dislike you. We waited a month and you walked into a tryout. Face three serves after school. Dare you?")
	if index in TROUBLE:
		if challenged(index):
			return Book.pick("场号已经改回来了。你能还原那套跑位，我才服气。","The number is fixed. Show me you can reconstruct that play.") if index==12 else Book.pick("申请放回去了。校史展的年表还等着咱们核对。","I restored the request. We still need to check the history display.")
		if occurred(index):return Book.word(INCIDENT_REPLY[index])
		return Book.word({
			8:["他们一笑就肯带我玩。让新来的出丑最容易了。","They let me join when I make them laugh. The new kid’s an easy target."],
			12:["你占了我的训练时间。我宁愿你找错场地。","You took my practice time. I’d rather you got lost looking for the court."],
			18:["你排在学生会前面。我不喜欢有人挡我的安排。","You’re ahead of the council in line. I don’t like anyone getting in my way."]
		}[index])
	return ""

# One actual exchange per person can cause an incident. No automatic friendship,
# romance, repeated penalty or invented calendar change. Reparation is explicit.
static func encounter(index:int,remote:bool,line:String) -> String:
	if not active(index):return ""
	var h=Book.hero
	if can_object(index) and objection(line):
		h.props["boundary_%d"%index]=int(h.day)
		h.respect[index]+=1
		var correction=Book.word(REPAIR[index])
		Book.remember(index,correction)
		return Book.pick("你提出了异议。尊重 +1","You spoke up. Respect +1")
	if kind(index)==KIND and Book.Feelings.value(index)<0:return ""
	if objection(line) or remote or occurred(index) or index not in INCIDENT or kind(index) not in [KIND,MEAN]:return ""
	var event=INCIDENT[index]
	h.props["incident_%d"%index]=int(h.day)
	var before=h[event[0]]
	h[event[0]]=clampi(before+event[1],0,100)
	var diff=h[event[0]]-before
	var note=event[2+Book.locale]
	if diff:
		var stat=Book.pick("体力","Energy") if event[0]=="energy" else Book.pick("心情","Mood")
		note+="  "+stat+" %+d"%diff
	if event[1]<0:h.rival[index]+=1
	Book.remember(index,note)
	return note

static func boundary_reply(index:int) -> Array:
	if can_object(index):return [Book.word(REPAIR[index]),7]
	if enemy(index):return [Book.pick("行，到此为止。你也别再来烦我。","Fine. We’re done here. Leave me alone."),5]
	if index in TROUBLE and challenged(index):
		return [Book.pick("我知道你介意。我已经改了，不会再来一次。","I hear you. I fixed it, and I won’t do it again."),0]
	return [Book.pick("好，我停下。你想说的时候我再听。","Okay, I’ll stop. I’ll listen when you’re ready."),7]

static func asks_about_peer(line:String) -> bool:
	var q=line.to_lower()
	for term in ["怎么看","觉得","看待","你喜欢","你讨厌","你恨","关系","合得来","好感","印象","你和","你跟","think of","think about","feel about","you like ","you hate ","you dislike ","get along","friends with","your opinion of"]:
		if term in q:return true
	return false

# 中文可以直接紧挨英文名。匹配整段英文字母，避免把 Jade 当成 Jayden 等名字的一部分。
static func peer(index:int,line:String) -> Dictionary:
	if line.is_empty():return {}
	var words=[]
	var word=""
	for ch in line.to_lower()+" ":
		if ch>="a" and ch<="z":word+=ch
		elif word:
			words.append(word)
			word=""
	for target in 88:
		if target==index:continue
		var names=Book.db.people[target] if target<25 else Book.Feelings.KIN[target-85] if target>=85 else ["",Book.db.townsfolk[target-25]]
		if not ((names[0] and names[0] in line) or names[1].to_lower() in words):continue
		if names[1]=="Will" and "Will" not in line and not line.to_lower().strip_edges().trim_suffix("?").ends_with("will"):continue
		return {"target":target,"name":Book.Feelings.label(target),"value":Book.Feelings.value(index,target),"reason":Book.Feelings.reason(index,target),"status":Book.Feelings.status(index,target),"enemy":Book.Feelings.value(index,target)<=-5,"dating":Book.Feelings.partner(index)==target}
	return {}

static func peer_reply(other:Dictionary) -> Array:
	var n=other.name
	var v=other.value
	if other.dating and v>-5:return [Book.pick("我在跟%s交往。两个人的事，细节我就不说了。","I’m dating %s. I’ll keep the rest between us.")%n,4]
	if v==-10:return [Book.pick("%s是我最讨厌的敌人。别让我跟这个人一组。","%s is my worst enemy. Don’t put us on the same team.")%n,5]
	if v<=-5:return [Book.pick("%s是我的敌人。碰见了也想绕路。","%s is my enemy. I’d go out of my way to avoid them.")%n,5]
	if v<0:return [Book.pick("我跟%s不太合得来。能各做各的最好。","I don’t click with %s. We work better apart.")%n,10]
	if v==0:return [Book.pick("%s啊？还说不上喜欢或讨厌。","%s? I haven’t made up my mind yet.")%n,7]
	if v==10:return [Book.pick("我最信得过%s。有件好事，我总想第一个告诉这个人。","I trust %s completely. They’re the first person I want to tell good news.")%n,11]
	if v>=5:return [Book.pick("跟%s在一起，连不说话都很自在。","With %s, even the silences feel comfortable.")%n,1]
	return [Book.pick("我挺喜欢跟%s聊天的。","I enjoy talking to %s.")%n,1]

static func context(index:int,line:String) -> Dictionary:
	var value=Book.Feelings.value(index)
	var info={"source":index,"target":-1,"value":value,"reason":Book.Feelings.reason(index),"attitude":label(index),
		"scale":"-10 strongest dislike, 0 neutral, +10 closest. Speaker toward player. Keep personal boundaries and unresolved conflicts. Enemy at -5 or below. Dating only with confirmed partner (-2 none, -1 player). Express naturally without scores."}
	info.status=Book.Feelings.status(index)
	info.enemy=value<=-5
	var partner=Book.Feelings.partner(index)
	info.partner=partner
	if partner!=-2:info.partner_name=Book.Feelings.label(partner)
	if info.enemy:info.tone="Enemy. Curt, keep distance, no comfort, flirtation or favors."
	elif partner==-1:info.tone="Dating the player. Keep the character's own voice."
	elif partner>=0:info.tone="Dating the named partner, keep clear boundaries with the player."
	var other=peer(index,line)
	if other:info.peer=other
	return info

static func asks_partner(line:String) -> bool:
	var q=line.to_lower().replace("’","'")
	for term in ["对象","你有恋人","你的恋人","你跟谁交往","你和谁交往","和谁在一起","跟谁在一起","谈恋爱","男女朋友","男朋友","女朋友","你单身","你有喜欢的人","在交往","在恋爱","dating anyone","are you dating","your partner","your boyfriend","your girlfriend","you have a boyfriend","you have a girlfriend","are you single","are you seeing anyone","are we dating"]:
		if term in q:return true
	return false

static func partner_reply(index:int) -> Array:
	var who=Book.Feelings.partner(index)
	if who==-1:return [Book.pick("我在跟你交往呀。怎么，还要我再说一遍？","I’m dating you. Did you just want to hear me say it?"),4]
	if who>=0:
		var line=Book.pick("我和%s在交往。","I’m dating %s.")%Book.Feelings.label(who)
		return [line+Book.pick("别打听了。"," Drop it.") if enemy(index) else line,5 if enemy(index) else 4]
	if enemy(index):return [Book.pick("我没对象。也不会考虑你。","I’m single. You’re not an option."),5]
	return [Book.pick("我现在没跟谁交往。","I’m not seeing anyone."),0]
