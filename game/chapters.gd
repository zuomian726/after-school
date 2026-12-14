extends RefCounted

const GROUPS = [
	preload("res://game/chapters_00_04.gd").STORIES,
	preload("res://game/chapters_05_09.gd").STORIES,
	preload("res://game/chapters_10_14.gd").STORIES,
	preload("res://game/chapters_15_19.gd").STORIES,
	preload("res://game/chapters_20_24.gd").STORIES
]
const People = preload("res://game/people.gd")
const Moments = preload("res://game/moments.gd").MOMENTS
const OPEN_MOODS = [11,9,10,7,7,10,9,6,3,11,9,7,8,6,1,9,1,7,10,11,6,7,10,11,7]
# town.json 的双语字段起点。第五章由每个人自己提出毕业后的约定。
const STORY_FIELDS = [6,8,10,12,-1,14]
const STEPS = [
	["开场","First words"], ["线索","The clue"], ["赴约","Meeting up"],
	["后来","What followed"], ["约定","A promise"], ["毕业后","After graduation"]
]

var app

func setup(owner):
	app = owner

# 只存新增的选择。旧进度仍由 chapter / storyDay / response / promise 决定。
# pages[学生编号] = [[章节(0..5), 游戏日, 选择(0..1)], ...]，旧档可从任意章接续。
static func fresh() -> Dictionary:
	return {"pages":{}}

static func valid(value) -> bool:
	if not value is Dictionary or value.size() != 1 or not value.get("pages") is Dictionary:
		return false
	if value.pages.size() > 25:
		return false
	for key in value.pages:
		if not key is String or key.length() > 2 or not key.is_valid_int():
			return false
		if str(int(key)) != key or int(key) not in range(25):
			return false
		var pages = value.pages[key]
		if not pages is Array or pages.is_empty() or pages.size() > 6:
			return false
		var last = -1
		var day = -1
		for page in pages:
			if not page is Array or page.size() != 3:
				return false
			if not page[0] is int or page[0] not in range(6) or last >= 0 and page[0] != last + 1:
				return false
			if not page[1] is int or page[1] <= day or page[1] > 100000:
				return false
			if not page[2] is int or page[2] not in [0,1]:
				return false
			last = page[0]
			day = page[1]
	return true

func _scene(index:int, stage:int) -> Array:
	return GROUPS[floori(index / 5.0)][index % 5][stage]

func _page(index:int, stage:int) -> Array:
	if stage < 0 or stage >= Book.hero.chapter[index]:
		return []
	for page in Book.hero.get("chapters",{}).get("pages",{}).get(str(index),[]):
		if page[0] == stage:
			return page
	return []

func _past(index:int, stage:int) -> Array:
	var page = _page(index,stage)
	if page.is_empty():
		return []
	return _scene(index,stage)[1 + page[2]]

func _gate(index:int) -> String:
	var h = Book.hero
	var stage = h.chapter[index]
	if stage >= 6: return "done"
	if h.storyDay[index] == h.day: return "tomorrow"
	if h.hearts[index] < 1: return "chat"
	if stage == 1 and index not in h.clues: return "clue"
	if stage == 5 and Book.today.grade < 4: return "graduate"
	if stage == 2 or (stage == 5 and h.promise[index] == 2):
		if Book.area != Book.db.stories[index][0]: return "place"
	return ""

func _promise(index:int) -> String:
	match Book.hero.promise[index]:
		1: return Book.pick("互相写信","Exchange letters")
		2: return Book.pick("每年重聚","Meet every year") + " · " + Book.place(Book.db.stories[index][0])
	return ""

func hint(index:int) -> String:
	if index not in range(25): return ""
	var place = Book.place(Book.db.stories[index][0])
	match _gate(index):
		"done": return Book.pick("六章已读完，随时可以翻看回忆。","All six chapters are in your memories.")
		"tomorrow": return Book.pick("让这件事沉淀一晚。明天再聊吧。","Let it settle overnight. Talk tomorrow.")
		"chat": return Book.pick("先聊聊吧。","Let’s chat first.")
		"clue": return Book.pick("去%s调查物品，找找「%s」。","Examine objects at %s to find the %s.") % [place,Book.word(People.CLUE_NAMES[index])]
		"graduate": return Book.pick("等到毕业后再联系吧。","Check back after graduation.")
		"place": return Book.pick("在%s见面。到了那里，再打开个人故事。","Meet at %s. Open the story again there.") % place
	return Book.word(STEPS[Book.hero.chapter[index]])

