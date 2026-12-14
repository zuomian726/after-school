extends RefCounted

# 只读投影。课堂、聊天和校园圈都回到同一份故事记录，不另外推进阶段或写入奖励。
const Data=preload("res://game/together_data.gd")
const CAST=Data.GROUPS
const MEMBERS=[1,5,0,17,19,21,18]
const TITLES=Data.TITLES
const CLASSES=[1,3,6]
const LEADS=[["梅森的战术本","Mason’s playbook"],["木屋的老照片","The cabin photo"],["缺席的演出","An empty audience"]]
const TOPICS=[
	"第十个球|第十球|第十次|最后一球|最后一个球|最后那球|篮球|战术|跑位|梅森的本子|投篮|传球|泄密|泄露|保密|tenth shot|tenth ball|10th shot|basketball|playbook|last shot|final shot|leak",
	"秘密基地|木屋|蓝窗|门牌|观鸟窗|湖边|湖畔|湖岸|旧照片|老照片|树屋|基地|hideout|secret base|hideout by the lake|clubhouse|cabin|lake|old photo|treehouse",
	"演出|海报|礼堂|音乐会|演唱会|排练|乐队|舞台|观众|摇滚|原声|幕后|展演|poster|concert|performance|the show|empty show|playing to empty seats|rehearsal|audience|backstage|acoustic|rock show"
]
# 每人的第一句只描述看得见的事。第二句只用于已经听过内情的玩家。
const VOICES={
	1:[["我投了九个。球弹回来，第十个我却没伸手。你看见没？","Nine shots. The ball bounced back and I let it go. Did you see that?"],["你知道我为什么停手了。梅森那页战术里，第十个球还没画箭头。","You know why I stopped. Mason left the arrow off shot ten."]],
	5:[["战术本最后一格空着。伊森盯了那格好久。","I left the last box in my playbook blank. Ethan kept looking at it."],["那页战术本你也看过。谁接最后一球，我还想听听伊森的意思。","You saw that page too. I want Ethan’s take on the last shot."]],
	0:[["小心脚下，是我外婆的老照片。木屋那扇蓝窗还在吗？","Mind the photo! That’s Grandma. Is the blue window still there?"],["你看过那张老照片了。窗框上有外婆和她朋友的名字，我舍不得换。","You saw the photo. Grandma and her friends carved their names in that frame. I want to keep it."]],
	17:[["我想把木屋和老照片拍成一对。可门牌怎么都对不上。","I want to photograph the cabin from the same angle. The house number won’t line up."],["你也看出来了，照片洗反了。门牌是 17。我想在那儿开扇观鸟窗。","You spotted the reversed print too. Number 17. I’d love a window for bird photos."]],
	19:[["演出的开场我练熟了。可台下要是没人，第一句唱给谁？","I know the opening by heart. If the seats stay empty, who do I sing to?"],["我跟你说过，最难唱的是开头。听见你打拍子我就敢开口。","Like I told you, it’s that first line. Count me in and I can do it."]],
	18:[["礼堂的钥匙在我这里。你要借场地，先把申请留给我。","I have the hall key. Leave the booking form with me."],["我知道海报上的日期对不上。你先别找老师，我会解释。","I know the dates don’t match. Give me a chance to explain before you go to a teacher."]],
	21:[["我给演出画了海报。纸上那排观众，倒是坐得满满的。","I drew a poster for the show. At least on paper, every seat is full."],["四十张海报，我每张都检查过。谢谢你揭开重贴的日期。","I checked all forty posters. Thanks for peeling back the date."]]
}
# 同一个选择留给当事人的记忆不同。第 4 列只描述未到场的那一次。
const ENDINGS={
	1:[["你帮我稳住了第十个球。我记得你说，别急。","You helped me steady that tenth shot. I still hear you saying to take my time."],["你告诉教练战术是梅森画的。下回我也会当面谢他。","You gave Mason credit in front of Coach. I’ll thank him myself next time."],["最后一球被你抢走了。下回先喊我一声，行吗？","You took the last shot for yourself. Call it next time, okay?"],["第十个球打完了，你那天没来。球弹了几下，我都记得。","You missed shot ten. I still remember every bounce."]],
	5:[["你去帮伊森时，我在战术本最后补了个箭头。","When you helped Ethan, I added one last arrow to my playbook."],["你支持我的战术。那页我没撕，折了个角。","You backed my play. I folded the corner instead of tearing out the page."],["你抢了最后一球。那条路线，战术本上可没有。","You grabbed the last shot. That route wasn’t in my playbook."],["那场球你没赶上。我把最后一页留着了。","You missed the game. I saved the last page."]],
	0:[["你把木屋照老照片复原了。外婆的名字还在窗框上。","You restored the cabin from the photo. Grandma’s name is still on the frame."],["你选了新的观鸟窗。奥利弗让我从相机里看见了翠鸟。","You chose a new birdwatching window. Oliver showed me a kingfisher through his camera."],["你把秘密基地向大家开放了。第一次有人敲门，我还愣了一下。","You opened the hideout to everyone. That first knock surprised me."],["那天你没到湖边。合影里，木屋旁边空了一小块。","You missed the day at the lake. There’s a gap beside the cabin in the photo."]],
	17:[["照你选的原样补好木屋，连旧钉孔都对上了。","You chose restoration. Even the old nail holes line up."],["你选的新设计让我量了三次。木屋现在独一无二。","Your new design took three measurements. The cabin’s one of a kind."],["你说让大家都能来，木屋门槛得再磨平点。","You opened the cabin to everyone. I’ll sand that threshold again."],["那天你没来，我们在木屋边收了工具。","You weren’t there when we packed up the tools at the cabin."]],
	19:[["你选了原声。那晚连我换气的声音都听得清。","You chose acoustic. You could hear every breath I took."],["你选摇滚，我唱到最后才发现嗓子哑了。","You went for rock. I didn’t notice I’d lost my voice until the last note."],["你把幕后画作搬上了台。我第一次对着一幅画唱歌。","You brought the backstage art onstage. First time I sang to a painting."],["你没赶上那场演出。我还是唱完了最后一句。","You missed the show. I sang the last line anyway."]],
	18:[["原声是你定的。我们连停顿都合上了。","You picked acoustic. Even our silences lined up."],["你选的摇滚版，第一拍我就踩得地板直响。","You picked rock. The floor shook on my first downbeat."],["你让幕后美术上台，我跟着每次换画打拍子。","You put the art onstage. I timed each beat to a change of scene."],["演出那天你没来。我还是多留了一拍。","You missed the show. I still held that extra beat."]],
	21:[["你选原声，我就留了一束灯，刚好照亮琴弦。","You picked acoustic. One light was enough to catch the strings."],["你选了摇滚，我把海报上的闪电画到了幕布上。","You chose rock. I painted the poster’s lightning across the curtain."],["你让幕后美术成了展演。第一次，散场后有人问画是谁画的。","You made a show of the backstage art. Someone finally asked who drew it."],["你没赶上演出。我把那张海报卷好收起来了。","You missed the show. I rolled up the poster for safekeeping."]]
}
const LATE=[
	[" 后来你回来给新生演示战术，我可记着呢。"," You came back to show the rookies our play. I remember."],
	[" 后来你回来补好了另一扇窗。"," You came back later and fixed the other shutter."],
	[" 后来补录演出时，你也来了。"," You came back for the recording."]
]
const CLASS_MEMORY=[
	["你把数学本上那九个叉连起来了？小声点，那是伊森失手的位置。","You joined those nine crosses in the math book? Keep it down. Those are Ethan’s misses."],
	["历史课那张照片里，蓝窗映出了一块门牌。先别急着读，照片可能是反的。","Look at the house number in the blue window in that history photo. The print might be reversed."],
	["音乐课那张谱子别丢。拿它跟米娅的海报一对，日期根本不一样。","Keep that score from music class. The date doesn’t match Mia’s poster."]
]
const WORK=[
	["咱们一起练过第十个球，最好那轮是 %d/3。","We practiced shot ten together. Our best round was %d/3."],
	["咱俩一起动手修过木屋，最好那轮是 %d/3。","We worked on the cabin together. Our best round was %d/3."],
	["我们一起排过那场演出，最好那轮是 %d/3。","We rehearsed together. Our best round was %d/3."]
]
const UPDATES=[
	[["篮筐下，伊森把第十个球留在手里。","Ethan held on to the tenth ball."],["梅森的战术本，最后一格还空着。","The last box in Mason’s playbook is blank."],["第十个球的配合练习开始了。","Practice for the tenth shot has begun."],["第十个球，轮到谁出手？","Who gets the tenth shot?"],["第十个球的练习告一段落。","Practice for shot ten has wrapped."]],
	[["一张旧照片里出现了湖边的木屋。","A lakeside cabin turned up in an old photo."],["旧照里那块门牌好像印反了。","The house number in the print looks reversed."],["木屋修整需要搭把手。","The cabin crew could use a hand."],["秘密基地该留下什么，添点什么？","What should stay in the hideout? What should change?"],["木屋的这轮修整结束了。","This round of cabin work has ended."]],
	[["礼堂试音，空座比到场的人多。","More empty seats than people at sound check."],["演出海报不见了，有人保留了底稿吗？","The show poster is missing. Did anyone keep a draft?"],["这次排练，台前幕后都缺人。","Rehearsal needs hands onstage and off."],["演出到了选定最后版本的时候。","It’s time to choose the final version of the show."],["这场演出已经落幕。","The curtain has fallen."]]
]

