extends RefCounted

# Each envelope has a fixed author and two reply threads. Store only dates and branch IDs.
const LETTERS=[
	[0,["压在课本底下","Under your books"],
	["铁盒还在老地方吗？我留了两张空白车票。第一张填今天，第二张你想填哪天？","Is the tin still there? I saved two blank tickets. Today goes on the first. What date goes on the other?"],
	["下一次下雪","The next snow"],["毕业那天","Graduation day"],
	["我用白蜡笔写好了。要把车票对着窗户，才看得见雪花。","I used white crayon. Hold the ticket up to a window to see the snowflakes."],
	["第二张我没撕。等我们回学校，它还是一张回程票。","I left the second ticket whole. It’ll be our return ticket when we come back."]],
	[16,["轮子的声音","The wheels"],
	["放学后，滑板经过走廊的每一道砖缝都会响。你觉得那声音像什么？","Every floor tile clicks under my board after school. What does that sound like to you?"],
	["一小段鼓点","A drum fill"],["一列小火车","A little train"],
	["我数了数，正好八拍。下一次我把最后一拍留给你。","I counted eight beats exactly. Next time you get the last beat."],
	["我在板底画了两扇小窗，靠窗的位置留给你。","I painted two carriage windows on the deck. You’ve got the window seat."]],
	[21,["一张光斑","A spot of light"],
	["冬天的窗子上有一块橘色的光。想在日落之前拍下来，你说该把谁放在里面？","There’s an orange patch of winter light on the window. Who should be in the picture before the sun goes?"],
	["值日生的影子","The hall monitor’s shadow"],["两只手套","Two mittens"],
	["照片晒出来了。影子拎着一把扫帚，看上去像要去旅行。","The print is ready. With a broom over its shoulder the shadow looks ready for a trip."],
	["两只手套没配成一双。来领的人反而凑成了朋友。","The mittens didn’t match. The two kids who claimed them became friends."]],
	[3,["第二年的地图","A second-year map"],
	["我给新生画了一张地图，最后还空了一格。除了食堂，还有什么值得画上去？","My map for the new class has one blank square left. Besides the diner, what belongs on it?"],
	["图书馆的窗边","The library window"],["躲雨的车站","The sheltered stop"],
	["我画了一本打开的书。新生问我，是不是从这里能走到别的世界。","I drew an open book. Someone asked if it was a door to another world."],
	["多亏你。雨一落下来，屋檐下就多了好几双干鞋。","Good call. When it rained there were a few extra pairs of dry shoes under that roof."]],
	[19,["走廊的录音","Hallway recording"],
	["第三年啦。想把走廊里的声音留在一卷磁带上。开头收什么好？","Our third year. I’m making a tape of hallway sounds. What goes first?"],
	["柜门的咔哒声","A locker click"],["课间的脚步","Footsteps at break"],
	["我录了好多次，最喜欢那次咔哒之后，你没忍住笑了。","I did a dozen takes. My favorite is the click with your laugh just after it."],
	["脚步乱成一团，最后却同时停在门口。那一秒可真安静。","A hundred footsteps, all stopping at one door. What a second of silence."]],
	[5,["最后一排座位","The back row"],
	["最后一个学年，我把座位表折成了纸飞机。它的第一趟飞行，往哪儿？","Our last year. I folded the seating chart into a plane. Where should it fly first?"],
	["飞向操场","The field"],["飞往讲台","The teacher’s desk"],
	["风把它送回窗台，正好停在你名字那一格。","A gust brought it back to the sill. It landed on your name."],
	["老师给它盖了个章，说这是她收过最轻的一份作业。","The teacher stamped it. Lightest assignment she ever collected."]],
	[0,["毕业留钥匙","Keep the key"],
	["我把17号柜的备用钥匙装进了信封。假如有一天回来看它，你会带什么？","I slipped the spare key to 17 into this envelope. What would you bring back here?"],
	["一张新照片","A new photograph"],["从前的点心","Our old snack"],
	["那我就带一个空相框。留一点地方，给还没拍到的那一天。","Then I’ll bring an empty frame. Let’s leave some room for a day we haven’t photographed yet."],
	["我问过烘焙店了，曲奇还是原来的配方。连边边都一样脆。","I asked the bakery. Same cookie recipe. Even the edges are just as crisp."]],
	[24,["给校友的明信片","An alumni postcard"],
	["离校一个月了。有人提议把校友通讯的末页留给我们，叫什么好？","A month out of school. We get the last page of the alumni newsletter. What should we call it?"],
	["铃声以后","After the Bell"],["第十七格","Box Seventeen"],
	["栏目印出来了。小标题下面我画了一枚会响的小铃铛。","It’s in print. I drew a tiny ringing bell under the byline."],
	["我把栏目排成十七个方格。第一格留给你。","I set it in seventeen squares. The first is yours."]],
	[6,["来自看台","From the stands"],
	["那场比赛结束以后，大家在看台上留了一条彩带。我们拿它做点什么吧？","After the game someone left a ribbon in the stands. What could we make with it?"],
	["一枚书签","A bookmark"],["系上钥匙","A key loop"],
	["织带夹在赛程表里。一翻开，耳边就又响起加油声。","The ribbon marks our fixture list. When I open it I can hear the cheering again."],
	["我打了个不会松的结。钥匙碰到柜门的声音也轻多了。","I tied a firm knot. Even the key tapping the locker is quieter."]]
]

