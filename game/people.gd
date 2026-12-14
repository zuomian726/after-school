extends RefCounted

const Resident=preload("res://game/resident.gd")
const Bonds=preload("res://game/bonds.gd")

const MOODS=[
 ["平静","Calm"],["开心","Happy"],["难过","Sad"],["吃惊","Surprised"],["害羞","Shy"],["生气","Angry"],
 ["担心","Worried"],["思考","Thoughtful"],["困倦","Sleepy"],["得意","Proud"],["尴尬","Awkward"],["期待","Excited"]
]
const FAMILY=[
 ["外婆","Grandma","车票边上有两排针眼。那时候她每次想你，就拿缝衣针扎一个小孔。","Two rows of pinholes. She made one each time she missed you."],
 ["哥哥","Brother","奖杯上的姓是一样的。他却把自己的名字贴到了背面。","We share a last name. He hid his first name on the back."],
 ["弟弟","Little brother","她教我接球，可我想学的其实是怎么煎她喜欢的蛋。","She teaches me digs. I want to learn how to fry her favorite eggs."],
 ["外婆","Grandma","球票背面那首诗？是我写的。他还以为只有他会偷偷写诗。","The poem on the ticket is mine. He thinks only he writes in secret."],
 ["妈妈","Mom","租约到期那页被她折了角，旁边写着『能养猫』。","She marked the end of our lease and wrote: cats allowed."],
 ["妈妈","Mom","我换班来看他，不是来看比分的。","I change shifts to watch him, not the scoreboard."],
 ["爸爸","Dad","球架底下有三个小手印。那是她和两个邻居小孩。","Three handprints underneath. Hers and two neighborhood kids’."],
 ["小妹","Youngest sister","我们已经会自己扎头发了。可她一闲下来就很不安。","We can braid our own hair. Free time makes her nervous."],
 ["姐姐","Sister","那张没送出去的道歉卡，改到第五版了。","He’s on draft five of an apology card he hasn’t sent."],
 ["叔叔","Uncle","其实我不会用左脚。以前怕他笑话我。","I can’t kick with my left foot. I didn’t want him to laugh."],
 ["父亲","Father","那封外州的信我没拆。我等她亲口说。","I left the out-of-state letter sealed. I’m waiting for her to tell me."],
 ["爷爷","Grandpa","最后一页本来就是空的。总得给他留一道自己的甜品。","The last page was blank. One day he’ll put his own dessert there."],
 ["爸爸","Dad","他的第一张训练表是我写的。最后二十张，是他自己抄的。","I wrote the first schedule. The next twenty were his."],
 ["妹妹","Sister","他每天在浴室里喊战术，水声一停就安静了。","He calls plays in the shower. Stops when the water does."],
 ["父亲","Father","他问能不能把生日宴换成十张公共球场的通票。","He asked to swap his birthday party for ten public court passes."],
 ["姐姐","Sister","球拍没卖。我把它藏在了车库最里头。","I didn’t sell my racket. It’s tucked away in the garage."],
 ["妈妈","Mom","最后一班车亮着灯，是因为他一直滑在公交车旁边送我。","He skates beside the last bus so I don’t have to drive home alone."],
 ["妈妈","Mom","相册封底有张他的照片。那是他第一次拿相机。","His picture is behind the album cover. His first camera."],
 ["爸爸","Dad","旧演出票背面写的不是她的名字，是我的。","That concert stub has my name on it, not hers."],
 ["妹妹","Sister","洗衣机坏了以后，他还是按原来的节奏打拍子。","The machine broke. He still taps the old rhythm."],
 ["妈妈","Mom","冰箱里有五盒没拆的晚餐。她不喜欢一个人吃。","Five untouched dinners in the fridge. She hates eating alone."],
 ["妈妈","Mom","搬家那天是阴天。她画的蓝，是旧房间窗帘的颜色。","It was cloudy when we moved. That blue belongs to her old curtains."],
 ["表姐","Cousin","我不是不想上线。我怕他发现，我已经打不过他了。","I stopped logging on because I couldn’t beat him anymore."],
 ["舅舅","Uncle","她剪下了我第一篇报道，却没看见隔天的更正。","She clipped my first scoop but missed the correction the next day."],
 ["监护人","Guardian","第七次搬家被取消的时候，他偷偷把纸箱全拆了。","When move seven was cancelled, he quietly unpacked every box."]
]
const CLUE_NAMES=[
 ["打孔的车票","Punched ticket"],["旧奖杯","Old trophy"],["早餐画","Breakfast sketch"],["一张球票","Match ticket"],["折角租约","Folded lease"],
 ["换班单","Shift slip"],["手印","Handprints"],["三根发带","Three ribbons"],["道歉草稿","Draft apology"],["旧球鞋","Worn cleats"],
 ["未拆的信","Sealed letter"],["面粉封条","Flour seal"],["训练日历","Practice calendar"],["水声录音","Running water"],["十张通票","Ten passes"],
 ["车库钥匙","Garage key"],["夜班时刻表","Night timetable"],["相册底片","Photo negative"],["演出票根","Concert stub"],["旧节拍器","Metronome"],
 ["便当标签","Lunch label"],["蓝布样","Blue swatch"],["双人卡带","Two-player game"],["校报剪报","Paper clipping"],["纸箱编号","Box number"]
]