static func story_for(index:int) -> int:
	for i in CAST.size():
		if index in CAST[i]:return i
	return -1

static func state(i:int) -> Dictionary:
	var all_stories=Book.hero.get("together",{}).get("stories",[])
	return all_stories[i] if i>=0 and i<all_stories.size() else {}

static func phase(i:int) -> int:
	if state(i).is_empty():return 0
	return Data.phase(i,int(Book.hero.day),floori(Book.hero.time))

static func visible(i:int) -> bool:
	var s=state(i)
	return not s.is_empty() and (s.stage>0 or s.outcome>0 or s.late or s.get("lead",false) or phase(i)>0)

static func _trust(s:Dictionary) -> String:
	if s.get("healed",false):return Book.pick("战术本的事已经说开了。","We made peace over the playbook.")
	if s.get("leaked",false):return Book.pick("战术泄露了。这件事还没说开。","The play leaked. It’s still unresolved.")
	return ""

static func memory(index:int) -> Array:
	var i=story_for(index)
	if not visible(i):return []
	var s=state(i)
	var mood=7
	var line=Book.word(VOICES[index][1 if s.stage>=2 else 0])
	if s.outcome:
		line=Book.word(ENDINGS[index][s.outcome-1])
		mood=2 if s.outcome==4 else 6 if i==0 and s.outcome==3 else 1
	elif s.stage==3:
		line=Book.word(WORK[i])%s.score
		if index==18:line+=Book.pick(" 是我改了海报日期。对不起。"," I changed the date on the poster. I’m sorry.")
		mood=9 if s.score==3 else 1
	elif phase(i)==5:
		line=Book.word(UPDATES[i][4])
	elif s.stage==0 and s.get("lead",false):
		line=Book.word(CLASS_MEMORY[i])
	elif s.stage==1:
		line=Book.pick("那天你也看见了吧？","You saw it too, right? ")+line
	if s.late:
		line+=Book.word(LATE[i])
		mood=1
	if i==0:
		var trust=_trust(s)
		if trust:
			line+=" "+trust
			mood=1 if s.get("healed",false) else 6
	return [line,mood]

