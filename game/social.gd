extends "res://game/ties.gd"

const SharedSocial=preload("res://game/together_social.gd")
const Transfer=preload("res://game/transfer.gd")
const Attitude=Transfer.Disposition
var _incident_note:Label
var _protest:Button
const MessageInput=preload("res://game/voices_input.gd")
const LocalChat=preload("res://game/voices_local.gd")
const VoiceStyle=preload("res://game/voice_style.gd")
var _use_relay:bool:
	get:return Relay.is_enabled() and not OS.has_feature("offline_only")
	set(value):
		# Enabling requires a fresh key and an explicit action in Settings.
		if not value:Relay.disable()
var _pending_chat:Dictionary={}
var _chat_state:Dictionary={}
var _said:Label
var _invitation:Label
var _chat_options:Control
var _chat_urgent:Control
var _chat_detail:Label
var _heart_link:Button
var _heart_back:Callable
var _relationship_buttons:Array=[]
var _chat_activity:String
var _chat_topics:Control
var _reply_row:HBoxContainer
var _reply_generation=0
var speaker=-1
var speech:Label
var expression
var input:LineEdit
var typing:Label

func transfer_opening(index:int=0) -> Array:
	return Transfer.opening(index)

func chat(index:int,line:String="",mood:int=-1,remote=false,offer:Callable=Callable()):
	if index<0 or index>=85:return
	if _pending_chat and not is_same(_pending_chat.state,hero):_pending_chat={}
	_chat_state=hero
	world.schedule.refresh()
	speaker=index
	remote_chat=remote
	var activity=world.schedule.current[index]
	var greeting=People.opening(index,activity)
	if line.is_empty():
		var fresh=voices.line(index,activity)
		if fresh:greeting=fresh
	var phrase=greeting[0] if line.is_empty() else line
	var feeling=People.emotion(index,phrase,greeting[1]) if mood<0 else mood
	if line.is_empty() and Transfer.stage(index)==Transfer.GUARDED and phrase in [Transfer.phrase(index,0),Transfer.phrase(index,1)]:
		feeling=Transfer.reserved(index)
	var shared=SharedSocial.memory(index)
	var shared_greeting=not Attitude.wary(index) and not shared.is_empty() and line.is_empty() and not offer.is_valid() and not hero.calls.has(str(index)) and activity.get("gathering",false) and not Transfer.unsettled(index) and not (index==0 and hero.guide==1)
	if shared_greeting:
		phrase=shared[0]
		feeling=shared[1]
	if line.is_empty() and not offer.is_valid() and Attitude.enemy(index) and not hero.calls.has(str(index)):
		var cool=Transfer.distance(index)
		phrase=cool[0]
		feeling=cool[1]
	if not remote:
		world.life.react(index,feeling)
		world.queue_redraw()
	var title=Book.person(index)+"  ·  "+voices.identity(index)
	var height=604 if shared else 537 if offer.is_valid() else 483
	if Attitude.active(index) and index in Attitude.INCIDENT:height=mini(650,height+66)
	if not offer.is_valid():height=mini(680,height+65)
	var stack=panel(title,Callable(self,"hud"),1192,height,true)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",24)
	stack.add_child(row)
	var frame=PanelContainer.new()
	frame.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	var border=skin(Color("fffae9"),Color("844033"))
	border.set_content_margin_all(5)
	border.shadow_color=Color("ae6a42")
	frame.add_theme_stylebox_override("panel",border)
	row.add_child(frame)
	expression=Face.new()
	expression.configure(index,feeling)
	frame.add_child(expression)
	var body=column(row)
	body.add_theme_constant_override("separation",10)
	_chat_activity=Book.word(db.tasks[activity.task])
	if not remote and world.life.actors.has(index):
		var actor=world.life.actors[index]
		if not actor.walk and actor.act!=8:_chat_activity+=" · "+Book.word(world.life.ACTIVITIES[actor.act])
	if index<25:hero.met[index]=true
	elif hero.residents[index-25]!=hero.day:
		hero.residents[index-25]=int(hero.day)
		hero.familiarity[index-25]+=1
	var status=HBoxContainer.new()
	status.add_theme_constant_override("separation",9)
	body.add_child(status)
	var indicator=photo(status,ui_icons.texture("phone" if remote else "heart" if index<25 and coupled(index) else "sun"),Vector2(28,28))
	indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var detail_tag=text(status,_chat_details(index),18,TEAL)
	_chat_detail=detail_tag
	detail_tag.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail_tag.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	text(status,Book.clock(hero.time),18,RED)
	var paper=PanelContainer.new()
	var surface=skin(Color("fff9e6"),Color("e4ba76"))
	surface.set_border_width_all(1)
	surface.border_width_left=6
	surface.shadow_color=Color.TRANSPARENT
	paper.add_theme_stylebox_override("panel",surface)
	body.add_child(paper)
	speech=text(paper,phrase,24,INK,true)
	speech.custom_minimum_size.y=65
	speech.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_said=text(body,"",18,TEAL)
	_said.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_said.hide()
	body.move_child(_said,paper.get_index())
	_reply_row=null
	if not offer.is_valid():
		_reply_row=HBoxContainer.new()
		_reply_row.name="SuggestedReplies"
		_reply_row.add_theme_constant_override("separation",10)
		body.add_child(_reply_row)
		var hint=text(_reply_row,local("点选发送","Tap to send"),17,TEAL)
		hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	input=MessageInput.mount(self,body,send_message)
	# 保存的是当前聊天框的内容。返回时不重新抽开场白或提交输入。
	var state=hero
	var editor=input
	var bubble=speech
	var portrait=expression
	var resume={}
	editor.tree_exiting.connect(func():
		resume.draft=editor.text
		resume.reply=bubble.text
		resume.mood=portrait.mood
		resume.log=state.recollections[index],CONNECT_ONE_SHOT)
	_heart_back=func():
		if not is_same(state,hero):return
		var unchanged=resume.get("log")==hero.recollections[index]
		chat(index,resume.reply if unchanged else line,resume.mood if unchanged else mood,remote,offer)
		input.text=resume.get("draft","")
		input.caret_column=input.text.length()
	_heart_link=hearts_view.link(status,index,_heart_back)
	_relationship_buttons.clear()
	_incident_note=text(body,"",18,TEAL,true)
	_incident_note.hide()
	var footer=HBoxContainer.new()
	body.add_child(footer)
	typing=text(footer,"",17,TEAL,true)
	typing.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	typing.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_chat_mode()
	if _use_relay:
		var toggle=action(footer,local("切回本地并清除密钥","Go local & clear key"),_go_local.bind(input))
		toggle.add_theme_font_size_override("font_size",17)
		toggle.pressed.connect(toggle.hide)
	_invitation=text(body,phrase if offer.is_valid() else "",17,TEAL,true)
	_invitation.hide()
	if shared and get("together"):
		var number=SharedSocial.story_for(index)
		var shared_row=HBoxContainer.new()
		shared_row.add_theme_constant_override("separation",14)
		body.add_child(shared_row)
		var button=action(shared_row,Book.word(SharedSocial.TITLES[number]),get("together").open_story.bind(number),true)
		button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		if not shared_greeting and phrase!=shared[0]:text(shared_row,shared[0],18,TEAL,true)
	var urgent=flow(body)
	_chat_urgent=urgent
	_protest=null
	if Attitude.active(index) and index in Attitude.TROUBLE:
		_protest=action(urgent,local("要求纠正","Speak up"),_stand_up.bind(index,input),true)
		_protest.visible=Attitude.can_object(index)
	if Attitude.kind(index) in [Attitude.COLD,Attitude.MEAN] and index!=5:
		action(urgent,local("放学挑战","After school"),Callable(self,"after_school"))
	var post=get("street_life")
	if not remote and post and post.carried()==index:
		action(urgent,local("交还信件","Return letter"),post.deliver.bind(index,true),true)
	if offer.is_valid():offer.call(urgent)
	elif hero.calls.has(str(index)):
		action(urgent,local("查看留言","Open message"),Callable(self,"answer_invite").bind(index,remote),true)
	var extra=column(body)
	var expand=action(footer,local("展开互动","More actions"),_expand_chat.bind(extra,stack.get_parent()))
	expand.add_theme_font_size_override("font_size",18)
	extra.set_meta("toggle",expand)
	extra.hide()
	if not offer.is_valid() and not Attitude.enemy(index):voices.offer(flow(extra),index,remote)
	_chat_topics=flow(extra)
	var choices=flow(extra)
	_chat_options=choices
	var check_in=Transfer.check_in(index)
	if check_in!=Transfer.SMALL:
		var caption=local("向对方道歉","Apologize") if check_in==Transfer.SORRY else local("你还好吗？","Are you okay?")
		action(choices,caption,_check_in.bind(index,check_in,remote,input))
	if _pending_chat and _pending_chat.who==index:
		MessageInput.busy(input,true)
		typing.text=Book.person(index)+local(" 正在输入…"," is typing…")
	_refresh_replies(index)
	if index>=25 and School.is_student(index):action(choices,local("课表","Class"),Callable(self,"classes").bind(School.group(index)))
	if index>=25:
		var area=People.Resident.place(index)
		var stage=hero.favors[index-25]
		if stage==0:action(choices,local("记下来","Make a note"),resident_note.bind(index),true)
		elif stage==1:action(choices,"➜ "+Book.place(area),Callable(self,"change_area").bind(area),true)
		else:action(choices,local("后来呢？","What happened?"),chat.bind(index,People.Resident.line(index,1),9,remote))
		action(choices,local("今天的行程","Today’s route"),dashboard.itinerary.bind(index))
		if not remote and not CornerGifts.given(index):action(choices,local("送礼","Gift"),gifts.bind(index))
		action(choices,local("聊天记录","History"),history.bind(index))
		return
	if hero.talked[index]!=hero.day:
		for topic in 3:
			action(_chat_topics,local(["一起聊聊","我听着呢","要我帮忙吗？"][topic],["Chat","I’m listening","Can I help?"][topic]),respond.bind(index,topic),topic==0)
	action(choices,local("个人故事","Story")+" %d/6"%hero.chapter[index],story.bind(index))
	if not remote and hero.gifted[index]!=hero.day:action(choices,local("送礼","Gift"),gifts.bind(index))
	action(choices,local("回忆","Memories"),history.bind(index))
	var data=Bonds.stats(index)
	if data.late>=0 or data.split>=0 and not data.reunited:
		action(urgent,local("谈谈那天","Talk it over"),outing.bind(index),true)
	elif Bonds.waiting_for(index):
		action(urgent,local("赴约","Meet up"),outing.bind(index),true)
	_relationship_actions(index,false)
	action(choices,local("更多互动","More"),more_interactions.bind(index,remote))

