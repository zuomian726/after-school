extends RefCounted

const Home=preload("res://game/home.gd")
const Local=preload("res://game/voices_local.gd")
const Stories=preload("res://game/kinship_stories.gd")
const LIMIT=12
const WORRY="不开心|不高兴|难过|伤心|累|压力|烦|害怕|孤单|孤独|想哭|紧张|焦虑|生气|难受|考砸|没考好|输了|心情不好|sad|unhappy|not happy|tired|scared|worried|stressed|lonely|angry|nervous|anxious|upset|bad day|rough day|i lost|i failed"
const RECALL="记得|记住了|我喜欢什么|说过什么|聊过什么|remember|what do i like|what did i|my favorite|my favourite"
const CLUES=[
	"球衣|九号|磁带|录音|决赛|医院|哨声|jersey|number nine|no 9|tape|cassette|recording|final|finals|hospital",
	"食谱|配方|外婆|苹果派|肉桂|种子|向日葵|recipe|grandma|pie|cinnamon|seed|seeds|sunflower|sunflowers",
	"纸船|船长|车票|枫木湖|莉莉|折船|boat|captain|ticket|tickets|maple lake|lily"
]
const COMFORT=[
	["来，跟爸坐会儿。今天我不当教练，先听你说。","Come sit with me. I’m taking my coach’s hat off. Tell me what happened."],
	["我把烤箱的铃关了。慢慢说，今天哪件事让你最难受？","I’ve switched off the oven timer. Take your time. What hurt the most today?"],
	["我把最软的靠垫让给你。要是你想哭，我就坐这儿挡着。","You get the soft cushion. If you need to cry, I’ll sit here so nobody sees."]
]
const JOY=[
	["等等，让爸先得意一下。你最想把哪个瞬间放慢了再看一遍？","Give your dad a second to be proud. Which bit would you replay in slow motion?"],
	["瞧你笑的，我差点把面粉撒了。快告诉我，谁第一个知道的？","That grin! I nearly spilled the flour. Who was the first to hear?"],
	["等我拿一下遥控器当话筒！请问，今晚的主角有什么感想？","Wait, I need the remote for a microphone! How does tonight’s star feel?"]
]
const WELCOME=[
	["我正拿杯垫排阵呢。给你留了个位置，坐。","I was lining up the coasters for a play. Saved you a seat."],
	["刚好赶上面团发酵。趁它慢慢长，来跟我说说今天吧。","The dough’s rising. Tell me about your day while we wait."],
	["嘘，我在画一张藏宝图。你猜，沙发底下算不算山洞？","Shh, I’m drawing a treasure map. Does the space under the sofa count as a cave?"]
]
const FAVORITES=[
	["我喜欢看助攻。慢放的时候，你能看见两个人是从哪一秒开始心有灵犀的。","I love watching assists. In slow motion you can spot the instant two players have the same idea."],
	["面包出炉以后，外皮会噼啪响一小会儿。我每天最喜欢听那个。","My favorite sound is the crackle of a fresh loaf. You only get a few seconds to hear it."],
	["画地图！我画的每张地图都有一条近路，直通你房间。","Drawing maps! Every one has a shortcut straight to your room."]
]
const FOLLOW_UP=[
	["我想给那盘磁带留一段新的结尾。你愿意帮爸录下咱们现在的声音吗？","I’d love a new ending for that tape. Will you help me record what we sound like now?"],
	["外婆的食谱还有几张空白页。我想把你第一次烤派的日子写在上面。","Grandma left a few pages blank. I’d like to write down the day you baked your first pie."],
	["下回咱们把今天的事写在船帆里面。等长大了再拆，连我也不许偷看！","Let’s write about today inside the sail. We’ll open it when we’re grown. Even I won’t peek!"]
]

# Keep each relative’s recent player lines separate from their numbered story
# notes. The existing save format already checks that notes are string arrays.
static func exchange(who:int,message:String,previous:String,secret:bool) -> Array:
	var key="family:%d"%(85+who)
	var said=Book.hero.notes.get(key,[])
	var result=_reply(who,message,previous,said,secret)
	said.push_front(message)
	if said.size()>LIMIT:said.resize(LIMIT)
	Book.hero.notes[key]=said
	return result

