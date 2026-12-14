extends "res://game/teams.gd"


func play(sport:int,mode:int,league=false):
	if league and (hero.club!=sport or hero.league[season_index(sport)]>=3 or not mode or hero.energy<10 or not hero.skills[sport]):return
	clear("match",hud)
	Music.scene(2)
	var court=preload("res://game/match.gd").new()
	ui.add_child(court)
	Music.arcade(court,sport)
	var scoreboard=text(ui,"",22,PAPER)
	scoreboard.position=Vector2(22,7)
	var banner=rect(ui,Vector2(0,0),Vector2(1280,48),arcade.INK)
	ui.move_child(banner,1)
	rect(ui,Vector2(0,653),Vector2(1280,67),arcade.INK)
	var instructions=text(ui,"",18,PAPER,true)
	instructions.position=Vector2(15,658)
	instructions.size=Vector2(610,60)
	var controls=HBoxContainer.new()
	controls.position=Vector2(645,660)
	ui.add_child(controls)
	var strike=action(controls,"",court.act.bind(0),true)
	var helper=action(controls,"",court.act.bind(1))
	action(controls,local("冲刺","Dash"),court.act.bind(2))
	var pause=action(controls,local("开球","Start"),Callable())
	pause.pressed.connect(func():
		court.active=not court.active
		pause.text=local("暂停","Pause") if court.active else local("继续","Resume"))
	action(controls,local("退出","Exit"),hud)
	court.changed.connect(func():
		scoreboard.text="%s    %d : %d     %d / %d   ·   "%[Book.word(db.clubs[sport]),court.score,court.turn-court.score,mini(court.total,court.turn+1),court.total]+local("点场地 / WASD 移动 · 空格主动作 · E 配合 · Shift 冲刺","Tap or WASD · Space action · E assist · Shift dash")
		instructions.text=court.message
		strike.text=local(["投篮","垫球","射门","突破","抽击"][sport],["Shoot","Dig","Shoot","Run","Drive"][sport])
		helper.text=local("传球","Pass") if sport not in [1,4] else local("拦网","Block") if sport==1 else local("高吊","Lob")
		if court.defense:
			strike.text=local("抢断","Steal")
			helper.text=local("换人","Switch")
		if court.phase=="set":strike.text=local("扣球","Spike")
		if court.phase=="pass" and sport==3:strike.text=local("接球","Catch"))
	court.complete.connect(settle_match.bind(sport,mode,league))
	court.prepare(sport,mode,world.hero_texture(0,2),league)
	arcade.buttons(controls)

var street_life=preload("res://game/street_life.gd").new()
var chapter=0
var film=preload("res://game/film.gd").new()
var hud_clock:Button
var prompt:Button
var counter=0.0
var autosave=0.0
var elapsed=0.0

# Game minutes per real second. Explicit activities still use game minutes.
const CLOCK_RATES=[0.25,0.5,1.0,2.0]
const CLOCK_SECONDS=["4","2","1","0.5"]
var clock_rate=1

func _ready():
	get_tree().auto_accept_quit=false
	if OS.has_feature("android"):get_tree().quit_on_go_back=false
	clock_rate=clampi(int(Book.settings.get_value("options","clock_rate",1)),0,CLOCK_RATES.size()-1)
	build_theme()
	voices.setup(self)
	world.life.call_subject=call_subject
	chapters.setup(self)
	visits.setup(self)
	dashboard.setup(self)
	film.setup(self)
	decor.setup(self)
	years.setup(self)
	network.setup(self)
	places.setup(self)
	town.setup(self)
	together.setup(self)
	hearts_view.setup(self)
	planner.setup(self)
	encounters.setup(self)
	clinic.setup(self)
	wayfinder.setup(self)
	corner.setup(self)
	club_board.setup(self)
	dispute.setup(self)
	residential.setup(self)
	people_map.setup(self)
	letters.setup(self)
	rumors.setup(self)
	goals.setup(self)
	quiz.setup(self)
	festivals.setup(self)
	kinship.setup(self)
	world.edge.connect(change_area)
	world.used.connect(use_object)
	world.talked.connect(chat)
	world.invited.connect(answer_invite)
	world.petted.connect(play_pet)
	world.relative.connect(family)
	Relay.answered.connect(receive)
	Relay.answered.connect(_receive_family)
	title()
	var args=OS.get_cmdline_user_args()
	if "--demo-test" in args and "--verify-package" in args:
		preload("res://game/verify_build.gd").run(self)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED and OS.has_feature("android") and playing and screen=="world":
		Book.save()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and OS.has_feature("android"):
		if back_action.is_valid():back_action.call()
		elif screen=="world":options()
		elif screen=="title":get_tree().quit()
		return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if playing:Book.save()
		Music.silence()
		set_process(false)
		await get_tree().create_timer(.16).timeout
		get_tree().quit()

func title():
	playing=false
	clear("title")
	world.hide()
	background.show()
	background.texture=load("res://art/gate.png")
	effects.mode="title"
	Music.scene(0)
	film.title()
	var shade=GradientTexture2D.new()
	shade.gradient=Gradient.new()
	shade.gradient.colors=PackedColorArray([Color("21172bcd"),Color("34172b00")])
	shade.fill_to=Vector2(.67,0)
	var veil=photo(ui,shade,Vector2(1280,720))
	veil.stretch_mode=TextureRect.STRETCH_SCALE
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var menu=column(ui)
	menu.position=Vector2(90,158)
	menu.size.x=385
	menu.add_theme_constant_override("separation",18)
	text(menu,local("枫 木 高 中   ·   湖 畔 小 镇","M A P L E W O O D    H I G H"),23,Color("ffda88"))
	var heading=text(menu,local("放学以后","After School"),82 if not lang else 60,PAPER)
	heading.add_theme_constant_override("shadow_offset_y",7)
	heading.add_theme_color_override("font_shadow_color",RED)
	var auto=Book.read_save(Book.path(0))
	if auto:
		var resume=action(menu,local("继续","Continue")+"   ·   "+auto.name+"   "+Book.clock(auto.time),restore_game.bind(auto),true)
		resume.clip_text=true
	action(menu,local("新的学期","New game"),func():
		Book.reset()
		cutscene(0)
	,auto.is_empty())
	action(menu,local("读取存档","Load game"),saves)
	action(menu,local("设置","Settings"),options)
	fade()

func cutscene(index:int):
	film.open(index)

