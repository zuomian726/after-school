extends RefCounted

const INK=Color("191633")
const PAPER=Color("fff3d0")
const SUN=Color("ffcf46")
const POP=Color("f75241")
const SKY=Color("49dce5")

class Strip extends Control:
	var mode=0
	var streak=0
	var frame=0
	var clock=0.0
	const HEAD=[
		"...###..##..","..#########.",".###########",".##aaaaaa###","####bbbbbb#.",
		"##b##bbb###.",".#bb##bbb#b#",".#bbc#bbc#b#",".#bbc#bbc#b#","..#bbbbbbb#.",
		"...##bddb#..","....#####..."]
	func _process(dt):
		clock+=dt
		if int(clock*12)!=frame:
			frame=int(clock*12)
			queue_redraw()
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		var tint=[SKY,SUN,POP][posmod(mode,3)]
		for j in 6:
			var x=posmod(33*j-frame*(3+j),int(size.x))
			draw_rect(Rect2(x,3+j*7,minf(10+j*2,size.x-x),2),Color("423264"))
		var face=Color(Book.db.skin[Book.hero.look.skin])
		var colors={"#":Color("0a0b22"),"a":tint,"b":face,"c":PAPER,"d":POP}
		var phase=frame%6
		var p=Vector2(19,3 if phase%3==1 else 5)
		draw_rect(Rect2(11,43,34,2),Color("786388"))
		for leg in 2:
			var dx=[-5,-10,-6,4,10,6][(phase+leg*3)%6]
			var boot=p+Vector2(12+dx,32-int(abs(dx)*.25))
			draw_rect(Rect2(boot,Vector2(8,5)),PAPER)
			draw_rect(Rect2(boot+Vector2(0,4),Vector2(10,2)),POP)
			draw_rect(Rect2(p+Vector2(9-dx,26),Vector2(7,6)),face)
		draw_rect(Rect2(p+Vector2(3,21),Vector2(17,12)),INK)
		draw_rect(Rect2(p+Vector2(5,22),Vector2(13,8)),tint)
		draw_rect(Rect2(p+Vector2(10,23),Vector2(3,7)),PAPER)
		for y in HEAD.size():
			for x in HEAD[y].length():
				var k=HEAD[y][x]
				if k!=".":draw_rect(Rect2(p+Vector2(2*x,2*y),Vector2(2,2)),colors[k])
		var caption="×%02d"%streak if streak>0 else "1P"
		draw_string(get_theme_default_font(),Vector2(54,31),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,20,SUN)
		for k in 5:
			draw_rect(Rect2(110+k*8,14,5,18),tint if (frame/2+k)%6<3 else Color("513665"))

func _frame(source:StyleBoxFlat,color:Color,border:Color) -> StyleBoxFlat:
	var paint=source.duplicate()
	paint.bg_color=color
	paint.border_color=border
	paint.set_corner_radius_all(0)
	paint.shadow_color=INK
	paint.shadow_offset=Vector2(3,4)
	paint.shadow_size=1
	return paint

func buttons(root:Node):
	for item in root.find_children("*","Button",true,false):
		var original=item.get_theme_stylebox("normal")
		if not original is StyleBoxFlat:continue
		var hot=original.bg_color.is_equal_approx(Color("942c42"))
		var normal=SUN if hot else PAPER if original.bg_color.is_equal_approx(Color("fff1d1")) else original.bg_color
		item.add_theme_stylebox_override("normal",_frame(original,normal,INK))
		item.add_theme_stylebox_override("hover",_frame(original,SKY,INK))
		item.add_theme_stylebox_override("pressed",_frame(original,POP,INK))
		item.add_theme_color_override("font_color",INK if normal.get_luminance()>.36 else PAPER)
		item.add_theme_color_override("font_pressed_color",PAPER)
		item.add_theme_color_override("font_hover_color",INK)

func decorate(stack:Node,theme:int=0,combo:int=0):
	var panel=stack
	while panel and not (panel is PanelContainer and panel.get_parent() is CanvasLayer):
		if panel is PanelContainer and panel.get_child_count() and panel.get_child(0) is VBoxContainer and panel.get_child(0).get_child_count()>1 and panel.get_child(0).get_child(1) is ScrollContainer:break
		panel=panel.get_parent()
	if not panel:return
	Music.arcade(panel,theme,combo)
	var bar=panel.get_child(0).get_child(0)
	var runner=bar.get_node_or_null("Streak")
	if not runner:
		runner=Strip.new()
		runner.name="Streak"
		runner.custom_minimum_size=Vector2(160,48)
		runner.mouse_filter=Control.MOUSE_FILTER_IGNORE
		bar.add_child(runner)
		bar.move_child(runner,1)
		var style=panel.get_theme_stylebox("panel")
		if style is StyleBoxFlat:
			var paint=_frame(style,PAPER,INK)
			paint.shadow_color=Color("402952")
			paint.shadow_offset=Vector2(6,7)
			panel.add_theme_stylebox_override("panel",paint)
	runner.mode=theme
	runner.streak=combo
	buttons(panel)
