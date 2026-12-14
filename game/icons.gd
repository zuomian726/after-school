extends RefCounted

# Small indexed sprites. Build the atlas once at the native two-pixel scale.
const PALETTE={
 "#":"45253a","o":"9c5138","x":"bf3146","r":"ea5553","p":"ff9a7e","a":"ffd267","g":"e59538",
 "w":"fff7d9","l":"bde7df","b":"519ec0","t":"20666e","s":"727690","v":"ae798f","m":"79bb76","f":"438857"
}
const ART={
 "energy":["......#######.",".....#waaaa#..",".....#waag#...","....#waag#....","...#waag#.....","..#waaaa#####.",".#waaaaaaaag#.",".####aaaagg#..","....#aaagg#...","...#aaagg#....","...#aagg#.....","..#agg#.......","..#g#.........","..##.........."],
 "bell":["......##......",".....#aa#.....","....######....","...#awwaag#...","..#awwaaagg#..","..#awaaaagg#..","..#awaaaagg#..","..#aaaaaggg#..",".#aaaaaagggg#.",".############.","#aaaaaaaaaggg#","##############",".....#gg#.....","......##......"],
 "map":["...###....##..",".##aaa####wm#.","#mmamm#ww#wm#.","#mwwma#wm#mw#.","#wwbwm#mm#ww#.","#mbbwm#mw#ww#.","#wbmmw#ww#ba#.","#wbbwaw##aba#.","#wwbaa#xr#aa#.","#mmabw#rr#mw#.","#wmawwa##wmw#.","#wwa##wwaww##.","###...##w##...","........#....."],
 "bag":[".....####.....","....#gggg#....","...##aaaa##...","..#aaaaaaag#..","..#aggggggg#..","..#gxwwxxrg#..",".##groooxrg##.",".#g#oooooo#o#.",".#g#aggggg#o#.",".#o#wwwwww#o#.",".#o#rgwwgr#o#.",".###rxxxxr###.","..#ooooooo#...","...#######...."],
 "phone":["...########...","..#wttttttt#..","..#twwwwwlt#..","..#twllwllt#..","..#tllllblt#..","..#tlbbbbbt#..","..#tbbwwwbt#..","..#tbwbwbbt#..","..#tbbbbbbt#..","..#twwwwwwt#..","..#tttttttt#..","..#tttaattt#..","..#tttttttt#..","...########..."],
 "book":["..####..####..",".#wwww##wwww#.","#awwwwsswwwwa#","#awsswsswsswa#","#awwwwsswwwwa#","#awsswsswsswa#","#awwwwsswwwwa#","#awsswsswsswa#","#awwwwsswwwwa#","#awwwwsswwwwa#","#a####ss####a#","#ggggg##ggggg#",".#####xx#####.","......xx......"],
 "calendar":["...##....##...","..#ww#..#ww#..",".##ww####ww##.","#rx##xxxx##xr#","#rrrrrrrrrrrr#","#xxxxxxxxxxxx#","#wwwwwwwwwwww#","#wwsswsswssww#","#wwwwwwwwwwww#","#wwsswxxwssww#","#wwwwwxxwwwww#","#wwsswsswssww#","#llllllllllll#",".############."],
 "gear":[".....####.....","..##.#ww#.##..",".#ww#llll#ww#.",".#wlllllllsw#.","..#ll####ls#..","##wl#wwww#ls##","#wl#wwssww#ls#","#wl#wwssww#ls#","##sl#wwww#ls##","..#ll####ls#..",".#wlllllllsw#.",".#ss#llls#ss#.","..##.#ss#.##..",".....####....."],
 "heart":["..###....###..",".#prr#..#prr#.","#pwwrr##prrrr#","#pwwrrrrrrrrx#","#rrrrrrrrrrrx#","#rrrrrrrrrrxx#",".#rrrrrrrrxx#.","..#rrrrrrxx#..","...#rrrrxx#...","....#rrxx#....",".....#xx#.....","......##......"],
 "smile":["....######....","..##aaaaaa##..",".#awwaaaaaag#.",".#awaaaaaaag#.","#aaa##aa##aag#","#aaa##aa##aag#","#aaaaaaaaaaag#","#appaaaaaappg#",".#aa#aaaa#ag#.",".#gaa####aag#.","..##gggggg##..","....######...."],
 "coin":["....######....","..##aaaaag##..",".#gawwwwaagg#.",".#aawwggwaag#.","#aawagaaagaag#","#aawagaaagaag#","#aawagaaagaag#","#agaagaaagaog#",".#gaaaaggaag#.",".#ggaaaaaago#.","..##gggggo##..","....######...."],
 "sun":["......##......","..##..aa..##..",".#aa..gg..aa#.","..gg.####.gg..","....#awwa#....","...#awaaag#...","#ag#aaaaag#ga#","#ag#aaaagg#ga#","...#gaaggg#...","....#gggg#....","..gg.####.gg..",".#aa..gg..aa#.","..##..aa..##..","......##......"],
 "rain":[".....####.....","....#wwww#....","..##wwwwwl##..",".#wwwwwwwwll#.","#wwwwlllllll#.","#wllllllbbbb#.",".###########..","..............","...b..b...b...","..tb.tb..tb...","..t..t...t....","....b...b...b.","...tb..tb..tb.","...t...t...t.."],
 "cloud":["....####......","...#wwww#.....","..#wwwwwl##...","..#wwwwlllw#..",".#wwllllwll##.","#wllllwwwwwll#","#lllbwwwwwwww#",".##bwwwwlllll#","...#llllllllb#","....#########."],
 "snow":["......tt......","..t..tllt..t..",".tbt..ll..tbt.","..tbt.ll.tbt..","...tblbbblt...","tt..tbwwbt..tt","lblbbwwwwbblbl","lblbbwwwwbblbl","tt..tbwwbt..tt","...tblbbblt...","..tbt.ll.tbt..",".tbt..ll..tbt.","..t..tllt..t..","......tt......"],
 "letter":[".############.","#wwwwwwwwwwww#","#awwwwwwwwwwa#","#waawwwwwwaaw#","#wwwaxxxaawww#","#wwwxprrxwwww#","#wwagxrxgawww#","#wagwwxwwgaww#","#agwwwwwwwgaw#","#gggggggggggg#",".############."],
 "tasks":[".....####.....","...##wwww##...","..#og####go#..","..#owwwwwwo#..","..#owwwwwmo#..","..#owmwwmfo#..","..#owfmmfwo#..","..#owwffwwo#..","..#owwwwwwo#..","..#owsssswo#..","..#owwwwwwo#..","..#owsssswo#..","..#oggggggo#..","...########..."],
 "star":["......##......",".....#aa#.....",".....#aa#.....","....#awaa#....","####awwaaa####","#awwwwaaaaaag#",".#aaaaaaaaag#.","..#aaaaaaag#..","...#aaaaag#...","...#aaaaag#...","..#aaaggagg#..","..#ag#..#ag#..","..###....###.."],
 "home":["......##......",".....#rr#..##.","....#rrrr##o#.","...#rwrrrroo#.","..#rwrrrrrxr#.",".#rraaaaaxxx#.","#rrwwwwwwwxxx#","##agggggggga##","..#ww#oo#ww#..","..#ww#oo#ww#..","..#ww#og#ww#..","..#ww#oo#ww#..","..#gg#oo#gg#..","...########..."],
 "photo":[".....####.....","....#ssvs#....",".###wwwwww###.","#wwww####wwrx#","#ssw#bbbb#wws#","#tt#bwwbbt#tt#","#tt#bwlbbt#tt#","#tt#bbbbtt#tt#","#tt#bbtttt#tt#","#sss#tttt#sss#","#tttt####tttt#",".############."],
 "save":[".###########..","#b#wwwwww#bl#.","#b#wwwwss#bbb#","#b#wwwwss#bbb#","#b#wwwwss#bbb#","#b#wwwwww#bbb#","#bb######bbbb#","#bbblllllbbbt#","#bb#wwwwww#bt#","#bb#wssssw#bt#","#bb#wwwwww#bt#","#bt#wssssw#tt#","#tt#wwwwww#tt#",".############."],
 "search":["....#####.....","..##wwllb#....",".#wwwwwllb#...",".#wwwllwll#...","#wwwllllllb#..","#wwlllllllb#..","#blllllllbb#..",".#blllllbb#...",".#bblllbb##...","..##bbb##gg#..","....####.#xo#.","..........#xo#","...........#o#","............#."],
 "flag":["..########....",".#g#rrprrx##..",".#g#rprrrxxx#.",".#g#rrraarrr#.",".#g#rraaaarr#.",".#g#rrraaarr#.",".#g#xxxxrrrr#.",".#g#####xxxr#.",".#g#....####..",".#g#..........",".#g#..........",".#g#..........",".#g#..........","..#..........."],
 "flower":["....#####.....","...#wwppa#....","...#pprrr#....","..##prarr##...","##ppraaarpp##.","#wppraagrpppr#","#pprrrrrrrrpr#",".##rrppprrx##.","...#xppprx#...","...##xxx##....",".#mm##f#mm##..","..#mmmfmff#...","...###ff##....",".....#f#......"],
 "people":["...####..###..","..#oggg##ooo#.","..#gggg##ooo#.","..#a#p#a#p#p#.","..#aappa#ppp#.","...#aaa#.#pp#.","..#l###l#x##x#",".#llwlwll#rrx#",".#lblbbbl#rrx#",".#bbbbbbb#rrx#",".#ttttttt####.","..#######....."]
}
var cache={}
func texture(key:StringName,scale:int=2) -> Texture2D:
	var id=str(key)+str(scale)
	if cache.has(id):return cache[id]
	var rows=ART[key]
	var pixels=Image.create(14*scale,14*scale,false,Image.FORMAT_RGBA8)
	var offset=floori((14-rows.size())*.5)
	for y in rows.size():
		var row=rows[y]
		for x in row.length():
			var ch=row[x]
			if ch!=".":pixels.fill_rect(Rect2i(x*scale,(y+offset)*scale,scale,scale),Color(PALETTE[ch]))
	cache[id]=ImageTexture.create_from_image(pixels)
	return cache[id]