# A typed reply can unlock an action while this conversation stays open.
func _relationship_actions(index:int,only_new:bool):
	if Attitude.wary(index):return
	var data=Bonds.stats(index)
	var available=data.late<0 and (data.split<0 or data.reunited) and not Bonds.waiting_for(index)
	var hearts=Book.Feelings.value(index)
	if available and hearts>=3 and (not only_new or hearts==3):
		_relationship_buttons.append(action(_chat_options,local("约会","Date") if coupled(index) else local("一起出去","Hang out"),outing.bind(index)))
	if Book.Feelings.partner(index)==-2 and Bonds.can_confess(index) and (not only_new or hearts==6):
		_relationship_buttons.append(action(_chat_urgent if hero.chapter[index]>=3 else _chat_options,local("回应告白","Answer confession") if hero.chapter[index]>=3 else local("告白","Confess"),confession.bind(index)))

func more_interactions(index:int,remote:bool):
	var body=panel(Book.person(index),chat.bind(index,"",-1,remote),935,346,true)
	var choices=flow(body)
	action(choices,local("同学档案","Profile"),network.profile.bind(index))
	visits.offer(choices,index)
	if not remote and dispute.can_start(index):
		action(choices,local("发起冲突","Confront"),dispute.start.bind(index))
	action(choices,local("课表","Class"),Callable(self,"classes").bind(School.group(index)))
	action(choices,local("今天的行程","Today’s route"),dashboard.itinerary.bind(index))
	if not remote and Home.has("camera") and hero.house.photos.size()<12:
		action(choices,local("合影","Photo"),Callable(self,"take_photo").bind(index))
	if coupled(index):action(choices,local("谈谈分手","Talk about breaking up"),part_ways.bind(index))
	if Book.today.grade>=3 and not remote and not hero.signatures[index]:
		action(choices,local("纪念册签名","Sign yearbook"),func():
			hero.signatures[index]=true
			Book.save()
			chat(index,Book.word(Moments[index][6]),1))

