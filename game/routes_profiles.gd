extends RefCounted

const Resident=preload("res://game/resident.gd")

# 每行两种做法。前四项是地点、任务和两种语言，后四项供雨雪天或尚未开放的远郊使用。
const INTERESTS=[
 [12,7,"沿湖寻找老地图上的那棵树","Trace the old map to a lakeside tree",22,14,"把旧车票按打孔形状分类","Sort saved tickets by their punches"],
 [31,4,"从广场地砖缝练超远投","Shoot from the cracks in the square",18,4,"对着篮板的旧印练擦板球","Bank shots off a faded mark"],
 [19,7,"躺在草地上给云朵起外号","Give the clouds nicknames",30,15,"给弟弟的早餐袋画云朵","Draw clouds on a lunch bag for her brother"],
 [10,7,"沿边线数步子找诗的节奏","Pace the sideline for a poem’s rhythm",15,14,"给草叶书签抄一行短诗","Copy a verse onto a grass bookmark"],
 [19,15,"速写长椅底下打哈欠的猫","Sketch a cat yawning under a bench",25,6,"给领养栏重画猫咪头像","Draw new portraits for the adoption board"],
 [14,4,"在旧球馆试战术本上的虚线跑位","Try a dotted route from the playbook",15,15,"把挡拆画成翻页小动画","Draw a pick-and-roll flipbook"],
 [31,4,"用粉笔给三对三画轮换表","Chalk up the three-on-three rotation",32,6,"给街球队试调酸柠檬水","Test a tart lemonade for the pickup team"],
 [19,7,"把秒表收起来，陪妹妹找四叶草","Put the timer away and hunt clover with her sister",30,15,"给三个妹妹画不同的面包袋标签","Draw a pastry label for each of her three sisters"],
 [25,7,"去唱片架找能改成冷笑话的歌名","Find song titles to turn into puns",33,5,"给音游里每次失误配个笑声","Invent a laugh for every missed beat"],
 [10,4,"摆一排纸杯练左脚弧线球","Bend a left-footed shot past paper cups",32,15,"用吸管给左脚传中画轨迹","Plot left-footed crosses with straws"],
 [24,7,"对照车次算一趟客场往返","Plan the bus trip to an away game",26,9,"逐帧看后卫压上去的时机","Review a defender’s run frame by frame"],
 [30,6,"计时看舒芙蕾能撑多久","Time how long a soufflé stays up",15,14,"拿爷爷的食谱核对烤箱温度","Check oven temperatures against Grandpa’s recipe"],
 [12,7,"把半小时留给湖面上的涟漪","Leave half an hour free to watch ripples",15,15,"在方格纸上画一张空白周日","Sketch a free Sunday on graph paper"],
 [11,4,"在最后一排试拍手口令","Try clapped calls from the back row",25,16,"对着节拍器轻声练开球口令","Practice snap counts with a metronome"],
 [9,4,"在拍柄上系细线试风向","Read the breeze with thread on a racket",15,8,"查社区球场的免费开放时段","Look up free hours at public courts"],
 [19,7,"给姐姐找一丛长得最旺的薄荷","Find the best mint patch for her sister",30,6,"挑两杯一样甜的薄荷茶","Match the sweetness of two mint teas"],
 [24,7,"用滑板找车站前最平的路","Scout smooth pavement by the bus stop",25,6,"把滑板轮拆下来逐个擦干","Dry each skate wheel at the shop"],
 [19,7,"架好延时相机试拍自己的身影","Set a self-timer for a park self-portrait",26,9,"记下老电影里逆光的镜头","Study backlit scenes in an old film"],
 [31,16,"跟街头乐手试一段摇滚和声","Try rock harmonies with a busker",25,14,"给摇滚唱片的内页做索引","Index the liner notes of rock albums"],
 [31,16,"采一小段钟声当吉他前奏","Sample a clock chime for a guitar intro",25,16,"把窗上的滴答声配成和弦","Set the taps on the window to chords"],
 [31,4,"用砖缝标出啦啦队的换位点","Mark cheer positions along paving seams",26,9,"挑一部适合周五放映的喜剧","Pick a comedy for Friday night"],
 [12,15,"把湖水调成第十三种蓝","Mix a thirteenth blue at the lake",30,15,"隔着橱窗给蓝色加一笔橙","Add a dab of orange to a blue window scene"],
 [33,7,"试一局不看分数的双人游戏","Play a co-op round with the score hidden",32,15,"在餐垫上设计双人关卡","Design a co-op level on a placemat"],
 [25,7,"向摊主核对招牌上的旧店名","Check old shop names with the stall owners",15,14,"拿旧报纸逐行核对人名","Check spellings against old newspapers"],
 [24,7,"把候车长椅添到手绘地图里","Add bus benches to a hand-drawn map",15,14,"按借书卡的日期重排书单","Reorder a reading list by loan dates"]
]

