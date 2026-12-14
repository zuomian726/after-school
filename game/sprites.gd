extends RefCounted

# x, y, width, height, center of the eyes on the full texture.
const PEERS=[
 [88,8,124,230,152,76],
 [298,9,131,227,376,78],
 [526,12,108,226,582,76],
 [722,11,151,225,800,77],
 [955,9,120,228,1018,73],
 [1157,13,142,223,1234,78],
 [92,249,114,224,152,308],
 [288,250,154,223,374,315],
 [523,251,114,222,583,308],
 [732,249,117,224,794,311],
 [952,250,115,223,1014,310],
 [1157,255,142,218,1231,314],
 [77,487,150,227,155,552],
 [304,486,120,228,367,551],
 [485,483,168,231,600,555],
 [710,491,161,223,799,552],
 [948,487,121,227,1011,552],
 [1162,489,123,225,1226,551],
 [89,724,117,213,151,786],
 [285,726,154,211,367,790],
 [495,726,164,211,577,795],
 [731,724,119,213,793,786],
 [930,729,164,208,1016,789],
 [1170,726,117,211,1230,790],
 [71,949,154,193,155,1008],
 [311,945,109,197,367,1004],
 [521,945,118,197,581,1004],
 [712,950,152,192,797,1007],
 [949,945,114,197,1008,1003],
 [1171,949,115,193,1230,1007]
]
const LOCALS=[
 [60,11,144,245,145,89],
 [291,14,118,242,349,92],
 [518,13,126,243,580,81],
 [733,8,138,248,811,91],
 [966,9,118,247,1030,95],
 [1187,9,134,247,1258,92],
 [68,268,133,229,141,338],
 [289,268,121,229,356,342],
 [521,268,123,229,593,351],
 [738,267,133,230,806,338],
 [959,270,140,227,1040,348],
 [1189,265,129,232,1260,345],
 [66,508,139,216,143,571],
 [277,508,141,216,356,565],
 [512,508,132,216,584,569],
 [739,509,126,216,805,570],
 [961,505,140,220,1039,577],
 [1182,505,145,219,1260,580],
 [72,736,124,209,137,801],
 [277,738,149,207,357,810],
 [508,736,142,209,581,798],
 [717,730,151,215,811,807],
 [967,734,126,211,1030,791],
 [1179,738,157,207,1259,810],
 [49,950,168,191,151,1015],
 [292,951,117,190,354,1018],
 [517,951,123,190,583,1023],
 [744,951,118,190,805,1011],
 [962,956,138,185,1036,1016],
 [1193,953,121,188,1255,1012]
]
const PEER_SKIN=[
 "ffc598","ffc999","b56641","ffc292","ffba87","ffbf9b",
 "ffbb90","ba6947","ffc796","f7b681","d48a5b","ffc09e",
 "b36a48","ffc79b","ffbf91","faba90","fdb887","ffd3aa",
 "b85e3d","ffc09c","bd674f","fbbe95","ffbe97","d78750",
 "ffcaa2","ae593a","ffc08b","b36140","ffc897","f8b383"
]
const LOCAL_SKIN=[
 "ffbf8d","ac5e3c","fac490","fec399","f4b280","f7a46f",
 "f5b985","ffc391","aa603f","ffc593","fcc187","fdbf91",
 "ffbf91","ffc391","efa774","b86243","ac5935","f5b080",
 "ffc493","bb6840","f7bb89","ffc18a","f2af79","cc7d50",
 "a85537","ffc391","ffbd90","ffba82","ffbf95","ffc391"
]

static func student(index:int) -> bool:
	return (index-25)%12>=6

static func slot(index:int) -> int:
	return floori((index-25)/12.0)*6+(index-25)%6

static func metrics(index:int) -> Array:
	return (PEERS if student(index) else LOCALS)[slot(index)]

static func tone(index:int) -> Color:
	return Color((PEER_SKIN if student(index) else LOCAL_SKIN)[slot(index)])

static func region(index:int) -> Rect2:
	var data=metrics(index)
	return Rect2(data[0],data[1],data[2],data[3])

static func eye(index:int) -> Vector2:
	var data=metrics(index)
	var frame=region(index)
	return (Vector2(data[4],data[5])-frame.get_center())/frame.size.y-Vector2(0,.5)

static func portrait(index:int) -> AtlasTexture:
	var frame=region(index)
	frame.size.y=roundf(frame.size.y*.68)
	var tile=AtlasTexture.new()
	tile.atlas=load("res://art/peers.png" if student(index) else "res://art/locals.png")
	tile.region=frame
	tile.filter_clip=true
	return tile