func _chat_details(index:int) -> String:
	var hearts="♥ %d   "%Book.Feelings.value(index)
	var stance=Attitude.label(index)
	var partner=Book.Feelings.partner(index)
	if partner>=0:stance=local("恋人 ","Dating ")+Book.Feelings.label(partner)+(" · "+stance if stance else "")
	elif partner==-1:stance=Book.Feelings.status(index)
	var lead=hearts+(stance+"   ·   " if stance else "")
	if index>=25:return lead+_chat_activity+"   ·   "+local("熟悉度 ","Familiarity ")+str(int(hero.familiarity[index-25]))
	return lead+_chat_activity+"   ·   "+School.CLASSES[School.group(index)]+local(" 班   "," class   ")+local("信任 ","Trust ")+str(int(hero.trust[index]))

func _expand_chat(extra:Control,scroll:ScrollContainer):
	extra.visible=not extra.visible
	extra.get_meta("toggle").text=local("收起互动","Hide actions") if extra.visible else local("展开互动","More actions")
	if extra.visible:
		scroll.call_deferred("ensure_control_visible",extra)
	elif not DisplayServer.is_touchscreen_available():input.grab_focus()

func _chat_mode():
	typing.text=local("联网 AI · 发送本次消息和角色状态，可能收费，请勿输入隐私","Online AI · Shares this message and character status. Fees may apply. Avoid private details.") if _use_relay else local("本地对话 · 离线回复，记录保存在本机","Local dialogue · Offline replies, history on this device")

