extends RefCounted

const Data=preload("res://game/together_data.gd")
const Lines=preload("res://game/together_lines.gd")
const Art=preload("res://game/together_art.gd")
const Sites=preload("res://game/together_sites.gd")
const GAMES=["tenth_ball","cabin_repair","empty_stage"]
const TINT=["ffe2b1","d6eedc","fbd4ce"]
const ACTIONS=[["看一眼","Look"],["听内情","Listen"],["一起做","Team up"],["做决定","Decide"]]
const FOCUS=[[1,4],[0,2],[3,4]]
var art=Art.new()
var sites=Sites.new()
var game
var app
var h:Dictionary:
	get:return Book.hero
var t:Dictionary:
	get:return Book.hero.together

func setup(owner):
	app=owner
	sites.setup(owner)

func gain(skill:int,amount:int=1):
	Data.learn(skill,amount)

func built(i:int,choice:int):
	for e in t.album:
		if e[1]==1 and e[2]==i:return
	t.album.append([h.day,1,i,choice])
	gain([1,2,2,3,4,1,3,0][i])

func _stamp(day:int) -> String:
	var c=Book.calendar(day)
	return "%d/%d "%[c.month,c.num]+Book.word(app.School.WEEKDAYS[day%7])

func _time(i:int) -> String:
	var s=t.stories[i]
	if s.outcome in [1,2,3]:return Book.word(Lines.CHOICES[i][s.outcome-1])
	if s.outcome==4:return Book.pick("散场了 · 后续可参加","Over · follow-up open")
	var next=t.start+Data.DAYS[i][s.stage]
	var when=Book.pick("今天","Today") if h.day>=next and h.time<Data.CLOSE else _stamp(maxi(next,h.day+int(h.time>=Data.CLOSE)))
	return when+" 15:00 – 18:30"

func _line(stack,value:String,size:int=20,tone:Color=Color("462534")):
	return app.text(stack,value,size,tone,true)

func agenda(stack:Node):
	var row=app.flow(stack)
	var listed=false
	for i in 3:
		var s=t.stories[i]
		if s.stage>=4:continue
		var j=Data.DAYS[i].find(h.day-t.start)
		if j<0:continue
		listed=true
		var title=Book.word(Data.TITLES[i])+"  ·  "+Book.word(Data.JOBS[i][j])
		if j==3:title+="  18:30"
		app.action(row,title,open_story.bind(i),j==3)
	if not listed:app.action(row,Book.pick("看看结伴计划","See group plans"),hub)

func _timeline(box,i:int):
	var s=t.stories[i]
	var board=app.town.row(box,10)
	for k in 4:
		var day=t.start+Data.DAYS[i][k]
		var past=h.day>day or day==h.day and h.time>=Data.CLOSE
		var active=Data.phase(i,h.day,h.time)==k+1
		var tile=app.town.card(board,Color("ffda84" if active else "ddedd7" if past else "fff8e8"))
		tile.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.add_theme_constant_override("separation",1)
		_line(tile,_stamp(day),17,app.RED)
		_line(tile,Book.word(Data.JOBS[i][k]),17,app.INK)
	if s.stage<4:
		var place=Book.place(Data.area(i))
		if i==1 and Data.indoor(i):place+=Book.pick(" · 今天在屋里碰面"," · Meet inside today")
		var tip=Book.pick("每天下午 3 点起，按图上的日期推进。","Starts at 3 PM on the dates above.")
		if h.day==t.start+Data.DAYS[i][3]:tip=Book.pick("今天 18:30 散场。没赶上也可以参加后续。","Ends today at 18:30. A follow-up will be available.")
		_line(box,place+"    /    "+tip,18,app.TEAL)