static func identity(index:int) -> String:
	if index<25:return Book.word(Book.db.voices[index])
	var role=(index-25)%12
	return Book.word(Book.db.jobs[role])+" · "+Book.word(Book.db.residentTraits[role])

static func relative(index:int) -> String:
	return Book.person(index)+Book.pick("的"," · ")+Book.word(FAMILY[index])

static func emotion(index:int,line:String,default_mood:int=0) -> int:
	var tags=[["害羞","喜欢你","blush","like you"],["难过","输了","失去","哭","miss you","lost"],["生气","讨厌","angry"],["居然","真的？","怎么会","really?","what!"],["担心","害怕","怕","worry","afraid"],["困","sleepy","tired"],["抱歉","尴尬","sorry"],["想想","思考","maybe","wonder"],["赢了","赢啦","won!","厉害"],["期待","明天见","can’t wait"],["谢谢","开心","哈哈","thank","笑"]]
	for group in tags.size():
		for term in tags[group]:
			if line.to_lower().contains(term):return [4,2,5,3,6,8,10,7,9,11,1][group]
	if default_mood==0 and index<25 and Book.hero.trust[index]>5:return 1
	return default_mood

static func opening(index:int,activity:Dictionary) -> Array:
	var hero=Book.hero
	var day=Book.today
	var lang=Book.locale
	if index>=25:
		var last=hero.residents[index-25]
		if hero.favors[index-25]==2 and (hero.day+index)%3==0:return [Resident.line(index,1),9]
		if last==hero.day:return [Book.word(Book.db.residentsLines[(index-25)%12]),7]
		return [Resident.line(index,0) if hero.favors[index-25]<2 else Book.word(Book.db.residentsLines[(index-25)%12]),[1,7,9,6,3][floori((index-25)/12.0)]]
	var voice=Book.db.voices[index]
	var story=Book.db.stories[index]
	var follow=Bonds.follow_up(index)
	if follow:return follow
	if not hero.met[index]:return [voice[2+lang],[11,9,10,7,0][index%5]]
	if day.month==story[1] and day.num==story[2]:return [Book.pick("等等，你是来给我过生日的吗？","Wait, you came for my birthday?"),3]
	if activity.task==10 and day.event>=0:return [Book.pick("快看，节目单背后有人画了咱俩！ ","Look, someone drew us on the program! ")+Book.db.events[day.event][3+lang],1]
	if activity.task==12:return [Book.pick("陪我走一段？我得赶去","Walk with me? I’m late for ")+Book.place(activity.next),6]
	if hero.chapter[index]==2:return [Book.pick("答应我那件事，还算数吗？","Are we still on?")+"  ·  "+Book.place(story[0]),11]
	if hero.gifted[index]==hero.day-1 and hero.lastGift[index]>=0:return [Book.pick("昨天那份礼物……你什么时候偷偷去挑的？","When did you sneak out for yesterday’s gift?")+"  "+Book.word(Book.db.gifts[hero.lastGift[index]]),4]
	for sport in 5:
		if index in Book.db.teams[sport].players and hero.matchDay[sport]>=0 and hero.day-hero.matchDay[sport]<2:
			return [Book.pick("听见看台上那声怪叫了吗？我喊破音了。","That squeak in the stands? I lost my voice.") if hero.results[sport]==1 else Book.pick("一闭眼睛，我还在重打最后一球。","Every time I close my eyes I replay that last point."),9 if hero.results[sport]==1 else 2]
	if hero.talked[index]==hero.day:return [voice[4+lang],1]
	if hero.topics[index]==1 and hero.day%3==1:return [Book.pick("上次你没有打断我。其实那天我正需要有人听。","You let me finish last time. I really needed that."),4]
	if hero.chapter[index]>=4 and hero.day%3==2:return [story[12+lang],9]
	if day.weather in [2,3]:return [Book.pick("往里站点。你半边肩膀都湿了。","Come in closer. Your shoulder is soaked."),6]
	if hero.time>=1220:return [Book.pick("还没睡？我也是，刚才差点把手机砸脸上。","Still up? I almost dropped my phone on my face."),8]
	return [Book.db.people[index][7+lang] if (hero.day+index)%2 else voice[2+lang],index%12]