func _go_local(field:LineEdit):
	if field!=input or not _in_chat(speaker):return
	_use_relay=false
	_chat_mode()
	if not DisplayServer.is_touchscreen_available():field.grab_focus()

func _in_chat(index:int) -> bool:
	return speaker==index and screen=="dialog" and is_same(_chat_state,hero) and is_instance_valid(input) and input.is_visible_in_tree()

# 只建议当前角色能接住的话。带专门按钮的邀约、问答由原 offer 处理。
func _suggested_replies(index:int) -> Array:
	var choices=[]
	var said=LocalChat._said(index)
	var last=said[0] if said else ""
	var why=local("你为什么针对我？","Why pick on me?")
	var sorry=local("上次的事，对不起。","I’m sorry about that.")
	var listen=local("慢慢说，我在听。","Take your time.")
	var next=local("接下来去哪？","Where to next?")
	var today=local("今天过得怎么样？","How was your day?")
	var how=local("你怎么看我？","What do you think of me?")
	var more=local("后来呢？","And then?")
	if Attitude.can_object(index):
		choices.append_array([local("别再这样，改回来。","Stop it. Fix it."),why])
	if Transfer.check_in(index)==Transfer.SORRY:choices.append(sorry)
	if Attitude.enemy(index):
		choices.append_array([local("我们是敌人吗？","Are we enemies?"),sorry,next,how])
	else:
		# 与 typed_answer 使用同一份题面和原文。预览不选择、不结算。
		if not voices._pending_teacher() and hero.time+voices.COST<=1439:
			for topic in voices._topics(index,world.schedule.current[index]):
				var words=voices._question(index,topic)
				if words.size()<4 or not speech.text.ends_with(words[1]):continue
				for i in range(2,words.size(),2):choices.append(words[i])
				break
		var memory=SharedSocial.memory(index)
		if memory:
			if speech.text==memory[0]:choices.append(more)
			else:
				var questions={1:["第十球怎么了？","The tenth shot?"],5:["战术本呢？","Your playbook?"],0:["木屋还在吗？","Is the cabin there?"],17:["老照片找到了吗？","Found the old photo?"],19:["演出怎么样？","How was the show?"],21:["海报画好了吗？","How’s the poster?"],18:["排练顺利吗？","How’s rehearsal?"]}
				choices.append(Book.word(questions[index]))
		if Attitude.wary(index):choices.append_array([why,how])
		if world.schedule.current[index].get("daily",false):
			choices.append(local("你在忙什么？","What are you doing?"))
		if index<25 and speech.text==Book.word(VoiceStyle.STUDENTS[index][1]):choices.append(more)
		if index>=25 and hero.favors[index-25]==2:choices.append(more)
		if Attitude.occurred(index) and index in Attitude.SUPPORT:choices.append(local("谢谢你帮我！","Thanks for helping!"))
		if Book.Feelings.partner(index)>=0:choices.append(local("你在跟谁交往？","Who are you dating?"))
		if last and LocalChat._like(last):choices.append(local("还记得我喜欢什么吗？","What do I like?"))
		var personal=voices._personal(index)
		if personal[1] in speech.text:choices.append(personal[8])
		elif Transfer.stage(index) in [Transfer.OFF,Transfer.FRIEND] and voices._next(index)==voices.PERSONAL:
			choices.append(local("%s？我听着。","%s? I’m listening.")%personal[0])
		else:choices.append(local("%s，今天怎么样？","How was your day, %s?")%Book.person(index))
		if index>=25 and hero.favors[index-25]==0:choices.append(local("有什么需要我帮忙？","Need help?"))
		elif Transfer.stage(index)==Transfer.GUARDED:choices.append(listen)
		elif Book.Feelings.partner(index)==-1:choices.append(local("我喜欢你。","I like you."))
		elif remote_chat:choices.append(local("你在哪里？","Where are you?"))
		else:choices.append(local("要我搭把手吗？","Can I help?"))
		choices.append_array([next,today,how])
	var result=[]
	for reply in choices:
		if not reply or reply==last or reply in result:continue
		result.append(reply)
		if result.size()==3:break
	return result

func _refresh_replies(index:int):
	if not is_instance_valid(_reply_row):return
	_reply_generation+=1
	for child in _reply_row.get_children().slice(1):
		_reply_row.remove_child(child)
		child.queue_free()
	# 右侧在 1280 横屏下至少有 840 像素。长题面优先留两项，完整显示发送内容。
	var available=810.0-_reply_row.get_child(0).get_combined_minimum_size().x
	var count=0
	for reply in _suggested_replies(index):
		var b=action(_reply_row,reply,_send_suggestion.bind(index,input,_reply_generation,reply),count==0)
		b.add_theme_font_size_override("font_size",18)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var width=b.get_combined_minimum_size().x+10
		if count>=2 and width>available:
			_reply_row.remove_child(b)
			b.queue_free()
			break
		available-=width
		b.disabled=not input.editable
		count+=1

