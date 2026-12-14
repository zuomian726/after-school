extends "res://game/household.gd"

const LESSONS=[
 ["你让离家的人在最后一页折回来取伞。全班都在等那扇门打开。","Your traveler comes back for an umbrella. Everyone waits for the door to open."],
 ["最后一步写错了。台下传来一声很轻的『负号』，你转身把它补上。","A whisper from the back. ‘Minus.’ You turn around and fix the last line."],
 ["叶脉画到一半，一只瓢虫慢悠悠爬过你的指尖。你也把它画了进去。","A ladybug inches across your hand. You sketch it beside the veins of the leaf."],
 ["同一场暴雪，镇报说学校停课，校工的日记却写着他给六个人开了门。","The paper says snow closed school. The custodian’s diary says six students came."],
 ["你带大家跑了半圈，发现有人落在后面。第二圈大家一起放慢了。","You spot a straggler halfway around. Next lap everyone slows down."],
 ["你把钟楼画歪了。老师把画转过来，问你愿不愿画一个刮大风的小镇。","The tower leans in your drawing. Your teacher asks if you might draw the wind."],
 ["鼓点断了一拍，你用指节轻敲桌面，把大家接了回来。","The beat slips. You tap the desk and the others find their way back."],
 ["等高线越挤，坡越陡。难怪从湖边抄近路回家，反而累得够呛。","Close contours mean steep hills. So that’s why the lakeside shortcut is so hard."]
]
const EXAM_NAMES=[["秋季期中","Fall midterm"],["秋季期末","Fall final"],["春季期中","Spring midterm"],["春季期末","Spring final"]]
const EpisodeDays = preload("res://game/episodes_days.gd")
const EPISODES=[
 [0,["窗边空着的位置","Window seat"],["你还坐窗边吗？我书包先放上去了。要是不想跟我坐，我现在就拿走。","Still like the window seat? My bag’s on it. I can move it."],["坐下，把窗户推开一点","Sit down and crack the window"],["让给怕闷的同学","Save it for someone who needs air"],["好。那下雨时，你负责关窗。","Deal. When it rains, you close it."],["也好。那咱们坐后排，我有话跟你说。","Back row then. I have news."]],
 [5,["自动售货机","Stuck snack"],["我这袋薯片卡了快一节课了。别笑，我现在连生气都没力气。","My chips have been stuck for a whole period. I’m too hungry to be mad."],["分一半午饭","Split lunch"],["一起去找校工","Find the custodian"],["明天别带午饭了。我妈做的三明治得两个人才吃得完。","No lunch tomorrow. Mom’s sandwiches feed two."],["他真有钥匙啊。我还以为他是来笑我的。","He has a key? I thought he was here to laugh."]],
 [17,["缺一个人的照片","Behind the camera"],["全班都在里面了。你说少了谁？……哦，我自己啊。","Everyone’s in the frame. Who’s missing? Oh. Me."],["接过相机","Take the camera"],["打开自拍倒计时","Set a timer"],["我很久没站在镜头前了。手放哪儿？","Where do I put my hands?"],["等我一下！倒计时只有三秒吗？","Wait! Only three seconds?"]],
 [7,["招新名单","The signup sheet"],["有人把名字擦掉了，纸都快破了。你觉得我该去问问吗？","Someone rubbed their name out. Should I ask why?"],["把纸翻到背面重新贴","Pin up a fresh side"],["留一句欢迎试课","Leave a trial invitation"],["嗯。给每个人一次重新写的机会。","A clean page for everyone."],["好，我再加一行，试完不入社也行。","I’ll add that they can try it and leave."]],
 [3,["借书卡","Library card"],["借书卡上有句诗。只剩半句，你说后面接什么？","Half a poem on the library card. How does it end?"],["湖面开始下雨","Rain on the lake"],["晚班车亮起了灯","Lights on the late bus"],["停一下。你听，外面真下起来了。","Listen. It actually started raining."],["那我想让最后一个人也赶上车。","Let the last person catch it."]],
 [24,["没寄出的地址","An address"],["我每次转学都把新地址写在本子最后一页。你有空白的纸吗？","I write each new address on the last page. Got paper?"],["撕下第一页","Offer a first page"],["递一张明信片","Offer a postcard"],["第一页？也对。这回拿它开头好了。","The first page? Maybe I’ll start here."],["这条街我认得。原来我已经认得路了。","I know that street. Huh, I know my way around."]],
 [2,["护膝上的补丁","A patch"],["护膝又磨穿了。我答应弟弟，下次要带他看我上场。","My knee pad tore again. I promised my brother a game."],["一起去器材室","Go to the equipment room"],["一起缝好","Sew it together"],["备用的那双也太大了，能装两个我。","These spares could fit two of me."],["这针脚跟蜈蚣一样。弟弟肯定喜欢。","Looks like a centipede. He’ll love it."]],
 [19,["走廊的节拍","Hallway beat"],["听，储物柜的声音刚好有四种。要不要一起试试？","Four different locker sounds. Want to try?"],["跟着轻轻敲两下","Tap twice"],["给他录一小段","Record it"],["对！就差你这两拍。","Yes! Those were the missing beats."],["等毕业的时候，放给我们自己听。","Play it for us at graduation."]],
 [21,["没用完的蓝","Leftover blue"],["调了太多蓝色。洗掉，好像有一点可惜。","I mixed too much blue. It feels wrong to waste it."],["给教室画一片湖","Paint a lake"],["画小小的邮票","Paint stamps"],["接缝刚好能画一座桥。","A bridge will hide that seam."],["每一张都不一样。你先挑。","Every one’s different. You pick first."]],
 [23,["校报的空白栏","Blank column"],["头版空了这么大一块。学校最近有什么大事吗？","A gap on page one. Any big news?"],["写写最早到校的人","Interview the first arrival"],["找最后离校的人","Interview the last to leave"],["清晨六点门口见。带上外套。","Six at the gate. Bring a coat."],["我知道去哪里找。音乐教室的灯又亮了。","Try the music room. The light’s still on."]]
] + EpisodeDays.Stories.MORE