func enroll():
	background.scale=Vector2.ONE
	var stack=panel(local("枫木高中  ·  新生登记","Maplewood  ·  Enrollment"),title,1060,674)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",32)
	stack.add_child(row)
	var left=column(row)
	left.size_flags_stretch_ratio=.45
	var view=preload("res://game/student_card.gd").new()
	left.add_child(view)
	view.setup(world)
	var tools=HBoxContainer.new()
	left.add_child(tools)
	var caption=text(tools,local("点照片转身","Tap to turn"),17,TEAL)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	view.toggle_button=action(tools,local("捏脸","Edit face"),view.toggle_face,true)
	var name_input=LineEdit.new()
	name_input.text=hero.name
	name_input.placeholder_text=local("姓名","Name")
	name_input.max_length=14
	name_input.text_changed.connect(func(value):hero.name=value.strip_edges())
	left.add_child(name_input)
	var right=column(row)
	right.add_theme_constant_override("separation",3)
	var choices=HBoxContainer.new()
	choices.add_theme_constant_override("separation",12)
	right.add_child(choices)
	for gender in 2:
		var label=local("女孩","Girl") if gender==0 else local("男孩","Boy")
		var choice=action(choices,label,func():
			if not is_instance_valid(view) or not view.is_inside_tree():return
			hero.gender=gender
			if not view.length_chosen:hero.look.long=gender==0
			refresh_enrollment(view)
		)
		view.add_choice(choice,gender)
	var fields=[
		["group","班级","Class",School.CLASSES,School.CLASSES],
		["garment","款式","Outfit",["校园款","连帽衫","针织背心","棒球夹克"],["Classic","Hoodie","Sweater vest","Varsity"]],
		["build","体型","Build",["标准","纤细","健壮"],["Regular","Slim","Athletic"]],
		["style","发型","Cut",["侧分","卷发","马尾","齐刘海"],["Side","Curls","Ponytail","Bangs"]],
		["long","长度","Length",["短发","长发"],["Short","Long"]],
		["extra","头饰","Head",["无","发夹","发带","帽子"],["None","Clip","Band","Cap"]],
		["glasses","眼镜","Specs",["无","眼镜"],["No","Yes"]],
		["eyes","瞳色","Eyes",["栗","蓝","绿","琥珀","紫","青"],["Brown","Blue","Green","Gold","Violet","Aqua"]],
		["brows","眉形","Brows",["自然","平眉","挑眉","弯眉"],["Natural","Flat","Bold","Arched"]],
		["lashes","眼型","Lids",["自然","上扬","柔和","浓睫"],["Natural","Wing","Soft","Lashes"]],
		["cheeks","脸颊","Cheeks",["无","雀斑","红晕","星贴","创可贴"],["None","Freckles","Blush","Star","Bandage"]],
		["mouth","嘴型","Mouth",["微笑","抿嘴","露齿","小圆嘴"],["Smile","Calm","Grin","Round"]],
		["hair","发色","Hair",db.hair,db.hair],
		["skin","肤色","Skin",db.skin,db.skin],
		["coat","衣服颜色","Dye",db.coats,db.coats],
		["pet","宠物","Pet",["猫","狗"],["Cat","Dog"]]
	]
	hero.group=hero.get("group",0)
	for field in fields:
		var key=field[0]
		var container=hero if key in ["pet","group"] else hero.look
		var line=flow(left if key=="pet" else right)
		line.add_theme_constant_override("h_separation",7)
		if key in ["brows","lashes","cheeks","mouth"]:
			view.face_rows.append(line)
			line.hide()
		elif key in ["group","garment","build","coat"]:
			view.body_rows.append(line)
		var label=text(line,field[1+lang],20)
		label.custom_minimum_size=Vector2(84,41)
		for index in field[3+lang].size():
			var value=field[3+lang][index]
			var palette=value.begins_with("#")
			var button=action(line,"◆" if palette else value,func():
				if not is_instance_valid(view) or not view.is_inside_tree():return
				container[key]=bool(index) if key in ["long","glasses"] else index
				if key=="long":view.length_chosen=true
				if key in ["hair","skin","eyes","coat"]:view.refresh_colors()
				view.queue_redraw()
				for sibling in line.get_children():
					if sibling is Button:mark_option(sibling,sibling.get_index()==index+1,palette)
			)
			button.custom_minimum_size.y=41
			button.add_theme_font_size_override("font_size",19)
			for state in ["hover","pressed"]:
				var style=button.get_theme_stylebox(state)
				style.content_margin_top=4
				style.content_margin_bottom=4
			if key=="long":view.length_buttons.append(button)
			mark_option(button,int(container[key])==index,palette)
			if palette:button.add_theme_color_override("font_color",Color(value))
	refresh_enrollment(view)
	action(left,local("在新家醒来","Wake up at home"),func():
		if not is_instance_valid(view) or not view.is_inside_tree() or playing:return
		if hero.name.is_empty():hero.name="Sam"
		Book.move_in()
		playing=true
		school_start()
	,true)

func refresh_enrollment(view):
	for i in 2:
		mark_option(view.choices[i],hero.gender==i,false)
		mark_option(view.length_buttons[i],int(hero.look.long)==i,false)
		view.choices[i].queue_redraw()
	view.queue_redraw()

func mark_option(button:Button,selected:bool,palette:bool):
	var tone=Color("ffebb3") if palette else TEAL
	var style=skin(tone if selected else Color("fff9e7"),TEAL if selected else Color("bd8c65"))
	style.content_margin_top=4
	style.content_margin_bottom=4
	style.shadow_color=Color("91553370")
	style.shadow_offset=Vector2(0,2)
	if selected:
		style.border_width_bottom=4
		style.border_color=Color("164c46")
	button.add_theme_stylebox_override("normal",style)
	if not palette:button.add_theme_color_override("font_color",PAPER if selected else INK)
	else:
		button.add_theme_color_override("font_outline_color",Color("583527bb"))
		button.add_theme_constant_override("outline_size",3)

func school_start():
	School.sync_day()
	show_world()
	if not hero.has("transfer_day") and not hero.welcome and hero.day==0 and Book.area==17 and hero.school.pending<0:
		hero.welcome=true
		chat(0,local("你真的回来了！我差点没认出你。先去左边的校门，点「进入」，再找蓝色的 17 号柜。","You’re back! I almost didn’t recognize you. Enter the school on the left and look for blue locker 17."),3)
	Book.save()

func touch_mode():
	return Book.settings.get_value("options","stick",OS.has_feature("android") or DisplayServer.is_touchscreen_available())

func change_clock_rate(index:int):
	clock_rate=index
	Book.option("clock_rate",index)
	options()

const ApiSettings=preload("res://game/api_settings.gd")

func choose_dialogue(online:bool):
	if online and not OS.has_feature("offline_only"):
		ApiSettings.open(self)
		return
	_use_relay=false
	options()

func options():
	var stack=panel(local("设置","Settings"),hud if playing else title,940,656 if playing else 522)
	var row=flow(stack)
	for index in 2:
		action(row,["简体中文","English"][index],func():
			Book.locale=index
			Book.option("locale",index)
			options()
		,lang==index)
	action(row,local("关于游戏","About"),credits)
	var mode=flow(stack)
	text(mode,local("对话与日程","Chats & plans"),22,TEAL)
	var offline_only=OS.has_feature("offline_only")
	var detail=local("完全离线，无需密钥。对话和存档留在本机。","Play offline without a key. Chats and saves stay on this device.")
	if offline_only:
		detail=local("纯离线版 · 对话、日程和存档均在本机处理。","Offline edition · Chats, plans and saves stay on this device.")
	else:
		action(mode,local("本地模式","Local mode")+("" if _use_relay else "  ✓"),choose_dialogue.bind(false),not _use_relay)
		action(mode,local("AI 模式","AI mode")+("  ✓" if _use_relay else "…"),choose_dialogue.bind(true),_use_relay).name="ApiOpen"
		if _use_relay:
			detail=local("仅本次联网，可能收费。切回本地模式即清除密钥。","Online for this session. Fees may apply. Local mode clears your key.")
	text(stack,detail,18,INK,true)
	var sound=flow(stack)
	action(sound,local("配乐","Music")+("  ✓" if Music.enabled else "  —"),func():
		Music.enabled=not Music.enabled
		Book.option("music",Music.enabled)
		options())
	action(sound,local("音效","Sounds")+("  ✓" if Music.effects else "  —"),func():
		Music.effects=not Music.effects
		Book.option("effects",Music.effects)
		options())
	action(sound,local("偶遇提示","Encounter hints")+("  ✓" if encounters.enabled() else "  —"),encounters.toggle).name="MomentHints"
	var pace=flow(stack)
	text(pace,local("探索时的时间流速","Exploration clock"),22,TEAL)
	for i in CLOCK_RATES.size():
		var label=local(["悠闲","舒缓","轻快","快速"][i],["Leisurely","Relaxed","Brisk","Fast"][i])
		action(pace,label,change_clock_rate.bind(i),clock_rate==i)
	var rate_text=local("现实 %s 秒 = 游戏内 1 分钟","%s real sec = 1 game minute")%CLOCK_SECONDS[clock_rate]
	text(stack,rate_text+local("。对话和菜单会暂停计时。",". Menus and dialogue pause the clock."),19,INK,true)
	if playing:
		var pad_options=flow(stack)
		action(pad_options,local("虚拟摇杆","Joystick")+("  ✓" if touch_mode() else "  —"),func():
			Book.option("stick",not touch_mode())
			options())
		if touch_mode():
			for level in 3:
				action(pad_options,local(["小","中","大"][level],["Small","Medium","Large"][level]),func():
					hero.controlSize=level
					Book.save()
					options(),level==hero.controlSize)
		action(stack,local("纯友情模式","Friendship only")+("  ✓" if hero.friendOnly else "  —"),func():
			hero.friendOnly=not hero.friendOnly
			Book.save()
			options())
		action(stack,local("存档管理","Saves"),saves)
		action(stack,local("保存并回标题","Save & exit"),func():
			if Book.save():title()
			else:save_warning(options))
	text(stack,local("WASD 移动 · Shift 奔跑 · E 互动 · M 地图 · Tab 背包 · Esc 返回","WASD move · Shift run · E interact · M map · Tab bag · Esc back"),20,TEAL,true)