func _send_suggestion(index:int,editor:LineEdit,generation:int,line:String):
	if generation!=_reply_generation or not _in_chat(index) or input!=editor or not editor.editable:return
	var draft=editor.text
	var caret=editor.caret_column
	send_message(line)
	if _in_chat(index):
		input.text=draft
		input.caret_column=caret

func _stand_up(index:int,editor:LineEdit):
	if not _in_chat(index) or editor!=input or not editor.editable or not Attitude.can_object(index):return
	var draft=editor.text
	send_message(local("别再这样，请你改回来。","Stop it. Please fix it."))
	if _in_chat(index) and editor==input:editor.text=draft

func send_message(line:String):
	line=line.replace("\n"," ").replace("\r"," ").strip_edges().left(160)
	if line.is_empty() or not _in_chat(speaker) or not input.editable:return
	var index=speaker
	var activity=world.schedule.current[index]
	var turn={"state":hero,"who":index,"question":line,"editor":input.get_instance_id(),"day":hero.day,
		"locale":lang,"previous":speech.text,"activity":activity.duplicate(),"name":Book.person(index)}
	turn.by_phone=remote_chat
	turn.branch={} if Attitude.objection(line) or Attitude.enemy(index) else voices.typed_answer(index,remote_chat,line)
	turn.gesture=Transfer.intent(line) if Transfer.enabled(index) and not turn.branch else Transfer.SMALL
	input.clear()
	_said.text=local("我说　","You  ")+line
	_said.show()
	if not _use_relay or _pending_chat:
		_finish_chat(turn,"",_use_relay)
		return
	var data=_dialogue_context(turn)
	_pending_chat=turn
	if not Relay.request(index,line,data):
		_pending_chat={}
		_finish_chat(turn,"",true)
		return
	typing.text=local("联网 AI · 正在回复…","Online AI · Typing…")
	MessageInput.busy(input,true)
	if is_instance_valid(_reply_row):
		for button in _reply_row.get_children().slice(1):button.disabled=true
	expression.mood=7

func _dialogue_context(turn:Dictionary) -> Dictionary:
	var index:int=turn.who
	var activity:Dictionary=turn.activity
	var data={"name":Book.person(index),"identity":voices.identity(index),"player":local("同学","Student"),"language":local("简体中文","English"),"time":Book.dateline(),"place":Book.place(activity.area),"activity":Book.word(db.tasks[activity.task]),"recent":hero.recollections[index].right(800),"memories":hero.notes.get(str(index),[]).slice(-5),"last_line":speech.text,"emotion":Book.word(People.MOODS[clampi(expression.mood,0,11)])}
	var question:String=turn.get("question","")
	data.feelings=Attitude.context(index,question)
	data.routine=world.schedule.description(index)
	var next=LocalChat.next_stop(world.schedule,index)
	if next:data.next_plan=[Book.clock(next[0]),Book.place(next[1]),next[2]]
	data.shared_conversations=voices.recall(index)
	if not remote_chat and world.life.actors.has(index):
		data.action=Book.word(world.life.ACTIVITIES[world.life.actors[index].act])
	if index<25:
		var experience=SharedSocial.context(index)
		if experience:data.together=experience
		data.voice=db.voices[index][2+lang]
		data.delivery=VoiceStyle.STUDENTS[index][0]
		data.trust=hero.trust[index]
		data.relationship="dating" if coupled(index) else "classmates" if data.feelings.value<=0 or Attitude.wary(index) else "friends"
		data.story_stage=hero.chapter[index]
		var past=Bonds.stats(index)
		data.shared={"outings":past.friends,"holidays":past.companions,"made_up":past.resolved,"missed_plan":past.late,"met_family":past.family==1}
		if past.gift==1:data.shared.keepsake=Book.word(Moments[index][2])
		if coupled(index):data.shared.dates=past.dates
		if _booked(index):data.meeting={"in_days":hero.circle.meeting[1]-hero.day,"where":Book.place(hero.circle.meeting[2]),"time":"15:30"}
		if hero.chapter[index]>0:data.known=db.stories[index][6+lang]
		if hero.chapter[index]>=4:data.result=db.stories[index][12+lang]
	else:
		data.voice=People.Resident.line(index,0)
		data.delivery=Book.word(db.residentTraits[(index-25)%12])
		data.speech_sample=voices._personal(index)[1]
		data.delivery+=" / "+Book.word(LocalChat.Town.TODAY[index-25])
		data.familiarity=hero.familiarity[index-25]
		if hero.favors[index-25]==2:data.result=People.Resident.line(index,1)
	var transfer=Transfer.context(index,turn.gesture)
	if transfer:
		data.transfer=transfer
		if transfer.stage!="trusted" and not coupled(index):
			data.relationship=transfer.stage
			data.speech_sample=transfer.tone
	if data.feelings.enemy:
		data.relationship="enemy"
		data.speech_sample=Transfer.distance(index)[0]
	elif data.feelings.partner==-1:data.relationship="dating"
	if Attitude.objection(question):
		data.intent="objection"
		data.can_correct=Attitude.can_object(index)
		data.expected_response=Attitude.boundary_reply(index)[0]
		if transfer:
			transfer.gesture="objection"
			transfer.response_hint=data.expected_response
	elif turn.branch:data.expected_response=turn.branch.reply
	elif Attitude.asks_partner(question):
		data.intent="partner"
		data.expected_response=Attitude.partner_reply(index)[0]
	elif data.feelings.has("peer") and Attitude.asks_about_peer(question):
		data.intent="peer_opinion"
		data.expected_response=Attitude.peer_reply(data.feelings.peer)[0]
	elif Attitude.direct_question(question):
		data.intent="opinion"
		data.expected_response=Transfer.opinion(index)[0]
	data.channel="phone" if remote_chat else "in person"
	return data