func _school_go(area:int,room:int,then:Callable=Callable()):
	get("wayfinder").go(area,room,-1,then)

func classroom(section:int):
	if section not in range(School.CLASSES.size()):return
	if Book.area==17 and Book.inside and hero.classroom==section:
		call("hud")
		return
	if Book.area!=17 or not Book.inside or hero.classroom>=0 or Book.pos.distance_to(Vector2(953,431))>102:
		_school_go(17,section)
		return
	Book.enter(17,true,Vector2(1189,324))
	world.direction=3
	hero.classroom=section
	School.process_time()
	call("show_world")
	Book.save()

func class_list():
	var stack=panel(local("教学楼二层","Second floor"),Callable(self,"hud"))
	for section in 5:
		var row=flow(stack)
		var current=School.course_at(hero.day,section,hero.time)
		var room=School.CLASSES[section]+local(" 班"," class")+("  ★" if section==School.group(-1) else "")
		action(row,room,classroom.bind(section),section==School.group(-1))
		text(row,Book.word(School.ROOMS[current]) if current>=0 else local("课间 / 自习","Free time"))
		action(row,local("课表","Class"),Callable(self,"classes").bind(section))
		action(row,local("名册","Roster"),roster.bind(section,0))
		if current==4:action(row,local("去体育馆","Go to gym"),_school_go.bind(18,-1))

func roster(section:int,offset:int):
	var stack=panel(School.CLASSES[section]+local(" 班名册"," · Class roster"),Callable(self,"classes").bind(section,offset))
	if section==School.group(-1):text(stack,hero.name+local("  ·  我","  ·  Me"),22,TEAL)
	world.schedule.refresh()
	for who in School.roster(section):
		var row=flow(stack)
		var state=world.schedule.current[who]
		action(row,Book.person(who),chat.bind(who,"",-1,true)).custom_minimum_size.x=172
		text(row,People.identity(who),18,INK).custom_minimum_size.x=307
		text(row,Book.place(state.area)+" · "+Book.word(db.tasks[state.task]),18,TEAL)

func exam_title(code:String) -> String:
	return Book.word(db.grades[floori(int(code)/4.0)])+"  ·  "+Book.word(EXAM_NAMES[int(code)%4])

func _final_notice(stack:Node):
	var code=School.failed_final()
	if code.is_empty():return
	text(stack,exam_title(code)+"   %d / 60   "%hero.school.grades[code]+local("未及格。动手每节耗 6 点体力（平时 4 点）。放学后或休息日到学校或图书馆补考，每门 60 分钟，补至 60 分。全部通过后恢复，不影响毕业。","Failed. Active lessons cost 6 energy instead of 4 until all finals pass. Retake at school or the library after school or on days off. Each takes 60 min and raises the score to 60. Graduation stays open."),19,RED,true)

func _retake_final(code:String):
	if not School.retake(code):return
	Book.save()
	Music.chime(1)
	info(exam_title(code),local("补考通过，成绩记为 60 分。","Retake passed. Final grade raised to 60.")+local(" 动手每节消耗 %d 点体力。"," Active lessons now cost %d energy.")%School.active_cost(),tutoring)

func exam_history():
	var stack=panel(local("历次考试","Exam history"),Callable(self,"classes"))
	var keys=hero.school.grades.keys()
	keys.reverse()
	for code in keys:
		action(stack,exam_title(code)+"     "+str(hero.school.grades[code]),transcript.bind(code))