func credits():
	var body=panel(local("放学以后   ·   枫木高中","After School   ·   Maplewood High School"),options)
	text(body,local("美术采用原创像素绘制、AI 辅助绘图与实时动画。配乐和环境声由游戏合成。","Original pixel art, AI-assisted illustrations and real-time animation. The game synthesizes the score and ambient sounds."),20,TEAL,true)
	if OS.has_feature("offline_only"):
		text(body,local("纯离线版。可在存档管理中导出进度。","Offline edition. Export your progress from Saves."),19,INK,true)
	else:
		text(body,local("默认本地游玩。可在设置中自带密钥启用 AI 对话和日程。服务商会收到本次消息、角色状态和行程摘要，可能收费。切回本地或退出游戏即清除密钥。","Play locally by default. You can use your own key for AI chats and plans in Settings. The provider receives your current message, character status and schedules. Fees may apply. Switching to local mode or quitting clears your key."),19,INK,true)
	text(body,"Godot Engine  "+Engine.get_version_info().string,22,RED)
	text(body,Engine.get_license_text(),17,INK,true)
	text(body,"Noto Sans CJK SC",22,RED)
	text(body,FileAccess.get_file_as_string("res://art/OFL-Noto.txt"),17,INK,true)

func save_warning(back:Callable):
	info(local("未能写入存档","Couldn’t save"),local("进度仍保留在游戏里。请检查可用空间，或导出 JSON 留作备份。","Your progress is still in memory. Check free space or export a JSON backup."),back)

func manual_slot(index:int):
	if not playing or index not in [1,2,3]:return
	if not Book.save(index):
		save_warning(saves)
		return
	Music.chime(1)
	saves(index)

func saves(written:int=-1):
	var stack=panel(local("存档管理","Save files"),hud if playing else title,1000,646)
	for index in 4:
		var saved=Book.read_save(Book.path(index))
		var paper=PanelContainer.new()
		paper.add_theme_stylebox_override("panel",skin(Color("e6f1d9") if written==index else Color("fff8e5"),TEAL if written==index else Color("c88e5b")))
		stack.add_child(paper)
		var line=HBoxContainer.new()
		line.add_theme_constant_override("separation",13)
		paper.add_child(line)
		photo(line,ui_icons.texture("save" if index else "calendar"),Vector2(32,32))
		var tag=local("自动存档","Auto") if index==0 else local("存档 ","Slot ")+"#"+str(index)
		var label=column(line)
		label.add_theme_constant_override("separation",1)
		var valid=not saved.is_empty()
		var empty=local("文件无法读取","Unreadable") if FileAccess.file_exists(Book.path(index)) else local("空","Empty")
		var caption=text(label,tag+"   ·   "+(saved.name if valid else empty),21,INK)
		caption.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		if valid:
			var day=Book.calendar(saved.day)
			var address=Book.place(saved.area) if saved.version==2 else local("旧版存档","Legacy")
			var when=local("第 %d 天","Day %d")%(saved.day+1)+"   ·   %s/%s   %s   ·   "%[day.month,day.num,Book.clock(saved.time)]
			var details=text(label,when+address,17,TEAL)
			details.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		if written==index:text(line,local("✓ 已保存","✓ Saved"),19,TEAL)
		if not saved.is_empty():action(line,local("读取","Load"),restore_game.bind(saved))
		if playing and index>0:action(line,local("保存","Save"),manual_slot.bind(index),true)
	var actions=flow(stack)
	action(actions,local("导入 JSON","Import JSON"),choose_file.bind(false))
	if playing:action(actions,local("导出 JSON","Export JSON"),choose_file.bind(true))
	if FileAccess.file_exists(years._cycle_path(4)):action(actions,local("历届存档","Cycle archives"),years._archives)
	text(stack,local("读取或导入后会更新自动存档。手动存档可跨学年保留。","Loading or importing updates your autosave. Manual saves persist across years."),18,TEAL,true)

func restore_game(value:Dictionary):
	Book.restore(value)
	dashboard.page=0
	dashboard.mode=0
	playing=true
	school_start()

var browser_import

func _receive_file(args:Array,source_id:int):
	if screen!="menu" or not is_instance_valid(panel_root) or panel_root.get_instance_id()!=source_id:return
	var value=Book.parse_save(str(args[0])) if args.size()==1 else {}
	if value.is_empty():
		info(local("导入失败","Import failed"),local("请选用完整的游戏存档（最多 6 MB）。","Choose a valid save up to 6 MB."),saves)
	else:
		restore_game(value)

func choose_file(exporting:bool):
	if OS.has_feature("web"):
		if exporting:
			JavaScriptBridge.download_buffer(Book.snapshot().to_utf8_buffer(),"Maplewood.json","application/json")
		else:
			browser_import=JavaScriptBridge.create_callback(_receive_file.bind(panel_root.get_instance_id()))
			var browser=JavaScriptBridge.get_interface("window")
			browser.mapleReadSave=browser_import
			JavaScriptBridge.eval("""
			(() => {
				const input = document.createElement('input');
				input.type = 'file';
				input.accept = '.json,application/json';
				const receive = window.mapleReadSave;
				delete window.mapleReadSave;
				input.onchange = async () => {
					const file = input.files[0];
					if (!file) return;
					let text = '';
					try { if (file.size <= 6000000) text = await file.text() } catch {}
					receive(text);
				};
				input.click();
			})()
			""",true)
		return
	var picker=FileDialog.new()
	picker.access=FileDialog.ACCESS_FILESYSTEM
	picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	picker.add_filter("*.json","Maplewood")
	if exporting:picker.current_file="Maplewood.json"
	picker.file_selected.connect(func(path):
		if exporting:
			if not Book.save(0,path):save_warning(saves)
		else:
			var value=Book.read_save(path)
			if not value.is_empty():restore_game(value)
			else:info(local("导入失败","Import failed"),local("请选择完整的游戏存档。","Choose a valid save."),saves))
	ui.add_child(picker)
	picker.popup_centered_ratio(.82)

