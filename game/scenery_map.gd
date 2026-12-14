extends Control

const ATLAS_PATH := "res://art/maplewood_atlas.png"
const MAP := Vector2(1176, 520)
const INK := Color("422736")
const PAPER := Color("fff3d6")
const RED := Color("982e40")
const JADE := Color("135f58")
const GOLD := Color("ffcd52")

# 图上坐标均以 1176 × 520 的显示尺寸为准。路牌落在门前步道上，
# 足球场的路牌略微上移，给下一排高中的钟楼留出空间。
const SIGNS := [
	Vector2(106,94), Vector2(272,98), Vector2(418,96), Vector2(590,99), Vector2(759,99), Vector2(929,93), Vector2(1102,96),
	Vector2(90,201), Vector2(233,198), Vector2(417,201), Vector2(585,177), Vector2(764,202), Vector2(930,205), Vector2(1101,202),
	Vector2(96,300), Vector2(256,302), Vector2(407,300), Vector2(585,308), Vector2(765,302), Vector2(945,297), Vector2(1086,302),
	Vector2(97,399), Vector2(260,398), Vector2(413,395), Vector2(583,396), Vector2(748,395), Vector2(914,395), Vector2(1082,397),
	Vector2(91,503), Vector2(267,498), Vector2(424,498), Vector2(584,501), Vector2(747,501), Vector2(913,500), Vector2(1079,502),
]

# 每排沿树篱、街巷分割热区。分界也用作步行路线的拐点。
const ROWS := [0, 112, 219, 322, 415, 520]
const STREETS := [
	[0, 178, 350, 512, 659, 851, 1004, 1176],
	[0, 170, 339, 500, 666, 847, 1011, 1176],
	[0, 177, 332, 479, 683, 855, 1020, 1176],
	[0, 175, 336, 483, 650, 839, 995, 1176],
	[0, 190, 341, 506, 662, 833, 998, 1176],
]
# 从上一排走到下一排时，按目的地选左侧或右侧小路。
const PASSAGES := [
	[1, 1, 2, 3, 4, 6, 6],
	[1, 2, 2, 3, 5, 5, 6],
	[1, 2, 2, 3, 5, 5, 6],
	[1, 2, 3, 3, 4, 5, 6],
]

var background:Texture2D
var pointed := -1
var choose:Callable
var preview:Array[int] = []

func setup(on_pick:Callable):
	choose = on_pick
	# 非整数缩放时只对底图采样，保留树叶、屋瓦和球网的细节。
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if ResourceLoader.exists(ATLAS_PATH):
		background = load(ATLAS_PATH)
	else:
		# 新增的原图在编辑器首次导入前也可用于直接运行。
		background = ImageTexture.create_from_image(Image.load_from_file(ATLAS_PATH))
	custom_minimum_size = MAP+Vector2(0,36)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var empty := StyleBoxEmpty.new()
	for i in 35:
		# Keep all 35 hit targets, even locked places. The caller owns the
		# actual journey, requirements, travel time and touch behaviour.
		var button := Button.new()
		button.name = "Place%d"%i
		button.accessibility_name = Book.place(i)
		button.flat = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var hit := _hit(i)
		button.position = hit.position
		button.size = hit.size
		for state in ["normal","hover","pressed","hover_pressed","focus"]:
			button.add_theme_stylebox_override(state,empty)
		button.mouse_entered.connect(highlight.bind(i))
		button.focus_entered.connect(highlight.bind(i))
		button.mouse_exited.connect(_out.bind(i))
		button.focus_exited.connect(_out.bind(i))
		button.pressed.connect(_select.bind(i))
		add_child(button)
	queue_redraw()

func _select(i:int):
	if choose.is_valid():
		Music.fx()
		choose.call(i)

func _out(i:int):
	if pointed==i:highlight(-1)

func highlight(i:int):
	if pointed==i:return
	pointed=i
	preview=route(Book.area,i)
	queue_redraw()

