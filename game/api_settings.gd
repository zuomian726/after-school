extends RefCounted

# Only the active Relay holds credentials. Nothing on this screen is written
# to Book, save slots or user preferences, including during provider changes.
static func open(app):
	if OS.has_feature("offline_only"):return
	var body=app.panel(Book.pick("AI 模式   ·   自带 API Key","AI mode   ·   Bring your own API key"),app.options,986,576)
	body.name="ApiSettings"
	var intro=app.town.row(body,12)
	app.photo(intro,app.ui_icons.texture("gear"),Vector2(30,30))
	app.text(intro,Book.pick("请选择可信的 OpenAI Chat Completions 兼容服务。","Use a trusted provider that supports OpenAI Chat Completions."),20,app.TEAL,true)
	var active=Relay.is_enabled()
	var url=_field(app,body,"ApiBase",Book.pick("服务地址","Base URL"),Relay.base_url if active else Relay.DEFAULT_BASE_URL,LineEdit.KEYBOARD_TYPE_URL)
	var model=_field(app,body,"ApiModel",Book.pick("模型","Model"),Relay.model if active else Relay.DEFAULT_MODEL,LineEdit.KEYBOARD_TYPE_DEFAULT)
	var key=_field(app,body,"ApiKey","API Key","",LineEdit.KEYBOARD_TYPE_PASSWORD)
	key.secret=true
	key.placeholder_text=Book.pick("更换服务或模型时，请重新输入密钥","Re-enter your key to change provider or model") if active else Book.pick("输入服务商提供的密钥","Enter your API key")
	# Editing the destination invalidates any draft key for the old host.
	url.text_changed.connect(func(_value):key.text="")
	key.tree_exiting.connect(func():key.text="")
	var note=PanelContainer.new()
	note.add_theme_stylebox_override("panel",app.skin(Color("e6f1d9"),app.TEAL))
	body.add_child(note)
	app.text(note,Book.pick(
		"上方服务商将收到密钥、本次消息、角色状态和每日行程摘要，可能收费。请勿输入隐私。\n联网失败时自动使用本地内容。切回本地或退出游戏会清除密钥。",
		"The provider receives your key, current message, character status and daily plans. Fees may apply. Avoid private details. Local play takes over if the request fails. Switch to local mode or quit to clear your key."
	),18,app.INK,true)
	var status=app.text(body,Book.pick("当前配置仍生效，返回可取消更改。","Your current settings remain active until you apply changes.") if active else Book.pick("默认本地游玩，无需密钥。","Local play needs no API key."),18,app.TEAL,true)
	status.name="ApiStatus"
	var row=app.town.row(body,14)
	var local_button=app.action(row,Book.pick("切回本地并清除密钥","Go local & clear key") if active else Book.pick("保持本地模式","Stay local"),app.choose_dialogue.bind(false))
	local_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var enable=app.action(row,Book.pick("仅本次启用","Enable for this session"),func():
		if not key.is_inside_tree():return
		if not Relay.configure(url.text,model.text,key.text):
			status.add_theme_color_override("font_color",app.RED)
			status.text=Book.pick("请检查 HTTPS 服务地址、模型名和密钥，三个字段均为必填。","Check the HTTPS base URL, model and key. All three are required.")
			return
		app.options()
	,true)
	enable.name="ApiEnable"
	enable.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if OS.has_feature("android") or DisplayServer.is_touchscreen_available():
		# Leave room to scroll the active field above a landscape keyboard.
		var pad=Control.new()
		pad.custom_minimum_size.y=450
		pad.hide()
		body.add_child(pad)
		for field in [url,model,key]:
			field.focus_entered.connect(func():
				pad.show()
				body.get_parent().set_deferred("scroll_vertical",int(field.get_parent().position.y)))
			field.focus_exited.connect(pad.hide)

static func _field(app,body:Control,id:String,caption:String,initial:String,keyboard:LineEdit.VirtualKeyboardType) -> LineEdit:
	var row=app.town.row(body,12)
	var title=app.text(row,caption,21,app.INK)
	title.custom_minimum_size.x=136
	title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var field=LineEdit.new()
	field.name=id
	field.accessibility_name=caption
	field.text=initial
	field.virtual_keyboard_type=keyboard
	field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	field.custom_minimum_size.y=54
	field.add_theme_stylebox_override("focus",app.skin(Color("fffdf1"),app.TEAL))
	row.add_child(field)
	return field
