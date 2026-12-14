extends RefCounted

const Film = preload("res://game/year_film.gd")
const YearsStory = preload("res://game/years_story.gd")
const Data = preload("res://game/together_data.gd")
const Lines = preload("res://game/together_lines.gd")
const Projects = preload("res://game/build_projects.gd")
const STORIES = Data.TITLES
const SITES = Projects.TITLES
const AREAS = Projects.AREAS
const NOTES = [
	["最后一下，球落地的声音比哨子响。我在页边画了十个小圈。","The last bounce was louder than the whistle. I drew ten circles in the margin."],
	["我试着画下湖面。铅笔才划到一半，水里的云就换了形状。","I tried to sketch the lake. Halfway across the page the clouds in the water changed shape."],
	["节目单折过两次。摊开的时候，仿佛还能听见幕布滑过吊轨的声音。","Two folds in the program. Unfold it and you can almost hear the curtain slide along its rail."]
]
const BUILD_NOTES = [
	["旧地板上那道磨痕还在。以后会有新的球鞋从这里跑过去。","That scuff is still on the boards. New sneakers will run over it."],
	["从楼下看不见这里的绿。得亲自爬完最后一段楼梯。","You have to climb the last flight to see all this green."],
	["窗框把湖水裁成了一幅会动的画。","The window frames a moving picture of the lake."],
	["下课铃一响，走廊就挤满了人。今天有人停下来看周报。","The bell fills the hall. Today someone stops to read the school paper."],
	["街角有了可以停一停的地方。把它圈进回家的地图里。","A new stop on the corner. I circled it on my route home."],
	["地上的白线晒得发亮。下一场球，天黑前还来得及。","The lines gleam in the sun. Time for one more game before dark."],
	["我站在最后一排试了一下。舞台上的每一步都听得见。","From the very back row I could hear every step on stage."],
	["公园的风把这一页翻了过去。我又把它翻了回来。","The breeze in the park turned this page. I turned it back."]
]

# Entries live only for this view. Undated totals stay separate from calendar dates.
static func _page(day:int, kind:String, title:String, text:String, area:int, scene:String="photo") -> Dictionary:
	return {"day":day,"kind":kind,"title":title,"text":text,"area":area,"scene":scene,
		"who":-1,"sport":0,"project":-1,"choice":0,"shared":false,"note":""}

static func _story(day:int, index:int, phase:int, choice:int, late:bool) -> Dictionary:
	var item := _page(day,"story",Book.word(STORIES[index]),Book.word(NOTES[index]),
		Data.area(index),["court","lake","stage"][index])
	item.shared=true
	item.project=index
	item.choice=choice
	if phase in [1,2,4]:
		var line:Array
		if phase==4:
			line=Lines.LINES[index][4] if choice==4 else Lines.ENDS[index][choice-1]
		else:
			line=Lines.LINES[index][phase-1]
		item.text=Book.person(line[0])+"   ·   "+line[2+Book.locale]
		item.who=line[0]
	match phase:
		1:
			item.note=Book.pick("第一次留意","First glimpse")
		2:
			item.note=Book.pick("听到了内情","The story behind it")
		3:
			item.kind="coop"
			item.note=Book.pick("一起完成   ·   %d / 3","Teamwork   ·   %d / 3") % choice
		4:
			item.note=Book.pick("那天我缺席了","The day I missed") if choice==4 else Book.word(Lines.CHOICES[index][choice-1])
	if late:
		item.note+="   ·   "+Book.word(Lines.LATE[index])
	return item

static func _building(day:int, index:int, choice:int, built:bool) -> Dictionary:
	var item := _page(day,"site",Book.word(SITES[index]),Book.word(BUILD_NOTES[index]),AREAS[index])
	item.project=index
	item.shared=true
	item.choice=choice
	item.note=Book.pick("落成","Completed")
	if choice and Projects.PLANS.has(index):
		item.note+="   ·   "+Book.word(Projects.PLANS[index][choice-1])
	elif choice:
		item.note+="   ·   "+Book.word(Projects.USES[index])
	if not built:
		item.note=Book.pick("施工中","In progress")
		item.text=Book.pick("给完工那天的照片，留一块空白。","I left room for a photograph of opening day.")
	return item

