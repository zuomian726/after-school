extends RefCounted

const Story=preload("res://game/festivals_story.gd")
const Booth=preload("res://game/festivals_games.gd")
const KIN=[["爸爸","Dad"],["妈妈","Mom"],["妹妹","Sister"]]
const SEASON_COLORS=["ffc788","c9e6fa","bce5c3","ffe581"]
const PIGMENT={"k":Color("462534"),"r":Color("be3549"),"g":Color("ec892a"),"t":Color("207374"),"w":Color("fffaf0")}
const PAGE_SIZE=8

var app
var booth
var hero:Dictionary:
	get:return Book.hero

func setup(owner):
	app=owner

# 旧纪念册继续用 holidays 中的 day * 2 + option。
# 票根只记录可重新翻译的数字与布尔值，以游戏日为键 [选项, 入场分钟, 同伴, 星章]。
static func fresh() -> Dictionary:
	return {"pages":{}}

static func valid(value) -> bool:
	if not value is Dictionary or not value.get("pages") is Dictionary:return false
	if value.pages.size()>5100:return false
	for key in value.pages:
		if not key is String or not key.is_valid_int() or str(int(key))!=key:return false
		if int(key)<0 or int(key)>100000:return false
		var page=value.pages[key]
		if not page is Array or page.size()!=4:return false
		if not page[0] is int or page[0] not in [0,1]:return false
		if not page[1] is int or page[1]<0 or page[1]>=1440:return false
		if not page[2] is int or (page[2] not in range(-1,25) and page[2] not in [85,86,87]):return false
		if not page[3] is bool:return false
	return true

func _pages() -> Dictionary:
	return hero.get("festivals",{}).get("pages",{})

func _used(day:int) -> bool:
	return _pages().has(str(day)) or day*2 in hero.holidays or day*2+1 in hero.holidays

func _choice(day:int) -> int:
	var page=_pages().get(str(day))
	if page:return page[0]
	return int(day*2+1 in hero.holidays)

func _at_site() -> bool:
	return Book.today.event>=0 and Book.area==app.db.events[Book.today.event][2]

# Book 在毕业典礼当天就切到校友。该年 6 月到 8 月仍有专属的毕业季故事。
func _chapter(day:int,date:Dictionary) -> int:
	if date.grade==4 and date.year==Book.calendar(app.db.graduation).year and date.month<9:return 3
	return date.grade

func _label(day:int,date:Dictionary) -> String:
	if date.grade==4 and _chapter(day,date)==3:return app.local("毕业季","Graduation summer")
	return Book.word(app.db.grades[date.grade])

func _name(who:int) -> String:
	if who<0:return app.local("自由参加","On my own")
	return Book.person(who) if who<25 else Book.word(KIN[who-85])

func _days() -> Array:
	var known={}
	for code in hero.holidays:
		if code>=0 and code<=hero.day*2+1:known[floori(code/2.0)]=true
	for key in _pages():
		if int(key)<=hero.day:known[int(key)]=true
	var days=known.keys()
	days.sort()
	days.reverse()
	return days

func _echo(day:int,event:int) -> String:
	for prior in _days():
		if prior>=day:continue
		var then=Book.calendar(prior)
		if then.event!=event:continue
		var page=_pages().get(str(prior))
		var line=str(then.year)
		if page and page[2]>=0:line+=" · "+_name(page[2])
		return line+"   /   "+Book.word(Story.STORIES[event].routes[_choice(prior)][5])
	return ""

func _draw_stamp(mark:Control,event:int):
	var rows=Story.STAMPS[event]
	for y in rows.size():
		for x in rows[y].length():
			var key=rows[y][x]
			if key!=".":mark.draw_rect(Rect2(4*x,4*y,4,4),PIGMENT[key])
	for y in range(1,44,7):mark.draw_rect(Rect2(58,y,2,4),Color("46253488"))

func _heading(stack,day:int,date:Dictionary,with_story:bool=true):
	var event=app.db.events[date.event]
	var banner=PanelContainer.new()
	banner.add_theme_stylebox_override("panel",app.skin(Color(SEASON_COLORS[date.season])))
	stack.add_child(banner)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	banner.add_child(row)
	var mark=Control.new()
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mark.custom_minimum_size=Vector2(60,44)
	mark.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	mark.draw.connect(_draw_stamp.bind(mark,date.event))
	row.add_child(mark)
	var line="%d / %02d / %02d   ·   "%[date.year,date.month,date.num]+Book.word(app.db.seasons[date.season])
	line+="   ·   "+_label(day,date)+"   ·   "+Book.place(event[2])+"   ·   "+Book.word(app.db.skies[date.weather])
	app.text(row,line,20,app.INK,true).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if not with_story:return
	app.text(stack,Book.word(Story.STORIES[date.event].years[_chapter(day,date)]),23,app.INK,true)
	var echo=_echo(day,date.event)
	if echo:app.text(stack,echo,19,app.TEAL,true)