func _opening(index:int, stage:int) -> String:
	if stage == 0:
		return Book.db.voices[index][2 + Book.locale]
	var previous = _past(index,stage - 1)
	if previous:
		return Book.word(previous[4])
	# 旧档只引用原有台词和保存过的两个决定，不倒填新剧情。
	var entry = Book.db.stories[index]
	match stage:
		1: return entry[6 + Book.locale]
		2:
			if Book.hero.response[index] == 1:
				return Book.pick("我想自己试一次。你在旁边就好。","Let me try. Just stay close.")
			if Book.hero.response[index] == 2:
				return Book.pick("我把我们的计划都写下来了。","I wrote down our plan.")
			return entry[8 + Book.locale]
		3: return Book.pick("还记得那天吗？","Remember that day?") + "  ·  " + entry[10 + Book.locale]
		4: return entry[12 + Book.locale]
		5:
			if Book.hero.promise[index] == 1:
				return Book.pick("翻信封的时候，又看到了你的回信地址。","I found your return address going through my envelopes.")
			if Book.hero.promise[index] == 2:
				return Book.pick("说好每年回来，咱们都没忘。","Our yearly reunion. We both remembered.")
	return Book.pick("好久不见。","It’s been a while.")

func _line(index:int, stage:int) -> String:
	if stage in [2,4]:
		return Book.word(_scene(index,stage)[3])
	return Book.db.stories[index][STORY_FIELDS[stage] + Book.locale]

func _inscription(stack, index:int):
	# 毕业时回扣第一次对话。老存档没有首章记录时只显示原有题词。
	var first = _past(index,0)
	var message = Book.word(Moments[index][6])
	if first:
		message += "\n" + Book.word(first[5])
	app.text(stack,Book.pick("纪念册","Yearbook") + "   ·   " + message,20,app.RED,true)

func _title(index:int) -> String:
	return Book.person(index) + "   ·   " + Book.db.stories[index][4 + Book.locale]

func _label(stage:int) -> String:
	return "%d / 6   ·   " % (stage + 1) + Book.word(STEPS[stage])

func _say(stack, index:int, mood:int, line:String):
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",18)
	stack.add_child(row)
	var face = app.photo(row,app.Face.portrait(index,mood),Vector2(126,126))
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var body = app.column(row)
	body.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	app.text(body,Book.person(index) + "  ·  " + Book.word(People.MOODS[mood]),18,app.TEAL)
	app.text(body,line,24,app.INK,true)

func _mine(stack, line:String):
	app.text(stack,Book.pick("我","Me") + "   ·   " + line,21,app.RED,true)

func _key(button:Button, code:Key):
	var key = InputEventKey.new()
	key.keycode = code
	var shortcut = Shortcut.new()
	shortcut.events = [key]
	button.shortcut = shortcut
	button.shortcut_in_tooltip = false

func _context(stack, index:int, stage:int):
	var entry = Book.db.stories[index]
	match stage:
		0:
			app.text(stack,People.identity(index) + "   ·   " + Book.pick("生日 %d/%d","Birthday %d/%d") % [entry[1],entry[2]],19,app.TEAL,true)
		1:
			app.text(stack,Book.word(People.CLUE_NAMES[index]) + "   ·   " + People.relative(index),20,app.TEAL,true)
			app.text(stack,People.FAMILY[index][2 + Book.locale],20,app.INK,true)
		2:
			app.text(stack,Book.place(entry[0]) + "   ·   " + entry[10 + Book.locale],20,app.TEAL,true)
		4:
			app.text(stack,Book.word(Moments[index][1]) + "   ·   " + Book.word(Moments[index][2]),19,app.TEAL,true)
		5:
			if _promise(index): app.text(stack,_promise(index),20,app.TEAL,true)

func _chat(index:int, remote:bool) -> Callable:
	return Callable(app,"chat").bind(index,"",-1,remote)