# Use the same meetup windows as open_story. A missed final has a separate
# follow-up, never a second showing of the expired event.
func _hub_pick() -> Dictionary:
	var pick={}
	var best=INF
	for i in 3:
		var s=t.stories[i]
		if s.outcome in [1,2,3] or not Book.opened(Data.area(i)):continue
		var follow=s.outcome==4
		var practice=not s.late if follow else s.stage==2
		var minutes=45 if practice else 15 if not follow and s.stage<2 else 0
		var deadline=t.start+Data.DAYS[i][3]
		var day=int(h.day) if follow else maxi(h.day,t.start+Data.DAYS[i][s.stage])
		var area=Data.area(i)
		var here=_present(area,Data.indoor(i))
		var trip=0 if here else 2 if Book.area==area else app.town.travel_minutes(Book.area,area)
		var start=maxi(Data.OPEN,int(h.time)+trip)
		if day==h.day:
			var busy=_busy(i)>=0 or h.get("school",{}).get("pending",-1)>=0
			for who in Data.GROUPS[i]:
				if app.Bonds.meeting_today(who) and start>=app.Bonds.START:busy=true
			if busy or start>=Data.CLOSE or start+minutes>Data.CLOSE or (practice and t.spent==h.day):
				day+=1
		if day>deadline:follow=true
		# Earlier playable day first, then the closest deadline. Open-ended
		# follow-ups yield to the stories that can still be missed.
		var rank=(day-h.day)*1000+(100 if follow else (deadline-day)*10)-s.stage-int(here)
		if rank>=best:continue
		best=rank
		pick={"id":i,"day":day,"follow":follow,"here":here,"trip":trip,
			"live":day==h.day and h.time>=Data.OPEN}
	return pick

func _hub_button(parent:Control,label:String,callback:Callable,icon:String="",primary=false) -> Button:
	var button=app.action(parent,label,callback,primary)
	button.focus_mode=Control.FOCUS_ALL
	button.add_theme_constant_override("h_separation",10)
	button.add_theme_font_size_override("font_size",23 if primary else 19)
	if icon:
		button.icon=app.ui_icons.texture(icon,2)
		button.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	return button

func _hub_still(parent:Control,i:int):
	var shot=preload("res://game/year_film.gd").new()
	parent.add_child(shot)
	shot.picture(app,{"scene":["court","lake","stage"][i],"choice":t.stories[i].outcome,"sport":0},Vector2(658,392))
	shot.name="StoryStill"
	# Portraits share the film's lower border without hiding the action.
	var cast=Data.GROUPS[i]
	for n in cast.size():
		var frame=PanelContainer.new()
		var rim=app.skin(Color(TINT[i]),Color("fff3ce"))
		rim.set_content_margin_all(3)
		frame.add_theme_stylebox_override("panel",rim)
		frame.position=Vector2(642-(cast.size()-n)*104,270)
		frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
		shot.add_child(frame)
		var face=app.photo(frame,app.Face.portrait(cast[n],1),Vector2(90,90))
		face.accessibility_name=Book.person(cast[n])
		face.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _hub_fact(parent:Control,icon:String,text:String):
	var row=app.town.row(parent,12)
	app.photo(row,app.ui_icons.texture(icon,2),Vector2(28,28))
	_line(row,text,22,app.TEAL)

func _hub_feature(parent:Control,pick:Dictionary):
	var archive=pick.is_empty()
	var i=0 if archive else pick.id
	_hub_still(parent,i)
	var side=app.column(parent)
	side.alignment=BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation",14)
	var title=Book.pick("共同纪念册","Our yearbook")
	var action=app.years.shared_album.bind(hub)
	var caption=Book.pick("翻开纪念册","Open yearbook")
	if archive:
		_line(side,Book.word(Lines.THEMES[Book.today.grade]),19,app.TEAL)
		_line(side,title,35,app.INK)
	else:
		var s=t.stories[i]
		var date=Book.calendar(pick.day)
		var when=Book.pick("正在进行","Happening now") if pick.live else Book.pick("今天","Today") if pick.day==h.day else Book.pick("明天","Tomorrow") if pick.day==h.day+1 else Book.word(app.School.WEEKDAYS[pick.day%7])
		var job=Book.word(Lines.LATE[i]) if pick.follow else Book.word(Data.JOBS[i][s.stage])
		if pick.follow and s.late:job=Book.word(ACTIONS[3])
		_line(side,when+"    %d/%d"%[date.month,date.num],21,app.RED)
		_line(side,Book.word(Data.TITLES[i]),34,app.INK)
		_line(side,job,22)
		var inside=Data.indoor(i) if pick.day==h.day else (i!=1 or date.weather in [2,3,5])
		var place=Book.place(Data.area(i))
		if i==2:place=Book.pick("枫木高中 · 礼堂","Maplewood High · Auditorium")
		elif i==1:place+=Book.pick(" · 木屋内"," · Inside") if inside else Book.pick(" · 湖边"," · Lakeside")
		_hub_fact(side,"map",place)
		_hub_fact(side,"bell",Book.clock(Data.OPEN)+" – "+Book.clock(Data.CLOSE))
		action=open_story.bind(i)
		caption=Book.pick("查看约定","View plan")
		if pick.live:
			if pick.here:caption=Book.word(ACTIONS[3]) if s.stage==3 or s.late else Book.pick("加入大家","Join in")
			else:
				caption=Book.pick("现在出发   ·   %d 分钟","Go now   ·   %d min")%pick.trip
				action=_travel.bind(Data.area(i),inside,open_story.bind(i))
	var main=_hub_button(side,caption,action,"",true)
	main.name="HubPrimary"
	main.custom_minimum_size.y=68

