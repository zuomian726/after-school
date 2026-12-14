extends RefCounted

const Disposition=preload("res://game/disposition.gd")
const School=preload("res://game/school.gd")
const Lines=preload("res://game/transfer_lines.gd").LINES
const OFF=-1
const GUARDED=0
const OPENING=1
const FRIEND=2
const SMALL=0
const LISTEN=1
const HELP=2
const PUSH=3
const SORRY=4

static func enabled(index:int) -> bool:
	var day=Book.hero.get("transfer_day")
	return day is int and day==0 and index>=0 and index<85 and School.is_student(index)

static func phrase(index:int,part:int) -> String:
	var name=Book.db.people[index][1] if index<25 else Book.db.townsfolk[index-25]
	return Book.word(Lines[name]).get_slice("|",part)

# 私下的互动按人记录。核心同学仍使用原信任值，其他学生不把打开窗口次数当作信任。
static func _record(index:int) -> Dictionary:
	var all=Book.hero.get("transfer_memory",{})
	if all is Dictionary:
		var row=all.get(str(index))
		if row is Dictionary and row.get("day") is int and row.get("care") is int and row.get("hurt") is bool:
			return row
	return {"day":-1,"care":0,"hurt":false}

static func kept(index:int) -> bool:
	if index>=25:return Book.hero.favors[index-25]==2
	var done=Book.hero.field.done[index]
	if done>=0 and done<=Book.hero.day:return true
	for event in Book.hero.circle.log:
		if event[1]==index and event[2]==1 and event[0]<=Book.hero.day:return true
	return false

static func stage(index:int) -> int:
	if not enabled(index):return OFF
	if Disposition.enemy(index):return GUARDED
	var h=Book.hero
	var row=_record(index)
	if index<25:
		var past=h.circle.people.get(str(index),{})
		var stance=Disposition.kind(index)
		if stance in [Disposition.COLD,Disposition.MEAN,Disposition.HURT]:return GUARDED
		if h.partner==index or stance==Disposition.RESPECT:return FRIEND
		if h.chapter[index]>=2 or past.get("friends",0)>0 or past.get("resolved",0)>0 or kept(index):return FRIEND
		return clampi(h.trust[index],0,FRIEND)
	if row.hurt:return GUARDED
	if kept(index):return FRIEND
	return clampi(row.care,0,FRIEND)

static func seen(index:int) -> bool:
	return Book.hero.met[index] if index<25 else Book.hero.residents[index-25]>=0

# 只读。开场可直接调用，展示后由 chat 正常登记 met。
static func reserved(index:int) -> int:
	# 初始表情随关系转变，其他学生保留自己的反应。
	const EXPRESSIONS=[6,9,5,4,7,6,5,7,9,5,9,6,7,4,7,9,9,6,7,9,6,4,8,7,7]
	if Disposition.enemy(index):return 5
	match Disposition.kind(index):
		Disposition.KIND:return 1
		Disposition.COLD:return 5
		Disposition.MEAN:return 9 if index==8 else 0
	return EXPRESSIONS[index] if index<25 else [7,5,6,8,7,6][index%6]

static func opening(index:int) -> Array:
	var level=stage(index)
	if level==OFF:return []
	if index<25 and Book.hero.circle.people.get(str(index),{}).get("late",-1)>=0:return []
	if Disposition.enemy(index):return distance(index)
	if _record(index).hurt:return [Book.pick("上次那句话还让我有点难受。","What you said still stings."),2]
	var stance=Disposition.kind(index)
	if stance==Disposition.RESPECT:return [Disposition.change_line(index),1]
	if stance in [Disposition.COLD,Disposition.MEAN] and (seen(index) or index in [1,5]):
		return [Disposition.reason(index),reserved(index)]
	if seen(index) and Book.Feelings.value(index)<=-3:return distance(index)
	if seen(index) and Book.Feelings.value(index)>=4:return [phrase(index,3),1]
	if level==FRIEND:return [phrase(index,3),1]
	if level==OPENING:return [phrase(index,2),7]
	return [phrase(index,1 if seen(index) else 0),reserved(index)]

static func _has(q:String,terms:String) -> bool:
	for term in terms.split("|"):
		if q.contains(term):return true
	return false