# 镇民地点和小事共用 Resident 的索引。即使职业相同，下班后要办的事也不同。
const ERRANDS=[
 [7,"凭香味挑一束给妈妈的花","Pick flowers for Mom by scent",25,6,"给香味不同的花分纸袋","Bag blooms by fragrance"],
 [7,"检查码头那张长椅有没有松动","Check the bench on the pier",32,15,"给码头长椅画一张修补图","Sketch a repair for the pier bench"],
 [7,"认一认旧图书馆留下的墙砖","Identify bricks from the former library",15,14,"翻旧馆平面图找诗集书架","Find the poetry shelf on an old floor plan"],
 [7,"挑香气浓的苹果试烤果皮","Pick fragrant apples for roasted peel",30,6,"给苹果咖啡试另一种烘烤时间","Time a new roast for apple coffee"],
 [6,"给旧馆门上的铜牌除尘","Dust the old gym’s brass doorplate",17,6,"把旧钥匙逐个描在登记本上","Trace the old keys in the ledger"],
 [7,"挑几穗玉米试做生日蛋糕","Choose corn for a birthday cake",30,6,"称两份玉米粉试祖父的配方","Weigh cornmeal for Grandpa’s recipe"],
 [16,"采集座椅弹回去的鼓点","Record the snap of folding seats",25,16,"把座椅声剪成一小节鼓点","Loop a bar of folding-seat sounds"],
 [7,"把早班车的录音剪成家书","Edit morning bus sounds into a letter home",30,16,"给有声明信片录一句问候","Record a greeting for an audio postcard"],
 [4,"给爷爷录下最后一百米","Film the last hundred meters for Grandpa",18,4,"把最后一圈拆成四段练","Run the final lap in four splits"],
 [5,"给故事角的孩子试读独白","Read a monologue at story hour",26,5,"对着散场的空座练独白","Rehearse a monologue for empty seats"],
 [7,"给灯塔前的合影找机位","Frame a family portrait at the lighthouse",25,7,"给爸爸挑一个相机定时器","Pick a camera timer for Dad"],
 [6,"清点借给新人的排球鞋","Count volleyball shoes on loan",18,6,"把备用球鞋按尺码排好","Sort spare sneakers by size"],
 [6,"给姐姐种的雏菊补苗","Fill gaps in her sister’s daisy ring",25,6,"分装雏菊种子留给姐姐","Pack daisy seeds for her sister"],
 [7,"等桥下出现校车的倒影","Watch for a bus reflected under the bridge",30,15,"把校车画成一艘小船","Draw a school bus as a little ship"],
 [7,"给莉莉家送一本旧绘本","Drop off a picture book at Lily’s",15,14,"核对带小手印的借书卡","Check library cards with tiny handprints"],
 [6,"跟弟弟调一杯不苦的咖啡","Blend mild coffee with his brother",30,6,"试试牛奶和可可的新比例","Try a new milk-to-cocoa ratio"],
 [6,"擦亮看台下的旧记分牌","Polish the old scoreboard",17,6,"查旧记分牌的启用日期","Look up the scoreboard’s first game"],
 [6,"照奶奶的方向编辫子面包","Braid bread from Grandma’s side of the table",15,15,"把辫子面包的步骤反着画一遍","Sketch the braid steps in reverse"],
 [16,"跟广场慢半拍的钟对拍","Play along with the slow town clock",25,16,"把开头空出的半拍录下来","Record a half-beat rest at the start"],
 [7,"找一张家乡街头放过的唱片","Find a record played back home",15,14,"查家乡老唱片的发行年份","Look up a hometown record’s release year"],
 [4,"跑上山给哥哥捎瓶水","Run uphill with water for his brother",18,4,"背着两瓶水练台阶跑","Run steps with two water bottles"],
 [9,"从最后一排看自己的三秒镜头","Watch for his three seconds on screen",15,5,"给三秒钟的角色编一段身世","Invent a backstory for a three-second role"],
 [7,"拍瀑布前仰起头的人","Photograph upturned faces at the falls",26,9,"看纪录片怎么拍围观的人","Study crowd shots in a documentary"],
 [6,"用蓝线补球网的小洞","Mend a goal net with blue thread",16,6,"给球网的蓝色补线打结","Practice knots with blue net twine"],
 [6,"给救助站送空花箱","Deliver empty flower boxes to the shelter",25,6,"把空花箱折成猫窝","Fold flower cartons into cat beds"],
 [7,"给失物信封寻找座位号","Match a lost envelope to a bus seat",15,15,"给失物登记册画座位图","Draw a seating chart for lost property"],
 [6,"往营地小书箱添一本书","Restock the camp book box",15,14,"给营地书箱挑防水封面的书","Choose splashproof books for camp"],
 [7,"沿沙滩找旧咖啡车的车辙","Follow the old coffee cart’s tracks",32,6,"给推车上的保温壶试热茶","Test hot tea in the cart’s flasks"],
 [6,"给场边那条弯线补漆","Touch up a bend in the sideline",18,6,"卷好球场划线用的绳子","Coil the field marking line"],
 [14,"给面团主角写小说开头","Start a novel about a lump of dough",30,15,"把小说草稿抄在面粉袋背面","Copy a draft onto a flour sack"],
 [16,"在旧馆里数鼓声的回音","Count drum echoes in the old gym",25,16,"给弟弟录一段回声伴奏","Record an echo track for her brother"],
 [7,"找跟妈妈一起看月亮的角度","Find a spot to share a moonrise with Mom",15,14,"对照两地月出时间","Compare moonrise times in two towns"],
 [4,"给爸爸量一圈慢跑路程","Measure a gentle jogging loop for Dad",18,4,"把慢跑的步幅缩到和爸爸一样","Match Dad’s shorter running stride"],
 [5,"排练一棵被风吹动的树","Rehearse a tree bending in the wind",26,5,"借幕布的影子练树枝动作","Use curtain shadows to practice branches"],
 [7,"守着树枝拍苹果掉落的一瞬","Wait for an apple to fall on camera",30,7,"用连拍抓糖粉落下的一瞬","Catch falling sugar in a burst of photos"],
 [6,"找球筒里夹着的乐谱","Look for music tucked inside a ball can",25,14,"把琴谱和练球时间排开","Fit music practice around court hours"],
 [7,"用落花给老狗留个路标","Leave a trail of petals for an old dog",25,6,"把落花压成爪印","Press petals into a paw print"],
 [7,"记下游园小火车的停靠点","Log the miniature train’s stops",33,7,"试着把小火车开到满分","Try for a perfect train simulator run"],
 [14,"在旧书摊辨认姑妈的签名","Identify an aunt’s signature in used books",15,14,"拿扉页上的笔迹做比对","Compare handwriting on title pages"],
 [6,"试着在面包上画拉花","Try latte art on a loaf",32,6,"用奶泡练妈妈喜欢的花形","Practice Mom’s favorite milk-foam flower"],
 [6,"给观测台的老钟校时","Set the observatory’s old clock",15,14,"查老钟的齿轮图","Study the old clock’s gear diagram"],
 [15,"把湖里的鸭子画成店章","Sketch a duck for a bakery stamp",30,15,"用面团试压小鸭印章","Test a duck stamp on dough"],
 [16,"试着跟排队的人一起打拍子","Keep time with the arcade queue",25,16,"先用鼓垫练音游的难段","Practice a tricky rhythm level on a pad"],
 [6,"给寄宿家的羊送苹果","Take apples to a host family’s sheep",30,7,"给农场挑一袋苹果边角料","Pick up apple trimmings for the farm"],
 [4,"沿码头慢跑核对首班船时间","Jog the pier and check the first ferry",32,15,"画一张去接姐姐的路线图","Map a route to meet her sister"],
 [5,"试讲篝火故事的第七个结尾","Try a seventh campfire ending",15,14,"给篝火故事查一段新结尾","Look for a new campfire ending"],
 [7,"抓拍排球队员互相击掌","Photograph volleyball high fives",26,9,"研究没有球入镜的比赛镜头","Study sports shots without a ball"],
 [6,"给无号码的球衣缝标签","Label an unnumbered jersey",16,6,"给备用队服绣上零号","Stitch zero onto a spare jersey"],
 [7,"送一枝黄花给守灯人","Take a yellow flower to the keeper",25,6,"给守灯人的黄花包上防水纸","Wrap the keeper’s flower in waxed paper"],
 [4,"停车后陪女儿跑一圈","Run a lap with his daughter after parking",18,4,"跟女儿比一次折返跑","Race his daughter in shuttle runs"],
 [14,"带着野花书签读完一章","Read a chapter with a wildflower bookmark",15,14,"替还回来的书夹一张花签","Slip a pressed flower into a return"],
 [6,"给点两杯的常客留个靠窗座","Save a window seat for the two-cup regular",30,6,"试一款能分两杯的热饮","Test a hot drink made for two"],
 [6,"检查放映室里闪烁的灯","Check the flickering projection booth light",25,6,"给放映室找合适的灯泡","Find a bulb for the projection booth"],
 [7,"给不同品种的苹果派取名字","Name pies after orchard varieties",30,6,"给星期五派做一张小名牌","Make a tag for the Friday pie"],
 [16,"把海风里的口哨声录进鼓点","Mix a seaside whistle into a beat",25,16,"跟爸爸的口哨录音合拍","Play along to Dad’s recorded whistle"],
 [15,"给交换生补一张不迷路的地图","Draw a shortcut map for new arrivals",15,15,"给路线图补上双语图例","Add a bilingual key to a route map"],
 [4,"沿草地慢跑一圈，不带秒表","Run a grass lap without a watch",18,4,"在看台下做一组慢速高抬腿","Do slow high knees under the bleachers"],
 [5,"给有声书试一个反派嗓音","Audition a villain’s audiobook voice",26,5,"模仿预告片里的反派笑声","Rehearse a villain’s trailer laugh"],
 [7,"照着爸爸的照片找山顶机位","Match the angle of Dad’s summit photo",15,14,"查老照片那天的日出时刻","Look up sunrise on the old photo’s date"],
 [6,"给更衣室的匿名留言簿添纸","Refill the locker room’s anonymous notebook",16,6,"给留言簿装新封皮","Rebind the locker room notebook"]
]