func hub():
	Data.sync()
	var pick=_hub_pick()
	var title=Book.pick("放学后","After school")
	var stack=app.panel(title,app.hud,1192,658)
	stack.name="AfterSchool"
	stack.add_theme_constant_override("separation",22)
	var header=stack.get_parent().get_parent().get_child(0)
	header.add_theme_constant_override("separation",14)
	var when=app.text(header,"%d/%d    %s"%[Book.today.month,Book.today.num,Book.clock(h.time)],20,app.TEAL)
	header.move_child(when,1)
	var quiz=_hub_button(header,Book.pick("特别问答","Challenge"),app.quiz.open.bind(hub),"star")
	header.move_child(quiz,2)
	_hub_feature(app.town.row(stack,30),pick)
	var row=app.town.row(stack,14)
	for i in 3:
		if i==pick.get("id",-1):continue
		var other=_hub_button(row,Book.word(Data.TITLES[i]),open_story.bind(i))
		other.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		other.custom_minimum_size.y=88
		other.icon=app.Face.portrait(Data.GROUPS[i][0],1)
		other.expand_icon=true
		other.add_theme_constant_override("icon_max_width",56)
		if pick.is_empty():other.add_theme_font_size_override("font_size",16)
	_hub_button(row,Book.pick("共同建设","Projects"),_hub_projects,"home")
	_hub_button(row,Book.pick("更多","More"),_hub_more,"bag")

func _hub_projects():
	var stack=app.panel(Book.pick("建设与能力","Projects & skills"),hub,1090,600)
	sites.list_projects(stack)
	_line(stack,Book.pick("我的能力","My skills"),23,app.RED)
	var grid=GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	stack.add_child(grid)
	for i in 6:
		var tile=app.town.card(grid,Color(TINT[i%3]))
		tile.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var line=app.town.row(tile)
		_line(line,Book.word(Lines.SKILLS[i]),20)
		app.text(line,str(t.skills[i]),22,app.TEAL)

func _hub_more():
	var stack=app.panel(Book.pick("更多安排","More plans"),hub,912,470)
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",16)
	grid.add_theme_constant_override("v_separation",16)
	stack.add_child(grid)
	for entry in [
		["people","今天的邀约","Invites",app.after_school],
		["calendar","日程与快进","Calendar",app.years.open],
		["coin","小镇兼职","Jobs",app.town.jobs.board.bind(hub)],
		["tasks","成长目标","Goals",app.goals.open.bind(hub)],
		["photo","共同纪念册","Our yearbook",app.years.shared_album.bind(hub)],
		["home","建设与能力","Projects & skills",_hub_projects]]:
		var item=_hub_button(grid,entry[1+Book.locale],entry[3],entry[0])
		item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		item.custom_minimum_size.y=82

func _present(area:int,inside:bool) -> bool:
	return Book.area==area and Book.inside==inside and h.classroom<0

func _travel(area:int,inside:bool,back:Callable):
	app.wayfinder.go(area,-1 if inside else -2,-1,back)

func _route(parent,area:int,inside:bool,back:Callable):
	var gate=Book.milestones[Book.tier(area)]
	if not Book.opened(area):
		_line(parent,Book.pick("第 %d 天起，走访 %d 处后开放。","From day %d after visiting %d places.")%gate,20,app.RED)
		app.action(parent,Book.pick("查看地图","Map"),app.town_map)
		return
	var label=Book.pick("前往 ","Go to ")+Book.place(area)+(Book.pick(" · 室内"," · Inside") if inside else Book.pick(" · 户外"," · Outside"))
	app.action(parent,label,_travel.bind(area,inside,back),true)

