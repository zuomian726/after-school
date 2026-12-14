extends RefCounted

const School=preload("res://game/school.gd")
const Transfer=preload("res://game/transfer.gd")
const Cards=preload("res://game/club_board_cards.gd")
const COST=8
const MINUTES=40
const LIMIT=3
# 海报底色、队服条纹与球面亮色 / 暗色。球标以 16 像素为一格，整倍数显示。
const COLORS=[
	["a6333c","ffbd61","ff903d","d75223"],
	["604397","ffc967","ffd44e","e99a2b"],
	["175e82","77dce3","fffdf1","a5c2cd"],
	["763548","ffa472","c86b38","893d2c"],
	["166654","cbec78","daed51","8abd35"]
]
const BALLS=[
	[
		".....######.....","...##oo#ooo##...","..#owoo#oooo##..",".#o#woo#ooo#oo#.",
		".#oo#oo#oo#oo+#.","#ooo#oo#oo#ooo+#","#oooo#o#o#oooo+#","################",
		"#oooo#o#o#oooo+#","#oooo#o#o#ooo++#","#ooo#oo#oo#oo++#",".#oo#oo#oo#o++#.",
		".#o#ooo#oo+#++#.","..#ooo+#++++##..","...##++#+++##...",".....######....."
	],
	[
		".....######.....","...##wwwwbb##...","..#owwbbbbbbo#..",".#oowbbbwwwboo#.",
		".#oowbwwwwwwwo#.","#boowwwooooowoo#","#bboowoooooowoo#","#wbbooooooowwoo#",
		"#wwbbbooowwwboo#","#owwbbwwwwbbboo#","#ooowwwbbbbboo+#",".#ooowbbbbwoo+#.",
		".#booowwwwwo++#.","..#bbooowoo++#..","...##bbwww+##...",".....######....."
	],
	[
		".....######.....","...##oo##oo##...","..###oo##oo###..",".####o+oo+o####.",
		".#oo##oooo##oo#.","#ooooo####ooooo#","#oooo######oooo#","#oooo######ooo+#",
		"#ooo+######+oo+#","#oo+oo####oo+o+#","#o#oooo++oooo#+#",".####oo++oo####.",
		".####oo++oo####.","..##+o####++##..","...##+####+##...",".....######....."
	],
	[
		"..........#####.",".......###oooow#",".....##oowwoooo#","....#ooooowwooo#",
		"...#oowowwowooo#","..#oooowowowwo+#","..#oowowwoooow+#",".#oooowowooo++#.",
		".#oowowwooo+++#.","#oooowowoo+++#..","#wwoowooo++++#..","#owwoooo++++#...",
		"#oowwoo++++#....","#ooow++++##.....","#+++w+###.......",".#####.........."
	],
	[
		".....######.....","...##oooooo##...","..#owwooooooo#..",".#ooowwooooooo#.",
		".#oooowwoooooo#.","#ooooowwooooooo#","#ooooowwoooooo+#","#oooowwooooooo+#",
		"#ooowwoooowwwww#","#wwwwoooowwoo++#","#ooooooowwoo+++#",".#oooooowwo+++#.",
		".#ooooooww++++#.","..#ooo+++ww++#..","...##+++++w##...",".....######....."
	]
]
var _balls={}
var _owner:WeakRef
var app:
	get:return _owner.get_ref()
var hero:Dictionary:
	get:return Book.hero

func setup(owner):
	_owner=weakref(owner)

# 每队独立保存新社员与合练场次。邀请只占一个名额，体验完成前不算入队。
static func fresh() -> Dictionary:
	return {"members":[[],[],[],[],[]],"rounds":[0,0,0,0,0],"invite":[],"last":-1}

static func _student(who) -> bool:
	if not who is int or who<0 or who>=85 or not School.is_student(who):return false
	for team in Book.db.teams:
		if who in team.players:return false
	return true