static func context(index:int) -> Dictionary:
	var reply=memory(index)
	if not reply:return {}
	var i=story_for(index)
	var s=state(i)
	var result={"title":Book.word(TITLES[i]),"phase":phase(i),"stage":s.stage,"outcome":s.outcome,
		"late":s.late,"best_score":s.score,"memory":reply[0]}
	if i==0:
		result.leaked=s.get("leaked",false)
		result.healed=s.get("healed",false)
	return result

static func ask(index:int,q:String,previous:String) -> Array:
	var i=story_for(index)
	if i<0 or not visible(i):return []
	if "我喜欢" in q or "my favorite" in q or "i like " in q or "i love " in q:return []
	var answer=memory(index)
	for term in (TOPICS[i]+"|共同经历|我们一起做过|还记得那天|后来参与|我缺席|我没去|shared experience|what did we do|remember that day|i missed it").split("|"):
		if q.contains(term):return answer
	if q.strip_edges() in ["还记得吗","还记得吗？","你还记得吗","你还记得吗？","do you remember?","do you remember"]:return answer
	if phase(i)>0 and previous==answer[0] and q.strip_edges() in ["后来呢","后来呢？","然后呢","然后呢？","and then?","tell me more","what happened next?"]:
		var s=state(i)
		if s.late or s.outcome or s.stage==3:
			return [Book.word(VOICES[index][0 if s.outcome==4 else 1]),7]
		return [update(i),answer[1]]
	return []

static func update(i:int) -> String:
	var s=state(i)
	if not s:return ""
	var p=phase(i)
	if not p and not s.outcome:return ""
	var line=""
	if s.outcome:
		# 按结局选用当事人的原话。旁观结局不能把玩家写成首演或比赛的参与者。
		line=Book.word(ENDINGS[author(i)][s.outcome-1])
	elif s.stage==3 and p!=5:
		line=Book.word(WORK[i])%s.score
	else:
		line=Book.word(UPDATES[i][clampi(p-1,0,4)])
	if s.late:line+=Book.word(LATE[i])
	if i==0 and _trust(s):line+=" "+_trust(s)
	return line

static func author(i:int) -> int:
	var s=state(i)
	if i==0 and (s.get("leaked",false) or s.get("healed",false)):return 5
	var cast=CAST[i]
	return cast[(s.outcome-1 if s.outcome else maxi(0,phase(i)-1))%cast.size()]
