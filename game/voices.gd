extends RefCounted

# 私聊只读取本人已知的剧情和玩家主动分享的手账。不要把 notes、其他角色
# 的线索或聊天文本拼进台词。所有文案随当前语言解析，存档只保存数字。
const Transfer=preload("res://game/transfer.gd")
const Students=preload("res://game/voices_class.gd")
const Locals=preload("res://game/voices_town.gd")
const Context=preload("res://game/voices_context.gd")
const Pages=preload("res://game/voices_pages.gd")
const Tales=preload("res://game/places_stories.gd")
const Resident=preload("res://game/resident.gd")
const Bonds=preload("res://game/bonds.gd")
const PERSONAL=0
const FOLLOW=1
const STORY=2
const DAILY=3 # 17 项活动，随后是秋冬春夏
const SITE=24 # 地点编号 × 2 + 玩家当时的选择
const LIMIT=16
const DELAY=60
const COST=3

var app
var hero:Dictionary:
	get:return Book.hero
var _rendering=false

func setup(owner):
	app=owner

# people[人物编号] 由旧到新记录 [游戏日, 分钟, 话题, 玩家选择]。
# FOLLOW 的选择沿用 PERSONAL，回放时无需从已被截断的记录猜测。
static func fresh() -> Dictionary:
	return {"people":{}}

static func valid(value) -> bool:
	if not value is Dictionary or value.size()!=1 or not value.get("people") is Dictionary:return false
	if value.people.size()>85:return false
	for key in value.people:
		if not key is String or key.length()>2 or not key.is_valid_int():return false
		var who:=int(key)
		if who<0 or who>=85 or str(who)!=key:return false
		var entries=value.people[key]
		if not entries is Array or entries.is_empty() or entries.size()>LIMIT:return false
		var stamp:=-COST
		var last:Array=[]
		for row in entries:
			if not row is Array or row.size()!=4:return false
			for item in row:
				if not item is int:return false
			if row[0]<0 or row[0]>100000 or row[1]<0 or row[1]+COST>1439:return false
			if row[2]<0 or row[2]>=SITE+70 or row[3] not in [0,1]:return false
			if who>=25 and row[2]==STORY:return false
			if row[0]*1440+row[1]<stamp+COST:return false
			stamp=row[0]*1440+row[1]
			if row[2]==PERSONAL and last and (last[2]!=FOLLOW or row[0]-last[0]<3):return false
			if row[2]==FOLLOW:
				if last.is_empty():
					# 滚动记录满了以后，最早的问题可能已经被截掉。
					if entries.size()<LIMIT:return false
				elif last[2]!=PERSONAL or last[3]!=row[3] or stamp<last[0]*1440+last[1]+DELAY:return false
			if row[2] in [PERSONAL,FOLLOW]:last=row
	return true

func _log(index:int) -> Array:
	return hero.get("voices",{}).get("people",{}).get(str(index),[])

func _personal(index:int) -> PackedStringArray:
	var pair=Students.TALKS[index] if index<25 else Locals.TALKS[index-25]
	return Book.word(pair).split("|")

# 可代替镇民资料栏里按职业重复的副标题。
func identity(index:int) -> String:
	if index<0 or index>=85:return ""
	if index<25:return Book.word(Book.db.voices[index])
	return Book.word(Book.db.jobs[(index-25)%12])+" · "+_personal(index)[0]

func _pending_teacher() -> bool:
	return hero.get("school",{}).get("pending",-1)>=0

func _priority(index:int,activity:Dictionary) -> bool:
	if _pending_teacher():return true
	if index>=25:return false
	var story=Book.db.stories[index]
	if index==0 and hero.guide==1:return true
	if Book.today.month==story[1] and Book.today.num==story[2]:return true
	if activity.get("task",-1) in [10,11,12] or hero.chapter[index]==2:return true
	if hero.day>0 and hero.gifted[index]==hero.day-1:return true
	var bond=hero.circle.people.get(str(index),{})
	if bond.get("late",-1)>=0 or bond.get("split",-1)>=0 and not bond.get("reunited",0):return true
	if Bonds.waiting_for(index) or hero.day>0 and bond.get("last",-1)==hero.day-1:return true
	if Bonds.active(index) and hero.datingSince>=0 and hero.day>hero.datingSince:
		var start=Book.calendar(hero.datingSince)
		if start.month==Book.today.month and start.num==Book.today.num and bond.get("anniversary",-1)!=hero.day:return true
	for sport in Book.db.teams.size():
		var day=hero.matchDay[sport]
		if day>=0 and day<=hero.day and hero.day-day<2 and index in Book.db.teams[sport].players:return true
	return false