func story(index:int, remote:bool):
	if index not in range(25): return
	var stage = int(Book.hero.chapter[index])
	var gate = _gate(index)
	if gate == "":
		_talk(index,remote,stage,false)
		return
	var stack = app.panel(_title(index) + "   ·   %d/6" % stage,_chat(index,remote),1010,580)
	var entry = Book.db.stories[index]
	app.text(stack,Book.pick("生日 %d/%d","Birthday %d/%d") % [entry[1],entry[2]],19,app.TEAL)
	if gate == "done":
		_say(stack,index,1,entry[14 + Book.locale])
		_inscription(stack,index)
	else:
		app.text(stack,hint(index),23,app.INK,true)
		if stage == 5 and _promise(index):
			app.text(stack,_promise(index),20,app.TEAL,true)
		if gate in ["clue","place"]:
			app.action(stack,"➜  " + Book.place(entry[0]),_visit.bind(weakref(stack),Book.hero,index,gate),true)
		elif gate == "chat":
			app.action(stack,Book.pick("聊聊","Chat"),_chat(index,remote),true)
	if stage > 0:
		_archive(stack,index,story.bind(index,remote))

func _visit(panel:WeakRef, hero:Dictionary, index:int, gate:String):
	var stack = panel.get_ref()
	if stack and stack.is_inside_tree() and is_same(hero,Book.hero) and gate == _gate(index):
		app.change_area(Book.db.stories[index][0])

func _talk(index:int, remote:bool, stage:int, asked:bool):
	var stack = app.panel(_title(index) + "   ·   " + _label(stage),_chat(index,remote),1060,584)
	var scene = _scene(index,stage)
	_context(stack,index,stage)
	# 按钮仅对当前人物、当前存档和这一张仍在树中的面板有效。
	var turn = {"panel":weakref(stack),"hero":Book.hero,"day":int(Book.hero.day),"index":index,"stage":stage,"remote":remote}
	if not asked:
		var earlier = _past(index,stage - 1)
		var opening = _opening(index,stage)
		var mood = OPEN_MOODS[index] if stage == 0 else People.emotion(index,opening,earlier[0] if earlier else 7)
		_say(stack,index,mood,opening)
		app.text(stack,Book.pick("我","Me") + ("" if app.touch_mode() else "   ·   Enter"),18,app.TEAL)
		_key(app.action(stack,Book.word(scene[0]),_ask.bind(turn),true),KEY_ENTER)
		return
	_mine(stack,Book.word(scene[0]))
	_say(stack,index,[7,6,11,9,7,1][stage],_line(index,stage))
	var keys = "" if app.touch_mode() else "   ·   1 / 2"
	app.text(stack,Book.pick("选一句回应   ·   20 分钟","Choose a reply   ·   20 min") + keys,18,app.TEAL)
	for choice in 2:
		var button = app.action(stack,Book.word(scene[1 + choice][2]),_choose.bind(turn,choice))
		_key(button,KEY_1 if choice == 0 else KEY_2)

func _current(turn:Dictionary) -> bool:
	var stack = turn.panel.get_ref()
	if not stack or not stack.is_inside_tree() or not is_same(turn.hero,Book.hero): return false
	if Book.hero.day != turn.day or Book.hero.chapter[turn.index] != turn.stage: return false
	return _gate(turn.index) == ""

func _ask(turn:Dictionary):
	if _current(turn):
		_talk(turn.index,turn.remote,turn.stage,true)

