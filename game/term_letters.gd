extends RefCounted

const Lines=preload("res://game/letter_lines.gd")
const Days=preload("res://game/episodes_days.gd")
const Together=preload("res://game/together_data.gd")
# Offsets from Book.START (2026-09-07). The specified dates are fixed, even
# when the school moves an exam to Monday. Year two includes Feb 29, 2028.
const DEADLINES=[99,259,464,625,830,990,1195,1355]
const BELL=900
const COUNT=25
const PER_PAGE=5
const ORIGINAL_CAST=[0,5,17,7,3,24,2,19,21,23]

var app
var stack:VBoxContainer
var tabs:Array[Button]=[]
var pages:Array[Button]=[]
var papers:VBoxContainer
var heading:Label
var summary:Label
var previous:Button
var following:Button
var term:int
var page:int

func setup(owner):
	app=owner

static func fresh() -> Dictionary:
	return {"terms":[]}

static func valid(state) -> bool:
	if not state is Dictionary or state.size()!=1 or not state.get("terms") is Array:return false
	if state.terms.size()>DEADLINES.size():return false
	for i in state.terms.size():
		var bundle=state.terms[i]
		if not bundle is Dictionary or bundle.size()!=3 or not bundle.get("read") is bool:return false
		if not bundle.get("day") is int or bundle.day!=DEADLINES[i]:return false
		if not bundle.get("notes") is Array or bundle.notes.size()!=COUNT:return false
		for note in bundle.notes:
			if not note is Array or note.size()!=3 or not note[0] is int or note[0]<-10 or note[0]>10:return false
			for n in [1,2]:
				var line=note[n]
				if not line is String or line.length()>400 or line.strip_edges().is_empty():return false
				if "\n" in line or "\r" in line or "\t" in line:return false
	return true

# Reconstruct skipped bells from dated evidence. Never move the game clock,
# apply goodwill, or use a newer relationship to write an earlier term.
static func _score(who:int,until:int,edge:Array) -> int:
	if until==Book.hero.day:return Book.Feelings.value(who,-1)
	var points:int=Book.Feelings._initial(who,-1)
	if edge and edge[1]<=until:points=Book.Feelings._aged(edge,until)
	return clampi(int(points/10.0),-10,10)

static func _episodes(start:int,until:int,memories:Dictionary):
	var journal:Dictionary=Book.hero.get("agenda",{}).get("entries",{})
	if journal.is_empty():return
	for entry in Days.timeline(journal,until):
		if entry.day<start:continue
		var id:int=entry.event
		var who:int=ORIGINAL_CAST[id] if id<Days.ORIGINAL else Days.Stories.MORE[id-Days.ORIGINAL][0]
		var arc:Array=Days.Stories.ARCS[id][entry.part]
		var echo:Array=arc[entry.choice if entry.part==0 else 5+entry.choice].duplicate()
		# A few follow-up scenes mention a third classmate by name.
		for person in Book.db.people:
			echo[0]=echo[0].replace(person[0],"有位同学")
			echo[1]=echo[1].replace(person[1],"A classmate" if echo[1].begins_with(person[1]) else "a classmate")
		memories[who]=echo

static func _stories(start:int,until:int,memories:Dictionary):
	var missed:Dictionary={}
	for event in Book.hero.get("together",{}).get("album",[]):
		var day:int=event[0]
		if day>until or event[1]==1:continue
		var story:int=event[2]
		if event[1]==0 and event[3]==4:missed[story]=true
		if day<start:continue
		var choice:int=event[3] if event[1]==0 else 0
		if event[1]==2 and missed.has(story):choice=5
		for who in Together.GROUPS[story]:
			memories[who]=Lines.story_line(who,story,choice)

static func _memories(start:int,until:int) -> Dictionary:
	var h=Book.hero
	var memories:Dictionary={}
	var plans:Dictionary={}
	var done:Array=h.get("field",{}).get("done",[])
	for who in COUNT:
		var edge:Array=h.get("feelings",{}).get(Book.Feelings._key(who,-1),[])
		if edge and edge[1]>=start and edge[1]<=until and edge[2]<Lines.REACTIONS.size():
			memories[who]=Lines.REACTIONS[edge[2]]
		if who<done.size() and done[who]>=start and done[who]<=until:
			memories[who]=Lines.INVITE[who%Lines.INVITE.size()]
		var late:int=h.get("circle",{}).get("people",{}).get(str(who),{}).get("late",-1)
		if late>=start and late<=until:plans[who]=Lines.PLANS[3]
	for event in h.get("circle",{}).get("log",[]):
		if event[0]<start or event[0]>until or not Lines.PLANS.has(event[2]):continue
		var code:int=event[2]
		if code in [3,4]:plans[event[1]]=Lines.PLANS[code]
		else:memories[event[1]]=Lines.PLANS[code]
	_episodes(start,until,memories)
	_stories(start,until,memories)
	# A later reconciliation replaces the missed meeting, even in a busy term.
	memories.merge(plans,true)
	return memories