func _process(delta):
	elapsed+=delta
	reel_tick(delta)
	if screen=="title":background.scale=Vector2.ONE*(1.014+.012*sin(elapsed*.41))
	if screen=="reveal":background.scale=Vector2.ONE*minf(1.13,background.scale.x+delta*.014)
	if screen!="world":return
	Book.advance(delta*CLOCK_RATES[clock_rate])
	counter+=delta
	autosave+=delta
	if counter>.15:
		counter=0
		if School.process_time():teacher()
		elif hero.time>=1439:sleep_until(hero.day+1)
		else:
			update_hud()
			wayfinder.update()
			if screen=="world":
				dispute.tick()
				if screen=="world" and not is_instance_valid(dispute.field):
					corner.tick()
					if screen=="world":encounters.tick()
	if autosave>15:
		planner.update()
		autosave=0
		Book.save()

func _unhandled_key_input(event):
	if not event.pressed or event.echo:return
	if event.keycode==KEY_ESCAPE:
		if back_action.is_valid():back_action.call()
		elif screen=="world":options()
		return
	if screen=="cinema" and event.keycode in [KEY_ENTER,KEY_SPACE]:
		cutscene(chapter+1)
		return
	if screen!="world":return
	match event.keycode:
		KEY_E:interact()
		KEY_M:town_map()
		KEY_TAB:bag()
		KEY_P:phone()
		KEY_J:together.hub()
		KEY_G:goals.open(hud)
		KEY_R:dashboard.toggle_run()

func _input(event):
	# A press can reach the new scene in the same frame as the old door.
	if screen=="world" and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed and has_node("DoorTransition"):
		get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if screen=="world" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		world.point_to(world.to_local(event.position))

func show_world():
	background.hide()
	background.texture=null
	background.scale=Vector2.ONE
	world.show()
	world.load_area()
	hud()
	fade()
	if screen=="world" and hero.has("transfer_day") and not hero.welcome and Book.area==17 and not Book.inside:
		hero.welcome=true
		if not hero.met[0] and hero.day==0 and hero.time<495:
			var opening=transfer_opening(0)
			if opening:chat(0,opening[0]+local(" ……柜子在左边那扇门里。"," …The locker’s through the door on the left."),opening[1],true)
		Book.save()

func hud():
	planner.update()
	if playing:
		Book.Rumors.sync()
		Book.Letters.sync()
	if hero.school.pending>=0:
		teacher()
		return
	if Book.today.grade==4 and hero.future<0:
		graduation()
		return
	clear("world")
	world.active=true
	effects.mode="off" if Book.inside else "world"
	dashboard.hud()
	if not Book.inside:
		var index=Book.area
		for pair in [[-7,Vector2(545,90),"▲ "],[7,Vector2(541,645),"▼ "],[-1,Vector2(17,366),"◀ "],[1,Vector2(1080,366),"▶ "]]:
			var other=index+pair[0]
			if other<0 or other>34 or (abs(pair[0])==1 and floori(index/7.0)!=floori(other/7.0)):continue
			var sign_button=action(ui,pair[2]+Book.place(other),change_area.bind(other))
			sign_button.position=pair[1]
			if pair[0]==-7:sign_button.name="BlockNorth"
			if pair[0]==1:sign_button.position.x=1263-sign_button.get_minimum_size().x
			sign_button.modulate=Color.WHITE if Book.opened(other) else Color("b9a2a9")
	world.passages.mount(self)
	world.avenue.follow(world)
	if Home.at_home():
		var home_bar=HBoxContainer.new()
		home_bar.position=Vector2(251 if touch_mode() else 20,645)
		home_bar.add_theme_constant_override("separation",9)
		ui.add_child(home_bar)
		action(home_bar,local("线索本","Clues"),hints)
		action(home_bar,local("收藏","Items"),collection)
		action(home_bar,local("环顾四周","Look around"),look_around)
	prompt=action(ui,"",interact,true)
	prompt.position=Vector2(811,645)
	street_life.mount(self)
	world.commute.mount(self)
	update_hud()
	wayfinder.mount()
	if not hero.agenda.appointment.is_empty() and hero.time>=900:
		action(ui,local("放学约谈","Meet teacher"),tutoring,true).position=Vector2(1034,85)
	if touch_mode():
		if not ui.has_node("TownStick"):
			var stick=preload("res://game/stick.gd").new()
			stick.name="TownStick"
			stick.configure(hero.controlSize)
			stick.moved.connect(func(axis):world.analog=axis)
			ui.add_child(stick)
		prompt.custom_minimum_size=Vector2(175+hero.controlSize*16,50+hero.controlSize*7)

var phone_button:Button

func update_hud():
	dashboard.update()
	var who=world.interaction()
	var spot=Home.nearest()
	prompt.text="E  ·  "+(Book.person(who) if who>=0 else Book.word(Home.LABELS[spot]) if spot>=0 else local("地点活动","Activities"))
	if Home.at_home():
		var kin=world.relative_at(Book.pos)
		if kin>=0:prompt.text="E  ·  "+Book.word(KIN[kin])
		elif world.companion.point.distance_to(Book.pos)<62:prompt.text=local("E  ·  摸摸","E  ·  Pet")
	if decor.by_locker():prompt.text=local("E  ·  17 号柜","E  ·  Locker 17")
	if world.life.caller>=0:
		var caller=world.life.caller
		prompt.text=local("E  ·  回应 ","E  ·  Reply ")+(Book.person(caller) if caller<85 else Book.word(KIN[caller-85]))
	var door=world.passages.nearby()
	var use_door=door>=0
	prompt.visible=not use_door
	for i in world.passages.signs.size():
		var sign_button=world.passages.signs[i].button
		if is_instance_valid(sign_button):sign_button.get_node("Shortcut").visible=use_door and door==i and not touch_mode()
	var project=together.art.near(Book.pos)
	if project>=0 and world.life.caller<0 and who<0:prompt.text="E  ·  "+together.art.title(project)
	var nearby=street_life.nearest()
	if not nearby.is_empty() and world.life.caller<0 and who<0:prompt.text="E  ·  "+nearby
	street_life.refresh()
	world.commute.refresh()
	if town.transit.at_stop() and world.life.caller<0:prompt.text=local("E  ·  校车","E  ·  Bus")
	if touch_mode():prompt.text=prompt.text.trim_prefix("E  ·  ")

func interact():
	var door=world.passages.nearby()
	if door>=0:
		world.passages.signs[door].callback.call()
		return
	if world.life.caller>=0:
		answer_invite(world.life.caller)
		return
	if decor.by_locker():
		decor.open_locker()
		return
	if town.transit.at_stop():
		town.transit.bus(hud)
		return
	if Home.at_home():
		var kin=world.relative_at(Book.pos)
		if kin>=0:
			family(kin)
			return
		if world.companion.point.distance_to(Book.pos)<62:
			play_pet()
			return
	var who=world.interaction()
	if who>=0 and hero.calls.has(str(who)):answer_invite(who)
	elif who>=0:chat(who)
	elif street_life.use_nearest():return
	elif together.art.near(Book.pos)>=0:together.site(together.art.near(Book.pos))
	elif Home.nearest()>=0:house_object(Home.nearest())
	else:activities()