static func valid(v) -> bool:
	if not v is Dictionary or v.size()!=4:return false
	if not v.get("last") is int or v.last< -1 or v.last>100000:return false
	for key in ["members","rounds"]:
		if not v.get(key) is Array or v[key].size()!=5:return false
	var seen=[]
	var total=0
	for sport in 5:
		var ids=v.members[sport]
		var count=v.rounds[sport]
		if not ids is Array or ids.size()>LIMIT:return false
		if not count is int or count<ids.size() or count>100001:return false
		total+=count
		for who in ids:
			if not _student(who) or who in seen:return false
			seen.append(who)
	if (total==0)!=(v.last==-1) or total>v.last+1:return false
	if not v.get("invite") is Array or v.invite.size() not in [0,2]:return false
	if v.invite:
		var sport=v.invite[0]
		var who=v.invite[1]
		if not sport is int or sport not in range(5) or v.members[sport].size()>=LIMIT:return false
		if not _student(who) or who in seen:return false
	return true

static func state() -> Dictionary:
	if not Book.hero.has("club_board"):Book.hero.club_board=fresh()
	return Book.hero.club_board

static func roster(sport:int) -> Array:
	return Book.db.teams[sport].players+state().members[sport]

# 按课程名称查当前课表，沿用学校的同科日限、学期上限、考试更新与毕业判断。
static func course_id(subject:String) -> int:
	for i in School.COURSES.size():
		if subject in School.COURSES[i]:return i
	return -1

static func credit(subject:String,clean:bool) -> int:
	var course=course_id(subject)
	if course<0 or Book.today.grade>=4:return 0
	var gain=School.credit(course,clean)
	if gain>0:Book.hero.study+=1
	return gain

static func teamwork(who:int,amount:int):
	if who<25:
		Book.hero.met[who]=true
		Book.hero.bond[who]+=1
	Book.Feelings.spent(who,amount,Book.Feelings.TEAM)

func eligible(sport:int,who:int) -> bool:
	if sport not in range(5) or hero.club!=sport or Book.today.grade>=4:return false
	if not _student(who) or not Transfer.seen(who):return false
	if Book.Feelings.points(who)<0 or Book.Feelings.points(-1,who)<0:return false
	if state().members[sport].size()>=LIMIT:return false
	for ids in state().members:
		if who in ids:return false
	return true

func _save() -> bool:
	if Book.save():return true
	app.info(Book.pick("存档未写入","Save failed"),Book.pick("进度保留在游戏中，请手动存档。","Progress is in memory. Please save manually."),app.hud)
	return false

func enroll(sport:int):
	if Book.area!=17 or sport not in range(5) or Book.today.grade>=4 or hero.club==sport:return
	hero.club=sport
	state().invite=[]
	if _save():open()

func invite(sport:int,who:int):
	if Book.area!=17 or not eligible(sport,who):return
	if state().invite and state().invite[0]==sport:return
	state().invite=[sport,who]
	if _save():open()

func cancel(sport:int):
	if hero.club!=sport or not state().invite or state().invite[0]!=sport:return
	state().invite=[]
	if _save():open()

func _label(parent,line:String,color:Color):
	app.text(parent,line,21,color,true)

func _button(parent,line:String,callback:Callable,primary=false):
	var button=app.action(parent,line,callback,primary)
	button.custom_minimum_size=Vector2(126,56)
	return button

func _club(sport:int) -> String:
	return Book.word(Book.db.clubs[sport])

func _ball(sport:int) -> Texture2D:
	if _balls.has(sport):return _balls[sport]
	var palette={"#":Color("37263c"),"w":Color("fffef3"),"b":Color("2964ae"),
		"o":Color(COLORS[sport][2]),"+":Color(COLORS[sport][3])}
	var image=Image.create(18,18,false,Image.FORMAT_RGBA8)
	# 球标留一圈浅色贴纸边，压在队员照片上也能看清轮廓。
	for y in 16:
		for x in 16:
			var pixel=BALLS[sport][y][x]
			if pixel==".":continue
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var p=Vector2i(x+1,y+1)+d
				if image.get_pixelv(p).a==0:image.set_pixelv(p,palette.w)
			image.set_pixel(x+1,y+1,palette[pixel])
	_balls[sport]=ImageTexture.create_from_image(image)
	return _balls[sport]