func _check_in(index:int,gesture:int,remote:bool,editor:LineEdit):
	if not _in_chat(index) or input!=editor or not input.editable or gesture!=Transfer.check_in(index):return
	var reply=Transfer.reaction(index,gesture,speech.text)
	if not reply:return
	Transfer.record(index,gesture)
	_share(index,reply[0],reply[1],remote)

func resident_note(index:int):
	if hero.favors[index-25]!=0:return
	hero.favors[index-25]=1
	Book.remember(index,People.Resident.line(index,0))
	Book.save()
	chat(index,People.Resident.line(index,0),7,true)

func resident_return(index:int):
	if hero.favors[index-25]!=1 or Book.area!=People.Resident.place(index):return
	hero.favors[index-25]=2
	hero.familiarity[index-25]+=2
	hero.money+=5
	hero.mood=mini(100,hero.mood+6)
	Book.advance(15)
	School.process_time()
	var result=People.Resident.line(index,1)
	Book.remember(index,result)
	Book.save()
	chat(index,result,1,true)

func town_requests():
	var stack=panel(local("镇上的小事","Small-town stories"),Callable(self,"phone"))
	var total=hero.favors.count(2)
	text(stack,local("已了解 %d / 60 位镇民的故事。和镇民聊天后，点「记下来」保留线索。","%d / 60 stories. Meet locals and choose Make a note to keep a lead.")%total,20,TEAL,true)
	for step in [1,2]:
		for index in range(25,85):
			if hero.favors[index-25]!=step:continue
			var row=flow(stack)
			action(row,Book.person(index),chat.bind(index,"",-1,true))
			if step==1:
				var area=People.Resident.place(index)
				action(row,Book.place(area),Callable(self,"change_area").bind(area))
				if Book.area==area:action(row,local("告诉对方","Report back"),resident_return.bind(index),true)
			text(stack,People.Resident.line(index,step-1),20,INK,true)

func receive(index:int,answer:String,question:String):
	if not _pending_chat or _pending_chat.who!=index or _pending_chat.question!=question:return
	var turn=_pending_chat
	_pending_chat={}
	if not is_same(turn.state,hero):return
	_finish_chat(turn,answer.strip_edges() if _use_relay else "",true)

func _show_turn(question:String,online:bool):
	var source=local("联网 AI 回复","Online AI reply") if online else local("本地回复","Local reply")
	_said.text=source+local("  ·  我说　","  ·  You  ")+question
	_said.show()
	_invitation.visible=not _invitation.text.is_empty()