# 每天都可挂到「今天」，包括非活动日。由 Book.calendar 判定浮动的感恩节日期。
func agenda(stack):
	var row=app.flow(stack)
	var today=Book.today
	if today.event>=0:
		var event=app.db.events[today.event]
		if _used(hero.day):
			app.action(row,app.local("回看  ·  ","Recall  ·  ")+event[3+app.lang],_recall.bind(int(hero.day),app.agenda))
		elif _at_site():
			app.action(row,event[3+app.lang]+"   ·   "+Book.place(event[2]),open,true)
		else:
			app.action(row,event[3+app.lang]+"   →   "+Book.place(event[2]),app.change_area.bind(event[2]),true)
	app.action(row,app.local("节日票根","Festival tickets"),album)
	var yesterday=int(hero.day)-1
	var page=_pages().get(str(yesterday))
	if page and yesterday>=0 and Book.calendar(yesterday).event>=0:
		var message=app.local("昨日手记","Yesterday’s note")
		if page[2]>=0:message=app.local("昨日留言  ·  ","Note from ")+_name(page[2])
		app.action(row,message,_recall.bind(yesterday,app.agenda))
	for offset in range(1,367):
		var day=int(hero.day)+offset
		var date=Book.calendar(day)
		if date.event<0:continue
		var event=app.db.events[date.event]
		var line=app.local("下次  ·  %d 天后","Next  ·  in %d days")%offset
		line+="   %02d/%02d   %s   ·   %s"%[date.month,date.num,event[3+app.lang],Book.place(event[2])]
		app.action(row,line,_preview.bind(day))
		break

func _preview(day:int):
	var date=Book.calendar(day)
	var event=app.db.events[date.event]
	var stack=app.panel(app.local("节目预告  /  ","Coming up  /  ")+event[3+app.lang],app.agenda,992,542)
	_heading(stack,day,date)
	for option in 2:
		var route=Story.STORIES[date.event].routes[option]
		var hint=event[5+option*2+app.lang]+"   ·   "+Book.word(Booth.TITLES[route[0]])+"   ·   "+str(route[1])+app.local(" 分钟"," min")
		app.text(stack,hint,20,app.TEAL,true)
	app.text(stack,app.local("当天到达现场后，点左上角的地点和时间参加。两项任选其一。","Visit on the day and tap the location and time at top left. Pick one of the two activities."),19,app.INK,true)
	app.action(app.flow(stack),app.local("查看日历","Calendar"),app.calendar)

# 参加节庆的人会分批到场。以日程中的当前地点和任务为准，不给路人或缺席者增加回忆。
func _guests() -> Array:
	var here=[]
	if Book.area==23:return here
	var schedule=app.world.schedule
	schedule.refresh()
	var walking=hero.get("circle",{}).get("walk",[])
	for i in 25:
		var visit=schedule.current[i]
		var with_me=walking.size()==4 and walking[0]==i and walking[1]>hero.time and walking[2]==Book.area
		if visit.area==Book.area and (visit.task==10 or with_me):here.append(i)
	return here

func _arrival() -> int:
	var time=1440
	var schedule=app.world.schedule
	for i in 25:
		for step in schedule.plans[i]:
			if step[2]==10 and step[1]==Book.area and hero.time<step[0]:time=mini(time,step[0])
	return time

func _family(event:int,option:int) -> int:
	if event==4:return 85+option
	if event==7:return 87 if option==0 else 86
	return -1

func open():
	booth=null
	if not _at_site():
		app.agenda()
		return
	if _used(hero.day):
		_recall(hero.day,app.hud)
		return
	_render(-1)