# Private time at home. The first 25 routines follow individual interests,
# followed by the twelve work / student roles in the other neighborhoods.
const HOME_TIME=[
 ["拿描图纸补旧地图上缺掉的路","Trace missing streets on the old map"],
 ["看比赛录像，只记没进的球","Replay a game and tally the missed shots"],
 ["帮弟弟把纸风筝的尾巴粘好","Mend a little brother’s kite"],
 ["把昨天写的诗誊到本子上","Copy yesterday’s poem into a notebook"],
 ["在窗台给流浪猫留一碗水","Set out water for the neighborhood cat"],
 ["翻出第一双球鞋，重新穿好鞋带","Relace the first pair of basketball shoes"],
 ["剪一段街球集锦给队友","Edit streetball highlights for teammates"],
 ["帮妹妹们分装明天的点心","Pack tomorrow’s snacks for the girls"],
 ["录了一段假电台，给朋友猜声音","Record a pretend radio show for friends"],
 ["把旧足球上的签名一个个抄下来","Copy the names off a signed soccer ball"],
 ["给自己的客场球衣补号码","Fix the number on an away jersey"],
 ["按爷爷的配方试烤小蛋糕","Try Grandpa’s cupcake recipe"],
 ["关掉闹钟，听一整张唱片","Turn off the alarm and play a whole record"],
 ["对着镜子练一次开球口令","Rehearse the snap count in the mirror"],
 ["给球拍缠一圈新握把胶","Rewrap a racket handle"],
 ["把窗台的薄荷挪到阳光下","Move the mint into the sun"],
 ["蹲在玄关给滑板轮上油","Oil the skateboard bearings by the door"],
 ["挑出一张舍不得洗掉的底片","Choose a negative to keep"],
 ["戴耳机练一段摇滚和声","Rehearse rock harmonies in headphones"],
 ["在卧室录吉他的第一段副歌","Record a first chorus on guitar"],
 ["在地毯上编新的啦啦队步子","Try new cheer steps on the rug"],
 ["在画册边上试调湖水的颜色","Mix lake colors in the sketchbook margin"],
 ["边吃点心边改双人关卡","Tweak a co-op level over a snack"],
 ["反复听采访录音里漏掉的半句话","Replay a half-heard interview answer"],
 ["把新家附近的小巷添进手绘地图","Add a few alleys to the hand-drawn map"],
 ["把花束余下的小花压进书页","Press spare blossoms between pages"],
 ["在家给电台点一首路上听过的歌","Request a song heard on the road"],
 ["给借来的书缝一只布书套","Sew a cloth cover for a library book"],
 ["给家人磨一杯低因咖啡","Grind decaf for the family"],
 ["把松动的柜门铰链紧一紧","Tighten a loose cabinet hinge"],
 ["试做明天的早餐卷","Try a new breakfast roll"],
 ["用鼓垫练节拍，没敢开音箱","Practice a beat on the quiet drum pad"],
 ["给新同学做一叠双语词卡","Make bilingual flashcards for a new classmate"],
 ["晾好跑鞋，重看上次的分段成绩","Air out trainers and check lap splits"],
 ["在厨房背明天排练的台词","Learn lines for rehearsal in the kitchen"],
 ["挑选下期校报要用的照片","Choose photos for the school paper"],
 ["把破口的护腕缝起来","Mend a frayed wristband"]
]
static func at_home(index:int) -> Array:
	var task=HOME_TIME[index if index<25 else 25+(index-25)%12]
	return [Book.Visits.district(index),0,task[0],task[1]]