func _poster_row(box:Control,member:bool):
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	box.add_child(row)
	var small=member and Book.today.grade<4
	var title_height=42 if small else 76
	var height=166 if small else 474
	var faces=load("res://art/portraits.png")
	for i in 5:
		var team=Book.db.teams[i]
		var who=team.players[0]
		var portrait=Book.atlas(faces,who%5,floori(who/5.0),5,5,2)
		var selected=i==hero.club
		var label=("★ " if selected else "")+_club(i)
		var place=Book.place(Book.db.venues[i])
		if Book.locale==1:place+=[" Gym"," Gym"," Field"," Field"," Court"][i]
		var time=Book.pick("%s 起","From %s")%Book.clock(School.ENDS[-1]) if Book.today.school else Book.pick("全天开放","All day")
		if i>=2 and Book.today.weather in [3,5]:time=Book.pick("天气延期","Postponed")
		if Book.today.grade>=4:time=Book.pick("校友杯","Alumni Cup")
		var button=_button(row,label,_details.bind(i),true)
		button.name="ClubPoster%d"%i
		button.accessibility_name=" · ".join([label,Book.person(who),place,time])
		button.custom_minimum_size=Vector2(182,height)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		button.add_theme_font_size_override("font_size",21 if small else 27)
		var tone=Color(COLORS[i][0])
		for mode in ["normal","hover","pressed"]:
			var color=tone.lightened(.10) if mode=="hover" else tone.darkened(.16) if mode=="pressed" else tone
			var skin=app.skin(color,Color("e69731") if selected or mode=="hover" else app.INK)
			skin.set_content_margin_all(4)
			skin.content_margin_bottom=height-title_height+4
			skin.shadow_offset.y=1 if mode=="pressed" else 4
			button.add_theme_stylebox_override(mode,skin)
		button.add_theme_color_override("font_pressed_color",app.PAPER)
		# 标题、点击和读屏仍由同一枚按钮处理，照片与文字不拦截触摸。
		button.draw.connect(_draw_poster.bind(button,i,portrait,_ball(i),Book.person(who),place,time,small))

func _caption(button:Button,value:String,area:Rect2,pt:int,color:Color):
	var font=button.get_theme_default_font()
	while pt>16 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>area.size.x:pt-=1
	var baseline=area.get_center().y+(font.get_ascent(pt)-font.get_descent(pt))*.5
	button.draw_string(font,Vector2(area.position.x,roundf(baseline)),value,HORIZONTAL_ALIGNMENT_CENTER,area.size.x,pt,color)

func _stripes(button:Button,y:int,length:int,accent:Color):
	for side in 2:
		for j in 2:
			var span=length-7*j
			var x=button.size.x-4-span if side else 4
			button.draw_rect(Rect2(x,y+j*9,span,5),accent)