func _render(guest:int):
	var date=Book.today
	var event=app.db.events[date.event]
	var stack=app.panel(event[3+app.lang]+"   ·   "+Book.clock(hero.time),app.hud,1060,654)
	_heading(stack,hero.day,date)
	var row=app.flow(stack)
	if Book.area==23:
		app.text(row,app.local("今天和家人一起过节。","Celebrating at home with family."),21,app.TEAL)
	else:
		var guests=_guests()
		app.action(row,_name(-1),_render.bind(-1),guest<0)
		for i in guests:app.action(row,_name(i),_render.bind(i),guest==i)
		if not guests:
			var next=_arrival()
			if next<1440:
				app.action(row,app.local("等同学到场  ·  ","Wait for classmates  ·  ")+Book.clock(next),app.confirm_wait.bind(next))
		else:
			app.text(stack,app.local("可选一位在场的朋友，留下共同回忆。","Choose a friend at the festival to share this memory, if you like."),18,app.TEAL,true)
	for option in 2:
		var route=Story.STORIES[date.event].routes[option]
		var who=_family(date.event,option) if Book.area==23 else guest
		var choice=event[5+2*option+app.lang]+"    ·    "+Book.word(Booth.TITLES[route[0]])+"    /    "+str(route[1])+app.local(" 分钟"," min")
		var ticket={"day":int(hero.day),"event":date.event,"time":hero.time,"option":option,"guest":who}
		var button=app.action(stack,choice,_start.bind(ticket),option==0)
		button.disabled=hero.time+route[1]>1439
		var detail=_effect(route,who,option,false)
		if button.disabled:detail=app.local("今晚时间不够了。","Too late to finish tonight.")
		elif date.school and _overlaps_lesson(route[1]):
			detail+="    ·    "+app.local("会占用上课时间","Overlaps class")
		app.text(stack,detail,18,app.RED if button.disabled else app.TEAL,true)
	app.text(stack,app.local("一天选一项。可以跳过小游戏，仍能读到结尾、收下票根。","One choice today. Skip the challenge if you like. You still get the ending and the ticket."),18,app.INK,true)

func _overlaps_lesson(minutes:int) -> bool:
	if not Book.today.school or minutes<=0:return false
	for p in app.School.STARTS.size():
		if hero.time<app.School.ENDS[p] and hero.time+minutes>app.School.STARTS[p]:return true
	return false

func _can_play(t:Dictionary) -> bool:
	if not _at_site() or t.day!=hero.day or t.event!=Book.today.event or t.time!=hero.time:return false
	if _used(t.day) or t.option not in [0,1]:return false
	if t.time+Story.STORIES[t.event].routes[t.option][1]>1439:return false
	var kin=_family(t.event,t.option)
	if kin>=0:return t.guest==kin
	return t.guest==-1 or t.guest in _guests()

func _start(t:Dictionary):
	if not _can_play(t):
		open()
		return
	booth=Booth.new()
	booth.start(app,t,_chapter(hero.day,Book.today))

func _effect(route:Array,who:int,option:int,star:bool) -> String:
	var stat=route[2]
	var gains=[]
	if hero.attributes[stat]<99:gains.append(Book.word(app.db.attributes[stat])+" +1")
	if hero.mood<100:gains.append(app.local("心情","Mood")+" +"+str(mini(8,100-int(hero.mood))))
	if who>=85:gains.append(_name(who)+app.local(" 亲情 +1"," Family +1"))
	elif who>=0:
		gains.append(_name(who)+app.local(" 好感 +1"," Friendship +1"))
		gains.append(app.local("信任 +1","Trust +1") if option else app.local("尊重 +1","Respect +1"))
	if star:gains.append(Book.word(app.db.gifts[3])+" +1")
	if not gains:gains.append(app.local("节日票根","Festival ticket"))
	return "   ·   ".join(gains)

func settle(t:Dictionary,star:bool):
	# 返回、切档和重复点击都不能二次领取，也不能在错过日程后远程结算。
	if not booth or not is_same(t,booth.ticket) or star!=booth.won or not booth._live():return
	if not _can_play(t):
		open()
		return
	var route=Story.STORIES[t.event].routes[t.option]
	var who=t.guest
	var gains=_effect(route,who,t.option,star)
	if not hero.has("festivals"):hero.festivals=fresh()
	hero.festivals.pages[str(t.day)]=[t.option,int(t.time),who,star]
	hero.holidays.append(t.day*2+t.option)
	if hero.attributes[route[2]]<99:hero.attributes[route[2]]+=1
	hero.mood=mini(100,hero.mood+8)
	if star:hero.presents[2]+=1
	if who>=0:
		if who>=85:hero.family[who-85]+=1
		else:
			hero.met[who]=true
			var data=Book.Bonds.stats(who)
			data.holiday=t.day
			data.companions+=1
			if t.event==13:data.prom=1
			Book.Bonds.log_event(who,5,Book.area)
			Book.remember(who,Book.word(Book.Bonds.ACTIVITIES[6 if t.event==13 else 12]))
			hero.hearts[who]+=1
			if t.option:hero.trust[who]+=1
			else:hero.respect[who]+=1
		var note="%d/%02d/%02d  "%[Book.today.year,Book.today.month,Book.today.num]
		note+=app.db.events[t.event][3+app.lang]+"  ·  "+Book.word(route[4])
		Book.remember(who,note)
	Book.advance(route[1])
	app.School.process_time()
	var saved=Book.save()
	Music.fx(1)
	_recall(t.day,app.hud,gains,saved)