static func _shared(rows:Array, data:Dictionary):
	var stories:Array=data.get("stories",[])
	var endings:Dictionary={}
	var sessions:Dictionary={}
	var sites:Dictionary={}
	for r in data.get("album",[]):
		if not r is Array or r.size()!=4: continue
		var id:int=r[2]
		if r[1]==1 and id in range(8) and r[3] in [1,2]:
			rows.append(_building(r[0],id,r[3],true))
			sites[id]=true
		elif id in range(3) and r[1] in [0,2]:
			var late:bool=id<stories.size() and stories[id].get("late",false)
			if r[1]==0 and r[3] in [1,2,3,4]:
				rows.append(_story(r[0],id,4,r[3],late and r[3]!=4))
				endings[id]=r[3]
			elif r[1]==2 and r[3] in [0,1,2,3]:
				rows.append(_story(r[0],id,3,r[3],late and endings.get(id)==4))
				sessions[id]=true
	# Older saves may only retain a stage or a finished site. Never assign a made-up date.
	for i in mini(stories.size(),3):
		var s:Dictionary=stories[i]
		var stage:int=s.get("stage",0)
		if stage==4 and s.get("outcome",0) in [1,2,3,4]:
			if endings.get(i)!=s.outcome:
				rows.append(_story(-1,i,4,s.outcome,s.get("late",false)))
		elif stage in [1,2,3] and not sessions.has(i) and not endings.has(i):
			rows.append(_story(-1,i,stage,s.get("score",0),s.get("late",false)))
	var trained:Array=data.get("trained",[])
	for i in mini(6,trained.size()):
		if trained[i]<0: continue
		var skill:=_page(trained[i],"practice",Book.word(Lines.SKILLS[i]),Book.pick("这一天的练习，给了我再试一次的底气。","This day of practice gave me the nerve to try again."),17)
		skill.note=Book.pick("当前能力 %d","Current level %d")%data.skills[i]
		rows.append(skill)
	var progress:Array=data.get("sites",[])
	for i in mini(8,progress.size()):
		if progress[i] in [1,2] and not sites.has(i):
			rows.append(_building(-1,i,0,progress[i]==2))

static func _friends(rows:Array, app, hero:Dictionary):
	var done:Array=hero.get("field",{}).get("done",[])
	for who in mini(25,done.size()):
		if done[who]<0: continue
		var task:Array=app.INVITES[who]
		var item:=_page(done[who],"invite",Book.person(who)+"   ·   "+Book.word(app.CARDS[task[1]]),task[4+Book.locale],task[0])
		item.note=Book.pick("放学邀约","After-school invitation")
		item.who=who
		rows.append(item)
	var missed:Dictionary={}
	for r in hero.get("circle",{}).get("log",[]):
		if r.size()!=4 or r[1] not in range(25) or r[2] not in [0,1,2,3,4,5,10,11,12]: continue
		var who:int=r[1]
		var kind:String={3:"miss",4:"repair",10:"repair"}.get(r[2],"friend")
		var item:=_page(r[0],kind,Book.person(who),Book.word(Book.Bonds.LOG[r[2]]),r[3])
		item.who=who
		item.note=item.text
		match r[2]:
			0:item.text=Book.pick("约好了在%s见面。我把地点写在手背上。","We made plans to meet at %s. I wrote it on my hand.")%Book.place(r[3])
			1:item.text=Book.pick("还好，抬起头就看见了你。","I looked up and there you were.")
			2:item.text=Book.pick("说好换个日子。原来的日期上留了一道浅浅的铅笔线。","We agreed to reschedule. A faint pencil line crosses the old date.")
			3:
				item.text=Book.pick("那天我没去。写在日历上的约定，直到翻页也没有打勾。","I didn’t make it. The box on my calendar was still empty when I turned the page.")
				missed[who]=r[0]
			4:
				item.text=Book.pick("终于把那天没说出口的话说完了。","At last we finished the conversation we’d left hanging.")
				if missed.has(who):
					item.text=Book.pick("还记得 %s 那次失约。今天，我们终于把话说开了。","I remember missing our plans on %s. Today we finally talked it through.")%_date(missed[who])
					missed.erase(who)
			5:item.text=Book.pick("在%s一起待过的那段时间，我想单独留一页。","I kept a page just for the time we spent together at %s.")%Book.place(r[3])
			10:item.text=Book.pick("重新做朋友。再打招呼的时候，不用先在心里练习了。","Friends again. I don’t have to rehearse saying hello anymore.")
			11:item.text=Book.pick("那天交换的小东西，刚好能夹进书页。","The keepsakes we traded fit between these pages.")
			12:item.text=Book.pick("我们谈起了毕业以后。那时候，今天还很远。","We talked about life after graduation. Today seemed so far away.")
		rows.append(item)