func transcript(code:String=""):
	var record=hero.school
	var score=School.projected() if code.is_empty() else record.grades[code]
	var stack=panel((local("学期预估","Current estimate") if code.is_empty() else exam_title(code))+"    /    "+str(score),Callable(self,"classes") if code.is_empty() else exam_history,991,653)
	if code.is_empty():_final_notice(stack)
	elif record.retakes.has(code):text(stack,local("补考通过 · 原分 %d，分科明细保留原记录。","Retake passed · original %d. Subject scores show the original report.")%record.retakes[code],19,TEAL,true)
	elif int(code)%2 and score<School.PASS:action(stack,local("期末未通过 · 查看补考","Failed final · Retake options"),tutoring,true)
	text(stack,local("动手 2 分，听课或补课 1 分，缺席 0 分。总分 = 22 + 每节平均分 × 38 + 作业补习（最多 4）+ 小游戏，满分 100。","Active 2 · Attend or make up 1 · Miss 0. Grade = 22 + average × 38 + homework and tutoring (up to 4) + games, capped at 100."),19,TEAL,true)
	var extra=School.bonus() if code.is_empty() else record.get("bonus_log",{}).get(code,0)
	text(stack,local("小游戏加分  +%d / 10   ·   同科每天一次，独立完成加 2 分，提示或重试后加 1 分。","Arcade bonus +%d / 10   ·   Once per subject per day. +2 unaided, +1 with help or retries.")%extra,19,RED,true)
	var sheet=School.report() if code.is_empty() else record.reports.get(code,[])
	var grid=GridContainer.new()
	grid.columns=6
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",10)
	stack.add_child(grid)
	for label in local("科目/课时/参与分/缺课/补回/成绩","Subject/Classes/Points/Missed/Made up/Score").split("/"):
		text(grid,label,20,RED).custom_minimum_size.x=136
	for course in sheet.size():
		var marks=sheet[course]
		text(grid,Book.word(School.COURSES[course]),20)
		for amount in marks:text(grid,str(amount) if amount>=0 else "—",20,TEAL)
	if sheet.is_empty():text(stack,local("旧存档仅保留总分。","Legacy record · total only."))
	if code.is_empty():
		var row=flow(stack)
		if not record.grades.is_empty():action(row,local("历次考试","Past exams"),exam_history)
		if hero.missed>0 or School.failed_final()!="":action(row,local("补习与补考","Tutoring & retakes"),tutoring)

func tutoring():
	var stack=panel(local("补习与补考","Tutoring & retakes"),Callable(self,"hud"),1020,640)
	var record=hero.school
	_final_notice(stack)
	var plan=hero.agenda.appointment
	if plan.size():text(stack,School.COURSES[plan[1]][2]+local(" 老师还在等你。"," is waiting for you."),22,RED)
	if Book.area not in [15,17]:
		action(stack,local("去学校","Go to school"),_school_go.bind(17,-1,tutoring))
		action(stack,local("去图书馆","Go to library"),_school_go.bind(15,-1,tutoring))
		return
	if Book.today.school and hero.time<900:
		text(stack,local("下午三点开始。先把今天的课上完吧。","Come after 3 pm. There are still classes today."),22,TEAL)
		action(stack,local("去上课","Classes"),Callable(self,"classes"))
		return
	var found=false
	for code in record.grades:
		if int(code)%2==1 and record.grades[code]<School.PASS:
			found=true
			action(stack,local("补考 · ","Retake · ")+exam_title(code)+"   /   60 min",_retake_final.bind(code),true).disabled=not School.can_study()
	for course in 8:
		var owed=record.misses[course]-record.recovered[course]
		if owed<=0:continue
		found=true
		var label=Book.word(School.COURSES[course])+"  ·  "+School.COURSES[course][2]+"   × %d   /  60 min"%owed
		action(stack,label,make_up.bind(course),plan.size()>0 and course==plan[1]).disabled=hero.time>1379
	if not found:text(stack,local("这学期没有落下的课。以前的成绩单已经封存。","All caught up this term. Previous grades are archived."),22,TEAL,true)

func make_up(course:int):
	if not School.tutor(course):return
	Book.advance(60)
	School.process_time()
	Book.save()
	Music.chime(1)
	info(School.COURSES[course][2],local("「两支笔，一支记重点，一支画你想问的地方。今天的笔记我收到了。」","“One pen for notes, one for questions. Thanks for showing up.”"),Callable(self,"hud"))

const Seminar = preload("res://game/seminar.gd")
const SeminarArt = preload("res://game/seminar_art.gd")

# Both entry points are post-attendance. Only main.take_class owns the bell.
func lesson_scene(course:int,period:int):
	if not _active_lesson(course,period):
		lesson_recap(course,period)
		return
	Music.cue(&"chalk")
	var page = _seminar_record(course)
	if page.get("day",-1) != hero.day:
		page = {"day":int(hero.day),"moves":[],"missed":false,"help":false,"found":false}
	var heading = Book.word(School.COURSES[course])+"   /   "+Book.word(Seminar.TITLES[course])+"    ·    "+Book.clock(School.ENDS[period])
	var body = panel(heading,Callable(self,"classes"),1100,642)
	_seminar_stage(body,course,period,page)

func _active_lesson(course:int,period:int) -> bool:
	return (course in range(8) and period in range(School.STARTS.size()) and Book.today.school and hero.school.date==hero.day
		and hero.school.marked[period] in [1,2] and School.subject(hero.day,School.group(-1),period)==course)