func _draw_poster(button:Button,i:int,portrait:Texture2D,ball:Texture2D,who:String,place:String,time:String,small:bool):
	var w=button.size.x
	var mid=roundf(w*.5)
	var accent=Color(COLORS[i][1])
	var paper=Color("fff7df")
	var ink=Color("402539")
	var shift=2 if button.is_pressed() else 0
	if small:
		_stripes(button,66,31,accent)
		button.draw_rect(Rect2(mid-53,41,66,66),accent)
		button.draw_texture_rect(portrait,Rect2(mid-50,44,60,60),false)
		button.draw_texture_rect(ball,Rect2(mid+3,54+shift,54,54),false)
		_caption(button,place,Rect2(5,108,w-10,25),19,paper)
		_caption(button,time,Rect2(5,133,w-10,25),18,accent)
		return
	var frame=Rect2(mid-83,77,166,166)
	button.draw_rect(frame.grow(7),ink)
	button.draw_rect(frame.grow(4),accent)
	button.draw_texture_rect(portrait,frame,false)
	# 照片左上角的斜胶带和右下角的队徽。
	button.draw_line(Vector2(frame.position.x-10,97),Vector2(frame.position.x+24,65),Color("ffe6acdd"),13)
	button.draw_texture_rect(ball,Rect2(w-87,212+shift,72,72),false)
	_caption(button,who,Rect2(12,251,w-95,41),21,paper)
	button.draw_rect(Rect2(3,298,w-6,109),paper)
	button.draw_rect(Rect2(3,298,w-6,4),accent)
	button.draw_rect(Rect2(3,403,w-6,4),accent)
	for x in range(17,int(w)-17,10):
		button.draw_rect(Rect2(x,351,5,2),Color("d6b48e"))
	button.draw_texture_rect(app.ui_icons.texture("map"),Rect2(16,313,28,28),false)
	button.draw_texture_rect(app.ui_icons.texture("bell"),Rect2(16,363,28,28),false)
	_caption(button,place,Rect2(51,304,w-65,46),21,ink)
	_caption(button,time,Rect2(51,354,w-65,46),20,ink)
	_stripes(button,432,24,accent)
	_caption(button,Book.pick("查看社团","View club"),Rect2(32,409+shift,w-64,60),21,paper)

func _guest(sport:int) -> int:
	var slot=state().invite
	return slot[1] if slot and slot[0]==sport else -1

func _partner(sport:int) -> int:
	var guest=_guest(sport)
	if guest>=0:return guest
	var newcomers=state().members[sport]
	if newcomers:return newcomers[-1]
	return Book.db.teams[sport].players[state().rounds[sport]%3]

func _blocked(sport:int) -> String:
	if hero.club!=sport or Book.today.grade>=4:return Book.pick("限在校社员。","Current student members only.")
	if state().last>=hero.day:return Book.pick("今天已完成，明天再来合练。","Done today. Come back tomorrow for pairs practice.")
	if _guest(sport)>=0 and not eligible(sport,_guest(sport)):
		return Book.pick("搭档暂时不愿参加，可以撤回邀请。","Your guest is unavailable. You can cancel the invitation.")
	if Book.today.school and hero.time<School.ENDS[-1]:
		return Book.pick("放学后 %s 开始。","Starts after the bell at %s.")%Book.clock(School.ENDS[-1])
	if hero.time+MINUTES>1439:return Book.pick("今天太晚了，明天再来。","Too late today. Try tomorrow.")
	if hero.energy<COST:return Book.pick("体力不足，先休息一下。","Rest first. You need more energy.")
	if hero.get("school",{}).get("pending",-1)>=0:return Book.pick("先去见老师。","See your teacher first.")
	if sport>=2 and Book.today.weather in [3,5]:return Book.pick("天气不佳，户外合练延期。","Outdoor practice postponed for weather.")
	return ""

