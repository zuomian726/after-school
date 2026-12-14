extends RefCounted

const Cards=preload("res://game/quiz_cards.gd")
const Stage=preload("res://game/quiz_stage.gd")
const GROUPS=[4,6]
var app
var back:Callable
var hero:Dictionary
var day:int
var card:Array
var selected:=[-1,-1]
var buttons:=[[],[]]
var fields:Array=[]
var submit:Button
var notice:Label
var stage:Control
var runner:Control
var panel:Control
var revision:=0
var paused:=false
var unsaved:=false

func setup(owner):
	app=owner

func open(return_to:Callable):
	back=return_to if return_to.is_valid() else app.hud
	if not is_same(hero,Book.hero) or day!=Book.hero.day:unsaved=false
	hero=Book.hero
	day=hero.day
	card=Cards.CARDS[day%Cards.CARDS.size()]
	selected=[-1,-1]
	_show()

func _done() -> bool:
	return hero.props.get("quiz_day",-1)==day

func _active(token:int) -> bool:
	return token==revision and is_instance_valid(panel) and panel.is_inside_tree() and app.panel_root==panel and is_same(hero,Book.hero) and day==hero.day

func _button(parent:Node,caption:String,action:Callable,primary:=false) -> Button:
	var b:Button=app.action(parent,caption,action,primary)
	b.focus_mode=Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size",20)
	b.custom_minimum_size.y=54
	return b

func _row(parent:Node,gap:=12) -> HBoxContainer:
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",gap)
	parent.add_child(line)
	return line

func _show(typing:=false,message:=""):
	revision+=1
	var done=_done()
	var theme:int=card[1]
	if done:
		var answer=clampi(hero.props.get("quiz_pick",0),0,8)
		selected=[answer/3,answer%3]
		theme=(theme+(2 if selected[1]==2 else 1))%3
	var title=Book.pick("今日特别问答","Daily special")+"  /  "+Book.word(card[2])
	var stack=app.panel(title,back,1210,684)
	panel=app.panel_root
	var scroll:ScrollContainer=stack.get_parent()
	scroll.follow_focus=true
	var line=_row(stack,24)
	var left=VBoxContainer.new()
	left.add_theme_constant_override("separation",10)
	line.add_child(left)
	left.custom_minimum_size.x=348
	app.text(left,Book.person(card[0])+"   /   "+Book.clock(hero.time),23,app.arcade.INK)
	stage=Stage.new()
	stage.setup(card[0],card[1],selected[1] if done else -1)
	left.add_child(stage)
	var tip=Book.pick("每日一题，不限时。提交前可随时离开。","One a day. No timer. Leave freely before confirming.")
	if done:tip=Book.pick("今天已作答。回看不会重复改变好感，明天再见！","Already answered. Reviewing is free. See you tomorrow!")
	app.text(left,tip,18,app.TEAL,true)
	var motion=_button(left,"",_motion.bind(revision))
	motion.name="Motion"
	var body=app.column(line)
	body.add_theme_constant_override("separation",10)
	app.text(body,Book.word(card[3]),22,app.arcade.INK,true)
	buttons=[[],[]]
	fields=[]
	if done:_receipt(body)
	elif typing:_typing(body)
	else:_choices(body,message)
	app.arcade.decorate(stack,theme,0)
	var bar=panel.get_child(0).get_child(0)
	runner=bar.get_node("Streak")
	for b in bar.get_children():
		if b is Button:b.focus_mode=Control.FOCUS_ALL
	_apply_motion(motion)
	if not done and not typing:_refresh(message)
	if typing and not done:fields[0].grab_focus.call_deferred()

func _motion(token:int):
	if not _active(token):return
	paused=not paused
	_apply_motion(stage.get_parent().get_node("Motion"))

func _apply_motion(control:Button):
	stage.set_process(not paused)
	runner.set_process(not paused)
	control.text=Book.pick("继续动画","Resume motion") if paused else Book.pick("暂停动画","Pause motion")

func _order(group:int,slot:int) -> int:
	# Shuffle each row separately so neither the fact nor the kind reply has a fixed key.
	var offset:int=(day+1) if group==0 else (day/3+2)
	return posmod(offset+slot*(1 if (day+group)%2==0 else -1),3)

func _heading(group:int) -> String:
	return Book.pick("① 你的答案","1. Your answer") if group==0 else Book.pick("② 你会怎么做？这会影响好感","2. How do you respond? This affects hearts.")