static func _seal(index:int) -> Dictionary:
	var until:int=DEADLINES[index]
	var start:int=0 if index==0 else DEADLINES[index-1]+1
	var memories:=_memories(start,until)
	var notes:Array=[]
	var rng:=RandomNumberGenerator.new()
	rng.randomize()
	for who in COUNT:
		var edge:Array=Book.hero.get("feelings",{}).get(Book.Feelings._key(who,-1),[])
		var score:=_score(who,until,edge)
		var note:=Lines.write(who,index,score,memories.get(who,[]))
		# A local shuffle leaves the game's random stream alone. The archive
		# contains no author ID, roster order, portrait or mutable references.
		notes.insert(rng.randi_range(0,notes.size()),note)
	return {"day":until,"read":false,"notes":notes}

static func sync():
	var h=Book.hero
	if not h.has("letters"):h.letters=fresh()
	var terms:Array=h.letters.terms
	while terms.size()<DEADLINES.size():
		var day:int=DEADLINES[terms.size()]
		if h.day<day or (h.day==day and h.time<BELL):break
		terms.append(_seal(terms.size()))

func has_new() -> bool:
	sync()
	for bundle in Book.hero.letters.terms:
		if not bundle.read:return true
	return false

const TONES=[["讨厌","Dislike"],["有隔阂","Uneasy"],["观望","Unsure"],["喜欢","Fond"],["很喜欢","Very fond"]]
const INKS=[Color("53467d"),Color("385c86"),Color("775742"),Color("9d423f"),Color("922548")]
const TINTS=[Color("e6def8"),Color("dcecf6"),Color("ffedc2"),Color("ffe2bf"),Color("ffd6d7")]

func _row(parent:Node,gap:int) -> HBoxContainer:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",gap)
	parent.add_child(row)
	return row

func _button(parent:Node,id:String,caption:String,callback:Callable,hotkey:int=0) -> Button:
	var b:Button=app.action(parent,caption,callback)
	b.name=id
	b.custom_minimum_size=Vector2(65,50)
	b.focus_mode=Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size",18)
	var rim:=StyleBoxFlat.new()
	rim.draw_center=false
	rim.border_color=Color("1b877f")
	rim.set_border_width_all(3)
	rim.set_corner_radius_all(9)
	rim.set_expand_margin_all(2)
	b.add_theme_stylebox_override("focus",rim)
	if hotkey:
		var event:=InputEventKey.new()
		event.keycode=hotkey
		b.shortcut=Shortcut.new()
		b.shortcut.events=[event]
		b.tooltip_text=caption+"  ·  "+OS.get_keycode_string(hotkey)
	return b

func _paint(b:Button,chosen:bool):
	var fill:Color=app.TEAL if chosen else app.PAPER
	var style:StyleBoxFlat=app.skin(fill)
	style.content_margin_left=7
	style.content_margin_right=7
	b.add_theme_stylebox_override("normal",style)
	b.add_theme_color_override("font_color",app.PAPER if chosen else app.INK)

func _title(index:int) -> String:
	var year:=floori(index/2.0)
	var grade:String=Book.word(Book.db.grades[year])
	if Book.locale==0:return grade+("上" if index%2==0 else "下")
	return "Y%d %s"%[year+1,"Fall" if index%2==0 else "Spring"]

func _date(index:int) -> String:
	var d:Dictionary=Book.calendar(DEADLINES[index])
	return "%04d/%02d/%02d"%[d.year,d.month,d.num]

func open(back:Callable):
	sync()
	var terms:Array=Book.hero.letters.terms
	stack=app.panel(Book.pick("期末匿名信箱","Anonymous term letters"),back if back.is_valid() else Callable(app,"hud"),1216,690)
	stack.name="TermLetters"
	stack.add_theme_constant_override("separation",9)
	var rail:=_row(stack,9)
	rail.alignment=BoxContainer.ALIGNMENT_CENTER
	tabs.clear()
	pages.clear()
	term=-1
	for i in DEADLINES.size():
		var tab:=_button(rail,"Term%d"%i,_title(i),_select.bind(i))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.x=130
		tab.disabled=i>=terms.size()
		tab.tooltip_text=_date(i)+"   15:00"
		if tab.disabled:
			tab.add_theme_stylebox_override("disabled",app.skin(Color("ebdec5"),Color("bca58e")))
			tab.add_theme_color_override("font_disabled_color",Color("7b6554"))
		elif not terms[i].read:
			term=i
			tab.icon=app.ui_icons.texture("letter",1)
			tab.accessibility_name=_title(i)+Book.pick("，未拆封",", unopened")
		tabs.append(tab)
	if terms.is_empty():
		_empty()
		return
	var head:=_row(stack,16)
	heading=app.text(head,"",20,app.TEAL)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	summary=app.text(head,"",18,app.INK)
	papers=app.column(stack)
	papers.name="Slips"
	papers.add_theme_constant_override("separation",8)
	var nav:=_row(stack,14)
	nav.alignment=BoxContainer.ALIGNMENT_CENTER
	previous=_button(nav,"Previous",Book.pick("上一页","Previous"),_turn.bind(-1),KEY_PAGEUP)
	for i in range(0,COUNT,PER_PAGE):
		var page_id:=floori(i/float(PER_PAGE))
		pages.append(_button(nav,"Page%d"%page_id,str(page_id+1),_show.bind(page_id)))
	following=_button(nav,"Next",Book.pick("下一页","Next"),_turn.bind(1),KEY_PAGEDOWN)
	for b in [previous,following]:b.custom_minimum_size.x=146
	_select(term if term>=0 else terms.size()-1)
	if not DisplayServer.is_touchscreen_available():tabs[term].grab_focus()

