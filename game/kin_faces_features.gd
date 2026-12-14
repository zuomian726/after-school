extends RefCounted

# Source pixels on the 1254 × 1254 staff sheet, before Book.atlas trims it.
# Eyes: outer bounds in X and a catchlight inside the iris. Mouth: X bounds,
# resting centre and slope. Each contour has four vertical samples per edge.
# In particular, the thin gaps between Chen's eyelids and glasses are intentional.
const LEFT = [
	[152,192,179,114, 121,107,101,110, 125,128,126,120],
	[449,479,471,104, 107,100,97,100, 112,110,109,107],
	[752,793,782,111, 115,102,97,104, 122,123,121,118],
	[1068,1105,1097,92, 99,88,81,85, 104,101,100,97],
	[142,176,165,386, 390,382,380,381, 395,393,392,392],
	[464,505,494,401, 400,394,391,395, 405,407,409,412],
	[767,800,792,399, 405,395,391,394, 410,406,404,404],
	[1091,1132,1121,410, 417,406,400,404, 423,422,420,418],
	[167,206,198,712, 711,705,704,709, 715,714,717,723],
	[462,497,488,705, 706,700,697,701, 710,709,712,714],
	[766,804,793,700, 704,697,692,695, 710,706,704,704],
	[1083,1123,1114,718, 722,715,710,711, 728,726,725,724],
	[143,177,167,1031, 1037,1027,1022,1025, 1041,1039,1037,1036],
	[454,494,484,1048, 1057,1043,1037,1039, 1063,1060,1058,1053],
	[762,802,790,1070, 1080,1058,1054,1067, 1087,1090,1088,1083],
	[1087,1115,1106,1052, 1058,1049,1044,1048, 1062,1060,1058,1056]
]
const RIGHT = [
	[217,240,229,104, 105,94,92,95, 116,116,114,113],
	[509,531,523,97, 97,92,90,92, 103,102,101,100],
	[820,849,837,100, 101,89,88,90, 113,112,111,109],
	[1132,1161,1150,86, 88,77,76,81, 95,93,92,91],
	[203,222,214,392, 391,386,386,389, 395,396,400,401],
	[529,551,544,411, 411,405,404,408, 417,418,420,422],
	[825,848,840,393, 396,388,386,389, 401,400,399,400],
	[1155,1178,1171,401, 405,395,392,396, 411,410,409,409],
	[227,248,242,725, 725,720,719,722, 729,726,728,733],
	[520,542,536,718, 714,711,712,716, 719,720,724,726],
	[830,855,846,700, 702,696,694,697, 705,705,704,705],
	[1147,1168,1162,715, 715,708,706,709, 723,722,719,718],
	[202,224,216,1023, 1024,1017,1016,1017, 1031,1031,1029,1028],
	[519,542,534,1033, 1035,1025,1023,1025, 1045,1044,1040,1038],
	[831,856,846,1056, 1052,1042,1042,1051, 1068,1073,1072,1067],
	[1145,1169,1158,1038, 1040,1034,1030,1035, 1047,1045,1044,1042]
]
const MOUTH = [
	[188,234,162,-6, 160,161,157,154, 168,174,174,167],
	[476,526,155,-7, 154,154,151,146, 161,161,158,155],
	[790,841,156,-7, 154,152,148,145, 161,169,170,160],
	[1094,1164,140,-6, 139,137,135,131, 149,148,146,142],
	[155,224,436,1, 426,426,425,428, 438,445,445,446],
	[489,539,453,7, 444,446,446,451, 453,462,468,463],
	[791,853,451,-6, 446,443,439,438, 456,461,459,455],
	[1131,1179,455,-7, 453,452,448,445, 461,466,468,460],
	[186,234,768,8, 755,757,758,763, 766,784,789,777],
	[467,531,758,11, 745,746,749,755, 754,766,770,774],
	[788,856,750,-3, 745,738,737,741, 756,761,762,758],
	[1118,1165,771,-4, 766,766,763,761, 775,781,782,772],
	[164,228,1082,-6, 1079,1080,1077,1073, 1087,1089,1086,1082],
	[493,545,1093,-9, 1091,1091,1086,1080, 1100,1105,1106,1095],
	[808,852,1110,-10, 1105,1099,1095,1093, 1116,1131,1130,1118],
	[1115,1169,1101,-9, 1100,1099,1096,1089, 1108,1113,1111,1101]
]