func effective_kind(index:int,kind:String) -> String:
	if kind=="confess" and not Bonds.can_confess(index):kind="personal"
	if kind=="anniversary" and not Bonds.anniversary(index):kind="personal"
	if kind=="planned" and not Bonds.waiting_for(index):kind="personal"
	if kind=="amends" and Bonds.stats(index).late<0:kind="personal"
	if kind=="local" and hero.favors[index-25]==2:kind="news"
	if kind=="note" and hero.guide!=1:kind="personal"
	if kind=="promise" and hero.chapter[index]!=2:kind="personal"
	if kind=="invite" and hero.field.done[index]==hero.day:kind="personal"
	return kind

func call_subject(index:int,kind:String) -> String:
	var label=voices.subject(index,kind)
	return label if label else Greetings.title(index,effective_kind(index,kind))

func answer_invite(index:int,remote=false):
	if index>=85:
		family(index-85)
		return
	if voices.initiate(index,remote):return
	var key=str(index)
	var missed=hero.calls.get(key,[])
	if missed.is_empty():return
	var kind=effective_kind(index,missed[2])
	hero.invitations[key]=int(hero.day)
	hero.calls.erase(key)
	var lines=Greetings.exchange(index,kind,INVITES)
	if world.life.caller==index:world.life.react(index,lines[3])
	chat(index,lines[0],lines[3],remote,offer_answer.bind(index,kind,lines,remote,missed))
	Book.remember(index,Book.clock(missed[0])+" · "+Book.place(missed[1])+"   “"+lines[0]+"”")
	world.queue_redraw()
	Book.save()

func offer_answer(row:Node,index:int,kind:String,lines:Array,remote:bool,missed:Array):
	if kind=="invite":
		if hero.time<=1290:action(row,lines[1],meet_up.bind(index),true)
		action(row,local("记下邀约","Keep invite"),keep_invite.bind(index))
	elif kind=="promise":
		var destination=db.stories[index][0]
		action(row,lines[1]+" · "+Book.place(destination),change_area.bind(destination),true)
	elif kind=="confess":action(row,lines[1],confession.bind(index),true)
	elif kind in ["planned","amends"]:action(row,lines[1],outing.bind(index),true)
	elif kind=="anniversary":action(row,lines[1],outing.bind(index),true)
	elif kind in ["local","news"]:
		if hero.favors[index-25]>0:action(row,local("翻开镇上的小事","Open local stories"),town_requests,true)
	else:
		action(row,lines[1],reply_to_offer.bind(index,kind,lines,remote),true)
	action(row,local("待会儿聊","Later"),func():
		hero.calls[str(index)]=missed
		Book.save()
		hud())

func reply_to_offer(index:int,kind:String,lines:Array,remote:bool):
	if hero.talked[index]!=hero.day:
		hero.talked[index]=int(hero.day)
		hero.hearts[index]+=1
		hero.growth[index]+=1
		hero.trust[index]+=1
		if kind=="lunch":hero.energy=mini(100,hero.energy+5)
		if kind in ["anniversary","birthday","festival"]:hero.bond[index]+=1
		Book.advance(4)
	if kind=="note":hero.guide=2
	Book.remember(index,hero.name+" · "+lines[1]+"\n"+Book.person(index)+" · "+lines[2])
	School.process_time()
	Book.save()
	chat(index,lines[2],4 if kind=="anniversary" else 1,remote)

func missed_calls():
	world.schedule.refresh()
	var body=panel(local("今天谁找过我","Who called today"),phone,980,566)
	if hero.calls.is_empty():
		text(body,local("路上没来得及回的话，放学后还能在这里接着聊。","Missed someone on the way? Pick up the conversation here today."),22,TEAL,true)
	var keys=hero.calls.keys()
	keys.reverse()
	for key in keys:
		var index=int(key)
		var entry=hero.calls[key]
		var row=flow(body)
		action(row,Book.person(index)+"   “"+call_subject(index,entry[2])+"”",answer_invite.bind(index,true),true)
		text(row,Book.clock(entry[0])+"   ·   "+Book.place(entry[1]),19,TEAL)
		action(row,local("去找对方","Find"),locate.bind(index))

func look_around():
	var stack=panel(Home.scene_name(),hud,932,372,true)
	text(stack,local("轻点家具，或靠近后按 E。闪光的地方值得仔细看看。","Tap the furniture or approach and press E. Watch for glints."),20,TEAL,true)
	var row=flow(stack)
	if decor.bedroom():action(row,local("布置卧室","Decorate room"),decor.room,true)
	for spot in Home.spots():action(row,Book.word(Home.LABELS[spot]),house_object.bind(spot))

func change_area(index:int):
	wayfinder.go(index)

func leave_room():
	if hero.classroom>=0:
		Book.enter(17,true,Vector2(953,431))
		world.direction=0
		show_world()
		Book.save()
		return
	Book.enter(Book.area,false,world.passages.return_to(Book.area))
	Book.pos=world.restrict(Book.pos)
	world.direction=0
	show_world()
	Book.save()

func town_map():
	var stack=panel(local("枫木镇地图","Maplewood")+"   ·   %d / 35"%hero.visited.size(),hud,1232,686)
	var bar=stack.get_parent().get_parent().get_child(0)
	var find_people=action(bar,local("地图找人","Find people"),people_map.open,true)
	find_people.name="FindPeople"
	find_people.icon=ui_icons.texture("people",2)
	bar.move_child(find_people,1)
	var atlas=preload("res://game/scenery_map.gd").new()
	stack.add_child(atlas)
	atlas.setup(change_area)

func guide_text():
	if Book.hero.guide==0 and Book.area in [23,24]:return local("去学校 · 08:15 上课","School starts at 08:15")
	return local(["① 领取 17 号柜","② 找莉莉聊聊","③ 试课或自由探索","✓ 认识校园"][int(hero.guide)],["① Find locker 17","② Talk to Lily","③ Try a club or explore","✓ Welcome"][int(hero.guide)])

func guide():
	var stack=panel(guide_text(),hud)
	text(stack,local("下楼吃早饭。出门点校车站牌，或往东走到车站再向北。到校后进门找 17 号柜。","Have breakfast downstairs. Tap the bus sign outside or walk east, then north. Find locker 17 inside school."),23,INK,true)
	if Book.area in [23,24] and not Book.inside:
		action(stack,local("步行去学校","Walk to school"),func():
			hud()
			world.commute.cancel(world)
			world.commute.toggle(world))
	else:action(stack,local("去学校","School"),change_area.bind(17))
	action(stack,local("给莉莉发消息","Message Lily"),chat.bind(0,"",-1,true))
	action(stack,local("关闭引导","Hide guide") if not hero.guideHidden else local("恢复引导","Show guide"),func():
		hero.guideHidden=not hero.guideHidden
		hud())