func _finish_chat(turn:Dictionary,answer:String,attempted:bool):
	var index:int=turn.who
	var mood=People.emotion(index,answer)
	var parts=answer.split("|",true,1)
	if parts.size()==2 and parts[0].is_valid_int():
		mood=clampi(int(parts[0]),0,11)
		answer=parts[1].strip_edges()
	var online=not answer.is_empty()
	if not online and turn.branch:
		answer=turn.branch.reply
		mood=-1
	elif not online:
		var result=LocalChat.reply(voices,index,turn.question,turn.previous,turn.activity)
		answer=result[0]
		mood=result[1]
	answer=answer.replace("\r"," ").replace("\n"," ").left(240)
	var log=hero.recollections[index]
	hero.recollections[index]=(log+"\n"+hero.name+"："+turn.question+"\n"+turn.name+"："+answer).right(1900)
	# A free reply counts as the daily conversation, never as consenting to a plan.
	var first=index<25 and hero.day==turn.day and hero.talked[index]!=hero.day
	var gesture=turn.get("gesture",Transfer.SMALL)
	var incident=""
	var wary=Attitude.wary(index)
	var partner=Book.Feelings.partner(index)
	var hearts=Book.Feelings.value(index)
	if hero.day==turn.day:
		Transfer.record(index,gesture)
		Book.Feelings.spoken(index,turn.question)
		var same_editor=_in_chat(index) and input.get_instance_id()==turn.editor
		var correcting=Attitude.objection(turn.question) and Attitude.can_object(index)
		if not turn.branch and gesture not in [Transfer.PUSH,Transfer.SORRY] and (same_editor or correcting):
			incident=Attitude.encounter(index,turn.get("by_phone",remote_chat),turn.question)
	if first:
		hero.talked[index]=int(hero.day)
		if gesture!=Transfer.PUSH and not wary:
			hero.hearts[index]+=1
			hero.growth[index]+=1
		hero.topics[index]=LocalChat.topic(turn.question)
		if Transfer.enabled(index):hero.topics[index]=gesture if gesture in [1,2] else 0
		elif hero.topics[index]==1:hero.trust[index]+=1
		if hero.topics[index]==2 and not wary:hero.bond[index]+=1
		if index==0 and hero.guide==1:hero.guide=2
	elif index>=25 and gesture!=Transfer.PUSH:
		hero.familiarity[index-25]+=1
	var draft=input.text if turn.branch and _in_chat(index) and input.get_instance_id()==turn.editor else ""
	if turn.branch and voices.resolve_typed(turn.branch,answer,mood):
		if _in_chat(index):
			if draft:
				input.text=draft
				input.caret_column=draft.length()
			_show_turn(turn.question,online)
			if attempted and not online and _use_relay:typing.text=local("本条为本地回复，下条重试联网","Local reply. Next message retries online.")
		return
	var saved=Book.save()
	if not _in_chat(index):return
	if attempted:
		MessageInput.busy(input,false)
		if not DisplayServer.is_touchscreen_available():input.grab_focus()
	if first:_chat_topics.hide()
	var changed=partner!=Book.Feelings.partner(index) or wary!=Attitude.wary(index) or hearts!=Book.Feelings.value(index)
	if changed and index<25:
		for button in _relationship_buttons:
			button.hide()
			button.queue_free()
		_relationship_buttons.clear()
		_relationship_actions(index,false)
	_chat_detail.text=_chat_details(index)
	if is_instance_valid(_heart_link) and (changed or hearts!=Book.Feelings.value(index)):
		var status=_heart_link.get_parent()
		status.remove_child(_heart_link)
		_heart_link.queue_free()
		_heart_link=hearts_view.link(status,index,_heart_back)
	if is_instance_valid(_protest):_protest.visible=Attitude.can_object(index)
	if incident:
		_incident_note.text=incident
		_incident_note.add_theme_color_override("font_color",RED if Attitude.can_object(index) else TEAL)
		_incident_note.show()
	if input.get_instance_id()!=turn.editor or turn.locale!=lang:
		typing.text=local("上一条回复已收进聊天记录","Previous reply in history")
	else:
		_show_turn(turn.question,online)
		speech.text=answer
		expression.mood=mood
		if not remote_chat:world.life.react(index,mood)
		_chat_mode()
		if attempted and not online and _use_relay:
			typing.text=local("联网不可用 · 本条为本地回复，下条重试联网","Local reply · Online unavailable. Next message retries online.")
		Music.fx(1)
	_refresh_replies(index)
	if not saved:typing.text+=local(" · 自动保存失败"," · Autosave failed")

func history(index:int):
	var body=panel(Book.person(index),chat.bind(index,"",-1,remote_chat))
	voices.history(body,index)
	for entry in hero.notes.get(str(index),[]):text(body,entry,21,TEAL,true)
	if index<25:
		text(body,local("成长 %d   默契 %d   尊重 %d   竞争 %d","Growth %d   Bond %d   Respect %d   Rivalry %d")%[hero.growth[index],hero.bond[index],hero.respect[index],hero.rival[index]])
		action(body,local("同学档案和朋友圈","Classmate profile and friends"),network.profile.bind(index))
		var memory=SharedSocial.memory(index)
		if memory:
			var number=SharedSocial.story_for(index)
			text(body,Book.word(SharedSocial.TITLES[number])+"   ·   "+memory[0],21,TEAL,true)
		shared_history(body,index)
		chapters.history(body,index)
	if hero.recollections[index]:text(body,hero.recollections[index],22,INK,true)
	elif not voices.recall(index) and not hero.notes.get(str(index),[]):
		text(body,local("我们还有很多时间。","There’s still time."),22,INK,true)