static func _sports(rows:Array, hero:Dictionary):
	var dated:=false
	for sport in 5:
		var day:int=hero.matchDay[sport]
		var result:int=hero.results[sport]
		var level:int=hero.skills[sport]
		var played:=day>=0 and result in [1,2]
		if level<=0 and not played: continue
		var item:=_page(day if played else -1,"sport",Book.word(Book.db.clubs[sport]),"",Book.db.venues[sport],"court")
		item.sport=sport
		item.note=Book.pick("专项能力 %d","Skill %d")%level
		item.text=Book.pick("练习时反复做过的动作，合上眼也想得起来。","Eyes closed, I can still remember the moves I practiced.")
		if played:
			dated=true
			item.note+=Book.pick("   ·   最近一场","   ·   Last game")
			item.text=Book.pick("我们赢了。记得最清楚的，是终场那一刻看台上的声音。","We won. What I remember best is the sound of the stands at the final whistle.") if result==1 else Book.pick("这场没赢。回去的路上，我还在想最后一次机会。","We didn’t win. I replayed that last chance all the way home.")
		rows.append(item)
	if not dated and hero.matches>0:
		rows.append(_page(-1,"sport",Book.pick("比赛记分册","Scorebook"),Book.pick("参赛 %d 场，其中 %d 场获胜。","Games played %d   ·   Wins %d")%[hero.matches,hero.wins],17))

static func pages(app) -> Array:
	var hero:Dictionary=Book.hero
	var rows:Array=[]
	_shared(rows,hero.get("together",{}))
	_friends(rows,app,hero)
	_sports(rows,hero)
	var written:Array=hero.get("years",{}).get("pages",[])
	for i in mini(written.size(),YearsStory.PAGES.size()):
		var scene:Array=YearsStory.PAGES[i]
		var decision:Array=scene[5+written[i][2]]
		var item:=_page(written[i][0],"school",Book.word(scene[3]),Book.word(decision[1]),17)
		item.note=Book.word(decision[0])
		rows.append(item)
	for code in hero.get("holidays",[]):
		var day:=floori(code/2.0)
		var event:int=Book.calendar(day).event
		if event<0: continue
		var entry:Array=Book.db.events[event]
		rows.append(_page(day,"festival",entry[3+Book.locale],entry[5+2*(code%2)+Book.locale],entry[2]))
	if hero.signatures.has(true):
		var signed_names:=PackedStringArray()
		for i in 25:
			if hero.signatures[i]: signed_names.append(Book.person(i))
		var names:="  ·  ".join(signed_names.slice(0,5))
		if signed_names.size()>5:names+="  …"
		var page:=_page(-1,"friend",Book.pick("写在扉页的名字","Names on the flyleaf"),names,17)
		page.who=hero.signatures.find(true)
		page.note=Book.pick("纪念册签名 %d","Signatures %d")%signed_names.size()
		rows.append(page)
	for i in rows.size(): rows[i].order=i
	rows.sort_custom(func(a,b): return a.order<b.order if a.day==b.day else a.day<b.day)
	return rows

static func _date(day:int) -> String:
	if day<0: return Book.pick("未标日期","Undated")
	var d:=Book.calendar(day)
	return "%04d / %02d / %02d"%[d.year,d.month,d.num]

static func _key(button:Button, code:Key):
	var event:=InputEventKey.new()
	event.keycode=code
	button.shortcut=Shortcut.new()
	button.shortcut.events=[event]
	button.custom_minimum_size=Vector2(135,55)

