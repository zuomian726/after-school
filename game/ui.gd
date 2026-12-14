extends Control

const People=preload("res://game/people.gd")
const Face=preload("res://game/face.gd")
const KinFaces=preload("res://game/kin_faces.gd")
const School=preload("res://game/school.gd")
const Home=preload("res://game/home.gd")
const INK=Color("462534")
const PAPER=Color("fff1d1")
const RED=Color("942c42")
const TEAL=Color("23665f")
@onready var ui=$Interface
@onready var world=$World
@onready var effects=$Atmosphere
@onready var background=$Backdrop
@onready var curtain=$Curtain
var screen=""
var back_action=Callable()
var playing=false
var clinic=preload("res://game/clinic.gd").new()
var wayfinder=preload("res://game/wayfinder.gd").new()
var corner=preload("res://game/corner_shop.gd").new()
var club_board=preload("res://game/club_board.gd").new()
var dispute=preload("res://game/dispute.gd").new()
var residential=preload("res://game/residential.gd").new()
var voices=preload("res://game/voices.gd").new()
var chapters=preload("res://game/chapters.gd").new()
var visits=preload("res://game/visits.gd").new()
var ui_icons=preload("res://game/icons.gd").new()
var arcade=preload("res://game/arcade.gd").new()
var rumors=preload("res://game/rumors.gd").new()
var letters=preload("res://game/term_letters.gd").new()
var goals=preload("res://game/goals.gd").new()
var quiz=preload("res://game/secret_quiz.gd").new()
var encounters=preload("res://game/encounters.gd").new()
var people_map=preload("res://game/people_map.gd").new()
var planner=preload("res://game/day_planner.gd").new()
var hearts_view=preload("res://game/hearts_view.gd").new()
var together=preload("res://game/together.gd").new()
var dashboard=preload("res://game/dashboard.gd").new()
var decor=preload("res://game/decor.gd").new()
var years=preload("res://game/years.gd").new()
var network=preload("res://game/network.gd").new()
var places=preload("res://game/places.gd").new()
var town=preload("res://game/town_life.gd").new()
var festivals=preload("res://game/festivals.gd").new()
var kinship=preload("res://game/kinship.gd").new()
var panel_root:Control
var hero:Dictionary:
	get:return Book.hero
var db:Dictionary:
	get:return Book.db
var lang:int:
	get:return Book.locale

func build_theme():
	var base=Theme.new()
	base.default_font=Book.body_font()
	base.default_font_size=22
	base.set_color("font_color","Label",INK)
	base.set_color("font_color","LineEdit",INK)
	base.set_color("caret_color","LineEdit",INK)
	base.set_stylebox("normal","LineEdit",skin(Color("fffbeb")))
	base.set_color("font_placeholder_color","LineEdit",Color("956453"))
	theme=base

func local(zh:String,en:String) -> String:
	return Book.pick(zh,en)

func skin(color:Color,border:Color=INK) -> StyleBoxFlat:
	var style=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(9)
	style.set_border_width_all(3)
	style.border_color=border
	style.shadow_color=Color("30172eb0")
	style.shadow_size=1
	style.shadow_offset=Vector2(0,4)
	style.content_margin_left=14
	style.content_margin_right=14
	style.content_margin_top=7
	style.content_margin_bottom=7
	return style

func clear(next:String,back=Callable()):
	screen=next
	back_action=back
	world.active=false
	world.analog=Vector2.ZERO
	for child in ui.get_children():
		if world.avenue.crossing and child.name=="TownStick":continue
		ui.remove_child(child)
		child.queue_free()

func rect(parent:Control,pos:Vector2,span:Vector2,color:Color) -> ColorRect:
	var tint=ColorRect.new()
	tint.position=pos
	tint.size=span
	tint.color=color
	tint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(tint)
	return tint

func text(parent:Node,value:String,size:int=22,color:Color=INK,wrap=false) -> Label:
	var label=Label.new()
	label.text=value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if wrap:
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label

func action(parent:Node,label:String,callback:Callable,primary=false) -> Button:
	var button=Button.new()
	button.text=label
	button.focus_mode=Control.FOCUS_NONE
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size",21)
	button.custom_minimum_size=Vector2(0,49)
	button.add_theme_color_override("font_color",PAPER if primary else INK)
	button.add_theme_color_override("font_hover_color",PAPER if primary else INK)
	button.add_theme_color_override("font_pressed_color",INK)
	button.add_theme_stylebox_override("normal",skin(RED if primary else PAPER))
	button.add_theme_stylebox_override("hover",skin(Color("bb473d") if primary else Color("ffdb89")))
	button.add_theme_stylebox_override("pressed",skin(Color("efaa69")))
	button.pressed.connect(func():
		Music.fx()
		if callback.is_valid():callback.call()
	)
	parent.add_child(button)
	return button

func flow(parent:Node) -> HFlowContainer:
	var line=HFlowContainer.new()
	line.add_theme_constant_override("h_separation",12)
	line.add_theme_constant_override("v_separation",10)
	parent.add_child(line)
	return line

func column(parent:Node) -> VBoxContainer:
	var stack=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",12)
	parent.add_child(stack)
	return stack

func box_at(pos:Vector2,span:Vector2) -> PanelContainer:
	var panel=PanelContainer.new()
	panel.position=pos
	panel.size=span
	var style=skin(PAPER)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel",style)
	ui.add_child(panel)
	return panel

func panel(title:String,back:Callable,wide=940,tall=566,dialog=false) -> VBoxContainer:
	clear("dialog" if dialog else "menu",back)
	if not dialog:rect(ui,Vector2.ZERO,Vector2(1280,720),Color("21152c75"))
	var top=700-tall if dialog else (720-tall)*.5
	panel_root=box_at(Vector2((1280-wide)*.5,top),Vector2(wide,tall))
	var base=column(panel_root)
	var bar=HBoxContainer.new()
	base.add_child(bar)
	var heading=text(bar,title,27,RED)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	if back.is_valid():action(bar,local("返回","Back"),back)
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	base.add_child(scroll)
	var inner=column(scroll)
	panel_root.position.y+=14
	panel_root.create_tween().tween_property(panel_root,"position:y",top,.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return inner

func info(title:String,line:String,back:Callable):
	var stack=panel(title,back,840,310,true)
	text(stack,line,25,INK,true)

func photo(parent:Node,image:Texture2D,span:Vector2,dialogue:String="") -> TextureRect:
	var view=TextureRect.new()
	view.texture=image
	view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.custom_minimum_size=span
	parent.add_child(view)
	return KinFaces.attach(view,dialogue)

func fade():
	var scenery_layer=world.get("scenery")
	if scenery_layer:
		if not world.visible:scenery_layer.reset()
		elif scenery_layer.before_change(world):return
	# Only the very first frame, a new day or a cinematic needs a curtain.
	# Bind it to this screen, behind its controls. A quick skip cancels it
	# automatically, and it never competes with the camera's white flash.
	var veil=rect(ui,Vector2.ZERO,Vector2(1280,720),Color("281933d9"))
	ui.move_child(veil,0)
	var sweep=veil.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	sweep.tween_property(veil,"color:a",0.0,.31)
	sweep.tween_callback(veil.queue_free)