var app
var d:
	get:return app.decor
var letters:Array:
	get:return app.hero.interiors.mail

func available(i:int) -> bool:
	if letters[i][0]>=0:return true
	match i:
		0:return true
		1:return app.hero.day>=7
		2:return app.hero.day>=85
		3,4,5,6:return Book.today.grade>=i-2
		7:return app.hero.day>=app.db.graduation+30
		_:return app.hero.matches>0

func _arrived(m:Array) -> bool:
	return m[2]>=0 and app.hero.day>=m[2]+2

func _new(i:int) -> bool:
	var m=letters[i]
	return available(i) and (m[0]<0 or _arrived(m) and m[3]<0)

func unread() -> int:
	var number=0
	for i in letters.size():
		if _new(i):number+=1
	return number

func replies() -> int:
	var number=0
	for m in letters:
		if m[2]>=0:number+=1
	return number

func _status(i:int) -> String:
	var m=letters[i]
	if m[0]<0:return app.local("新信","New")
	if m[1]<0:return app.local("待回信","Reply")
	if _arrived(m):return app.local("新回音","New reply") if m[3]<0 else app.local("已珍藏","Filed")
	return app.local("回音预计","Due")+"  "+d.date(m[2]+2)

func inbox():
	if not d.accessible():return
	var body=app.panel(app.local("柜门里的信","Locker mail")+"    /    "+app.local("未读 %d","Unread %d")%unread(),d.cabinet.home,981,606)
	app.text(body,app.local("写下的回复会留下记录。两天后回柜子看回信，毕业后也能在卧室收信。","Your replies stay here. Check back in two days for a response. Alumni can also read mail at home."),20,app.TEAL,true)
	for fresh in [true,false]:
		for i in range(letters.size()-1,-1,-1):
			if not available(i) or _new(i)!=fresh:continue
			var line=d.row(body)
			app.text(line,Book.person(LETTERS[i][0]),21,app.RED).custom_minimum_size.x=145
			app.text(line,Book.word(LETTERS[i][1]),21,app.INK,true)
			app.action(line,_status(i),read_letter.bind(i),fresh)
	if Book.today.grade<4:app.text(body,app.local("新学年和比赛结束后，别忘了再来看看。","Check here after playing a match and at the start of a new school year."),18,app.TEAL,true)

func read_letter(i:int):
	if not d.accessible() or not available(i):return
	var entry=LETTERS[i]
	var m=letters[i]
	var author=entry[0]
	var fresh=_new(i)
	if m[0]<0:m[0]=int(app.hero.day)
	if _arrived(m) and m[3]<0:
		m[3]=int(app.hero.day)
		Book.remember(author,app.local("柜门里的回信","Locker reply")+" · "+Book.word(entry[5+m[1]]))
	if fresh and not d.finish(0):return
	var body=app.panel(Book.person(author)+"   /   "+Book.word(entry[1]),inbox,980,615)
	var letter=d.card(body)
	app.text(letter,app.local("拆信","Opened")+"    "+d.date(m[0]),18,app.TEAL)
	app.text(letter,Book.word(entry[2]),23,app.INK,true)
	if m[1]<0:
		app.text(body,app.local("回一张小纸条 · 5 分钟","Write back · 5 min"),20,app.RED)
		var row=app.flow(body)
		for answer in 2:
			app.action(row,Book.word(entry[3+answer]),_reply.bind(i,answer)).disabled=app.hero.time+5>1439
	else:
		app.text(body,d.date(m[2])+"    /    "+app.hero.name+"    “"+Book.word(entry[3+m[1]])+"”",21,app.RED,true)
		if _arrived(m):
			var result=d.card(body,Color("cfe2c4"))
			app.text(result,d.date(m[2]+2)+"   ·   "+Book.person(author),18,app.TEAL)
			app.text(result,Book.word(entry[5+m[1]]),22,app.INK,true)
		else:app.text(body,_status(i),19,app.TEAL)
	app.action(app.flow(body),app.local("联系","Contact")+"  "+Book.person(author),app.chat.bind(author,"",-1,true))

func _reply(i:int,answer:int):
	if not d.accessible() or not available(i) or answer not in [0,1] or app.hero.time+5>1439:return
	var m=letters[i]
	if m[0]<0 or m[1]>=0:return
	m[1]=answer
	m[2]=int(app.hero.day)
	var entry=LETTERS[i]
	var author=entry[0]
	app.hero.trust[author]+=1
	Book.remember(author,d.date(m[2])+"  "+Book.word(entry[1])+"  ·  "+Book.word(entry[3+answer]))
	if d.finish(5):read_letter(i)