func site(i:int):
	if i not in range(8):return
	if i in [2,6] and t.sites[i]!=2:
		open_story(1 if i==2 else 2)
		return
	if _present(Art.AREA[i],Art.INSIDE[i]):
		sites.open(i)
		return
	var box=app.panel(Art.title(i),hub,760,382)
	var line=app.town.row(box)
	app.town.site(line,Art.AREA[i])
	_line(line,Book.place(Art.AREA[i])+"\n"+Book.word(Sites.P.USES[i]),22,app.TEAL)
	_route(box,Art.AREA[i],Art.INSIDE[i],site.bind(i))

func class_lead(i:int,back:Callable):
	var s=t.stories[i]
	if not s.lead:
		s.lead=true
		gain(5)
		Book.remember(Data.GROUPS[i][1],Book.word(Lines.LESSON[i]))
		Book.save()
	var box=app.panel(Book.word(Data.TITLES[i]),back,830,405)
	var row=app.town.row(box)
	app.photo(row,app.Face.portrait(Data.GROUPS[i][1],7),Vector2(150,150))
	_line(row,Book.word(Lines.LESSON[i]),22)
	app.action(box,Book.pick("看放学后的约定","See plans after class"),open_story.bind(i))

func _bonus(i:int) -> int:
	var total=int(t.stories[i].lead)+int(t.stories[(i+2)%3].outcome in [1,2,3])
	for skill in FOCUS[i]:total+=int(t.skills[skill]>=2)
	return mini(2,total+int(t.skills[5]>=4))

func _window(i:int) -> bool:
	return _present(Data.area(i),Data.indoor(i)) and h.time>=Data.OPEN and h.time<Data.CLOSE and h.school.pending<0

func _busy(i:int) -> int:
	for who in Data.GROUPS[i]:
		if app.Bonds.waiting_for(who) or app.Bonds.walking(who) or h.house.visitors==[who,h.day]:return who
	return -1

func _gather(i:int):
	if not _window(i) or _busy(i)>=0:return
	t.stories[i].called=h.day
	app.world.schedule.refresh()
	app.world.load_area()
	Book.save()
	open_story(i)

func _can(i:int,step:int) -> bool:
	var s=t.stories[i]
	if not _window(i) or _busy(i)>=0:return false
	if s.outcome==4:return step==5
	return s.stage==step and step in range(4) and Data.phase(i,h.day,h.time)>step

func _meet(i:int,step:int):
	if step not in [0,1] or not _can(i,step):return
	var s=t.stories[i]
	s.stage+=1
	for who in Data.GROUPS[i]:
		h.met[who]=true
		if step==1:h.trust[who]+=1
		Book.remember(who,Book.word(Data.TITLES[i])+" · "+Book.word(Lines.CUES[i][step]))
	if i>0 and step==1:t.sites[Data.PROJECT[i]]=1
	gain([0,4][step])
	if app.town.finish(15):open_story(i)

func _tell(repair:bool):
	var s=t.stories[0]
	if not _window(0) or s.healed or s.leaked!=repair or s.stage<2:return
	if repair:
		s.healed=true
		h.trust[5]+=1
		Book.Feelings.change(5,-1,9,Book.Feelings.REPAIR)
		gain(4)
	else:
		s.leaked=true
		Book.Feelings.change(5,-1,-20,Book.Feelings.SECRET)
		h.trust[5]=maxi(0,h.trust[5]-2)
		h.respect[1]+=1
		h.rival[5]+=1
	Book.remember(5,Book.pick("把和解信交到了我手里。","Handed me an apology.") if repair else Book.pick("把我的战术本给别人看。","Shared my notebook without asking."))
	if app.town.finish(20):open_story(0)

func _wait(i:int):
	if h.time>=Data.OPEN:return
	if app.town.finish(Data.OPEN-h.time):open_story(i)

func _talk(box,entry:Array):
	var row=app.town.row(box)
	app.photo(row,app.Face.portrait(entry[0],entry[1]),Vector2(165,165))
	var side=app.column(row)
	_line(side,Book.person(entry[0]),23,app.RED)
	_line(side,entry[2+Book.locale],22)