static func intent(line:String) -> int:
	var q=line.to_lower().replace("’","'")
	if Disposition.objection(q) or Disposition.direct_question(q):return SMALL
	if _has(q,"不讨厌你|不想告诉所有人|don't hate you|won't tell everyone"):return SMALL
	if _has(q,"滚开|闭嘴|讨厌你|你真烦|你真笨|笨蛋|告诉所有人|shut up|hate you|you're stupid|go away|tell everyone"):return PUSH
	if _has(q,"对不起|抱歉|我错了|sorry|apologize"):return SORRY
	if _has(q,"不帮|不想帮|不想听|不听你|won't help|not listening|don't care|don't want to"):return SMALL
	if _has(q,"我听着|我在听|你慢慢讲|慢慢说|说给我听|你还好|你没事吧|你还好吗|你怎么了|你累不累|别怕|我愿意陪你|别着急|不着急|我陪你|别担心|愿意听|不追问|我会保密|我不会说出去|我不说出去|我不打扰|我等你|我相信你|辛苦了|i'm listening|i am listening|take your time|you okay|you alright|are you ok|what's wrong|here for you|no rush|keep your secret|i can wait|i believe you|i won't tell"):return LISTEN
	if _has(q,"帮忙|帮你|需要我|搭把手|help you|need help|give you a hand|can i help"):return HELP
	return SMALL

# 仅在实际回应后结算，不在预览、AI 请求或浏览记录时增加信任。
static func record(index:int,act:int):
	if not enabled(index) or act==SMALL:return
	var h=Book.hero
	var row=_record(index)
	if act==PUSH:
		row.hurt=true
	elif act==SORRY:
		row.hurt=false
	elif Disposition.wary(index):return
	elif row.day!=h.day and not row.hurt:
		row.day=int(h.day)
		row.care=mini(2,row.care+1)
		if index<25:h.trust[index]+=1
	if not h.get("transfer_memory") is Dictionary:h.transfer_memory={}
	h.transfer_memory[str(index)]=row

static func unsettled(index:int) -> bool:
	return enabled(index) and (_record(index).hurt or index<25 and Book.hero.circle.people.get(str(index),{}).get("late",-1)>=0)

static func check_in(index:int) -> int:
	if not enabled(index):return SMALL
	var row=_record(index)
	if row.hurt:return SORRY
	if Disposition.wary(index):return SMALL
	if row.day==Book.hero.day or stage(index)==FRIEND:return SMALL
	return LISTEN if index>=25 or Book.hero.talked[index]==Book.hero.day else SMALL

static func reaction(index:int,act:int,previous:String="") -> Array:
	var level=stage(index)
	if Disposition.enemy(index):
		if act==SORRY:return [Book.pick("道歉我听到了。别指望我马上原谅你。","I heard the apology. Don’t expect me to forgive you yet."),5]
		if act in [HELP,LISTEN]:return [Book.pick("省省吧。我的事不用你管。","Save it. I’ll handle it myself."),5]
		return distance(index)
	if level==OFF:return []
	if act==PUSH:return [phrase(index,1)+Book.pick(" 我不喜欢你这么说。"," That hurt."),5]
	if _record(index).hurt:
		if act==SORRY:return [Book.pick("谢谢你愿意道歉。我们慢慢来。","Thanks for apologizing. Let’s take it slowly."),7]
		return [Book.pick("上次那句话还让我有点难受。","What you said still stings."),2]
	if index<25 and Book.hero.circle.people.get(str(index),{}).get("late",-1)>=0:
		return [Book.pick("上次你没来。那天的事，我们得先谈谈。","You missed our meeting. We need to talk about that first."),6]
	if Disposition.wary(index):return [Disposition.reason(index),reserved(index)]
	if level==FRIEND:return []
	if act in [LISTEN,HELP]:
		if level==OPENING and _record(index).day!=Book.hero.day:return [phrase(index,3),1]
		if previous==phrase(index,2):return [Book.pick("嗯。让我慢慢来，好吗？","Can we take it slowly?"),7]
		return [phrase(index,2),7]
	if act==SORRY:return [Book.pick("没事，我们还不熟。","It’s okay. We barely know each other."),0]
	if level==OPENING:
		if previous==phrase(index,2):return [Book.pick("能先听我讲完吗？","Could you hear me out first?"),7]
		return [phrase(index,2),7]
	return [phrase(index,1) if previous!=phrase(index,1) else Book.pick("还有别的事吗？","Anything else?"),reserved(index)]