func _seminar_record(course:int) -> Dictionary:
	var notes = hero.field.get("seminar",{})
	if not notes is Dictionary: return {}
	var page = notes.get(str(course))
	if not page is Dictionary or not page.get("day") is int or page.day<0 or page.day>hero.day: return {}
	if not page.get("moves") is Array or page.moves.size()>5: return {}
	for flag in ["missed","help","found"]:
		if not page.get(flag) is bool: return {}
	var checked = []
	for pick in page.moves:
		var step = Seminar.new(course,page.day,lang,checked)
		if checked.size()>=step.steps or not pick is int or pick not in step.valid: return {}
		checked.append(pick)
	return page.duplicate(true)

func _seminar_store(course:int,page:Dictionary) -> bool:
	if not hero.field.get("seminar") is Dictionary: hero.field.seminar = {}
	hero.field.seminar[str(course)] = page.duplicate(true)
	return Book.save()

func _seminar_partner(course:int,day:int) -> int:
	var classmates = School.roster(School.group(-1))
	return classmates[(day+course*3)%classmates.size()]

func _decorate_stage(ref:WeakRef,course:int,step:int):
	var stack=ref.get_ref()
	if stack and stack.is_inside_tree():arcade.decorate(stack,-1 if course==6 else course,step)

func _seminar_stage(body,course:int,period:int,page:Dictionary,feedback:String="",failed:bool=false):
	var task = Seminar.new(course,page.day,lang,page.moves)
	var step = page.moves.size()
	if is_inside_tree():_decorate_stage.call_deferred(weakref(body),course,step)
	var partner = _seminar_partner(course,page.day)
	var view = column(body)
	if failed: text(view,local("自动保存失败，请在退出前手动保存。","Autosave failed. Save before quitting."),19,RED,true)
	if step == task.steps:
		var row = HBoxContainer.new()
		view.add_child(row)
		var face = Face.new()
		face.configure(partner,3 if page.missed else 1)
		row.add_child(face)
		var end = column(row)
		text(end,"✓   "+task.title+"    ·    "+Book.person(partner),23,TEAL,true)
		var reply = task.reflection()
		if page.missed: reply = local("还好你没擦掉前几步！","Good thing you kept the earlier steps! ")+reply
		elif page.help: reply = local("这次算我们合写的。","We did this one together. ")+reply
		text(end,reply,23,INK,true)
		text(end,local("本学期小游戏加分  +%d / 10","This term’s arcade bonus  +%d / 10")%School.bonus(),18,TEAL,true)
		text(end,_seminar_marks(course,page),18,TEAL,true)
		if course==6 and Music.effects: _seminar_listen_button(end,page.moves,local("听我的变奏","Play my variation"))
		text(end,Book.word(LESSONS[course]),19,TEAL,true)
		text(end,local("课后线索 · ","After school · ")+Book.place(Seminar.PLACES[course])+"   /   "+Book.word(Seminar.CLUES[course]),20,RED,true)
		_seminar_clue_button(end,course,page)
		_lesson_links(view,course,true,period)
		return
	var board = PanelContainer.new()
	board.add_theme_stylebox_override("panel",skin(Color("20524e"),Color("945936")))
	view.add_child(board)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",18)
	board.add_child(row)
	var drawing = SeminarArt.new()
	drawing.setup(task)
	row.add_child(drawing)
	var chalk = column(row)
	text(chalk,School.COURSES[course][2]+"   ·   %d / %d"%[step+1,task.steps]+"     "+_seminar_marks(course,page),19,Color("ffda8b"),true)
	text(chalk,task.board,23,PAPER,true)
	text(chalk,task.prompt,21,Color("d1f3df"),true)
	var buttons = flow(view)
	var callback = _seminar_move.bind(weakref(view),hero,course,period,page)
	for i in task.labels.size():
		var button = action(buttons,task.labels[i],callback.bind(i))
		button.custom_minimum_size = Vector2(94 if course==1 else 145,58)
		if task.colors: button.add_theme_stylebox_override("normal",skin(task.colors[i]))
	var custom=column(view)
	var write=action(buttons,local("自己作答","Write an answer"),func():
		if custom.get_child_count():
			custom.visible=not custom.visible
			return
		var note=text(custom,local("写答案、关键词或序号（如 #2），回车确认。","Type an answer, a keyword or an option number (e.g. #2)."),18,TEAL,true)
		MessageInput.mount(self,custom,func(line):
			var picked=_answer_index(line,task.labels)
			if picked>=0:callback.call(picked)
			else:note.text=local("还没看出你的意思。再具体一点，或者选上面的答案。","Try a more specific phrase or tap an option above.")
		,local("写下你的答案…","Your answer…"))
	)
	write.name="CustomAnswer"
	var bench=HBoxContainer.new()
	bench.add_theme_constant_override("separation",22)
	view.add_child(bench)
	var guarded=Transfer.stage(partner)==Transfer.GUARDED
	var response=7 if feedback==task.hint else 6 if feedback==task.miss else 1 if step else Transfer.reserved(partner) if guarded else 0
	photo(bench,Face.portrait(partner,response),Vector2(135,145))
	var side=column(bench)
	text(side,Book.person(partner)+local("  ·  同桌","  ·  Desk partner"),20,RED,true)
	var aside=[
		["我没说要跟你一组。……你写开头，后面我接。","I didn't ask to pair up. Start the first line… I'll take the next."],
		["收银盒归我。你算算零钱，咱们对一遍。","I'll mind the till. Count the change and we'll compare."],
		["先别动花盆，昨天我给叶子做了标记。","Don't move the pot. I marked the leaves yesterday."],
		["你信报纸？我奶奶当时就在现场。","You believe the paper? My grandma was there."],
		["别抢跑。我吹口哨，你再冲。","Don't jump the start. Wait for my whistle."],
		["这块玻璃是我挑的。你要用什么颜色？","I picked this pane. Which color are you using?"],
		["嘘。听第二拍，跟得上吗？","Shh. Listen to that second beat. Can you keep up?"],
		["别照着我的路线画。我上回在那儿迷路了。","Don't copy my route. I got lost there last time."]
	]
	var prompt=Book.word(aside[course]) if guarded else local("给你留了半张纸。还是跟上次一样，一人一步？","I saved you half the page. Take turns, like last time?")
	text(side,feedback if feedback else prompt,21,TEAL,true)
	var tools = flow(side)
	action(tools,local("问同桌","Ask partner"),callback.bind(-1))
	if course==6 and Music.effects: _seminar_listen_button(tools,task.melody,local("听原曲","Hear original"))
	action(tools,local("撤回一步","Undo"),callback.bind(-2)).disabled = step==0
	text(tools,local("今日故事里可接着做，考勤已记录。","Resume in Today. Attendance is recorded."),18,INK)
	view.add_child(HSeparator.new())
	_lesson_links(view,course,true,period)