func classes(section:int=-1,offset:int=0):
	School.sync_day()
	if School.process_time() or hero.school.pending>=0:
		teacher()
		return
	if section<0:section=School.group(-1)
	var date=Book.calendar(int(hero.day)+offset)
	var record=hero.school
	var stack=panel(local("每周课表","Weekly timetable")+"  ·  %s  %d/%d  %s"%[School.CLASSES[section],date.month,date.num,School.weekday(hero.day+offset)],hud,1130,667)
	var choices=flow(stack)
	for index in 5:action(choices,School.CLASSES[index]+(" ★" if index==School.group(-1) else ""),classes.bind(index,offset),index==section)
	if offset:action(choices,local("前一天","Earlier"),classes.bind(section,offset-1))
	if offset<6:action(choices,local("后一天","Later"),classes.bind(section,offset+1))
	action(choices,local("学生名册","Roster"),roster.bind(section,offset))
	action(choices,local("成绩单","Grades"),transcript)
	if not offset:action(choices,local("进教室","Classroom"),classroom.bind(section))
	if not date.school:text(stack,local("今天没有课，去过自己的周末或假期吧。","No classes. Enjoy your break."))
	else:
		var focus=School.next_period() if offset==0 and section==School.group(-1) else -1
		for period in School.STARTS.size():
			if period==1:text(stack,"%s – %s   "%[Book.clock(School.ENDS[0]),Book.clock(School.STARTS[1])]+local("课间与午餐","Break and lunch"),19,TEAL)
			var course=School.subject(hero.day+offset,section,period)
			var row=flow(stack)
			var title="%s – %s   %s · %s"%[Book.clock(School.STARTS[period]),Book.clock(School.ENDS[period]),Book.word(School.COURSES[course]),School.COURSES[course][2]]
			text(row,("▶  " if period==focus else "     ")+title,21,RED if period==focus else INK).custom_minimum_size.x=397
			if offset or section!=School.group(-1):continue
			var status=int(record.marked[period])
			if status!=0:
				text(row,["",local("出席","Present"),local("积极参与","Active"),local("缺席","Absent")][status],21,RED if status<0 else TEAL)
				if status<0 and period in record.checks and School.period_at(hero.time)==period and hero.time<=School.ENDS[period]-8:
					action(row,local("回去补听","Rejoin"),_rejoin.bind(period))
			elif period==focus:
				if not School.in_room(course):
					var goal=local("体育馆","Gym") if course==4 else local("%s 班","Class %s")%School.CLASSES[section]
					text(row,"→ "+goal,20,TEAL)
				action(row,local("动手 · ","Try · ")+Book.word(School.INTEREST[course]),take_class.bind(period,2),true).disabled=hero.energy<School.active_cost()
				action(row,local("听课","Attend"),take_class.bind(period,1))
				action(row,local("逃课","Skip"),take_class.bind(period,0))
		if School.exam_day(hero.day+offset)>=0:text(stack,local("考试日 · 放学后公布本学期成绩","Exam day · results after class"),21,RED)
	text(stack,local("缺课 %d 节 · 约谈 %d 次 · 期中 10/26、3/9 · 期末 12/15、5/24","Missed %d · Meetings %d · Midterms Oct 26, Mar 9 · Finals Dec 15, May 24")%[hero.missed,record.meetings],19,TEAL,true)
	var links=flow(stack)
	action(links,local("课堂笔记","Class notes"),seminar_notes)
	if hero.missed>0 or School.failed_final()!="":action(links,local("补习与补考","Tutoring & retakes"),tutoring)
	action(links,local("今日故事","Today’s story"),agenda)
	if record.grades.size():action(links,local("历次考试","Past exams")+"  ·  "+str(record.grades.size()),exam_history)
	_final_notice(stack)

func take_class(period:int,level:int):
	School.sync_day()
	if hero.school.pending>=0:
		teacher()
		return
	if period<0 or period!=School.next_period() or level not in range(3):return
	var course=School.subject(hero.day,School.group(-1),period)
	if level>0 and not School.in_room(course):
		_school_go(School.destination(course),-1 if course==4 else School.group(-1),_lesson_arrival.bind(hero.day,period,level))
		return
	if not School.attend(period,level):return
	if level>0:Book.Together.daily(5)
	if level:
		show_world()
		Music.chime(1)
	elif hero.classroom>=0:
		Book.enter(17,true,Vector2(953,431))
		world.direction=0
		show_world()
	Book.save()
	if hero.school.pending>=0:teacher()
	elif level==0:info(local("侧门开着","The side door"),local("铃响过了。老师可能来巡查，你可以去别处，也可以留下来。","The bell rings. A teacher may come by. Stay or head somewhere else."),hud)
	elif level==2:lesson_scene(course,period)
	else:lesson_recap(course,period)

func _lesson_arrival(day:int,period:int,level:int):
	if day!=hero.day or not School.in_room(School.subject(day,School.group(-1),period)):return
	if hero.school.pending>=0:
		teacher()
	elif level==-1:
		if School.catch_up(period):
			Book.Together.daily(5)
			Book.save()
			show_world()
		else:classes()
	elif period==School.next_period() and (level!=2 or hero.energy>=School.active_cost()):
		take_class(period,level)
	else:classes()

func _rejoin(period:int):
	var course=School.subject(hero.day,School.group(-1),period)
	hero.school.pending=-1
	if School.in_room(course):_lesson_arrival(hero.day,period,-1)
	else:_school_go(School.destination(course),-1 if course==4 else School.group(-1),_lesson_arrival.bind(hero.day,period,-1))

func teacher():
	var pending=int(hero.school.pending)
	if pending<0:return
	var subject=hero.school.get("pending_course",School.subject(hero.day,School.group(-1),pending))
	var teacher_name=School.COURSES[subject][2]
	var body=panel(teacher_name+local(" 老师"," · Teacher")+"  /  "+Book.place(Book.area),Callable(),981,430,true)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",23)
	body.add_child(row)
	var staff=photo(row,staff_portrait(subject),Vector2(238,256))
	var stack=column(row)
	var remark=local("「我刚点过名。你躲在这里，是不想回去，还是有什么事不敢告诉我？」","“I just took attendance. Are you avoiding class, or is something wrong?”")
	if hero.agenda.broken>0:remark=local("「上次你说放学会来，我等到灯都灭了。这次你想怎么补上？」","“Last time I waited until the lights went out. How do you want to make it up?”")
	elif hero.agenda.kept>0:remark=local("「你上回补的笔记写得挺好。我知道你跟得上，今天怎么了？」","“Those notes you made up were good. I know you can do this. What happened today?”")
	KinFaces.react(staff,remark,5 if hero.agenda.broken>0 else 6)
	text(stack,remark,22,INK,true)
	if School.period_at(hero.time)==pending and hero.time<=School.ENDS[pending]-8:
		action(stack,local("跟老师回去，补听后半节","Come back for the rest"),_rejoin.bind(pending),true)
	action(stack,local("说实话，约好放学补课","Explain and arrange tutoring"),func():
		hero.school.pending=-1
		hero.agenda.appointment=[int(hero.day),subject,pending]
		Book.remember(88+subject,local("约好今天放学后在学校补课。","Arranged to meet after school."))
		Book.save()
		info(teacher_name,local("「放学后我在学校等你。笔记我带，你带两支笔。」","“After school, here. I’ll bring notes, you bring two pens.”"),hud)).disabled=not hero.agenda.appointment.is_empty()
	action(stack,local("沉默，接受家长通知","Stay quiet · call home"),func():
		hero.school.pending=-1
		hero.mood=maxi(0,hero.mood-8)
		hero.school.fault=true
		Book.remember(85,local("学校打来电话，爸爸知道了逃课的事。","School called Dad about the missed class."))
		Book.save()
		hud())

func elapse(minutes:int):
	Book.advance(minutes)
	var seen=School.process_time()
	Book.save()
	if seen:teacher()
	elif hero.time>=1439:sleep_until(hero.day+1)
	else:hud()

func sleep_until(target:int):
	if target<=hero.day:return
	var previous=Book.today.grade
	School.sync_day()
	if hero.school.pending>=0:
		teacher()
		return
	hero.time=1439
	School.process_time()
	if Book.today.grade<4:target=mini(target,db.graduation)
	Bonds.update_clock(target,420)
	for missed_day in range(int(hero.day)+1,target):
		var day=Book.calendar(missed_day)
		if day.school:
			hero.day=missed_day
			Book.today=day
			# 23:59 只结算已结束的课和考试，不制造巡查记录。
			School.process_time()
	Book.rest(target)
	School.sync_day()
	show_world()
	Book.save()
	if previous!=4 and Book.today.grade==4:graduation()