const FAMILY_TABLE=[
 ["把汤端上桌，给晚归的人留一碗","Serve soup and save a bowl for the late shift"],
 ["一边包饺子，一边讲今天的趣事","Fold dumplings and trade stories about today"],
 ["给烤好的面包抹上自制果酱","Spread homemade jam on warm bread"],
 ["在窗边吃晚饭，看街灯一盏盏亮起","Watch the streetlights come on over dinner"],
 ["把菜园里摘的番茄切进沙拉","Slice garden tomatoes into a salad"],
 ["轮到自己洗碗，挑一张唱片来放","Pick a record for a turn at the dishes"]
]

static func family_supper(index:int) -> Array:
	var dish=FAMILY_TABLE[(index+int(Book.hero.day))%FAMILY_TABLE.size()]
	return [Book.Visits.district(index),0,dish[0],dish[1]]

static func interest(index:int,sheltered:bool) -> Array:
	if index<25:
		var entry=INTERESTS[index]
		return entry.slice(4) if sheltered or not Book.opened(entry[0]) else entry.slice(0,4)
	var entry=ERRANDS[index-25]
	var place=Resident.place(index)
	if sheltered or not Book.opened(place):return entry.slice(3)
	return [place,6 if Book.today.grade==4 and entry[0]==5 else entry[0],entry[1],entry[2]]