func _seminar_listen_button(parent,notes:Array,label:String):
	var button = action(parent,label,Callable())
	button.pressed.connect(_seminar_play.bind(weakref(button),notes.duplicate()))

func _seminar_play(ref:WeakRef,notes:Array):
	var button = ref.get_ref()
	if not button or not button.is_inside_tree() or button.disabled:return
	button.disabled = true
	for note in notes:
		Music.note([0,4,7,9][note],0,-9)
		await get_tree().create_timer(0.38).timeout
		if not is_instance_valid(button) or not button.is_inside_tree():return
	button.disabled = false

func _seminar_marks(course:int,page:Dictionary) -> String:
	var picked = PackedStringArray()
	var past = []
	for i in page.moves:
		var step = Seminar.new(course,page.day,lang,past)
		picked.append(step.labels[i])
		past.append(i)
	return "  ›  ".join(picked)

func _answer_index(line:String,labels:Array) -> int:
	var q=line.strip_edges().to_lower().trim_prefix("我选").trim_prefix("我觉得").trim_prefix("i choose ").strip_edges()
	# In the lab A and B are literal answers, and coins are numbers.
	# Reserve a distinct prefix for positions, regardless of option order.
	for prefix in ["#","＃","第","选项","option "]:
		if q.begins_with(prefix):
			var n=q.trim_prefix(prefix).trim_suffix("项").trim_suffix("个").strip_edges()
			return int(n)-1 if n.is_valid_int() and int(n)-1 in range(labels.size()) else -1
	for token in ["。","，","!","！","?","？"," ","¢","分"]:q=q.replace(token,"")
	q=q.trim_suffix(".")
	if q.is_empty():return -1
	var matches=[]
	for i in labels.size():
		var label=str(labels[i]).strip_edges().to_lower().replace(" ","").replace("¢","").replace("分","").trim_suffix(".")
		if label==q:return i
		if q.length()>1 and (label.contains(q) or (label.length()>1 and q.contains(label))):matches.append(i)
	if q.length()==1 and q.unicode_at(0)-97 in range(labels.size()):return q.unicode_at(0)-97
	if matches.size()!=1:return -1
	for negation in ["不选","不要","不是","排除","neither","don't","not","except"]:
		if q.contains(negation):return -1
	return matches[0]

func _seminar_move(index:int,ref:WeakRef,owner_state:Dictionary,course:int,period:int,page:Dictionary):
	var view = ref.get_ref()
	if not view or not view.is_inside_tree() or not is_same(owner_state,hero): return
	if hero.day!=page.day or not _active_lesson(course,period): return
	var task = Seminar.new(course,page.day,lang,page.moves)
	if page.moves.size()>=task.steps or index < -2 or index>=task.labels.size(): return
	var feedback = ""
	if index == -2:
		if not page.moves: return
		page.moves.pop_back()
		feedback = local("留着前面的步骤，换个走法吧。","Keep the earlier steps and try a different path.")
	elif index == -1:
		page.help = true
		feedback = task.hint
	else:
		if course==6 and Music.effects: Music.note([0,4,7,9][index],0,-9)
		if index not in task.valid:
			page.missed = true
			feedback = task.miss
		else:
			page.moves.append(index)
			feedback = local("记下了。下一步交给你。","Got it. Your turn again.")
			if page.moves.size()==task.steps:
				Music.chime(0)
				var partner=_seminar_partner(course,page.day)
				School.credit(course,not page.missed and not page.help)
				Book.Feelings.spent(partner,3,Book.Feelings.TEAM)
				if Transfer.enabled(partner):
					Book.remember(partner,local("我们在课堂上一起做完了「%s」。","We finished “%s” together in class.")%task.title)
					if page.help:Transfer.record(partner,Transfer.LISTEN)
	var body = view.get_parent()
	body.remove_child(view)
	view.queue_free()
	_seminar_stage(body,course,period,page,feedback,not _seminar_store(course,page))