func _choices(body:Node,message:String):
	for group in 2:
		app.text(body,_heading(group),19,app.RED)
		var row=_row(body) if group==0 else body
		for slot in 3:
			var idx=_order(group,slot)
			var key=slot+group*3+1
			var b=_button(row,"",_choose.bind(group,idx,revision))
			b.name="Option%d"%key
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if group==1:b.alignment=HORIZONTAL_ALIGNMENT_LEFT
			app.town.hotkey(b,KEY_0+key)
			b.set_meta("answer",idx)
			buttons[group].append(b)
	notice=app.text(body,message,18,app.TEAL,true)
	var actions=_row(body)
	_button(actions,Book.pick("自己输入","Type my answer"),_switch.bind(true,revision)).name="Type"
	submit=_button(actions,Book.pick("确认提交","Confirm answer"),_commit.bind(revision),true)
	submit.name="Confirm"
	submit.add_theme_color_override("font_disabled_color",Color("44394c"))
	submit.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _refresh(message:=""):
	for g in 2:
		for slot in 3:
			var b:Button=buttons[g][slot]
			var idx:int=b.get_meta("answer")
			var chosen=idx==selected[g]
			b.text=("%d  "%(g*3+slot+1))+("● " if chosen else "")+Book.word(card[GROUPS[g]][idx])
			b.accessibility_name=(Book.pick("已选，","Selected, ") if chosen else "")+b.text
			b.accessibility_description=_heading(g)
			var paint=b.get_theme_stylebox("normal").duplicate()
			paint.bg_color=app.arcade.SKY if chosen else app.arcade.PAPER
			b.add_theme_stylebox_override("normal",paint)
	submit.disabled=-1 in selected
	notice.text=message if message else Book.pick("点选或按 1–3 和 4–6，各选一项。","Tap or press 1–3 and 4–6. Choose one per row.")
	if not submit.disabled:
		notice.text=Book.pick("请核对两项选择，再确认提交。","Review both selections before confirming.")
		if selected[1]==2:notice.text=Book.pick("这个做法可能让对方难过。提交前可以改选。","This may hurt their feelings. You can still change it.")
	notice.add_theme_color_override("font_color",app.RED if selected[1]==2 or message else app.TEAL)

func _choose(group:int,idx:int,token:int):
	if not _active(token) or _done():return
	selected[group]=idx
	_refresh()

func _switch(typing:bool,token:int):
	if _active(token) and not _done():_show(typing)

func _typing(body:Node):
	app.text(body,Book.pick("每栏写一句或几个关键词。已点选的可以留空，识别后还能修改。","Use a phrase or keywords per field. Leave a field blank to keep a selection. Review before sending."),18,app.TEAL,true)
	for g in 2:
		var index:int=selected[g] if selected[g]>=0 else (_order(g,0) if g==0 else 1)
		var example=Book.word(card[GROUPS[g]][index])
		app.text(body,_heading(g),19,app.RED)
		var field=LineEdit.new()
		field.name="Input%d"%g
		field.max_length=96
		field.custom_minimum_size.y=56
		field.add_theme_font_size_override("font_size",20)
		field.placeholder_text=(Book.pick("已选 ","Selected · ") if selected[g]>=0 else (Book.pick("例如，我猜是","For example, I think it is ") if g==0 else Book.pick("例如，我会","For example, I would ")))+example
		field.accessibility_name=_heading(g)
		field.accessibility_description=field.placeholder_text
		body.add_child(field)
		fields.append(field)
	fields[0].text_submitted.connect(func(_s):fields[1].grab_focus())
	fields[1].text_submitted.connect(func(_s):_review(revision))
	notice=app.text(body,Book.pick("只识别选项含义，不保存输入的文字。","Only matched choices are saved. Your text stays private."),18,app.TEAL,true)
	var actions=_row(body)
	_button(actions,Book.pick("返回点选","Use choices"),_switch.bind(false,revision)).name="Choices"
	var check=_button(actions,Book.pick("识别并核对","Review matches"),_review.bind(revision),true)
	check.name="Review"
	check.size_flags_horizontal=Control.SIZE_EXPAND_FILL