func open_story(i:int):
	if i not in range(3):return
	Data.sync()
	var s=t.stories[i]
	var late=s.outcome==4
	var ended=s.outcome in [1,2,3]
	var stage=5 if late and s.late else s.stage
	var box=app.panel(Book.word(Data.TITLES[i])+"    /    "+_time(i),hub,1020,651)
	var where=Data.area(i)
	var inside=Data.indoor(i)
	_timeline(box,i)
	var feedback=app.town.card(box,Color(TINT[i]))
	var lines=Lines.LINES[i]
	var reveal=stage
	if not ended and not late:reveal=mini(stage,maxi(0,Data.phase(i,h.day,h.time)-1))
	_talk(feedback,Lines.ENDS[i][s.outcome-1] if ended else lines[reveal])
	if s.lead:_line(box,Book.word(Lines.LESSON[i]),18,app.TEAL)
	if s.leaked:
		_line(box,Book.pick("梅森把你的信压在战术本里。","Mason keeps your letter in his notebook.") if s.healed else Book.pick("梅森把椅子挪远了一点。「上次我只给你一个人看了。」","Mason edges away. “I only showed you.”"),19,app.RED)
	if s.played:
		var line=Book.pick("最好成绩  %d / 3","Best  %d / 3")%s.score
		if s.score==0:line+=Book.pick("  ·  没配合好。可以重试，也能带着失误往下走。","  ·  You missed a cue. Retry or live with it.")
		_line(box,line,19,app.TEAL)
	if late and not s.late:
		_line(box,Book.pick("上次的结局已经留在相册里。","The first ending stays in the album.")+"  "+lines[5][2+Book.locale],19)
	if ended:
		if i>0:app.action(box,Art.title(Data.PROJECT[i]),site.bind(Data.PROJECT[i]),true)
		else:
			if not _present(18,true):
				_route(box,18,true,open_story.bind(0))
				return
			app.action(box,Book.pick("去球馆训练","Practice at the gym"),app.play.bind(0,0),true).disabled=h.energy<10
		if not s.leaked or s.healed:return
	if not _present(where,inside):
		_route(box,where,inside,open_story.bind(i))
		return
	if h.time<Data.OPEN:
		_line(box,Book.pick("15:00 开始。等到放学会错过没上的课。","Starts at 15:00. Waiting will skip unattended classes."),19,app.RED)
		app.action(box,Book.pick("等到 15:00","Wait until 15:00"),_wait.bind(i))
		app.action(box,Book.pick("先去上课","Go to class"),app.classes)
		return
	if h.time>=Data.CLOSE:
		_line(box,Book.pick("今天散场了。明天 15:00 再来。","Everyone left. Come back tomorrow at 15:00."),21,app.TEAL)
		return
	var busy=_busy(i)
	if busy>=0:
		_line(box,Book.person(busy)+Book.pick("已经跟你约好了别的事，先去赴约吧。"," already has other plans with you."),20,app.RED)
		app.action(box,Book.pick("查看今天","See today"),app.agenda)
		return
	if not ended and (late or Data.phase(i,h.day,h.time)>s.stage or s.stage==3) and not Data.gathering(Data.GROUPS[i][0],h.time):
		app.action(box,Book.pick("发条消息，叫上大家","Text everyone to meet here"),_gather.bind(i),true)
		return
	if s.leaked and not s.healed:app.action(box,Book.pick("把战术本还给梅森，认真道歉","Return the notebook and apologize"),_tell.bind(true))
	if ended:return
	if i==0 and stage==2 and not s.leaked:
		app.action(box,Book.pick("把梅森的战术偷偷拿给伊森看","Secretly show Ethan the play"),_tell.bind(false))
	if late:
		if not s.late:_offer(box,i,5)
		else:_choices(box,i,5)
	elif _can(i,stage):
		if stage<=1:app.action(box,Book.word(Lines.CUES[i][stage])+"    15 min",_meet.bind(i,stage),true)
		elif stage==2:_offer(box,i,stage)
		else:_choices(box,i,3)
	else:
		_line(box,Book.pick("下一次碰面  ","Next meetup  ")+_time(i)+"   ·   "+Book.word(Data.JOBS[i][stage]),21,app.TEAL)
		if stage==3:_offer(box,i,3)
		app.action(box,Book.pick("看看同学们在忙什么","What else is happening?"),hub)