func lesson_recap(course:int,period:int):
	if course not in range(8) or period not in range(School.STARTS.size()): return
	Music.cue(&"chalk")
	var body=panel(Book.word(School.COURSES[course])+"  ·  "+Book.clock(School.ENDS[period]),Callable(self,"classes"),960,380,true)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",23)
	body.add_child(row)
	photo(row,staff_portrait(course),Vector2(185,185),Book.word(LESSONS[course]))
	var side=column(row)
	text(side,Book.word(LESSONS[course]),22,INK,true)
	if _active_lesson(course,period):
		var buddy=Book.person(_seminar_partner(course,hero.day))
		action(side,buddy+local(" 递来一张草稿纸 · "," slides you a note · ")+Book.word(Seminar.TITLES[course]),lesson_scene.bind(course,period))
	_lesson_links(side,course,false,period)

func _class_story(parent,course:int,period:int,back:Callable):
	var number=SharedSocial.CLASSES.find(course)
	var stories=get("together")
	if number<0 or not stories or not _active_lesson(course,period):return
	var day=hero.day
	var owner_state=hero
	var link=action(parent,Book.word(SharedSocial.LEADS[number]),func():
		if not is_same(owner_state,hero) or day!=hero.day or not parent.is_visible_in_tree():return
		if _active_lesson(course,period):stories.class_lead(number,back)
	)
	link.add_theme_font_size_override("font_size",19)

func _lesson_links(parent,course:int,active:bool,period:int=-1):
	var choices=flow(parent)
	var back=lesson_scene.bind(course,period) if active else lesson_recap.bind(course,period)
	_class_story(choices,course,period,back)
	if active and hero.field.lessons[course]!=hero.day:action(choices,local("课堂挑战","Challenge"),Callable(self,"open_challenge").bind(course),true)
	var after=hero.time>=School.ENDS[-1]
	action(choices,local("查看课表","Timetable") if after else local("继续上课","Next lesson"),Callable(self,"classes"),true)
	action(choices,local("放学走走","After school") if after else local("课间走走","Take a break"),Callable(self,"hud"))
	if after and School.exam_day(hero.day)>=0:
		var code=str(Book.today.grade*4+School.exam_day(hero.day))
		if hero.school.grades.has(code):
			action(choices,local("成绩单","Grades")+" · "+str(hero.school.grades[code]),transcript.bind(code),true)
	action(choices,local("今日故事","Today"),agenda)

func _seminar_clue_button(parent,course:int,page:Dictionary):
	var place = Seminar.PLACES[course]
	var clue = Seminar.CLUES[course]
	if page.found:
		text(parent,"✓  "+clue[2+lang],19,TEAL,true)
	elif Book.today.school and hero.time<900:
		text(parent,local("15:00 后从「今日故事 → 课堂笔记」出发。","After 15:00 open Today → Class notes."),19,TEAL,true)
	elif Book.area!=place:
		action(parent,local("前往","Go to ")+Book.place(place),Callable(self,"change_area").bind(place),true)
		text(parent,local("到达后重开「今日故事 → 课堂笔记」。","On arrival reopen Today → Class notes."),18,TEAL,true)
	else:
		action(parent,Book.word(clue),_seminar_find.bind(weakref(parent),hero,course,page.day),true)

func _seminar_find(ref:WeakRef,owner_state:Dictionary,course:int,day:int):
	var parent = ref.get_ref()
	if not parent or not parent.is_inside_tree() or not is_same(owner_state,hero):return
	if Book.area!=Seminar.PLACES[course] or (Book.today.school and hero.time<900):return
	var page = _seminar_record(course)
	if page.get("day",-1)!=day or page.found or page.moves.size()!=Seminar.new(course,day,lang,page.moves).steps:return
	page.found = true
	var response = Seminar.CLUES[course][2+lang]
	var who = _seminar_partner(course,day)
	Book.remember(who,Book.place(Book.area)+" · "+response)
	if not _seminar_store(course,page):
		response += local(" 自动保存失败，请手动保存。"," Autosave failed. Save manually.")
	Music.chime(1)
	info(Book.person(who),response,seminar_notes)