# Walk only through open neighbours. Never invent an east-west connection
# across the line break between the last and the first column.
static func route(start:int, goal:int) -> Array[int]:
	var path:Array[int]=[]
	if start<0 or start>34 or goal<0 or goal>34 or not Book.opened(goal):return path
	var came_from := {start:-1}
	var todo:Array[int]=[start]
	while not todo.is_empty():
		var index:int=todo.pop_front()
		if index==goal:
			while index!=-1:
				path.push_front(index)
				index=came_from[index]
			break
		for step in [1,-1,7,-7]:
			var dest:int=index+step
			if dest<0 or dest>34 or came_from.has(dest):continue
			if absi(step)==1 and absi(dest%7-index%7)!=1:continue
			if not Book.opened(dest):continue
			came_from[dest]=index
			todo.append(dest)
	return path

static func _hit(i:int) -> Rect2:
	var r := floori(i / 7.0)
	var c := i % 7
	return Rect2(Vector2(STREETS[r][c], ROWS[r]),
		Vector2(STREETS[r][c+1] - STREETS[r][c], ROWS[r+1] - ROWS[r]))

static func _junction(row:int, street:int) -> Vector2:
	var left := row * 7 + street - 1
	var y := roundf((SIGNS[left].y + SIGNS[left+1].y) * 0.5)
	if row == 1 and street in [3, 4]: y = 201
	return Vector2(STREETS[row][street], y)

static func _leg(a:int, b:int) -> PackedVector2Array:
	var row := floori(a / 7.0)
	var next_row := floori(b / 7.0)
	var points := PackedVector2Array([SIGNS[a]])
	if row == next_row:
		points.append(_junction(row, maxi(a, b) % 7))
	else:
		var side:int = PASSAGES[mini(row, next_row)][a % 7]
		points.append(_junction(row, side))
		points.append(_junction(next_row, side))
	points.append(SIGNS[b])
	return points

func _trail() -> PackedVector2Array:
	var points := PackedVector2Array()
	if preview.size() < 2: return points
	points.append(SIGNS[preview[0]])
	for i in range(1, preview.size()):
		var leg := _leg(preview[i-1], preview[i])
		# 两段共用同一路口时直接走过，省去折返路牌的支线。
		for j in range(1, leg.size()):
			if points.size() >= 2 and points[-2] == leg[j]:
				points.remove_at(points.size()-1)
			else:
				points.append(leg[j])
	return points

func _route():
	var points := _trail()
	if points.size() < 2: return
	draw_polyline(points, Color("62223b"), 6)
	draw_polyline(points, GOLD, 3)
	var d := 8.0
	for j in range(1, points.size()):
		var start := points[j-1]
		var end := points[j]
		var length := start.distance_to(end)
		while d < length:
			var dot := start.move_toward(end, d).round()
			draw_rect(Rect2(dot-Vector2(2,2), Vector2(4,4)), PAPER)
			d += 14.0
		d -= length

# 切掉两像素边角，给小路牌留一条暗边。
func _panel(rect:Rect2, color:Color):
	draw_rect(Rect2(rect.position+Vector2(2,0), rect.size-Vector2(4,0)), color)
	for x in [rect.position.x, rect.end.x-2]:
		draw_rect(Rect2(x, rect.position.y+2, 2, rect.size.y-4), color)

func _mark(p:Vector2, kind:String, color:Color):
	match kind:
		"here":
			draw_circle(p, 5, GOLD)
			draw_rect(Rect2(p-Vector2(2,3), Vector2(3,2)), PAPER)
		"seen":
			draw_polyline(PackedVector2Array([p+Vector2(-5,0),p+Vector2(-2,3),p+Vector2(5,-4)]), color, 2.5)
		"lock":
			draw_rect(Rect2(p-Vector2(3,5), Vector2(6,6)), color, false, 2)
			draw_rect(Rect2(p-Vector2(5,1), Vector2(10,7)), color)
			draw_rect(Rect2(p+Vector2(-1,1), Vector2(2,3)), PAPER if color == INK else INK)