static func open(app, back:Callable, at:int=-1, shared_only:bool=false):
	var all:=pages(app)
	var shared:=all.filter(func(p):return p.shared)
	var rows:=shared if shared_only and shared else all
	var index:=clampi(at if at>=0 else rows.size()-1,0,maxi(0,rows.size()-1))
	var heading:=Book.pick("共同纪念册","Our album")
	if rows: heading+="     %02d / %02d"%[index+1,rows.size()]
	var stack:VBoxContainer=app.panel(heading,back if back.is_valid() else Callable(app,"yearbook"),1180,646)
	stack.name="SharedAlbum"
	Music.cue(&"page")
	if not rows:
		var blank:=Film.new()
		stack.add_child(blank)
		blank.picture(app,{"scene":"gate","who":-1,"area":17},Vector2(0,300))
		app.text(stack,Book.pick("第一页还空着。去赴一次放学邀约，或和同学一起做点什么吧。","The first page is blank. Meet a friend after school or join a project."),23,app.TEAL,true)
		return
	var p:Dictionary=rows[index]
	var spread:=HBoxContainer.new()
	spread.add_theme_constant_override("separation",28)
	stack.add_child(spread)
	var image:=Film.new()
	spread.add_child(image)
	image.picture(app,p,Vector2(612,320))
	var side:VBoxContainer=app.column(spread)
	side.add_theme_constant_override("separation",11)
	app.text(side,_date(p.day)+"    ·    "+Book.place(p.area),19,app.TEAL,true)
	app.text(side,p.title,28,app.RED,true)
	if p.note: app.text(side,p.note,19,app.TEAL,true)
	app.text(side,p.text,22,app.INK,true)
	if p.shared and p.kind!="site" and p.project==0 and Book.hero.skills[0]>0:
		app.text(side,Book.pick("球场手记   ·   篮球专项 %d","Court notes   ·   Basketball skill %d")%Book.hero.skills[0],18,app.TEAL,true)
	var row=app.flow(stack)
	var prev:Button=app.action(row,Book.pick("上一页","Previous"),open.bind(app,back,index-1,shared_only))
	_key(prev,KEY_LEFT)
	prev.disabled=index==0
	var next:Button=app.action(row,Book.pick("下一页","Next"),open.bind(app,back,index+1,shared_only),index<rows.size()-1)
	_key(next,KEY_RIGHT)
	next.disabled=index==rows.size()-1
	if rows.size()>2:
		app.action(row,Book.pick("第一页","First"),open.bind(app,back,0,shared_only)).disabled=index==0
		app.action(row,Book.pick("最新一页","Latest"),open.bind(app,back,-1,shared_only)).disabled=index==rows.size()-1
	if shared and shared.size()!=all.size():
		app.action(row,Book.pick("全部经历","All memories") if shared_only else Book.pick("共同故事与建设","Stories & projects"),open.bind(app,back,-1,not shared_only))
	if Book.hero.future in [0,1,2]:
		app.action(row,Book.pick("重放毕业短片","Replay graduation"),play.bind(app,open.bind(app,back,index,shared_only)),true)

# Prefer one scene from each story, then real moments from different parts of school life.
static func montage(rows:Array) -> Array:
	var chosen:Array=[]
	for i in 3:
		for j in range(rows.size()-1,-1,-1):
			if rows[j].kind in ["story","coop"] and rows[j].project==i:
				chosen.append(rows[j])
				break
	for group in [["site"],["sport"],["invite"],["miss"],["repair"],["friend"],["school","festival","practice"]]:
		if chosen.size()>=8: break
		for j in range(rows.size()-1,-1,-1):
			if rows[j].kind in group:
				chosen.append(rows[j])
				break
	chosen.sort_custom(func(a,b): return a.order<b.order if a.day==b.day else a.day<b.day)
	return chosen

static func play(app, back:Callable):
	var shots:=montage(pages(app))
	if shots.is_empty():
		back.call()
		return
	shots.push_front(_page(-1,"opening",Book.pick("那张旧车票","The old bus ticket"),Book.pick("那张旧车票，又从书页里滑了出来。翻到背面，还有地方写下一站。","The old bus ticket slipped out of the book. There’s room on the back for one more stop."),17,"ticket"))
	var closing:=_page(-1,"closing",Book.pick("最后一次放学","The last bell"),Book.pick("把车票夹回去。推开门，听见有人在楼下喊我的名字。","I tuck the ticket away. Through the door, someone downstairs calls my name."),17,"gate")
	if Book.hero.future in [0,1,2]: closing.note=Book.word(Book.db.pathways[Book.hero.future])
	shots.append(closing)
	var film:=Film.new()
	film.play(app,shots,back)