func _recent(index:int,topic:int) -> Array:
	var log=_log(index)
	for n in range(log.size()-1,-1,-1):
		var row=log[n]
		if row[0]>hero.day or row[0]==hero.day and row[1]>hero.time:continue
		if row[2]==topic or topic==PERSONAL and row[2]==FOLLOW:return row
	return []

func _next(index:int) -> int:
	var last=_recent(index,PERSONAL)
	if last.is_empty():return PERSONAL
	if last[2]==PERSONAL:
		return FOLLOW if (hero.day-last[0])*1440+hero.time-last[1]>=DELAY else -1
	return PERSONAL if hero.day-last[0]>=3 else -1

func _story_known(index:int) -> bool:
	return index<25 and hero.chapter[index]>=4 and hero.storyDay[index]<=hero.day

func _daily(activity:Dictionary) -> int:
	var task=int(activity.get("task",-1))
	if task<0 or task>=17:return DAILY+17+Book.today.season
	return DAILY+task

# 只有回访过、且实际读到结果的分支才能讲给朋友听。
func _page_known(topic:int) -> bool:
	var site:=(topic-SITE)>>1
	var page=hero.get("places",{}).get("pages",{}).get(str(site),[])
	if page.size()!=7 or page[3]!=(topic-SITE)%2:return false
	return page[4]<hero.day or page[4]==hero.day and page[5]<=hero.time

func _page_topic(index:int,area:int) -> int:
	var best:=-1
	var newest:=-1
	for key in hero.get("places",{}).get("pages",{}):
		var page=hero.places.pages[key]
		if page.size()!=7:continue
		var topic:int=SITE+int(key)*2+page[3]
		if not _page_known(topic) or _recent(index,topic):continue
		if int(key)==area:return topic
		var at:int=page[4]*1440+page[5]
		if at>newest:
			newest=at
			best=topic
	return best

func _open_today(index:int,topic:int) -> bool:
	var last=_recent(index,topic)
	return last.is_empty() or last[0]<hero.day

func _topics(index:int,activity:Dictionary) -> Array:
	var topics=[]
	var next=_next(index)
	if next>=0:topics.append(next)
	if _story_known(index) and not _recent(index,STORY):topics.append(STORY)
	var page=_page_topic(index,activity.get("area",Book.area))
	if page>=0:topics.append(page)
	var day=_daily(activity)
	if _open_today(index,day):topics.append(day)
	var season:int=DAILY+17+Book.today.season
	if season!=day and _open_today(index,season):topics.append(season)
	return topics

# 统一成 [标题, 问句, 选项一, 回应一, 选项二, 回应二]。回访只有一句追问。
func _script_for(index:int,topic:int,branch:int=0) -> PackedStringArray:
	if topic==PERSONAL:
		var words=_personal(index)
		return PackedStringArray([words[0],words[1],words[2],words[3],words[5],words[6]])
	if topic==FOLLOW:
		var words=_personal(index)
		return PackedStringArray([words[0],words[4+branch*3],words[8],words[9]])
	if topic==STORY:
		if not _story_known(index):return PackedStringArray()
		return Book.word(Students.AFTER[index]).split("|")
	if topic<SITE:return Book.word(Context.DAYS[topic-DAILY]).split("|")
	if not _page_known(topic):return PackedStringArray()
	var site:=(topic-SITE)>>1
	return Pages.exchange(Tales.TALES[site],site,(topic-SITE)%2)

func _question(index:int,topic:int) -> PackedStringArray:
	return _script_for(index,topic,_recent(index,PERSONAL)[3] if topic==FOLLOW else 0)