func respond(index:int,topic:int):
	if hero.talked[index]==hero.day:return
	hero.talked[index]=int(hero.day)
	var wary=Attitude.wary(index)
	if not wary:
		hero.hearts[index]+=1
		hero.growth[index]+=1
	hero.topics[index]=topic
	hero.calls.erase(str(index))
	var reaction=Transfer.reaction(index,topic,speech.text)
	if Transfer.enabled(index):Transfer.record(index,topic)
	elif topic==1:hero.trust[index]+=1
	if topic==2 and not wary:hero.bond[index]+=1
	if index==0 and hero.guide==1:hero.guide=2
	var daily=voices.line(index,world.schedule.current[index])
	var options=[db.voices[index][4+lang],db.people[index][7+lang],db.voices[index][2+lang]]
	var reply=options[topic]
	if hero.day>0 or reply==speech.text:
		if daily and daily[0]!=speech.text:reply=daily[0]
		else:
			var alt=(topic+hero.day+1)%3
			reply=options[(alt+1)%3] if options[alt]==speech.text else options[alt]
	if reaction:reply=reaction[0]
	var incident=Attitude.encounter(index,remote_chat,"")
	Book.remember(index,reply)
	Book.advance(8)
	School.process_time()
	_share(index,reply,reaction[1] if reaction else [1,7,3][topic],remote_chat)
	if incident and _in_chat(index):
		_incident_note.add_theme_color_override("font_color",RED if Attitude.can_object(index) else TEAL)
		_incident_note.text=incident
		_incident_note.show()

func _declines_gift(index:int) -> bool:
	if not Attitude.wary(index):return false
	var opinion=Transfer.opinion(index)
	var reason=opinion[0] if opinion else ""
	chat(index,local("礼物你拿回去。","Keep the gift. ")+reason,5)
	return true

const CornerGifts=preload("res://game/corner_shop.gd")

func gifts(index:int):
	if index not in range(85) or remote_chat or CornerGifts.given(index):return
	if _declines_gift(index):return
	var body=panel(Book.person(index),chat.bind(index))
	CornerGifts.options(self,body,index,_give_corner.bind(index))
	if index>=25:return
	for item in 4:
		var count=hero.gifts if not item else hero.presents[item-1]
		action(body,Book.word(db.gifts[item])+" × "+str(int(count)),give.bind(index,item)).disabled=count<1
	for item in [6,8]:
		if Home.count(item)>0:action(body,Home.name_of(item)+" × "+str(Home.count(item)),give_handmade.bind(index,item))

func _give_corner(item:int,index:int):
	if index not in range(85) or remote_chat or speaker!=index or CornerGifts.given(index):return
	if CornerGifts.count(item)<1 or _declines_gift(index):return
	var birthday=index<25 and Book.today.month==db.stories[index][1] and Book.today.num==db.stories[index][2]
	var receipt=CornerGifts.present(index,item,birthday)
	if not receipt:return
	var score=CornerGifts.rating(index,item)
	Book.save()
	chat(index,CornerGifts.reply(index,item)+"  "+receipt,10 if score<0 else 11 if score==3 else 1)

func give_handmade(index:int,item:int):
	if hero.gifted[index]==hero.day or Home.count(item)<1:return
	if _declines_gift(index):return
	Home.add(item,-1)
	hero.gifted[index]=int(hero.day)
	hero.lastGift[index]=-1
	hero.hearts[index]+=2
	Book.Feelings.spent(index,6,Book.Feelings.GIFT)
	hero.trust[index]+=1
	Book.remember(index,local("你亲手准备了","You brought me ")+Home.name_of(item))
	Book.save()
	chat(index,local("这块给我？边上最脆的地方你都没舍得碰。","For me? You even saved the crispy edge.") if item==6 else local("你种的吗？明天早上我就放在窗边。","You grew this? It’s going by my window."),11)

func give(index:int,item:int):
	if hero.gifted[index]==hero.day or item not in range(4):return
	if (hero.gifts if item==0 else hero.presents[item-1])<1:return
	if _declines_gift(index):return
	var entry=db.stories[index]
	var birthday=Book.today.month==entry[1] and Book.today.num==entry[2]
	if not item:hero.gifts-=1
	else:hero.presents[item-1]-=1
	var points=3 if item==entry[3] else 0 if item==(int(entry[3])+2)%4 else 1
	hero.hearts[index]+=points*(2 if birthday else 1)
	if points>0:Book.Feelings.spent(index,points*3,Book.Feelings.GIFT)
	hero.gifted[index]=int(hero.day)
	hero.lastGift[index]=item
	if birthday:
		hero.birthdayGift[index]=item
		hero.trust[index]+=1
	var reply=local("你怎么知道我最喜欢这个？","How did you know it’s my favorite?") if points==3 else local("谢谢你惦记着我。","Thanks for thinking of me.") if points else local("唔……我好像不太用得到。","Oh… I’m not sure I can use this.")
	Book.remember(index,(local("生日礼物：","Birthday: ") if birthday else local("收到礼物：","Gift: "))+Book.word(db.gifts[item]))
	Book.save()
	chat(index,reply,11 if birthday or points==3 else 1 if points else 10)


func story(index:int):
	chapters.story(index,remote_chat)