func graduation():
	years.graduate()

func yearbook():
	var stack=panel(local("枫木纪念册","Yearbook"),hud)
	text(stack,local("上课 %d 节 · 比赛 %d 场 · 获胜 %d 场","Classes %d · Games %d · Wins %d")%[hero.study,hero.matches,hero.wins])
	if hero.future>=0:text(stack,Book.word(db.pathways[hero.future]),24,TEAL)
	years.yearbook(stack)
	Music.cue(&"page")
	for slot in hero.league.size():
		if hero.league[slot]>0:
			text(stack,Book.word(db.grades[floori(slot/5.0)])+" · "+Book.word(db.clubs[slot%5])+"   %d / %d"%[hero.medals[slot],hero.league[slot]]+("  ★" if hero.medals[slot]==3 else ""),21,TEAL)
	for index in 25:
		if hero.signatures[index]:text(stack,Book.person(index)+"  ·  "+Book.word(Moments[index][6]),20,RED,true)
		if hero.chapter[index]>=6:text(stack,db.stories[index][14+lang],20,INK,true)
	action(stack,local("节日票根","Festival tickets"),festivals.album)

func calendar():
	var stack=panel(local("校园日历","Calendar"),hud)
	action(stack,local("纪念册","Yearbook"),yearbook)
	for offset in 375:
		var day=int(hero.day)+offset
		var date=Book.calendar(day)
		if date.event<0:continue
		var event=db.events[date.event]
		var row=flow(stack)
		text(row,"%d / %02d / %02d   %s   ·  %s"%[date.year,date.month,date.num,event[3+lang],Book.place(event[2])])
		if offset:
			action(row,local("快进","Skip to"),func():
				var ask=panel(local("跳过 %d 天？","Skip %d days?")%offset,calendar)
				text(ask,local("跳过的课程记缺席，影响考试成绩。活动不会自动参加。","Skipped lessons count as absences and affect exams. Festivals will be missed."),22,INK,true)
				action(ask,local("确认","Confirm"),sleep_until.bind(day)))
		else:action(row,local("前往","Go"),change_area.bind(int(event[2])))

func bag():
	var stack=panel(hero.name+"  ·  "+local("背包","Bag")+"   $"+str(int(hero.money)),hud)
	var links=flow(stack)
	action(links,local("随身小物","Keepsakes"),collection,true)
	action(links,local("线索本","Clues"),hints)
	action(links,local("相册","Album"),album)
	var row=flow(stack)
	for index in 5:
		text(row,("★ " if hero.club==index else "")+Book.word(db.clubs[index])+" "+str(int(hero.skills[index])),20,TEAL)
	var stats=flow(stack)
	for index in 9:text(stats,Book.word(db.attributes[index])+" "+str(int(hero.attributes[index])),19)
	for index in 4:text(stack,Book.word(db.gifts[index])+" × "+str(int(hero.gifts if index==0 else hero.presents[index-1])))
	action(stack,local("吃曲奇 · 体力 +15","Cookie · Energy +15"),func():
		hero.gifts-=1
		hero.energy=mini(100,hero.energy+15)
		elapse(0)).disabled=hero.gifts<1
	town.bag(stack)
	action(stack,local("便利店礼物","Store gifts"),corner.bag)
	for index in hero.found:text(stack,Book.place(index)+"  ·  "+db.discoveries[index][2+lang],19,TEAL)

func locate(index:int):
	var now=planner.person_now(index)
	if not now:return
	if now.room==-3:
		if index<85:chat(index,"",-1,true)
		else:phone()
		return
	wayfinder.go(now.area,now.room,index)

func phone():
	dashboard.open()

func use_object(index:int):
	var area=Book.area
	if not Book.inside:
		Book.enter(area,true,Vector2(652,582))
		if area==23:hero.house.floor=1
		world.direction=1
		show_world()
		Book.save()
		return
	if Home.at_home():
		house_object(index)
		return
	if hero.classroom>=0:
		if index==0:classes(hero.classroom)
		elif index==1:agenda()
		else:tutoring()
		return
	var prop=Book.word(world.PROPS[world.room][index])
	var stack=panel(Book.place(area)+"  ·  "+prop,hud,900,439,true)
	town.prop_actions(stack,area,index)
	trail_actions(stack,area,index)
	var key="%d:%d"%[area,index]
	var use_count=int(hero.props.get(key,0))
	hero.props[key]=use_count+1
	if area==17 and index==0:
		if hero.guide==0:
			hero.guide=1
			world.life.seen.erase(world.life.hour_key(0))
			hero.calls.erase("0")
		text(stack,local("蓝色柜门响了一声。里面夹着莉莉的纸条：「铁盒还在老地方吗？」","The blue door clicks. A note from Lily: “Is our tin still there?”") if not use_count else local("纸条还压在课本底下。","The note is tucked under your books."),21,TEAL,true)
		action(stack,local("联系莉莉","Contact Lily"),chat.bind(0,"",-1,true))
		action(stack,local("打开 17 号柜","Open locker 17"),decor.locker,true)
	if area==12 and Home.has("boat") and not Home.has("lake"):action(stack,local("叫莉莉一起放纸船","Float the boat with Lily"),lake_boat,true)
	if area==17 and index==1:
		var board=flow(stack)
		action(board,local("社团招新","Club sign-ups"),club_board.open,true)
		action(board,local("今日课表","Today’s classes"),classes)
	if area==17:action(stack,local("教室走廊","Classrooms"),class_list)
	if area in db.venues:action(stack,local("球队活动","Club activities"),activities)
	if area not in hero.found:
		action(stack,db.discoveries[area][lang],discover,true)
	else:text(stack,local("曾在这里找到：","Found here: ")+db.discoveries[area][2+lang],20,TEAL)
	for who in 25:
		if int(db.stories[who][0])==area and who not in hero.clues:
			action(stack,local("查看：","Examine: ")+Book.word(People.CLUE_NAMES[who]),clue.bind(who))
	if hero.lastUse[area]!=hero.day:
		action(stack,[local("仔细翻找  ·  10 分钟","Look closer · 10 min"),local("整理一下  ·  20 分钟","Tidy up · 20 min"),local("停下来听一会儿","Stop and listen")][index],func():
			hero.lastUse[area]=int(hero.day)
			hero.inspected[area]+=1
			if index==0:hero.money+=2
			if index==1:hero.energy=mini(100,hero.energy+8)
			if index==2:hero.mood=mini(100,hero.mood+6)
			Music.fx(1)
			elapse([10,20,8][index]))
	action(stack,local("地点活动","Activities"),activities)
	Book.save()

func clue(index:int):
	hero.clues.append(index)
	var entry=People.FAMILY[index]
	Book.remember(index,entry[2+lang])
	var stack=panel(Book.word(People.CLUE_NAMES[index]),hud,944,405,true)
	text(stack,People.relative(index)+"  ·  "+local("留下的话","A note"),23,TEAL)
	text(stack,entry[2+lang],25,INK,true)
	if index==0:
		action(stack,local("打开铁盒","Open the tin"),func():
			clear("reveal",show_world)
			world.hide()
			background.show()
			background.texture=load("res://art/tin.png")
			effects.mode="tin"
			Music.scene(3)
			action(ui,local("把车票收好","Keep the tickets"),show_world).position=Vector2(978,620)
			fade())
	action(stack,local("记进手账","Keep this memory"),hud)
	Book.save()