func _empty():
	var blank:VBoxContainer=app.column(stack)
	blank.custom_minimum_size.y=430
	blank.alignment=BoxContainer.ALIGNMENT_CENTER
	var icon:=TextureRect.new()
	icon.texture=app.ui_icons.texture("letter",5)
	icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	blank.add_child(icon)
	var title:Label=app.text(blank,Book.pick("第一封信还在路上","Your first envelope is on its way"),25,app.RED)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var hint:Label=app.text(blank,Book.pick("每年 12 月 15 日和 5 月 24 日放学后，来拆同学们的匿名纸条。","Come back after school on December 15 and May 24 for unsigned notes from your classmates."),20,app.INK,true)
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var due:Label=app.text(blank,_date(0)+"   ·   15:00",21,app.TEAL)
	due.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func _select(index:int):
	var terms:Array=Book.hero.letters.terms
	if index<0 or index>=terms.size() or not stack.is_inside_tree():return
	term=index
	var bundle:Dictionary=terms[term]
	bundle.read=true
	tabs[term].icon=null
	tabs[term].accessibility_name=_title(term)
	for i in terms.size():_paint(tabs[i],i==term)
	var totals:=[0,0,0]
	for note in bundle.notes:totals[signi(note[0])+1]+=1
	heading.text=_date(term)+Book.pick("   ·   放学收信   /   25 张匿名纸条","   ·   After school   /   25 unsigned notes")
	summary.text=Book.pick("喜欢 %d     观望 %d     有隔阂或讨厌 %d","Fond %d     Unsure %d     Uneasy or dislike %d")%[totals[2],totals[1],totals[0]]
	_show(0)

func _turn(delta:int):
	_show(page+delta)

func _show(index:int):
	if index<0 or index>=pages.size() or not stack.is_inside_tree():return
	page=index
	for item in papers.get_children():
		papers.remove_child(item)
		item.queue_free()
	var notes:Array=Book.hero.letters.terms[term].notes
	for i in PER_PAGE:_paper(notes[page*PER_PAGE+i])
	for i in pages.size():_paint(pages[i],page==i)
	previous.disabled=page==0
	following.disabled=page==pages.size()-1

func _paper(note:Array):
	var mood:=Lines.tone(note[0])
	var paper:=PanelContainer.new()
	paper.custom_minimum_size.y=74
	var style:StyleBoxFlat=app.skin(Color("fffdf2"),Color("ceb599"))
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.shadow_color=Color("65443336")
	style.shadow_offset=Vector2(1,3)
	style.set_content_margin_all(6)
	style.content_margin_left=24
	style.content_margin_right=24
	paper.add_theme_stylebox_override("panel",style)
	paper.draw.connect(_stationery.bind(paper,mood))
	papers.add_child(paper)
	var row:=_row(paper,27)
	var label:Label=app.text(row,Book.word(TONES[mood]),18,INKS[mood])
	label.custom_minimum_size.x=113
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var words:String=note[1+Book.locale]
	var message:Label=app.text(row,words,19,app.INK,true)
	message.name="Message"
	message.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	paper.accessibility_name=label.text+"   "+words

func _stationery(paper:PanelContainer,mood:int):
	var center:=floorf(paper.size.y*.5)
	var right:=paper.size.x
	paper.draw_rect(Rect2(4,4,5,paper.size.y-8),INKS[mood])
	paper.draw_rect(Rect2(23,center-18,115,36),TINTS[mood])
	for y in range(-15,16,6):
		for x in [20,138]:paper.draw_rect(Rect2(x,center+y,3,3),TINTS[mood])
	paper.draw_rect(Rect2(150,3,2,paper.size.y-6),Color("e8b8a9"))
	for y in [center-15,center+15]:
		paper.draw_rect(Rect2(right-17,y-3,6,6),Color("decab0"))
		paper.draw_rect(Rect2(right-16,y-2,4,4),Color("af9077"))