func _choose(turn:Dictionary, choice:int):
	if not _current(turn) or choice not in [0,1]: return
	var index:int = turn.index
	var stage:int = turn.stage
	var h = Book.hero
	var previous = _past(index,stage - 1)
	var branch = _scene(index,stage)[1 + choice]
	# 保留每章的原基础收益。默契路线在下次兑现为信任，尊重路线兑现为成长。
	var trust = 1 + int(not previous.is_empty() and previous[1] == "bond")
	var growth = 2 + int(not previous.is_empty() and previous[1] == "respect")
	if not h.has("chapters"): h.chapters = fresh()
	var key = str(index)
	var pages = h.chapters.pages.get(key,[])
	pages.append([stage,int(h.day),choice])
	h.chapters.pages[key] = pages
	if stage == 1: h.response[index] = choice + 1
	if stage == 4: h.promise[index] = choice + 1
	h.storyDay[index] = int(h.day)
	h.chapter[index] = stage + 1
	h.hearts[index] += 1
	h.trust[index] += trust
	h.growth[index] += growth
	h[branch[1]][index] += 1
	Book.remember(index,_line(index,stage))
	Book.remember(index,Book.word(branch[3]))
	Book.advance(20)
	app.School.process_time()
	var saved = Book.save()
	var back = _chat(index,turn.remote) if h.school.pending < 0 else Callable(app,"teacher")
	var stack = app.panel(_title(index) + "   ·   " + _label(stage),back,1060,584)
	_mine(stack,Book.word(branch[2]))
	_say(stack,index,branch[0],Book.word(branch[3]))
	var relation = Book.pick("默契","Bond") if branch[1] == "bond" else Book.pick("尊重","Respect")
	app.text(stack,Book.pick("友情 +1    信任 +%d    成长 +%d    ","Friendship +1    Trust +%d    Growth +%d    ") % [trust,growth] + relation + " +1",19,app.TEAL,true)
	if not saved:
		app.text(stack,Book.pick("自动保存失败。进度仍在，请在离开游戏前手动保存。","Autosave failed. Please save manually before quitting."),20,app.RED,true)
	if stage == 5:
		_inscription(stack,index)
	elif stage == 4:
		app.text(stack,Book.pick("毕业后","After graduation") + "   ·   " + _promise(index),20,app.TEAL,true)
	elif stage == 0 and index not in h.clues:
		app.text(stack,Book.pick("线索","Clue") + "   ·   " + Book.place(Book.db.stories[index][0]) + "   ·   " + Book.word(People.CLUE_NAMES[index]),20,app.TEAL,true)
	elif stage == 1:
		app.text(stack,Book.pick("下次见面","Next meeting") + "   ·   " + Book.place(Book.db.stories[index][0]),20,app.TEAL,true)
	var next = Book.pick("继续","Continue") if h.school.pending < 0 else Book.pick("回应老师","Answer the teacher")
	_key(app.action(stack,next,back,true),KEY_ENTER)

func history(stack, index:int):
	if index not in range(25) or Book.hero.chapter[index] == 0: return
	_archive(stack,index,Callable(app,"history").bind(index))

func _archive(stack, index:int, back:Callable):
	app.text(stack,Book.pick("个人故事回忆","Story memories") + "   ·   " + Book.db.stories[index][4 + Book.locale],21,app.RED,true)
	var row = app.flow(stack)
	for stage in Book.hero.chapter[index]:
		app.action(row,"%d  " % (stage + 1) + Book.word(STEPS[stage]),_read.bind(index,stage,back))

func _read(index:int, stage:int, back:Callable):
	if stage < 0 or stage >= Book.hero.chapter[index]: return
	var stack = app.panel(_title(index) + "   ·   " + _label(stage),back,1020,640)
	var page = _page(index,stage)
	if not page:
		# 老版本没有逐章选择，显示当时能确定的内容。
		app.text(stack,Book.pick("旧日记","Earlier journal"),19,app.TEAL)
		if stage == 4:
			app.text(stack,_promise(index) if _promise(index) else Book.pick("一起聊过毕业以后的日子。","We talked about life after graduation."),23,app.INK,true)
		else:
			app.text(stack,Book.db.stories[index][STORY_FIELDS[stage] + Book.locale],23,app.INK,true)
		if stage == 1 and Book.hero.response[index] in [1,2]:
			_mine(stack,Book.pick("我会等你","Take your time") if Book.hero.response[index] == 1 else Book.pick("我们一起想办法","Let’s make a plan"))
		return
	var date = Book.calendar(page[1])
	var scene = _scene(index,stage)
	var branch = scene[1 + page[2]]
	app.text(stack,"%d / %d / %d" % [date.year,date.month,date.num],19,app.TEAL)
	_context(stack,index,stage)
	app.text(stack,Book.person(index) + "   ·   " + _opening(index,stage),21,app.INK,true)
	_mine(stack,Book.word(scene[0]))
	app.text(stack,Book.person(index) + "   ·   " + _line(index,stage),21,app.INK,true)
	_mine(stack,Book.word(branch[2]))
	_say(stack,index,branch[0],Book.word(branch[3]))
	if stage == 5:
		_inscription(stack,index)
	elif stage + 1 < Book.hero.chapter[index]:
		app.action(stack,Book.pick("下一章","Next chapter"),_read.bind(index,stage + 1,back))