func _mood(index:int,topic:int) -> int:
	if topic==FOLLOW:return 11
	if topic==STORY:return 7
	if topic==PERSONAL:return Context.MOODS[index] if index<25 else [7,1,11,3,0][floori((index-25)/12.0)]
	if topic==DAILY and hero.time>1200:return 8
	return 7

func line(index:int,activity:Dictionary) -> Array:
	if index<0 or index>=85 or _pending_teacher():return []
	var level=Transfer.stage(index)
	if level!=Transfer.OFF and Transfer.seen(index) and _next(index)==FOLLOW and not _priority(index,activity):
		return [_question(index,FOLLOW)[1],_mood(index,FOLLOW)]
	if level in [Transfer.GUARDED,Transfer.OPENING]:
		var greeting=Transfer.opening(index)
		if greeting:return greeting
	if hero.get("calls",{}).has(str(index)) or _priority(index,activity):return []
	var next=_next(index)
	if next==FOLLOW:return [_question(index,FOLLOW)[1],_mood(index,FOLLOW)]
	if level==Transfer.FRIEND and (hero.day+index)%3==1:
		if index>=25 or hero.field.done[index]<hero.day-1:return Transfer.opening(index)
	if index>=25:
		var stage=hero.favors[index-25]
		if stage<2 and hero.residents[index-25]<0:return [Resident.line(index,0),7]
		if stage==2 and (hero.day+index)%3==0:return [Resident.line(index,1),9]
		if next==PERSONAL and (hero.day+index+int(hero.time/180))%3!=0:
			return [_personal(index)[1],_mood(index,PERSONAL)]
		return Context.local_day(index,activity)
	var special=Context.memory(index,activity)
	if special:return special
	if _story_known(index) and not _recent(index,STORY):return [_question(index,STORY)[1],7]
	if next==PERSONAL and (hero.day+index+int(hero.time/180))%3==0:
		return [_personal(index)[1],_mood(index,PERSONAL)]
	return Context.student_day(index,activity)

func _activity(index:int) -> Dictionary:
	return app.world.schedule.current[index]

# 头顶气泡、手机留言和回应共用同一话题。只在适合闲聊时接续个人话题。
func call_topic(index:int,kind:String) -> int:
	if index<0 or index>=85 or hero.time+COST>1439:return -1
	if index<25:
		if kind!="personal":return -1
	elif kind not in ["local","news"] or hero.favors[index-25]==0:return -1
	if Transfer.stage(index) in [Transfer.GUARDED,Transfer.OPENING] and _next(index)!=FOLLOW:return -1
	var topic:=_next(index)
	if topic<0 or kind=="news" and topic!=FOLLOW:return -1
	return -1 if _priority(index,_activity(index)) else topic

func subject(index:int,kind:String) -> String:
	var topic:=call_topic(index,kind)
	if topic<0:return ""
	var name:=_personal(index)[0]
	if topic==FOLLOW:return Book.pick("上次的","About ")+name
	return Book.pick("聊聊","Got a sec? · ")+name

func initiate(index:int,remote:bool) -> bool:
	if index<0 or index>=85 or hero.time+COST>1439:return false
	var key:=str(index)
	var missed=hero.get("calls",{}).get(key,[])
	if missed.size()!=3:return false
	app.world.schedule.refresh()
	var topic:=call_topic(index,missed[2])
	if topic<0:return false
	var prompt=_question(index,topic)[1]
	var feeling:=_mood(index,topic)
	hero.invitations[key]=int(hero.day)
	hero.calls.erase(key)
	if remote and app.world.life.caller==index:app.world.life.react(index,feeling)
	app.chat(index,prompt,feeling,remote,_answers.bind(index,remote,topic,missed))
	Book.save()
	return true

func _later(t:Dictionary,missed:Array):
	if not _live(t) or hero.calls.has(str(t.who)):return
	hero.calls[str(t.who)]=missed
	Book.save()
	app.hud()

func _ticket(index:int,remote:bool) -> Dictionary:
	return {"panel":app.panel_root.get_instance_id(),"hero":hero,"who":index,"remote":remote,
		"day":hero.day,"time":hero.time,"locale":Book.locale,"area":Book.area,"inside":Book.inside}