func _plate(i:int, font:Font):
	var here := i == Book.area
	var hover := i == pointed
	var locked := not Book.opened(i)
	var kind := "here" if here else "lock" if locked else "seen" if i in Book.hero.visited else ""
	var label := Book.place(i)
	var inset := 15 if kind != "" else 0
	var hit := _hit(i)
	var center:Vector2 = SIGNS[i]
	var limit := 2 * minf(center.x-hit.position.x, hit.end.x-center.x) - 10
	var pt := 16
	var width := ceilf(font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x) + inset + 14
	while width > limit and pt > 12:
		pt -= 1
		width = ceilf(font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x) + inset + 14
	var plate := Rect2((center-Vector2(width*0.5, 11)).round(), Vector2(width, 22))
	var fill := RED if here else JADE if hover else Color("413343e8") if locked else Color("fff3d6f5")
	var fg := PAPER if here or hover or locked else INK
	var border := GOLD if here or (i in preview and not hover) else PAPER if hover else INK
	_panel(plate.grow(1 if border == INK else 2), border)
	_panel(plate, fill)
	if kind != "":
		_mark(plate.position+Vector2(12,11), kind, JADE if fg == INK else PAPER)
	var baseline := roundf((plate.size.y + font.get_ascent(pt) - font.get_descent(pt)) * 0.5)
	draw_string(font, plate.position+Vector2(7+inset,baseline), label, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, fg)
	if here or hover:
		# 只给当前位置和焦点路牌加小箭头。
		var tip := center - Vector2(0,14)
		for row in 4:
			var w := 2 + row * 4
			draw_rect(Rect2(tip.x-w/2.0-2, tip.y-row*2-2, w+4, 3), INK)
		draw_rect(Rect2(tip.x-9, tip.y-10, 18, 2), INK)
		for row in 4:
			var w := 2 + row * 4
			draw_rect(Rect2(tip.x-w/2.0, tip.y-row*2-2, w, 2), GOLD if here else PAPER)

func _caption() -> String:
	if pointed < 0:
		return Book.pick("点选地点前往，点锁查看开放条件。", "Select a place to travel or a lock to see the requirements.")
	if not Book.opened(pointed):
		var gate = Book.milestones[Book.tier(pointed)]
		return Book.place(pointed) + Book.pick("   ·   第 %d 天起，走访 %d 处后开放。", "   ·   From day %d after visiting %d places.") % gate
	if pointed == Book.area:
		return Book.place(pointed) + Book.pick("   ·   你在这里", "   ·   You are here")
	if preview.is_empty():
		return Book.place(pointed)
	var steps := preview.size()-1
	var distance := Book.pick("   ·   步行参考路线，途经 %d 个街区", "   ·   Walking route, %d block" if steps==1 else "   ·   Walking route, %d blocks")
	return Book.place(Book.area) + "   →   " + Book.place(pointed) + distance % steps

func _draw():
	var font := get_theme_default_font()
	draw_texture_rect(background, Rect2(Vector2.ZERO, MAP), false)
	_route()
	for i in 35:
		_plate(i, font)
	draw_rect(Rect2(Vector2.ZERO, MAP).grow(-1), INK, false, 2)
	draw_string(font, Vector2(6,547), _caption(), HORIZONTAL_ALIGNMENT_LEFT, 800, 18, INK)
	var x := MAP.x - 6
	for entry in [["lock",Book.pick("未开放","Locked")], ["seen",Book.pick("去过","Visited")], ["here",Book.pick("当前位置","You are here")]]:
		x -= ceilf(font.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x)
		draw_string(font, Vector2(x,546), entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
		if entry[0] == "here": draw_circle(Vector2(x-13,540), 7, RED)
		_mark(Vector2(x-13,540), entry[0], JADE if entry[0] == "seen" else INK)
		x -= 43