static func _has(line:String,terms:String) -> bool:
	for term in terms.split("|"):
		if term.unicode_at(0)<128:
			if line.contains(" "+term+" "):return true
		elif line.contains(term):return true
	return false

static func _words(line:String) -> String:
	var value=line.to_lower().replace("’","'")
	for mark in [",",".","!","?","，","。","！","？","…",":","："]:
		value=value.replace(mark," ")
	return " "+" ".join(value.split(" ",false))+" "

static func _favorite(line:String) -> String:
	var item=Local._like(line)
	if item.begins_with("你") and not item.begins_with("你的"):return ""
	if item.to_lower().begins_with("you "):return ""
	return item

static func _remember_like(said:Array) -> String:
	for line in said:
		var item=_favorite(line)
		if item:return item
	return ""

static func _clue(who:int) -> Array:
	if who==0:
		if Home.has("dad"):return [Book.pick("磁带里那声笑是爸的。我跑到医院，气都没喘匀，你的小手就攥住了我的手指。","That breathless laugh on the tape is mine. I’d barely reached the hospital when your tiny hand closed around my finger."),1]
		if Home.has("tape"):return [Book.pick("那盘蓝磁带得用楼下的收音机放。听听最后那声哨子后面有什么。","The downstairs radio plays that blue tape. Listen past the last whistle."),7]
		if Home.has("chest"):return [Book.pick("找到九号球衣了？再看看照片墙，最后一颗图钉还在吗？","Found my jersey? Check the photo wall. Is that last pin still there?"),7]
		return [Book.pick("九号是爸以前的号码。阁楼那只木箱的钥匙，好像掉在床底了。","Nine was my number. I think the key to the attic chest slipped under the bed."),7]
	if who==1:
		if Home.has("bloom"):return [Book.pick("窗边的向日葵开了，跟外婆种的一样高。我得画一朵夹在食谱里。","The sunflower’s as tall as Grandma’s. I’ll sketch it for the recipe book."),9]
		if Home.has("mom"):return [Book.pick("那包种子是外婆留的。楼下接水，窗边的花盆浇够三天，咱们一起等花开。","Grandma saved those seeds. Fill the can downstairs and water the window pot on three different days."),11]
		if Home.has("recipe"):return [Book.pick("冰箱里找找苹果和牛奶。烤派时把苹果切薄些，给我留一小块边儿。","Check the fridge for an apple and milk. Slice the apple thin for the pie. Save me a bit of crust."),1]
		return [Book.pick("你顺着肉桂味找找，书架上那本蓝皮书里夹着食谱。","Follow the cinnamon to the shelf. The recipe’s tucked in the blue book."),7]
	if Home.has("sister"):return [Book.pick("好吧，船长两个字是我写反的。下一艘你写，我来折，咱俩都签名！","Fine, I wrote Captain backwards. You write it next time, I’ll fold the boat, and we’ll both sign!"),4]
	if Home.has("boat"):return [Book.pick("船底的字得去枫木湖看。带莉莉一起去，别说是我告诉你的！","Take the boat to Maple Lake with Lily. You didn’t hear that from me!"),11]
	return [Book.pick("船也能停在客厅呀。你掀开沙发靠垫看看，别把帆压扁了！","Boats can dock in the living room. Lift the sofa cushion gently. Mind the sail!"),11]

static func _story(who:int) -> Array:
	var records=Book.hero.kinship.records
	for n in range(records.size()-1,-1,-1):
		var row=records[n]
		var page=row[0]-5*who
		if page>=0 and page<5:
			return [Book.word(Stories.PAGES[who][page][2+row[3]][2]),1]
	return _clue(who)