# A match only preselects an option. Reject competing intents, negations and
# English substrings (e.g. “me” in “someone”). Never submit on text entry.
static func identify(raw:String,options:Array) -> int:
	var s=raw.strip_edges().to_lower().replace("’","'")
	if s.is_empty():return -1
	for i in 3:
		if s==options[i][0] or s==options[i][1].to_lower().replace("’","'"):return i
	for mark in ["，","。","、","！",",",".","!",";","；","“","”","-"]:
		s=s.replace(mark," ")
	s=s.strip_edges()
	# Preserve explicit privacy phrases before rejecting ambiguous negations.
	# A bare "not" must never turn "do not post" into "post".
	for phrase in options[0][2].split("|",false):
		if phrase.begins_with("不"):s=s.replace(phrase," "+options[0][0]+" ")
	for deny in ["不","别","没","拒绝","或者","还是","?","？","n't"," not "," never "," or "," no "," avoid "]:
		if (" "+s+" ").contains(deny):return -1
	var found=-1
	var boundary=RegEx.new()
	boundary.compile("[^a-z0-9']+")
	var words=" "+boundary.sub(s," ",true)+" "
	for i in 3:
		var option:Array=options[i]
		var phrases=Array(option[2].split("|",false))
		phrases.append_array([option[0],option[1].to_lower()])
		for term in phrases:
			var hit:bool=false
			if term.unicode_at(0)<128:
				hit=words.contains(" "+term+" ")
			elif term.length()>1:
				hit=s.contains(term)
			else:
				hit=s==term or s.ends_with("是"+term) or s.ends_with("选"+term) or s.ends_with("有"+term) or s.ends_with("剩"+term)
			if hit:
				if found>=0 and found!=i:return -1
				found=i
				break
	return found

func _review(token:int):
	if not _active(token) or _done():return
	var matches=selected.duplicate()
	var missing=-1
	for g in 2:
		var input:String=fields[g].text.strip_edges()
		if input:matches[g]=identify(input,card[GROUPS[g]])
		if matches[g]<0 and missing<0:missing=g
	selected=matches
	if missing>=0:
		notice.text=(Book.pick("没看懂答案。","Unclear answer. ") if missing==0 else Book.pick("没看懂做法。","Unclear response. "))+Book.pick("请只写一种意思，或返回点选。尚未提交。","Try one idea or use choices. Nothing submitted.")
		notice.add_theme_color_override("font_color",app.RED)
		fields[missing].accessibility_description=notice.text
		fields[missing].grab_focus()
		return
	_show()

func _delta() -> int:
	if selected[1]==2:return -10
	if selected[1]==1:return 0
	return 10 if selected[0]==0 else 3

func _commit(token:int):
	if not _active(token) or _done() or -1 in selected or fields:return
	submit.disabled=true
	var who:int=card[0]
	var before=Book.Feelings.points(who)
	# Stamp before relationship callbacks. Save the actual clamped change for replays.
	hero.props.quiz_day=day
	hero.props.quiz_pick=selected[0]*3+selected[1]
	var reason=Book.Feelings.TEAM if card[1]==2 else Book.Feelings.KINDNESS
	if selected[1]==2:reason=Book.Feelings.SECRET if who in [0,17,23] else Book.Feelings.ARGUE
	Book.Feelings.change(who,-1,_delta(),reason)
	hero.props.quiz_before=before+100
	hero.props.quiz_after=Book.Feelings.points(who)+100
	unsaved=not Book.save()
	_show()

func _receipt(body:Node):
	var correct=selected[0]==0
	var result=Book.pick("答对了","Correct") if correct else Book.pick("答错了","Incorrect")
	app.text(body,result+"   /   "+Book.word(card[4][selected[0]]),24,app.TEAL if correct else app.RED,true)
	app.text(body,Book.pick("正确答案是 ","Answer · ")+Book.word(card[4][0])+"   ·   "+Book.word(card[5]),20,app.arcade.INK,true)
	app.text(body,Book.pick("你的做法  ·  ","Your response  ·  ")+Book.word(card[6][selected[1]]),19,app.TEAL,true)
	app.text(body,Book.person(card[0])+"  “"+Book.word(card[7][selected[1]])+"”",22,app.arcade.INK,true)
	var before:int=hero.props.get("quiz_before",100)-100
	var after:int=hero.props.get("quiz_after",100)-100
	var delta=after-before
	var diff=Book.pick("不变","unchanged") if delta==0 else ("+" if delta>0 else "")+"%.1f"%(delta/10.0)
	app.text(body,Book.pick("好感 ","Hearts ")+diff+"     %.1f → %.1f"%[before/10.0,after/10.0],24,app.RED,true)
	var why=Book.pick("你顾及了对方的感受。","You respected their feelings.")
	if selected[1]==1:why=Book.pick("只谈事情本身，好感没有变化。","You stuck to the facts. Hearts stayed the same.")
	if selected[1]==2:why=Book.pick("对方不喜欢这种做法。","They felt uncomfortable with that response.")
	if delta!=_delta():why+=Book.pick(" 已达好感上限、下限或当日限额。"," A daily or overall limit applied.")
	app.text(body,why,18,app.arcade.INK,true)
	if unsaved:
		_button(body,Book.pick("保存失败，重试保存","Save failed · Retry save"),_retry.bind(revision),true)
	else:
		_button(body,Book.pick("结束问答","Done"),back,true).name="Done"

func _retry(token:int):
	if _active(token) and _done() and unsaved:
		unsaved=not Book.save()
		_show()