func open():
	var sport=hero.club
	var box=app.panel(Book.pick("走廊公告栏  ·  运动社团","Hall board  ·  Sports clubs"),app.activities,1116,656)
	_poster_row(box,sport in range(5))
	if Book.today.grade>=4:
		_label(box,Book.pick("招新已结束。回场馆参加校友杯吧。","Recruitment has closed. Visit the venue for the Alumni Cup."),app.INK)
		return
	if sport not in range(5):
		_label(box,Book.pick("点海报认识队员。在校内报名后，去场馆参加活动。","Tap a poster to meet the team. Sign up at school, then walk to the venue."),app.TEAL)
		return
	var names=PackedStringArray()
	for who in roster(sport):names.append(Book.person(who))
	_label(box,_club(sport)+"  ·  "+" / ".join(names),app.TEAL)
	var guest=_guest(sport)
	var partner=_partner(sport)
	var row=HBoxContainer.new()
	box.add_child(row)
	app.photo(row,app.Face.portrait(partner,1),Vector2(130,136))
	var side=app.column(row)
	var title=Book.pick("招新体验","Tryout") if guest>=0 else Book.pick("双人合练","Pairs practice")
	_label(side,title+"  ·  "+Book.person(partner)+"  ·  "+Book.place(Book.db.venues[sport]),app.RED)
	if guest>=0:
		_label(side,Book.pick("给我留个位置！一起完成体验，我就把名字写上队员表。","Save me a spot! Once we finish the tryout, I’ll sign the team sheet."),app.INK)
	elif partner in state().members[sport]:
		_label(side,Book.pick("上次是你带我入队，今天换我出题。还记得那张战术图吗？","You got me on the team. My turn to quiz you! Remember our play sheet?"),app.INK)
	else:
		_label(side,Book.pick("来跟我拆解一场球吧。也可以先在学校邀请一位新搭档。","Break down a play with me, or invite a new partner at school first."),app.INK)
	var course=course_id(Cards.SUBJECTS[sport])
	var subject=Book.word(School.COURSES[course]) if course>=0 else ""
	_label(box,Book.pick("第 %d 场  ·  %d 分钟  ·  体力 −%d  ·  %s 加分机会  ·  双向好感","Session %d  ·  %d min  ·  −%d energy  ·  %s credit  ·  Mutual affinity")%[state().rounds[sport]+1,MINUTES,COST,subject],app.TEAL)
	var reason=_blocked(sport)
	if reason:_label(box,reason,app.RED)
	var actions=app.flow(box)
	if Book.area!=Book.db.venues[sport]:
		_button(actions,Book.pick("前往场馆","Go to venue"),app.change_area.bind(Book.db.venues[sport]),true)
	else:
		_button(actions,Book.pick("开始活动","Start session"),_challenge.bind(sport),true).disabled=not reason.is_empty()
		if guest<0 and not reason:
			_button(actions,Book.pick("另选搭档","Choose partner"),_choose.bind(sport))
	if guest>=0:
		_button(actions,Book.pick("撤回邀请","Cancel invite"),cancel.bind(sport))
	elif Book.area==17 and state().members[sport].size()<LIMIT:
		_button(actions,Book.pick("邀请新社员","Invite a student"),_candidates.bind(sport),true)
	elif Book.area!=17:
		_button(actions,Book.pick("回校招新","Recruit at school"),app.change_area.bind(17))

func _details(sport:int):
	var team=Book.db.teams[sport]
	var box=app.panel(_club(sport)+"  ·  "+Book.word(team.coach),open,982,486)
	_label(box,Book.word(team.hint),app.TEAL)
	var line=app.flow(box)
	for who in roster(sport):
		var col=app.column(line)
		app.photo(col,app.Face.portrait(who,1),Vector2(108,112))
		app.text(col,Book.person(who),19)
	if sport==hero.club:
		_button(box,Book.pick("查看本社活动","View our events"),open,true)
	elif Book.today.grade<4:
		if Book.area==17:
			if hero.club>=0:_label(box,Book.pick("转社将撤回未完成的邀请，已入队的同学会留下。","Switching cancels your invitation. Recruits stay on their teams."),app.RED)
			_button(box,Book.pick("确认转社","Confirm switch") if hero.club>=0 else Book.pick("报名入社","Join club"),enroll.bind(sport),true)
		else:_button(box,Book.pick("去学校报名","Sign up at school"),app.change_area.bind(17))

