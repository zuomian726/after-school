extends RefCounted

# Only the owner decides what is sent and where. Family conversations can use
# the same editor without sharing the town's transcript or network request.
static func mount(app,parent:Control,submit:Callable,placeholder:String="") -> LineEdit:
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	parent.add_child(row)
	var field=LineEdit.new()
	field.name="Message"
	field.max_length=160
	field.keep_editing_on_text_submit=true
	field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	field.custom_minimum_size.y=52
	field.placeholder_text=placeholder if placeholder else Book.pick("想说什么？输入后按回车…","Write a reply and press Enter…")
	field.add_theme_stylebox_override("focus",app.skin(Color("fffdf1"),app.TEAL))
	row.add_child(field)
	var state=Book.hero
	var send=func():
		if not is_same(state,Book.hero) or not is_instance_valid(field) or not field.is_visible_in_tree() or not field.editable:return
		var line=field.text.replace("\n"," ").replace("\r"," ").strip_edges()
		if line.is_empty():
			field.grab_focus()
			return
		if not submit.is_valid():return
		field.clear()
		submit.call(line)
		if is_instance_valid(field) and field.is_visible_in_tree() and field.editable:field.grab_focus()
	field.text_submitted.connect(func(_line):send.call())
	var button=app.action(row,Book.pick("发送","Send"),send,true)
	button.custom_minimum_size.x=103
	field.set_meta("send_button",button)
	if not DisplayServer.is_touchscreen_available():field.grab_focus()
	return field

static func busy(field:LineEdit,waiting:bool):
	field.editable=not waiting
	field.get_meta("send_button").disabled=waiting