func discover():
	var area=Book.area
	if area not in hero.found:
		hero.found.append(area)
		Book.Together.daily(0)
		hero.mood=mini(100,hero.mood+8)
		if area==30:hero.gifts+=3
		if area==15:hero.study+=1
		if area==17 and hero.guide==0:hero.guide=1
		if hero.found.size()%5==0:hero.money+=10
		Book.advance(15)
		Book.save()
		Music.fx(1)
	info(db.discoveries[area][lang],local("手账里多了一样东西：","Added to your journal: ")+db.discoveries[area][2+lang]+"   %d/35"%hero.found.size(),hud)

func activities():
	var area=Book.area
	var stack=panel(Book.place(area)+"    "+Book.dateline(),hud,1010,603)
	var row=flow(stack)
	for index in range(25,85):
		if hero.favors[index-25]==1 and People.Resident.place(index)==area:action(row,"✦  "+Book.person(index),resident_return.bind(index),true)
	action(row,local("成长目标","Goals"),goals.open.bind(hud))
	action(row,local("算我一个！","Count me in!"),together.hub,true)
	if hero.time>=900 or not Book.today.school:action(row,local("放学邀约","Invitations"),after_school)
	if Home.at_home():
		action(row,local("环顾四周","Look around"),look_around,true)
		action(row,local("上楼","Upstairs") if hero.house.floor else local("下楼","Downstairs"),home_floor.bind(1-hero.house.floor))
	elif hero.classroom>=0:
		action(row,local("班级名册","Roster"),roster.bind(hero.classroom,0))
		action(row,local("放学补习","Tutoring"),tutoring)
	elif Book.inside:
		for index in 3:action(row,Book.word(world.PROPS[world.room][index]),use_object.bind(index))
	else:action(row,local("进入","Enter"),wayfinder.go.bind(area,-1),true)
	if not Book.inside:
		action(row,local("住家门牌","House numbers"),visits.street.bind(area))
		action(row,local("街区散步","Take a walk"),street_life.stroll)
	if area==12 and Home.has("boat") and not Home.has("lake"):action(row,local("叫莉莉一起放纸船","Float the boat with Lily"),lake_boat,true)
	if area not in hero.found and area!=23:action(row,db.discoveries[area][lang],discover)
	if decor.bedroom():action(row,local("布置卧室","Decorate room"),decor.room,true)
	if decor.hall():action(row,local("17 号柜","Locker 17"),decor.locker)
	if area==17:action(row,local("医务室","Nurse"),clinic.visit)
	if area in [22,25]:action(row,local("居民街","Neighborhood") if area==22 else local("便利店","Corner shop"),wayfinder._side,true)
	if area==17 or hero.club>=0:action(row,local("社团公告栏","Club board"),club_board.open)
	action(row,local("新生引导","First steps"),guide)
	places.activities(stack)
	if Book.today.event>=0:
		var event=db.events[Book.today.event]
		if event[2]==area:
			action(stack,event[3+lang],festivals.open,true)
	if area==17:
		action(stack,local("校园特别问答","Campus challenge"),quiz.open.bind(activities),true)
		action(stack,local("查看课表 · 上课 / 逃课","Timetable · Attend / Skip"),classes,true)
		action(stack,local("教室走廊","Classrooms"),class_list)
		var clubs=flow(stack)
		for index in 5:action(clubs,Book.word(db.clubs[index]),change_area.bind(int(db.venues[index])))
	for index in 25:
		if hero.chapter[index]==2 and db.stories[index][0]==area:action(stack,Book.person(index)+" · "+db.stories[index][4+lang],story.bind(index),true)
	var sport=db.venues.find(area)
	if sport>=0:
		var team=db.teams[sport]
		text(stack,Book.word(team.coach)+"  ·  "+Book.word(team.hint),20,TEAL,true)
		var sports=flow(stack)
		action(sports,local("教练 · 联赛","Coach · League"),squad.bind(sport),hero.club==sport)
		if sport>=2 and Book.today.weather in [3,5]:
			action(sports,local("天气不佳 · 室内战术课","Indoor tactics"),func():
				hero.skills[sport]+=1
				var stat=team.focus[hero.drills[sport]]
				hero.attributes[stat]=mini(99,hero.attributes[stat]+2)
				hero.energy-=10
				elapse(45)).disabled=hero.energy<10
		else:
			action(sports,local("训练","Practice") if hero.club==sport else local("试课","Trial"),play.bind(sport,0),true).disabled=hero.energy<10
			if hero.club==sport and hero.skills[sport]>0:
				for mode in 3:action(sports,Book.word(db.matchModes[mode]),play.bind(sport,mode+1)).disabled=hero.energy<10
		action(sports,local("退社","Quit") if hero.club==sport else local("转社","Switch") if hero.club>=0 else local("加入社团","Join"),func():
			hero.club=-1 if hero.club==sport else sport
			Book.save()
			activities())
		var plans=flow(stack)
		for tactic in 3:action(plans,Book.word(team.plays[tactic]),func():
			hero.tactic[sport]=tactic
			activities(),hero.tactic[sport]==tactic)
	town.activities(stack)
	years.alumni(stack)
	if area==23:
		action(stack,local("家庭相册与活动","Family time"),kinship.open,true)
	var breaks=flow(stack)
	action(breaks,local("休息半小时","Rest 30 min"),func():
		hero.energy=mini(100,hero.energy+10)
		elapse(30))
	if hero.time<1080:action(breaks,local("等到傍晚","Wait for evening"),func():elapse(ceili(1080-hero.time)))
	action(breaks,local("回家睡觉","Sleep at home"),sleep_until.bind(int(hero.day)+1))
	var characters=flow(stack)
	for index in world.neighbors:action(characters,Book.person(index),chat.bind(index))

func family(index:int):
	var lines=[
		[["我那件九号球衣还在阁楼。要是找到一封信，先别拆。","My number nine jersey is upstairs. Leave the letter sealed."],["那年决赛我没去。我赶去医院见刚出生的你。","I missed the final to meet you at the hospital."],["想看我的招牌假动作吗？得先把客厅的茶几挪开。","Want to see my footwork? Move the coffee table first."]],
		[["烤箱旁的那张配方不是我的字。","That recipe by the oven isn’t in my handwriting."],["是外婆寄的。她一直说，想回小镇开店的人是我，不是她。","Grandma mailed it. She knew who really wanted a bakery here."],["店门上那只小狐狸，是你小时候画的。","The fox on the bakery door is your drawing."]],
		[["你没有在找一张旧车票吧？没有吧？","You’re not looking for an old ticket, right?"],["我想学你以前的字，给你做一张回家的车票。","I copied your handwriting to make you a ticket home."],["下次你比赛，我要坐第一排。","I want the front row at your next game."]]
	]
	var detail="" if index==0 and hero.school.fault else family_secret(index)
	var line=detail if not detail.is_empty() else Book.word(lines[index][mini(2,hero.family[index])])
	if index==0 and hero.school.fault:
		line=local("老师联系我了。先吃点东西，等你愿意说，我就听。","School called. Eat something first. I’ll listen when you’re ready.")
		hero.school.fault=false
	if hero.last_family[index]!=hero.day:
		hero.family[index]+=1
		hero.last_family[index]=int(hero.day)
	family_dialog(index,line,not detail.is_empty())