# Matched local base tones for the lid, mouth and lip. The family's tints are
# applied after painting in the source palette. Facial hair has its own shadow.
const INKS = [
	["ffc496","ffbf90","ac4139"],["fdb57e","ffb97f","963c35"],
	["ef975e","f29961","993036"],["bc623b","a45738","6b3029"],
	["b95c35","b55a34","6e2d26"],["f89e60","f9a05b","b43d31"],
	["febf8f","dc9467","963c31"],["e88950","eb9051","98332e"],
	["ffb880","ffbb85","ae403b"],["f39551","ee9553","8c382d"],
	["b45b33","ad5634","642b27"],["fdaf75","ffb47d","ab3c34"],
	["fca86f","fbb174","95382a"],["feb885","ffc18c","b9463d"],
	["ffb984","ffba80","b84737"],["fbb67d","feb780","af4934"]
]

static func bind_face(mat: ShaderMaterial, index: int):
	mat.set_shader_parameter("actor", index)
	for i in 3:
		var data: Array = [LEFT,RIGHT,MOUTH][i][index]
		var key: String = ["near","far","lips"][i]
		for j in 3:
			var offset := j*4
			var params := Vector4(data[offset],data[offset+1],data[offset+2],data[offset+3])
			mat.set_shader_parameter(key + ["_box","_roof","_base"][j], params)
		mat.set_shader_parameter(["lid_color","jaw_color","lip_color"][i], Color(INKS[index][i]))

# Prefer a scene's explicit mood. These phrases cover the existing bilingual
# classroom, home, and letter lines before falling back to general dialogue.
const CUES = [
	[11, "折回来取伞|back for an umbrella|篮筐，空位|meter hits gold|网前扣球|gold ring and spike|右侧达阵线|right goal line"],
	[7, "负号|minus.|同一场暴雪|the paper says snow|等高线|close contours|射门落点|keeper moves away|连续打两个对角|switch corners"],
	[3, "瓢虫|ladybug"],
	[9, "第二圈大家|next lap everyone|鼓点断了|the beat slips"],
	[1, "钟楼画歪|tower leans|是你小时候画的|is your drawing|she knew who really"],
	[6, "老师联系我|school called|我就听|愿意说|点过名|不敢告诉|took attendance|something wrong|怎么了|what happened|手心就出汗|hands were sweating|碰不到篮网|touch the net|担心|别怕|害怕|worr|afraid|nervous"],
	[2, "灯都灭|lights went out|我等到|不想让谁|miss you|难过|想念|伤心|要哭|眼泪|失去|tearful|crying|i miss |upset"],
	[10, "没有吧|old ticket, right|缺一颗牙|gap. like|尴尬|抱歉|对不起|sorry|awkward|embarrass"],
	[5, "生气|讨厌|气死|angry|furious|unfair|太过分"],
	[8, "半夜|midnight|好困|累了|睡不着|没睡|sleepy|tired|exhausted|asleep"],
	[3, "你听见了|you heard it|居然|真的？|怎么会|really?|what!|no way|没想到|surpris"],
	[4, "害羞|喜欢你|不好意思|偷偷|blush|like you|shy|secretly"],
	[11, "第一排|front row|是我折的|i made it|招牌假动作|my footwork|等不及|期待|明天见|快看|can't wait|look!|excited"],
	[9, "出生那天|first cry|刚出生|meet you at the hospital|得分|投进|做到了|厉害|骄傲|赢了|赢啦|proud|we won|i scored|i can score"],
	[1, "我没错过|i was there|外婆|grandma|小狐狸|bakery door|给你做一张|ticket home|一张单程|票根|谢谢|哈哈|开心|笑|thank|laugh|happy|smile"],
	[7, "先别拆|letter sealed|不是我的字|my handwriting|recipe by|怎么写|怎么办|你说我|想想|思考|也许|怎么分|how do i|how should|should i|what if|maybe|wonder|think"]
]

static func feeling(line: String, fallback := 0) -> int:
	if not line.is_empty():
		var text := line.to_lower().replace("’","'")
		for entry in CUES:
			for word in entry[1].split("|"):
				if text.contains(word): return entry[0]
	return clampi(fallback,0,11)