func _candidates(sport:int):
	var box=app.panel(_club(sport)+Book.pick("  ·  招新","  ·  Recruitment"),open,1040,622)
	_label(box,Book.pick("限已认识、双方好感不为负且未入队的学生。每队可招 %d 人，完成体验后正式入队。","Invite students you know with nonnegative affinity both ways and no team. Up to %d recruits per club. Membership starts after the tryout.")%LIMIT,app.TEAL)
	var line=app.flow(box)
	for who in 85:
		if eligible(sport,who):_button(line,Book.person(who),invite.bind(sport,who))
	if not line.get_child_count():_label(box,Book.pick("暂时没人符合条件。去走廊和同学聊聊吧。","No eligible guests yet. Meet some students in the hall."),app.RED)

func _choose(sport:int):
	var box=app.panel(Book.pick("选一位社员合练","Choose a teammate"),open,990,440)
	var line=app.flow(box)
	for who in roster(sport):
		var col=app.column(line)
		app.photo(col,app.Face.portrait(who,1),Vector2(112,118))
		_button(col,Book.person(who),_challenge.bind(sport,who),who in state().members[sport])

func _card(sport:int) -> Array:
	return Cards.SETS[sport][state().rounds[sport]%2]

func _challenge(sport:int,who:int=-1):
	if _blocked(sport) or Book.area!=Book.db.venues[sport]:return
	var card=_card(sport)
	if who<0:who=_partner(sport)
	var box=app.panel(_club(sport)+"  ·  "+Book.person(who),open,988,510)
	_label(box,Book.word(card[0]),app.INK)
	_label(box,Book.pick("点选结算。答对 +2，订正 +1。与课堂挑战共用同科每日一次、学期 10 分上限。","Tap to finish. Correct +2, review +1. Shared with class games, once per subject daily, up to 10 per term."),app.TEAL)
	for i in 3:
		_button(box,Book.word(card[i+1]),finish.bind(sport,who,hero.day,i))

func finish(sport:int,who:int,day:int,answer:int):
	if sport not in range(5) or day!=hero.day or answer not in range(3):return
	if _blocked(sport) or Book.area!=Book.db.venues[sport]:return
	var guest=_guest(sport)
	if guest>=0 and who!=guest:return
	if guest<0 and who not in roster(sport):return
	var card=_card(sport)
	var clean=answer==card[4]
	var joining=guest>=0
	var data=state()
	data.last=day
	data.rounds[sport]+=1
	if joining:
		data.members[sport].append(who)
		data.invite=[]
	hero.energy-=COST
	hero.skills[sport]+=1
	Book.Together.daily(1)
	var before=[Book.Feelings.points(who),Book.Feelings.points(-1,who)]
	teamwork(who,8 if clean else 6)
	var note=Book.pick("体验后正式入队","Joined after tryout") if joining else Book.pick("一起完成双人合练","Completed pairs practice")
	Book.remember(who,Book.dateline()+" · "+_club(sport)+" · "+note)
	Book.advance(MINUTES)
	School.process_time()
	var gain=credit(Cards.SUBJECTS[sport],clean)
	if not _save():return
	var box=app.panel(Book.person(who)+"  ·  "+note,open,990,520)
	_label(box,(Book.pick("答对了！","Correct! ") if clean else Book.pick("一起订正  ·  ","Review  ·  "))+Book.word(card[card[4]+1]),app.RED)
	_label(box,Book.word(card[5]),app.INK)
	_label(box,Book.pick("专项 +1  ·  学期加分 +%d  ·  好感（对方→我 / 我→对方）+%d / +%d","Skill +1  ·  Term bonus +%d  ·  Affinity (them → me / me → them) +%d / +%d")%[gain,Book.Feelings.points(who)-before[0],Book.Feelings.points(-1,who)-before[1]],app.TEAL)
	if joining:_label(box,Book.pick("明天再来吧，换我给你出题！以后训练和比赛也算我一个。","Come back tomorrow. I’ll set the quiz! Count me in for practice and matches too."),app.INK)
	_button(box,Book.pick("查看社员名单","View roster"),open,true)
