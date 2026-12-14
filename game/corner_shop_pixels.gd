extends Control

# Hand-pixelled stock, same order as the till. Dots are transparent.
const ART=[
	"..rrr.../.ryyyr../.rywrr../.rryr.../..rrr.../...w..../...w..../...w....",
	"......../..bbbbb./.bwwwbb./.bbyybb./.byyyyb./.bwwwwb./.bbbbb../........",
	"......../...ww.../..wbbw../.wwbbww./wwwwwwww/wbbbbbbw/.bbbbbb./........",
	"......../.....yy./....yy../...by.../..yy..../.by...../yy....../........",
	".gggggg./.ywwwwy./.yggwwy./.ywgggy./.ywgwwy./.ywgwwy./.gggggg./........",
	"......../.rrrrrr./rwwwwwwr/rw....wr/.w....w./..rrrr../......../........",
	"...rr.../..yyyy../.ryyyyr./.yykyyy./.yykkky./yyyyyyyy/.bbbbbb./........",
	"..kkkk../.rkyykr./rykyykyr/kkkkkkkk/rykyykyr/.rkyykr./..kkkk../........",
	"..kkkk../..yyyy../...bb.../.bbbbbb./.bwpwpb./.bwwwbb./.bppppb./.bbbbbb.",
	"......../.gg..gg./gggggggg/gwkkkkwg/gwkwbkwg/gggggggg/gkyyyykg/........",
	"..gg..r./..gg.ggg/g.gg.g.g/g.gg.g../gggggg../..gg..../.rrrrrr./..ryyr..",
	"...yyy../..yyyyy./.ykyyky./.yyyyyy./.yykkyy./.yyrry../..yyy.../........",
	"...w..../.yywyy../ywywywyy/ywyywywy/wwwwwwww/yyyyyyyy/wwwwwwww/.bbbbbb.",
	".yy...../.yyww.../.yyyyw../.ryyyww./.ryyyyyy/wwwwwwww/kkkkkkkk/........",
	".....yy./.bb..kk./pppppppp/pwwkkpyp/ppkbbkpp/ppkwbkpp/pppkkppp/kkkkkkkk",
	"......yy/....yyyy/..yyryyy/..y.yyyy/..y...yy/.pkwwwkp/pyyyyyyp/pppppppp",
	"..yyyy../.bwwwwb./bw.rr..b/b.gygg.b/b.ggg..b/b..y...b/.bggggb./..yyyy..",
	"...g..../...y..../p..y..p./ppppppp./pgpppgp./pwwkwwp./.pwwwp../..p.p..."
]
const COLORS={"k":"462534","w":"fffbe2","b":"59bcd0","p":"a075c5","r":"ef6150","y":"ffbe49","g":"64be75"}

static func icon(id:int,scale_by:int) -> Texture2D:
	var image=Image.create(10,10,false,Image.FORMAT_RGBA8)
	var rows=ART[id].split("/")
	for y in 8:
		for x in 8:
			var c=rows[y][x]
			if c==".":continue
			for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var point=Vector2i(x+1,y+1)+step
				if image.get_pixelv(point).a==0:image.set_pixelv(point,Color(COLORS.k))
			image.set_pixel(x+1,y+1,Color(COLORS[c]))
	image.resize(scale_by*10,scale_by*10,Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("482736"))
	draw_rect(Rect2(5,5,size.x-10,size.y-10),Color("965245"))
	for x in range(8,int(size.x)-12,32):
		var stripe=Color("eb6452") if (x-8)%64 else Color("ffedbd")
		draw_rect(Rect2(x,4,32,17),stripe)
		draw_rect(Rect2(x+4,21,24,5),stripe.darkened(.17))
	draw_rect(Rect2(4,size.y-24,size.x-8,7),Color("ffd78b"))
	draw_rect(Rect2(4,size.y-17,size.x-8,11),Color("d58350"))
	for x in range(12,int(size.x)-12,48):
		draw_rect(Rect2(x,size.y-14,5,5),Color("78393d"))