func _choices(box,i:int,step:int):
	var s=t.stories[i]
	var row=app.flow(box)
	for k in 3:
		var selected=k==(0 if s.intent==1 else 2 if i==0 else 1)
		app.action(row,Book.word(Lines.CHOICES[i][k]),_finish.bind(i,step,k+1),selected)
	if not s.late and h.time+45<Data.CLOSE:_offer(box,i,step)

func _offer(box,i:int,step:int):
	if t.spent==h.day:
		_line(box,Book.pick("今天的合练已经结束，明天可以再参加。","You've practiced today. Come back tomorrow."),19,app.TEAL)
		return
	var title=Book.word(Lines.LATE[i]) if step==5 else Book.word(Lines.CUES[i][2])
	if step==3:title=Book.pick("再练一次","Try again")
	app.action(box,title+"  ·  45 min  "+Book.pick("助力","Assist")+" +%d"%_bonus(i),_start.bind(i,step),step!=3)

func _start(i:int,step:int):
	if t.spent==h.day or not _window(i) or _busy(i)>=0:return
	if step==3:
		if t.stories[i].stage!=3:return
	elif not _can(i,step):return
	game=load("res://game/"+GAMES[i]+".gd").new()
	game.start(app,_score.bind(i,step),open_story.bind(i),_bonus(i))

func _score(points:int,intent:int,i:int,step:int):
	if t.spent==h.day or not _window(i):return
	var s=t.stories[i]
	if step==5 and s.outcome!=4 or step!=5 and s.stage!=step:return
	t.spent=h.day
	s.played=true
	s.intent=clampi(intent,1,2)
	s.score=maxi(s.score,clampi(points,0,3))
	if step==5:s.late=true
	else:s.stage=3
	gain(FOCUS[i][0])
	gain(FOCUS[i][1])
	for who in Data.GROUPS[i]:
		h.met[who]=true
		h.bond[who]+=1
		Book.Feelings.spent(who,5,Book.Feelings.TEAM)
		for mate in Data.GROUPS[i]:Book.Feelings.change(who,mate,3+points,Book.Feelings.TEAM)
		Book.remember(who,Book.word(Data.TITLES[i])+Book.pick(" · 一起合练"," · Practiced together"))
	t.album.append([h.day,2,i,clampi(points,0,3)])
	if app.town.finish(45):open_story(i)

func _finish(i:int,step:int,choice:int):
	if step not in [3,5] or not _can(i,step) or choice not in [1,2,3]:return
	var s=t.stories[i]
	if not s.played or step==5 and not s.late:return
	s.stage=4
	s.outcome=choice
	t.album.append([h.day,0,i,choice])
	if i>0:
		t.sites[Data.PROJECT[i]]=2
		built(Data.PROJECT[i],mini(choice,2))
	else:
		if choice==3:
			h.rival[1]+=3
			Book.Feelings.change(1,-1,-15,Book.Feelings.ARGUE)
		else:h.respect[1 if choice==1 else 5]+=2
		if choice==2 and (not s.leaked or s.healed):h.trust[5]+=2
	for who in Data.GROUPS[i]:
		h.met[who]=true
		if who!=5 or not s.leaked or s.healed:h.respect[who]+=1+s.score
		Book.remember(who,Book.word(Data.TITLES[i])+" · "+Book.word(Lines.CHOICES[i][choice-1]))
	Music.chime(1)
	if app.town.finish(20):open_story(i)

func encore():
	if t.sites[6]!=2 or not _present(17,true):return
	if h.time>=1394:
		app.info(Art.title(6),Book.pick("今晚太晚了，明天再来录吧。","Too late tonight. Come back tomorrow."),site.bind(6))
		return
	game=load("res://game/empty_stage.gd").new()
	game.start(app,_encore_score,site.bind(6),_bonus(2))

func _encore_score(points:int,_intent:int):
	if t.encore!=h.day:
		t.encore=h.day
		gain(3)
		h.mood=mini(100,h.mood+points)
	if app.town.finish(45):site(6)