func seminar_notes():
	var stack = panel(local("课堂笔记","Class notes"),agenda,1040,638)
	text(stack,local("积极参与后可在当天继续解题。每科保留最近一页，放学后到线索地点再打开这里。","Resume active lessons the same day. Each subject keeps its latest page. Return here at the marked place after school."),19,TEAL,true)
	action(stack,local("打开课表","Timetable"),Callable(self,"classes"))
	for course in 8:
		var period = -1
		for p in School.STARTS.size():
			if _active_lesson(course,p): period = p
		var page = _seminar_record(course)
		var title = Book.word(School.COURSES[course])+"   ·   "+Book.word(Seminar.TITLES[course])
		if period>=0:_class_story(stack,course,period,seminar_notes)
		if period>=0 and page.get("day",-1)!=hero.day:
			action(stack,title+local("   /   动手试试","   /   Start"),lesson_scene.bind(course,period),true)
		if page.is_empty(): continue
		var task = Seminar.new(course,page.day,lang,page.moves)
		if page.moves.size()!=task.steps:
			if period>=0 and page.day==hero.day:
				action(stack,title+"   ·   %d / %d"%[page.moves.size(),task.steps],lesson_scene.bind(course,period),true)
			continue
		stack.add_child(HSeparator.new())
		text(stack,title+"   /   "+Book.person(_seminar_partner(course,page.day))+"   ·   "+_seminar_marks(course,page),19,TEAL,true)
		text(stack,Book.place(Seminar.PLACES[course])+"   ·   "+Book.word(Seminar.CLUES[course]),21,INK,true)
		_seminar_clue_button(stack,course,page)

func agenda():
	var title=local("今天","Today")+"    %d/%d   "%[Book.today.month,Book.today.num]+Book.clock(hero.time)
	var stack=panel(title,Callable(self,"hud"),1080,647)
	var bar=flow(stack)
	action(bar,local("放学后","After school"),together.hub,true)
	action(bar,local("约定","Plans"),agenda_plans)
	action(bar,local("手账","Journal"),journal)
	if hero.encounters.seen:action(bar,local("小镇片段","Glimpses"),encounters.journal)
	if letters.has_new():action(bar,local("新评语","New notes"),letters.open.bind(agenda))
	daily_hours(stack)

func agenda_plans():
	var stack=panel(local("约定与活动","Plans & activities"),agenda,1080,647)
	plan_summary(stack)
	together.agenda(stack)
	var actions=flow(stack)
	action(actions,local("成长目标","Goals"),goals.open.bind(agenda),true)
	action(actions,local("校园特别问答","Campus challenge"),quiz.open.bind(agenda))
	if letters.has_new():action(actions,local("新的匿名评语","New anonymous notes"),letters.open.bind(agenda),true)
	action(stack,local("课堂笔记","Class notes"),seminar_notes)
	festivals.agenda(stack)
	kinship.agenda(stack)
	years.agenda(stack)
	network.agenda(stack)
	visits.agenda(stack)

func daily_hours(stack):
	var times=[420,School.STARTS[0],School.ENDS[0],School.STARTS[1],School.ENDS[-1],1080,1320]
	var phases=local("早餐和出门/上午课程/课间与午餐/下午课程/放学后的约定/晚餐与家人/写日记，休息","Breakfast/Morning class/Break and lunch/Afternoon class/After school/Dinner and family/Journal and bed").split("/")
	if not Book.today.school:times=[420,495,690,810,900,1080,1320]
	if not Book.today.school:phases=local("早安/小镇漫步/午餐/自由探索/朋友邀约/晚餐与家人/写日记，休息","Breakfast/Town walk/Lunch/Explore/Friends/Dinner/Journal and bed").split("/")
	for slot in times.size():
		var current=hero.time>=times[slot] and (slot==times.size()-1 or hero.time<times[slot+1])
		if not current and hero.time>=times[slot]:continue
		var row=flow(stack)
		text(row,("◆  " if current else "    ")+Book.clock(times[slot])+"    "+phases[slot],21,RED if current else INK).custom_minimum_size.x=326
		if slot in [1,3] and Book.today.school:action(row,local("课表","Classes"),Callable(self,"classes"))
		if slot in [0,5,6]:action(row,local("回家","Home"),Callable(self,"change_area").bind(23))
		if slot==2:action(row,local("餐厅","Diner"),Callable(self,"change_area").bind(32))
		if slot==4:
			action(row,local("放学邀约","Invitations"),Callable(self,"after_school"),current)
			if School.failed_final()!="":action(row,local("期末补考","Retake final"),tutoring,true)
			elif hero.agenda.appointment.size():action(row,local("老师在等你","Meet teacher"),tutoring,true)
			if hero.club>=0:action(row,Book.word(db.clubs[hero.club]),Callable(self,"change_area").bind(db.venues[hero.club]))
		if hero.time<times[slot]:action(row,local("等到此时","Wait"),confirm_wait.bind(times[slot]))
	var entry=EPISODES[episode_id()]
	var key=str(int(hero.day))
	if not hero.agenda.entries.has(key):
		action(stack,local("今日故事  ·  ","Story  ·  ")+Book.word(entry[1])+"   /   "+Book.person(entry[0]),episode,true)