# 25 位同学的社团分工，以及毕业后承接各人故事的工作或进修方向。
const PRACTICE=[
 [22,14,"给街坊的老照片写背签","Caption neighborhood photos"],
 [18,4,"练抬头找空位再传球","Look up and pass to an open teammate"],
 [16,4,"戴两色鞋带练接发球","Practice serve returns in color-coded laces"],
 [10,4,"从角旗退防，封住近门柱","Recover from the corner to cover the near post"],
 [9,4,"练贴网轻放短球","Practice soft drop shots"],
 [18,4,"从替补席一侧练反跑","Practice backdoor cuts from the bench side"],
 [18,4,"带下一组练抢进攻篮板","Lead an offensive rebounding drill"],
 [16,4,"让队友轮流带热身","Rotate warm-up leaders"],
 [16,4,"给练习球画笑脸再练跳发","Jump serve with smiley-face balls"],
 [10,4,"从底线练左脚传中","Cross left-footed from the end line"],
 [10,4,"练从后场带球越过中线","Carry the ball past midfield from defense"],
 [11,4,"练开球后第一步的重心","Work on balance after the snap"],
 [11,4,"掐着秒表练两分钟进攻","Run a timed two-minute drill"],
 [11,4,"把开球信号传到队尾","Relay snap signals to the back row"],
 [9,4,"在两侧底线轮流测风发球","Read the wind and serve from both ends"],
 [9,4,"练双打换位后的第一拍","Practice the first shot after switching sides"],
 [24,7,"在空地练滑板转向","Practice kick turns on the open pavement"],
 [19,7,"换三个角度拍同一棵树","Photograph one tree from three angles"],
 [15,6,"核对社团借阅登记","Check club loans against the ledger"],
 [31,16,"用吉他给街声配低音","Add a bass line to street sounds"],
 [16,4,"带啦啦队排两拍留白的队形","Rehearse a cheer with a two-beat pause"],
 [12,15,"给美术社画水面倒影","Study reflections for the art club"],
 [33,5,"测试两个人同时按开始键","Test simultaneous starts in co-op"],
 [25,7,"采访刚开张的小店","Interview a new shop owner"],
 [15,14,"绘制书架之间的近路","Map shortcuts between the stacks"]
]
const ALUMNI=[
 [15,6,"给小镇口述史的访谈编目","Catalog interviews for the town oral history"],
 [18,6,"带少年队练传球前先抬头","Coach kids to look up before a pass"],
 [16,8,"记录运动康复课的休息间隔","Log rest intervals for sports rehab"],
 [15,6,"给联赛写散场后的专栏","Write a league column about the empty stands"],
 [29,6,"接寄养小猫，核对喂养卡","Check feeding cards for foster kittens"],
 [18,4,"带着旧战术本练大学试训项目","Train for college tryouts with the old playbook"],
 [31,6,"给社区三对三分组发背心","Hand out jerseys for town three-on-three"],
 [15,8,"给管理课做赛事分工表","Plan tournament staffing for a management class"],
 [26,6,"带即兴剧场排开场小游戏","Lead an improv theater warm-up"],
 [10,4,"给客场联赛练左脚定位球","Practice left-footed set pieces for away games"],
 [24,7,"为大学队预订跨州客场班车","Book an interstate bus for the college team"],
 [30,6,"给第一份甜品菜单试菜","Test recipes for a debut dessert menu"],
 [11,6,"带社区球队排半场战术","Run a half-field clinic for the town team"],
 [31,6,"带新生营认路，照看最后一排","Guide new arrivals and check the back row"],
 [9,6,"验收社区球场的新球网","Inspect new nets at the public courts"],
 [9,4,"和姐姐备战双打联赛","Prepare for league doubles with her sister"],
 [25,15,"给滑板公园设计入口车站","Design the bus stop for a skate park"],
 [26,6,"给摄影展排挂片次序","Sequence prints for a photo show"],
 [25,6,"为大学电台挑深夜摇滚歌单","Pick late-night rock for college radio"],
 [25,16,"给首张唱片补录街头脚步声","Dub footsteps onto a debut record"],
 [26,6,"安排周五电影夜的单人留座","Save seats for solo guests at Friday films"],
 [12,15,"给湖边壁画添一辆橙色小卡车","Add an orange truck to the lakeside mural"],
 [33,6,"测试双人闯关后的合照功能","Test the victory photo in a new co-op game"],
 [25,6,"替镇报跑街访和更正栏","Cover street interviews and corrections for the local paper"],
 [15,6,"给新搬来的住户做借书指南","Make a library guide for new neighbors"],
 [25,16,"录制本地乐队的鼓轨","Record drum tracks for local bands"],
 [15,6,"替新来的家庭翻译小镇指南","Translate a town guide for new families"],
 [18,6,"带社区跑团练终点减速","Coach the town running group on cooldowns"],
 [26,6,"给社区剧场排周末场","Rehearse the community theater weekend show"],
 [25,6,"给镇报挑周末版照片","Choose weekend photos for the town paper"],
 [16,6,"管理社区联赛的器材借还","Manage equipment loans for the town league"]
]
const DUTIES=[
 [25,6,"给花桶换水，标上花期","Change flower water and tag bloom dates"],
 [24,6,"检查车厢，把失物送回站台","Check the bus and log lost property"],
 [15,6,"分拣还书箱里的书","Sort the book drop"],
 [32,6,"磨咖啡豆，试今天的第一杯","Grind beans and test the first brew"],
 [17,6,"巡查走廊，收好失物纽扣","Check the halls and collect lost buttons"],
 [30,6,"给第一盘面团记发酵时间","Time the first batch of dough"],
 [25,16,"给乐队的鼓皮调音","Tune the band’s drumheads"],
 [15,6,"给新来的同学整理双语路标","Organize bilingual signs for newcomers"],
 [10,4,"跟田径队练最后一百米","Run the final hundred with the track team"],
 [26,5,"对着玻璃排练谢幕","Practice curtain calls in a reflection"],
 [19,7,"给校报拍一组自然光肖像","Shoot natural-light portraits for the paper"],
 [18,6,"收好借出的护具和球衣","Collect loaned pads and jerseys"]
]
const MID_SHIFT=[
 [30,6,"给烘焙店的柜台换一束鲜花","Refresh the flowers at the bakery counter"],
 [24,6,"检查轮胎，核对下一班的发车表","Check tires and the next departure"],
 [15,6,"替读者找旧书里的铅笔批注","Help a reader find penciled notes in an old book"],
 [30,6,"带两种咖啡豆去配新面包","Pair two coffee roasts with new pastries"],
 [18,6,"修好看台上松动的座椅","Fix loose bleacher seats"],
 [32,6,"送一筐刚烤好的汉堡胚","Deliver a basket of fresh buns"]
]
const AFTERNOON_SHIFT=[
 [25,6,"按订单扎花束，给花茎剪斜口","Tie orders and trim stems at an angle"],
 [17,6,"在校门口排好放学接送的站牌","Set out pickup signs at the school gate"],
 [15,6,"给儿童故事角摆椅子","Set up chairs for story hour"],
 [32,6,"为下午茶调一壶当季特饮","Mix the afternoon’s seasonal special"],
 [16,6,"给体育馆的长凳换脚垫","Replace pads on the gym benches"],
 [30,6,"称好下一批面团，试烤一盘","Weigh the next batch and bake a test tray"]
]
const CLOSING=[
 [25,6,"把卖剩的花修枝放进冷柜","Trim and chill unsold flowers"],
 [24,6,"送完学生，登记末班失物","Log lost items after the school run"],
 [15,6,"把预订的书摆到取书架上","Put holds on the pickup shelf"],
 [32,6,"给晚班备好冰块和糖浆","Stock ice and syrup for the evening shift"],
 [17,6,"确认教室门窗关好，给钥匙归位","Check classroom windows and return keys"],
 [30,6,"洗净烤盘，给余下的面包贴折扣签","Wash trays and mark down leftover bread"]
]
const SHUTTLE=[
 [24,6,"开镇内接驳车，核对站名","Check stops for the local shuttle"],
 [31,6,"在广场停靠，给乘客放好行李","Stow passengers’ bags at the square"],
 [24,6,"为返程车换好站牌","Change the signs for the return ride"],
 [24,6,"交接班车，清扫车厢","Sweep the shuttle before handover"]
]