static func distance(index:int) -> Array:
	var v=Book.Feelings.value(index)
	var line=Book.pick("我最讨厌的人就是你。别靠过来。","You’re my worst enemy. Stay away.") if v==-10 else Book.pick("我们是敌人。有事直说，别套近乎。","We’re enemies. Get to the point.") if v<=-5 else Book.pick("我不太想跟你聊。","I don’t feel like talking to you.")
	var detail=""
	if Disposition.kind(index) in [Disposition.COLD,Disposition.MEAN]:detail=Disposition.reason(index)
	elif index in Disposition.SUPPORT:
		detail=Book.word({
			0:["那张车票，我想自己留着。","I’m keeping that ticket."],
			2:["球筐我自己收。","I’ll put the basket away myself."],
			6:["这次你自己找位置吧。","Find your own seat this time."],
			11:["蛋糕我留给别人了。","I saved the cake for someone else."],
			14:["书你自己拿。","Carry your own books."],
			21:["画册别碰。","Leave my sketchbook alone."],
			24:["你的书自己还。","Return your own books."]
		}[index])
	# 旧进度也保留本人的语气，不要求转学事件已触发。
	elif index in Disposition.RIVALS or index in Disposition.TROUBLE:detail=phrase(index,1)
	elif enabled(index) and v>-5:detail=phrase(index,1)
	return [line+(" " if Book.locale==1 else "")+detail,5 if v<=-5 else 10]

static func opinion(index:int) -> Array:
	var v=Book.Feelings.value(index)
	if v<=-5:return distance(index)
	if unsettled(index):return reaction(index,SMALL)
	var partner=Book.Feelings.partner(index)
	if partner==-1:return Disposition.partner_reply(index)
	if Disposition.wary(index):
		if v>0:return [Book.pick("我对你有点改观了。可上次那件事，我还没放下。","You’re growing on me. I’m still not over what happened."),7]
		return [Disposition.reason(index),reserved(index)]
	if v<0:return distance(index)
	if partner>=0 and v>=0:
		return [Book.pick("我愿意跟你做朋友。我在和%s交往。","I’m happy to be friends. I’m dating %s.")%Book.Feelings.label(partner),7]
	if v>=3:
		var line=Book.pick("有好消息，我第一个就想告诉你。","You’re the first person I want to tell good news. ") if v==10 else Book.pick("跟你在一起，我连心事都敢讲。","I can tell you what’s really on my mind. ") if v>=6 else Book.pick("我挺喜欢和你聊天的。","I like talking with you. ")
		if enabled(index):line+=phrase(index,3 if v>=6 else 2)
		return [line,11 if v==10 else 1]
	return _first_impression(index)

static func _first_impression(index:int) -> Array:
	var stance=Disposition.kind(index)
	match stance:
		Disposition.RESPECT:return [Disposition.change_line(index),1]
		Disposition.KIND:return [Book.pick("我喜欢跟你做朋友。","I like having you as a friend. ")+phrase(index,0),1]
		Disposition.NEUTRAL:
			if stage(index)==FRIEND:return [phrase(index,3),1]
			return [Book.pick("还在了解你。","Still getting to know you. ")+phrase(index,1),7]
	if Book.Feelings.value(index)>0:return [Book.pick("我喜欢跟你说话，听你讲讲最近的事也挺好。","I like talking with you and hearing what you’ve been up to."),1]
	return [Book.pick("还在了解你。咱们慢慢认识吧。","I’m still getting to know you. Give it time."),7]

static func context(index:int,act:int) -> Dictionary:
	var level=stage(index)
	if level==OFF:return {}
	var info={"stage":["guarded","warming","trusted"][level],"hurt":_record(index).hurt,
		"kept_promise":kept(index),"tone":phrase(index,[1,2,3][level]),"gesture":["talk","listen","help","push","apologize"][act]}
	if level==GUARDED:info.motive=phrase(index,0)
	if act in [LISTEN,HELP] and level!=FRIEND:info.response_hint=phrase(index,2)
	if index<25:info.missed=Book.hero.circle.people.get(str(index),{}).get("late",-1)>=0
	if Disposition.active(index):
		info.attitude=Disposition.label(index)
		info.incident=Disposition.occurred(index)
		info.objected=Disposition.challenged(index)
		info.boundary=Book.pick("同学间的态度，不代表恋爱。","Classmates’ attitudes are not romantic consent.")
		if Disposition.kind(index)==Disposition.HURT:
			info.tone=opinion(index)[0]
			info.response_hint=info.tone
		elif Disposition.kind(index) in [Disposition.MEAN,Disposition.COLD]:
			info.tone=Disposition.reason(index)
			info.response_hint=info.tone
		elif Disposition.kind(index)==Disposition.RESPECT:info.tone=Disposition.change_line(index)
	if Disposition.enemy(index):
		info.tone=distance(index)[0]
		info.response_hint=reaction(index,act)[0]
	elif not unsettled(index) and (Book.Feelings.value(index)>=4 or Book.Feelings.value(index)<=-3):
		info.tone=opinion(index)[0]
	return info
