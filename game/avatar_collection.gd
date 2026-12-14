extends RefCounted

# The 1.3 wardrobe stores numeric IDs. Preserve the order and prices when
# replacing the artwork, even for garments already worn in a saved game.
const FIRST=7
const PER_LINE=100
const COUNT=207
const CUTS=[
	["短开衫百褶裙","Mini cardigan"],["短款赛车衫","Track zip"],
	["棒球夹克","Varsity bomber"],["宽松格衬衫","Skate flannel"],
	["机车夹克","Moto jacket"],["麻花针织裙","Cable & pleats"],
	["水洗背带裤","Denim bib"],["学院格裙","Prep blazer"],
	["卫衣工装裤","Hoodie & cargo"],["碎花裙套衫","Daisy shrug"],
	["羊羔绒短夹克","Sherpa trucker"],["学院叠穿","Layered knit"],
	["复古棒球衫","Ball jersey"],["落肩牛仔衣","Boxy denim"],
	["连帽棒球服","Varsity hood"],["条纹橄榄衫","Rugby polo"],
	["绗缝马甲","Trail vest"],["街头球衣","Street jersey"],
	["拼色冲锋衣","Shell jacket"],["领带背心","Tie & vest"]
]
# Outer, inner, denim, skirt, detail and secondary fabric.
const DYES=[
	["樱桃红","Cherry","b82945","fff8ee","647da0","2c2939","7b1d34","f6a9ad"],
	["冰川蓝","Ice","86b4d8","fffafa","476282","374665","384469","d9eafa"],
	["松石绿","Ivy","166459","fff4de","86a2bc","282d3b","d69b45","accfc4"],
	["奶油白","Cream","f0dfbc","fffaf2","6991b8","484252","9e3843","ffeccf"],
	["银灰","Silver","a1a4b3","fffcf8","383a48","252536","3a4166","d8d9ec"],
	["橄榄绿","Olive","737d57","fff5df","576378","383431","483436","cdd39e"],
	["曜石黑","Ink","30303d","fff7f0","6c83a5","47485d","c73347","bfc2d2"],
	["芭蕾粉","Ballet","ef9fb7","fff6fa","879cc0","433545","a33c61","ffcddd"],
	["深海蓝","Navy","304477","fff5de","98afd0","363146","ae3642","9cb4d8"],
	["可可棕","Cocoa","754335","ffeed6","8194a9","373036","c78352","d4a48a"]
]

static func cut(id:int) -> int:
	return floori((id-FIRST)/10.0)

# Measured in the standing atlas. The motion rig and the fabric shader
# share this seam so a skirt never separates into two trouser legs.
static func hem(id:int) -> int:
	if id<FIRST:return 0
	return [178,0,0,0,0,183,0,180,0,192, 0,0,0,0,0,0,0,0,0,0][cut(id)]

static func colors(id:int) -> Array:
	var swatch:Array=DYES[(id-FIRST)%10]
	var outer:=Color(swatch[2])
	var shirt:=Color(swatch[3])
	var pants:=Color(swatch[4])
	var accent:=Color(swatch[6])
	var pale:=Color(swatch[7])
	var wool:=Color(swatch[5])
	match cut(id):
		0,7:
			pants=wool
			if cut(id)==0:accent=Color("473349") if outer.get_luminance()>.32 else Color("29273a")
		1:
			pants=pants.lightened(.18)
		3:
			pants=Color("373844") if outer.get_luminance()>.32 else pants
		4:
			outer=outer.darkened(.18)
			accent=Color("dae0ed")
			pants=Color("343340").lerp(pants,.28)
		5:
			pants=Color("f7eddf") if outer.get_luminance()<.32 else wool
		6:
			accent=outer
			outer=pants.lerp(Color("477ba7"),.42)
			pants=outer
		8,16,18:
			pants=Color("414252") if outer.get_luminance()>.21 else Color("aba38e")
			if cut(id)==18:shirt=pale
		9:
			pants=outer
			outer=shirt
		10:
			pants=pants.lightened(.08)
		11,15:
			pants=Color("dbd0b9") if outer.get_luminance()<.22 else wool
		12,17:
			pants=Color("3d3c4a") if outer.get_luminance()>.26 else pants.lightened(.09)
		13:
			outer=outer.lerp(Color("72899e"),.25)
			pants=wool
		14:
			shirt=Color("cdccd3") if outer.get_luminance()<.30 else Color("363647")
		19:
			pants=wool
	return [outer,shirt,pants,accent]

static func item(id:int) -> Array:
	var design:=cut(id)
	var dye:Array=DYES[(id-FIRST)%10]
	var title:Array=CUTS[design]
	return [dye[0]+" · "+title[0],dye[1]+" "+title[1],18+2*(design%10)+(id-FIRST)%10]