static func work(index:int,phase:int) -> Array:
	var role=(index-25)%12
	if role==1 and not Book.today.school:return SHUTTLE[phase]
	return [DUTIES,MID_SHIFT,AFTERNOON_SHIFT,CLOSING][phase][role]

static func project(index:int,sheltered:bool) -> Array:
	var alum=Book.today.grade==4
	var role=(index-25)%12
	var entry=ALUMNI[index if index<25 else 25+role-6] if alum else PRACTICE[index] if index<25 else DUTIES[role]
	if not alum and index>=25 and role==10 and Book.today.weather==1:
		return [31,7,"趁阴天给街坊拍柔光肖像","Shoot soft-light portraits under cloud cover"]
	if alum and index==4 and not Book.opened(29):
		return [25,6,"给寄养家庭分装猫粮","Pack kitten food for foster families"]
	if sheltered and entry[0] in [9,10,11,12,19,24,31]:
		if alum:
			match index:
				6:return [18,6,"把三对三移到室内半场","Move three-on-three to an indoor half court"]
				10:return [15,8,"和大学队远程复盘客场录像","Review away footage with the college team online"]
				13:return [15,6,"带新生营认室内集合点","Show newcomers the indoor meeting points"]
				14:return [25,6,"核对社区球场维修账单","Check community court repair invoices"]
				21:return [30,15,"给湖边壁画打色稿","Make a color study for the lake mural"]
		match entry[0]:
			9:return [16,4,"室内练网前小碎步","Practice split steps indoors"]
			10:return [18,4,"室内绕桩练变向","Practice changes of direction indoors"]
			11:return [18,4,"在馆内走一遍开球阵型","Walk through the snap formation indoors"]
			_:return interest(index,true)
	return entry