func _live(t:Dictionary) -> bool:
	if not is_instance_valid(app.panel_root) or not app.panel_root.is_inside_tree():return false
	if t.panel!=app.panel_root.get_instance_id() or not is_same(t.hero,hero):return false
	if app.screen!="dialog" or app.speaker!=t.who or app.remote_chat!=t.remote:return false
	if t.day!=hero.day or t.time!=hero.time or t.locale!=Book.locale:return false
	return t.area==Book.area and t.inside==Book.inside and not _pending_teacher() and hero.time+COST<=1439

func _button(row,label:String,callback:Callable,primary:bool=false):
	var button=app.action(row,label,callback,primary)
	button.disabled=hero.time+COST>1439
	if button.disabled:button.tooltip_text=Book.pick("夜深了，明天接着聊。","It’s late. Let’s talk tomorrow.")

# 由 social.chat 在原有控件内调用。只有当前说出的确实是这个问题时才直接给回答。
func offer(row,index:int,remote:bool):
	if _rendering or index<0 or index>=85 or _pending_teacher():return
	var topics=_topics(index,_activity(index))
	var ticket=_ticket(index,remote)
	var count:=0
	for topic in topics:
		var lines=_question(index,topic)
		if lines[1]==app.speech.text:
			_answers(row,index,remote,topic)
			return
	for topic in topics:
		var label=Book.pick("接着聊","Follow up") if topic==FOLLOW else Book.pick("讲讲","Share") if topic>=SITE else Book.pick("聊聊","Talk")
		_button(row,label+" · "+_question(index,topic)[0],_ask.bind(ticket,topic))
		count+=1
		if count>=3:break

func _answers(row,index:int,remote:bool,topic:int,missed:Array=[]):
	var t=_ticket(index,remote)
	var words=_question(index,topic)
	t.prompt=words[1]
	for i in range(2,words.size(),2):
		var choice:=0 if i==2 else 1
		_button(row,words[i],_answer.bind(t,topic,choice),choice==0)
	app.text(row,Book.pick("  %d 分钟","  %d min")%COST,17,app.TEAL)
	if missed:
		_button(row,Book.pick("待会儿聊","Later"),_later.bind(t,missed))
		return
	var topics=_topics(index,_activity(index))
	if topics.size()>1:
		var next=topics[(topics.find(topic)+1)%topics.size()]
		_button(row,Book.pick("换个话题","Another topic"),_ask.bind(t,next))

func _ask(t:Dictionary,topic:int):
	if not _live(t) or topic not in _topics(t.who,_activity(t.who)):return
	var words=_question(t.who,topic)
	_rendering=true
	app.chat(t.who,words[1],_mood(t.who,topic),t.remote,_answers.bind(t.who,t.remote,topic))
	_rendering=false

# Recognize only an unambiguous answer to a currently visible story question.
# No intent inference is used for invitations, gifts, dates or commitments.
func typed_answer(index:int,remote:bool,line:String) -> Dictionary:
	var t=_ticket(index,remote)
	if not _live(t):return {}
	for topic in _topics(index,_activity(index)):
		var words=_question(index,topic)
		if not app.speech.text.ends_with(words[1]):continue
		var q=line.to_lower().strip_edges().trim_suffix("。").trim_suffix("！").trim_suffix("!")
		var match_id=-1
		for offset in range(2,words.size(),2):
			var label=words[offset].to_lower()
			if q==label:return {"ticket":t,"topic":topic,"choice":0 if offset==2 else 1,"reply":words[offset+1]}
			if label.length()<2 or not q.contains(label):continue
			if q.contains("不") or q.contains("别") or q.contains("not ") or q.contains("n't "):continue
			if match_id!=-1:return {}
			match_id=offset
		if match_id!=-1:
			return {"ticket":t,"topic":topic,"choice":0 if match_id==2 else 1,"reply":words[match_id+1]}
	return {}

func resolve_typed(branch:Dictionary,reply:String,feeling:int) -> bool:
	var t=branch.ticket
	if not _live(t) or branch.topic not in _topics(t.who,_activity(t.who)):return false
	var words=_question(t.who,branch.topic)
	if not app.speech.text.ends_with(words[1]):return false
	t.prompt=words[1]
	_answer(t,branch.topic,branch.choice,reply,feeling)
	return true