static func _reply(who:int,message:String,previous:String,said:Array,secret:bool) -> Array:
	var q=_words(message)
	var last=_words(said[0]) if said else ""
	var name=Book.hero.name
	if _has(q,"我叫什么|我是谁|what is my name|what's my name|who am i|remember my name"):
		return [Book.pick("当然是%s，隔着门我都认得你的脚步声。","%s, of course. I know your footsteps through a closed door.")%name,1]
	if _has(q,"好点了|好多了|没事了|感觉好些|不难过了|不累了|feel better|i'm better|i'm okay now|not sad anymore"):
		return [Book.pick("那我放心些了。下次难受，也来找我，好吗？","That’s a relief. Come find me next time things get hard, okay?"),1]
	if _has(q,"你喜欢什么|你最喜欢|你的爱好|what do you like|your favorite|your favourite|your hobby|你呢|how about you"):
		return [Book.word(FAVORITES[who]),11]
	if _has(q,WORRY):
		if _has(last,WORRY):return [Book.pick("嗯，我还在。说不下去也没关系，我陪你坐一会儿。","I’m still here. If the words won’t come, we can sit together a while."),6]
		return [Book.word(COMFORT[who]),6]
	if _has(q,"讨厌你|不喜欢你|不爱你|别管我|走开|hate you|leave me alone|go away|don't like you|don't love you"):
		return [Book.pick("好，我给你留点地方。等你想说了，我就在这儿。","Okay, I’ll give you some space. I’ll be here when you’re ready."),2]
	if _has(q,"爱你|喜欢你|想你了|抱抱|love you|miss you|hug") and not _has(q,"喜欢你的|爱你的"):
		return [Book.word([
			["爸也爱你。来，击个掌……还是抱一下吧。","Love you too. High five? Actually, make that a hug."],
			["妈妈也爱你。等我拍拍袖子上的面粉，抱紧点。","I love you too. Let me dust off my sleeves first. Come here."],
			["我也最喜欢你！说好了，抱到我数完十。第一下要数很久。","Love you too! Hug me till I count to ten. One is going to take ages."]
		][who]),1]
	if who==0 and _has(_words(previous),"老师联系我了|school called") and _has(q,"对不起|错了|逃课|补课|学校|老师|sorry|school|class|teacher"):
		return [Book.pick("愿意告诉爸就好。明天跟老师说说，漏掉的那一节怎么补，我陪你想。","Thanks for telling me. Let’s figure out what to ask your teacher tomorrow about catching up."),6]
	if _has(q,"对不起|抱歉|我错了|sorry|apologize"):
		return [Book.pick("嗯，我听见了。咱俩再慢慢说一遍，好不好？","I hear you. Let’s take it slowly and try again."),1]
	if _has(q,"开心|高兴|赢了|太棒了|好消息|考得好|happy|excited|i won|great news|good news|i passed"):
		return [Book.word(JOY[who]),9 if who==0 else 11]
	var item=_favorite(message)
	if item:
		return [Book.word([
			["喜欢%s啊。什么时候带爸也见识一下？","So you like %s. When do I get to try it with you?"],
			["%s，我记下了。你第一次喜欢上它是什么时候？","%s. I’ll remember that. When did you first get into it?"],
			["%s！我要画进咱们的秘密本子里，旁边给你画颗星。","%s! That’s going in our secret notebook with a star by your name."]
		][who])%item,1]
	if _has(q,"我喜欢什么|我最喜欢什么|what do i like|what is my favorite|what's my favorite|what's my favourite") or (_has(q,RECALL) and _has(q,"喜欢|like|favorite|favourite")):
		var liked=_remember_like(said)
		if liked:return [Book.pick("你说过喜欢%s。我没记错吧？","You told me you liked %s. Still a favorite?")%liked,1]
		return [Book.pick("这个我还不知道。你最喜欢什么？","I don’t know that one yet. What’s your favorite?"),7]
	if _has(q,CLUES[who]):return _clue(who)
	if _has(q,"家书|铁皮盒|壁炉|搬家|family letter|tin box|mantel|fireplace"):
		if Home.has("show"):return [Book.word([["搬家那天，你抓住我手指的样子，我又想起来了。","Packing brought back the day you held my finger."],["下次搬家，第一件要摆好的还是那把多出来的椅子。","Next move, the spare chair goes out first."],["回家的车票用不完。你用一张，我就再画一张！","You can’t run out of tickets home. I’ll draw another every time!"]][who]),1]
		if Home.has("dad") and Home.has("mom") and Home.has("sister"):return [Book.pick("壁炉上那三个名字下面有道缝。去看看？","See the seam under the three names on the mantel? Take a look."),11]
		return [Book.pick("咱们三个都藏着一段搬家前的故事，慢慢问吧。","Each of us has a story about the move. Ask us one at a time."),7]
	if _has(q,"后来呢|然后呢|接着说|讲故事|你的故事|tell me more|what happened next|your story|go on"):
		if (secret or previous==_clue(who)[0]) and Home.has(["dad","mom","sister"][who]):
			return [Book.word(FOLLOW_UP[who]),11]
		return _story(who)
	if _has(q,RECALL):
		for old in said:
			if not _has(_words(old),RECALL):return [Book.pick("你跟我说过「%s」。后来呢？","You told me “%s”. How did it turn out?")%old.left(46),7]
		return _story(who)
	if _has(q,"晚安|再见|睡觉|good night|goodnight|bye|bedtime"):
		return [Book.word([["晚安。明早别跟闹钟打加时赛。","Sleep well. No overtime with the alarm tomorrow."],["晚安，明早给你留第一片热面包。","Good night. First slice of warm bread is yours tomorrow."],["晚安！梦里见，记得带纸船。","Night! See you in my dreams. Bring a paper boat."]][who]),8]
	if _has(q,"谢谢|多谢|thanks|thank you"):
		return [Book.pick("跟我还客气呀。你愿意讲，我就很开心了。","Anytime. I’m glad you wanted to talk."),1]
	if _has(q,"学校|作业|考试|上课|同学|school|homework|exam|class"):
		return [Book.word([["爸先不问分数。今天在学校，有谁跟你站在一边？","Scores can wait. Who was on your side at school today?"],["带上本子坐到厨房来吧。你讲给我听，哪儿卡住了咱们一起看。","Bring your notebook to the kitchen. Talk me through the tricky part."],["我也有作业！我们背靠背写，谁先偷看谁就学猫叫。","I have homework too! Let’s work back to back. First one to peek has to meow."]][who]),7]
	if _has(q,"打球|比赛|练球|球赛|运动|basketball|practice|game|match"):
		return [Book.word([["拿三个杯垫来。你当教练，给爸讲讲刚才那球怎么跑。","Grab three coasters. You coach. Show me where to run."],["看台上我一紧张就攥着纸袋。上回回家才发现，面包都扁了。","I squeezed the bag so hard in the stands last time that the bread came home flat."],["让我来防你！这次我一定先抬头，看清楚你要往哪儿跑。","Let me guard you! This time I’ll look up and see where you’re going."]][who]),11]
	if _has(q,"你好|早安|在吗|今天|怎么样|干嘛|在忙|在做什么|嗨|我回来了|hi|hello|hey|how are you|what are you doing|i'm home"):
		if _has(last,WORRY):return [Book.pick("刚才听你说「%s」，我还惦记着。现在好些了吗？","I’ve been thinking about what you said, “%s”. Any better now?")%said[0].left(36),6]
		var liked=_remember_like(said)
		if liked:return [Book.pick("%s，上回说的%s，你最近还喜欢吗？","Hey %s, are you still into %s?")%[name,liked],1]
		return [Book.pick("%s，","Hey %s! ")%name+Book.word(WELCOME[who]),1]
	if _has(last,WORRY):return [Book.pick("原来是这样。你想让我陪你做点什么？","I see. What would help right now?"),6]
	return [Book.word([
		["你说「%s」的时候，爸有点跟不上了。从头跟我讲讲？","I got a little lost at “%s”. Walk me through it from the start?"],
		["「%s」……我听着呢。你最想让我知道的是哪一段？","“%s”… I’m listening. Which part matters most to you?"],
		["「%s」？等一下，我要挪近点听。然后呢？","“%s”? Wait, I’m scooting closer. What happened next?"]
	][who])%message.left(40),7]
