extends Control

# Each filled cell is one heart. A cut through the blue hearts keeps the
# negative scale distinguishable even without colour or a particular font.
const SPRITE := [
	"..###..###..",
	".#hhr##rrr#.",
	"#hwwhrrrrrr#",
	"#hwhrrrrrrs#",
	"#hrrrrrrrrs#",
	"#rrrrrrrrss#",
	".#rrrrrrss#.",
	"..#rrrrss#..",
	"...#rrss#...",
	"....#ss#....",
	".....##.....",
]
const PALETTES := [
	{"#":"39506c","h":"99dcf1","w":"f2fbff","r":"5b9cc6","s":"46639d"},
	{"#":"bb9679","h":"fff7e5","w":"fff7e5","r":"f8e3c2","s":"e9c8a5"},
	{"#":"72293d","h":"ff9a78","w":"fff7df","r":"ef5460","s":"bd304a"}
]
const CUT := [6,5,5,4,5,6,5,5,6,5,5]
const CELL := Vector2(24,22)
var amount:int
var icons:Dictionary
var lift:=1.0

static func icon(sign_value:int) -> Texture2D:
	var ink:Dictionary=PALETTES[signi(sign_value)+1]
	var image:=Image.create(24,22,false,Image.FORMAT_RGBA8)
	for y in SPRITE.size():
		for x in SPRITE[y].length():
			var pixel:String=SPRITE[y][x]
			if pixel==".":continue
			var color:=Color(ink[pixel])
			if sign_value<0:
				if x==CUT[y]:color=Color.TRANSPARENT
				elif x==CUT[y]-1 or x==CUT[y]+1:color=Color(ink["#"])
			image.fill_rect(Rect2i(x*2,y*2,2,2),color)
	return ImageTexture.create_from_image(image)

func setup(value:int,tiles:Dictionary):
	amount=clampi(value,-10,10)
	icons=tiles
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size=Vector2(288,34)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	accessibility_name=Book.pick("好感度 %d，范围负十到正十","Feeling %d on a scale from minus ten to plus ten")%amount
	if amount and is_inside_tree():
		lift=0
		create_tween().tween_method(_intro,0.0,1.0,.38)
	queue_redraw()

func _intro(value:float):
	lift=value
	queue_redraw()

func _draw():
	if icons.is_empty():return
	var stride:=minf(42,floorf((size.x-CELL.x)/9.0))
	var left:=floorf((size.x-9*stride-CELL.x)/2)
	for i in 10:
		var active:=i<absi(amount)
		var phase:=clampf(lift*2-i*.105,0,1)
		var hop:=roundf(4*sin(PI*phase)) if active else 0.0
		var top:=floorf((size.y-CELL.y)*.5)-hop
		draw_texture(icons[signi(amount) if active else 0],Vector2(left+stride*i,top))