func _answer(t:Dictionary,topic:int,choice:int,typed_reply:String="",typed_mood:int=-1):
	if not _live(t) or topic not in _topics(t.who,_activity(t.who)):return
	if choice not in [0,1] or topic==FOLLOW and choice!=0:return
	var words=_question(t.who,topic)
	if t.get("prompt",app.speech.text)!=words[1]:return
	var reply=words[3+choice*2]
	var branch:int=_recent(t.who,PERSONAL)[3] if topic==FOLLOW else choice
	if not hero.has("voices"):hero.voices=fresh()
	var key=str(t.who)
	if not hero.voices.people.has(key):hero.voices.people[key]=[]
	var log=_log(t.who)
	# 导入的存档可能带有晚于当前时间的记录。只在明确回答后处理本人的时间线。
	var now:int=int(hero.day)*1440+int(hero.time)
	while log and log[-1][0]*1440+log[-1][1]+COST>now:log.pop_back()
	var first_today=log.is_empty() or log[-1][0]<hero.day
	log.append([int(hero.day),int(hero.time),topic,branch])
	if log.size()>LIMIT:
		# 一直分享手账也不能挤掉还没收到回音的分支。
		if log[0][2]==PERSONAL and is_same(_recent(t.who,PERSONAL),log[0]):log.remove_at(1)
		else:log.pop_front()
	# 认真回应可累积成长。每天只算一次，仍保留普通聊天和送礼机会。
	if t.who<25:
		if first_today:hero.growth[t.who]+=1
		if topic==FOLLOW and not Transfer.enabled(t.who):hero.trust[t.who]+=1
		if topic==STORY:hero.bond[t.who]+=1
	if topic==FOLLOW:Transfer.record(t.who,Transfer.LISTEN)
	Book.advance(COST)
	app.School.process_time()
	var saved:=Book.save()
	if hero.school.pending>=0:
		app.teacher()
		return
	var feeling:int=1 if choice==0 else 11
	if t.who<25 and topic in [PERSONAL,FOLLOW]:
		feeling=Context.REPLIES[t.who][2 if topic==FOLLOW else choice]
	elif topic==STORY:
		feeling=7 if choice==0 else 1
	app.chat(t.who,typed_reply if typed_reply else reply,typed_mood if typed_mood>=0 else feeling,t.remote)
	if not saved:
		app.speech.text+="\n"+Book.pick("自动保存失败，请稍后手动保存。","Autosave failed. Please save manually later.")

# Only send conversations that this person took part in, in the current locale.
func recall(index:int) -> Array:
	var exchanges=[]
	for entry in _log(index):
		if entry[0]>hero.day or entry[0]==hero.day and entry[1]>hero.time:continue
		var words=_script_for(index,entry[2],entry[3])
		var offset=2 if entry[2]==FOLLOW else 2+2*entry[3]
		if words.size()<=offset+1:continue
		exchanges.append({"days_ago":hero.day-entry[0],"subject":words[0],"player":words[offset],"reply":words[offset+1]})
	return exchanges.slice(-3)

func history(stack,index:int):
	if index<0 or index>=85:return
	var log=_log(index)
	var title:=false
	for n in range(log.size()-1,-1,-1):
		var entry=log[n]
		if entry[0]>hero.day or entry[0]==hero.day and entry[1]>hero.time:continue
		var words=_script_for(index,entry[2],entry[3])
		if words.is_empty():continue
		if not title:
			app.text(stack,Book.pick("我们聊过的事","Our conversations"),23,app.RED)
			title=true
		var date=Book.calendar(entry[0])
		var pos:int=2 if entry[2]==FOLLOW else 2+entry[3]*2
		var stamp="%d/%02d/%02d  %s   ·   "%[date.year,date.month,date.num,Book.clock(entry[1])]
		app.text(stack,stamp+words[0],18,app.TEAL,true)
		var name=Book.person(index)+"   "
		app.text(stack,name+words[1]+"\n"+Book.pick("我   ","Me   ")+words[pos]+"\n"+name+words[pos+1],20,app.INK,true)