func _recall(day:int,back:Callable,gains:String="",saved:bool=true):
	var date=Book.calendar(day)
	if date.event<0 or not _used(day):return
	var option=_choice(day)
	var route=Story.STORIES[date.event].routes[option]
	var page=_pages().get(str(day))
	var event=app.db.events[date.event]
	var stack=app.panel(event[3+app.lang]+"   /   "+Book.word(route[3]),back,1030,637)
	_heading(stack,day,date,page!=null)
	var caption=event[5+option*2+app.lang]
	if page:
		caption+="   ·   "+_name(page[2])+"   ·   "+Book.clock(page[1])+" – "+Book.clock(page[1]+route[1])
		if page[3]:caption+="   ★"
	app.text(stack,caption,21,app.RED,true)
	if page:
		app.text(stack,Book.word(route[4]),23,app.INK,true)
		if hero.day>day:
			_postcard(stack,date.event,option,page[2])
		else:
			app.text(stack,app.local("明天再翻过这张票根，背面会多一行字。","Turn the ticket over tomorrow for a note on the back."),19,app.TEAL,true)
	else:
		app.text(stack,app.local("旧纪念册只记录了当天的选择。","The old yearbook recorded your choice only."),19,app.TEAL,true)
	if gains:app.text(stack,gains,20,app.RED,true)
	if not saved:
		app.text(stack,app.local("自动存档失败。请返回后手动存档。","Autosave failed. Please make a manual save when you return."),20,app.RED,true)
	var row=app.flow(stack)
	app.action(row,app.local("回到小镇","Back to town"),app.hud,true)
	if gains:app.action(row,app.local("翻开票根册","Festival tickets"),album)

func _postcard(stack,event:int,option:int,who:int):
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	stack.add_child(row)
	if who>=0:
		var portrait=app.staff_portrait(12+who-85) if who>=85 else app.Face.portrait(who,1)
		app.photo(row,portrait,Vector2(91,91))
	var side=app.column(row)
	side.add_theme_constant_override("separation",4)
	var author=_name(who) if who>=0 else app.local("我的手记","My journal")
	app.text(side,app.local("隔天  ·  ","The next day  ·  ")+author,18,app.RED,true)
	app.text(side,Book.word(Story.POSTCARDS[event][option]),20,app.TEAL,true)

# 分页回看，不重新结算；旧档只列出确实发生过的选择。
func album(page_index:int=0):
	var days=[]
	var seen={}
	var seasons=[0,0,0,0]
	var stars=0
	for day in _days():
		var date=Book.calendar(day)
		if date.event<0:continue
		days.append(day)
		seen[date.event]=true
		seasons[date.season]+=1
		var page=_pages().get(str(day))
		if page and page[3]:stars+=1
	var stack=app.panel(app.local("节日票根","Festival tickets")+"    %d / %d    ★ %d"%[seen.size(),app.db.events.size(),stars],app.agenda,1012,650)
	var row=app.flow(stack)
	for season in 4:
		var card=PanelContainer.new()
		card.add_theme_stylebox_override("panel",app.skin(Color(SEASON_COLORS[season])))
		row.add_child(card)
		app.text(card,Book.word(app.db.seasons[season])+"   × "+str(seasons[season]),19)
	if not days:
		app.text(stack,app.local("第一次参加节日后，票根会夹在这里。","Your first festival ticket will go here."),22,app.TEAL,true)
		app.action(app.flow(stack),app.local("查看日历","Calendar"),app.calendar)
		return
	if page_index>0:app.action(row,app.local("较新","Newer"),album.bind(page_index-1))
	if (page_index+1)*PAGE_SIZE<days.size():app.action(row,app.local("更早","Older"),album.bind(page_index+1))
	for day in days.slice(page_index*PAGE_SIZE,(page_index+1)*PAGE_SIZE):
		var date=Book.calendar(day)
		var page=_pages().get(str(day))
		var route=Story.STORIES[date.event].routes[_choice(day)]
		var caption="%d / %02d / %02d    ·    "%[date.year,date.month,date.num]+app.db.events[date.event][3+app.lang]
		if page:
			caption+="    /    "+Book.word(route[3])
			if page[2]>=0:caption+="   ·   "+_name(page[2])
			if page[3]:caption+="    ★"
		app.action(stack,caption,_recall.bind(day,album.bind(page_index)))