func confirm_wait(target:int):
	var stack=panel(Book.clock(target),agenda,665,318)
	text(stack,local("等到这个时间，期间没有上的课会记缺席。","Waiting will mark any unattended classes absent."),22,INK,true)
	action(stack,local("确定等待","Wait"),Callable(self,"elapse").bind(ceili(target-hero.time)))

func episode_id() -> int:
	var day = int(hero.day)
	var saved = hero.agenda.entries.get(str(day))
	return saved[0] if saved else EpisodeDays.scheduled(day)

func _episode_stamp(day:int, who:int) -> String:
	var date = Book.calendar(day)
	var room = School.CLASSES[School.group(who)]
	var section = room + " 班" if lang == 0 else "Class " + room
	if date.grade == 4:
		section = local("原","Former ") + section
	return "%d/%d/%d   %s   ·   %s   ·   %s" % [date.year,date.month,date.num,School.weekday(day),Book.word(db.grades[date.grade]),section]

func episode():
	var day = int(hero.day)
	if hero.agenda.entries.has(str(day)):
		journal()
		return
	var event = episode_id()
	var page = EpisodeDays.today(hero.agenda.entries,day,event)
	var entry = EpisodeDays.story(EPISODES[event],page)
	var who = entry[0]
	var stack = panel(Book.person(who) + "  ·  " + Book.word(entry[1]),agenda,1060,510,true)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",24)
	stack.add_child(row)
	var face = Face.new()
	face.configure(who,People.emotion(who,Book.word(entry[2]),7))
	row.add_child(face)
	var body = column(row)
	text(body,_episode_stamp(day,who) + local("   ·   10 分钟","   ·   10 min"),18,TEAL,true)
	if page.echo:
		text(body,Book.word(page.echo),20,TEAL,true)
	text(body,Book.word(entry[2]),23,INK,true)
	for choice in 2:
		var pick = _episode_pick.bind(weakref(stack),hero,page,choice)
		var button = action(body,Book.word(entry[3 + choice]),pick)
		var key = InputEventKey.new()
		key.keycode = KEY_1 if choice == 0 else KEY_2
		var shortcut = Shortcut.new()
		shortcut.events = [key]
		button.shortcut = shortcut

func _episode_pick(view:WeakRef, owner_state:Dictionary, page:Dictionary, choice:int):
	var stack = view.get_ref()
	if not stack or not stack.is_inside_tree() or not is_same(owner_state,hero): return
	var key = str(page.day)
	if hero.day != page.day or hero.agenda.entries.has(key) or episode_id() != page.event: return
	if choice not in [0,1]: return
	var entry = EpisodeDays.story(EPISODES[page.event],page)
	var who = entry[0]
	hero.agenda.entries[key] = [page.event,choice]
	hero.met[who] = true
	hero.hearts[who] += 1
	if choice: hero.trust[who] += 1
	else: hero.bond[who] += 1
	var response = Book.word(entry[5 + choice])
	Book.remember(who,Book.word(entry[1]) + " · " + response)
	Book.advance(10)
	School.process_time()
	var saved = Book.save()
	var mood = People.emotion(who,response,1 if choice == 0 else 3)
	if not saved:
		info(Book.person(who),response + "\n" + local("自动保存失败，请在退出前手动保存。","Autosave failed. Save manually before quitting."),Callable(self,"hud"))
	elif hero.school.pending >= 0:
		info(Book.person(who),response,Callable(self,"teacher"))
	else:
		chat(who,response,mood,true)

func journal():
	var pages = EpisodeDays.timeline(hero.agenda.entries,int(hero.day))
	pages.reverse()
	_journal_page(pages,0,hero)

func _journal_page(pages:Array, number:int, owner_state:Dictionary):
	if not is_same(owner_state,hero): return
	var stack = panel(local("手账","Journal"),agenda,1060,646)
	if pages.is_empty():
		text(stack,local("今天会写下第一件事吗？","What will be the first entry?"))
		return
	var per_page = 10
	var total = ceili(pages.size() / float(per_page))
	if total > 1:
		var nav = flow(stack)
		action(nav,local("较新","Newer"),_journal_page.bind(pages,number - 1,owner_state)).disabled = number == 0
		text(nav,"%d / %d" % [number + 1,total],20,TEAL)
		action(nav,local("较早","Older"),_journal_page.bind(pages,number + 1,owner_state)).disabled = number + 1 == total
	for page in pages.slice(number * per_page,(number + 1) * per_page):
		var entry = EpisodeDays.story(EPISODES[page.event],page)
		var who = entry[0]
		var name_tag = Book.person(who)
		text(stack,_episode_stamp(page.day,who) + "   ·   " + name_tag + "   ·   " + Book.word(entry[1]),20,RED,true)
		if page.echo: text(stack,Book.word(page.echo),19,TEAL,true)
		text(stack,Book.word(entry[2]),21,INK,true)
		text(stack,local("我","Me") + "   ·   " + Book.word(entry[3 + page.choice]),20,TEAL,true)
		text(stack,name_tag + "   ·   " + Book.word(entry[5 + page.choice]),21,INK,true)
		stack.add_child(HSeparator.new())
