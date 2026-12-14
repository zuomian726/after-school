extends RefCounted

# 与 town.json 的 events 顺序一致。每组先是四届学生和校友的开场，
# routes 与旧的两个选项同序：[摊位，分钟，属性，票根名，结尾，再来时的回音，配料（可选）]。
const LIGHTS=0
const BEAT=1
const TRAIL=2
const MIX=3

const STORIES=[
# 0 开学典礼
{"years":[
 ["门卫把三脚架支在粉笔线上。有人拿着倒过来的地图，已经第三次经过你身旁了。","The tripod stands on a chalk line. Someone with an upside-down map passes you for the third time."],
 ["地上的白线被鞋底磨淡了。一年级的同学问，站在这儿能把钟楼也拍进去吗？","Shoes have worn the line thin. A first-year asks if the clock tower still fits in the frame from here."],
 ["东楼换了门牌。门卫递来一支红笔，说今天拍进照片的每个人都得知道新教室在哪儿。","The east wing has new room numbers. The guard hands you a red pen. Everyone in the photo needs directions."],
 ["校门口只剩最后一张空白相纸。新生追着问你，四年是不是一眨眼就过去了。","One blank print left. A new kid wants to know if four years really go by in a blink."],
 ["来宾证垂在胸前。值日生请你站到老位置，给新生示范去哪儿领第一张地图。","Your visitor pass swings. A student asks you to stand in the old spot and show the new kids where to get a map."]
],"routes":[
 [LIGHTS,20,8,["钟楼合照","Clock tower print"],["快门比倒数快三拍。照片里每个人的嘴都在说「三」，钟楼刚好露出尖顶。","The shutter beats the countdown. Everyone is saying “three.” The very tip of the tower made it in."],["那张全班喊「三」的照片成了相机架上的取景样张。","The photo of everyone saying “three” is clipped to the tripod as a framing guide."]],
 [TRAIL,25,7,["红笔小径","Red pen trail"],["你把路画到地图背面。那个绕圈的人又回来了，这回是来领第二份，给同桌。","You extend the route onto the back. The kid who kept circling comes back for a second map, for a desk mate."],["新印的地图背面保留了你手绘的弯道，连那滴墨也在。","The new maps kept your bend in the path on the back, ink blot and all."]]
]},
# 1 社团招新
{"years":[
 ["篮球在桌沿打转，差点压过还没干的海报。五个社团同时向你伸出手。","A spinning ball nearly rolls over a wet poster. Five clubs reach out at once."],
 ["招新桌缩短了一半。五位队长商量着，怎样让每支队伍都能露个面。","Half the table space this year. Five captains are trying to give every team a turn."],
 ["体育馆借给新生排练，招新搬到走廊。只能用一只球、一张纸，不能喊口号。","Rehearsal took over the gym. Hallway fair rules allow one ball, one sheet of paper and no shouting."],
 ["低年级把招新桌交给你看十分钟。桌脚下压着一叠没敢交出去的申请表。","You get the table while the younger kids take a break. A stack of unsigned applications props up one leg."],
 ["社团请校友示范第一次试训。排在最前面的人把报名笔握得咯吱响。","Alumni are showing what a first practice feels like. The kid in front is squeezing a pen until it squeaks."]
],"routes":[
 [BEAT,25,2,["指尖旋纹","Fingertip spiral"],["球从指尖滚到桌下，捡起来的人也想试试。后来大家排着队轮流转。","The ball rolls off a fingertip. The kid who retrieves it wants a turn. Soon there’s a line."],["摊位边多了块软垫，专门接住从指尖溜走的球。","A new mat catches the balls that slip off fingertips at your old booth."]],
 [LIGHTS,35,3,["五色海报","Five-color poster"],["你在海报上画了五扇敞开的门。有人往最小的门里添了一只探头的猫。","You paint five open doors. Someone adds a cat peeking out of the smallest one."],["五扇门的海报已经褪色，那只猫倒被人描了一遍又一遍。","Your five doors have faded. Someone keeps inking in the little cat."]]
]},
# 2 返校节
{"years":[
 ["校友席空着一排。门外的人听得见鼓点，却找不到看台的入口。","A row of alumni seats sits empty. Outside, people can hear the drum but can’t find the entrance."],
 ["一位校友坚持说从前有条近道。墙后传来咚咚两声，像在替他作证。","An alum swears there used to be a shortcut. Two thumps behind the wall seem to agree."],
 ["半场只剩几分钟，老鼓手和今年的啦啦队都把节拍单递给了你。","Only minutes left at halftime. Both the old drummer and this year’s cheer squad hand you their cue sheets."],
 ["看台最后一排贴着你们这届的年份。明年，你也要从来宾通道进场了。","Your class year is taped to the back row. Next year you’ll come in through the guest entrance."],
 ["来宾席的座位竟然比记忆里矮。新鼓手向你打手势，想找找当年的节奏。","The guest seats are lower than you remember. The new drummer signals for the old rhythm."]
],"routes":[
 [BEAT,40,4,["双拍鼓签","Double beat"],["你在两拍之间留了一点空。看台那头有人用掌声接上，连替补席都站了起来。","You leave a gap between beats. The stands fill it with claps and even the bench gets up."],["看台还在等你那两拍之间的空隙，好把掌声塞进去。","The stands still wait for that gap you left between beats to clap."]],
 [TRAIL,30,7,["旧看台箭头","Bleacher arrow"],["你领着校友走过器材间。有人在门框上认出了自己当年画的身高线。","You lead the alumni past storage. Someone recognizes an old height mark on the doorframe."],["器材间门框上那条身高线旁，又多了一个日期。","The height mark you found by storage has a new date beside it."]]
]},
# 3 万圣节
{"years":[
 ["影院挂起「午夜场」的旧招牌，白天也循环放映。糖袋里混进了一小截透明胶片。","The cinema loops its midnight feature all day. A strip of clear film turns up in a candy bag."],
 ["放映员说电影里的幽灵少了一帧。卖糖的孩子举起手电，地毯上就多了个影子。","The projectionist says the ghost is missing a frame. A kid at the candy stand shines a light and a shadow appears."],
 ["影院征集新音效。有人捏着糖纸，在最后一排练习模仿阁楼的脚步声。","The cinema needs sound effects. In the back row someone crinkles wrappers to imitate attic footsteps."],
 ["散场灯坏了一盏。你们打赌，谁能认出片尾名单里混进了哪些同学的名字。","A house light is out. You bet on whose names have been slipped into the credits."],
 ["售票员递来老顾客专用的纸面具。扮幽灵的小孩从面具下沿认出了你的笑。","The clerk hands you a regular’s paper mask. A little ghost recognizes your smile under it."]
],"routes":[
 [LIGHTS,55,8,["漏光胶片","Leaky frame"],["幕布亮起的一瞬间，幽灵举起两只手，露出一截校服袖口。全场笑得忘了尖叫。","The ghost raises both hands, showing a school cuff. Everyone laughs too hard to scream."],["有人在你认出校服的那一帧画了一枚校徽。","Someone drew a school crest on the frame where you spotted the cuff."]],
 [MIX,25,3,["南瓜纸袋","Pumpkin bag"],["你把最后三种糖装在一起。回礼是一袋糖纸折的小蝙蝠，翅膀还粘着砂糖。","You mix the last three flavors. In return you get tiny wrapper bats with sugar on their wings."],["糖摊把你换来的小蝙蝠串成了一道门帘。","The stand has strung the little bats from your trade across its doorway."],["南瓜/薄荷/柠檬","Pumpkin/Mint/Lemon"]]
]},
# 4 感恩节
{"years":[
 ["爸爸把相册摊在餐桌上，妈妈正好要擀面。两人都说「借我半张桌子就好」。","Dad opens his album just as Mom rolls out dough. Both say they only need half the table."],
 ["相册里夹着去年的购物单。苹果只买了三个，照片上的派却足够两桌人吃。","Last year’s receipt is in the album. Three apples, but the pie in the photo could feed two families."],
 ["妹妹追问外婆年轻时爱吃什么。爸爸翻照片，妈妈拿出一把缺了角的木勺。","Your sister asks what Grandma liked to eat. Dad hunts for photos. Mom gets out a chipped wooden spoon."],
 ["家人在桌边试摆明年的座位。妈妈把你的椅子拉近一点，免得你够不着派。","The family tries next year’s seating plan. Mom pulls your chair closer so you can still reach the pie."],
 ["进门时，桌上留着一块干净的地方。爸爸跟妈妈谁也没舍得先把它占了。","There’s a clear spot at the table when you arrive. Neither parent wanted to take it first."]
],"routes":[
 [LIGHTS,35,8,["面粉指纹","Flour print"],["你和爸爸把两张照片拼在一起，才发现镜头外一直有只沾面粉的手在比胜利。","You and Dad line up two photos. A floury hand just out of frame has been making a victory sign all along."],["爸爸在你拼好的照片旁边补拍了那只手，这次拍全了。","Dad added a full shot of the hand beside the photos you joined."]],
 [MIX,45,2,["辫子派边","Braided crust"],["妈妈教你把边角料编成辫子。出炉时妹妹扯下最长的一条，平分给了每个人。","Mom teaches you to braid the scraps. Your sister breaks the longest braid into equal shares."],["妈妈特意多擀了一圈派皮，等着你那根可以分着吃的辫子。","Mom rolled extra pastry for another of your shareable braids."],["苹果/面皮/肉桂","Apple/Crust/Cinnamon"]]
]},
# 5 冬季舞会
{"years":[
 ["球网收起来了，地板上还留着界线。大家踩着白线，假装只是路过舞池。","The net is down but the lines remain. Everyone walks the white lines, pretending to cross the dance floor by accident."],
 ["去年的纸雪花被装进了球袋。有人提议把每一条折痕当作一步舞。","Paper snowflakes spent a year in a ball bag. Someone suggests a step for every crease."],
 ["音乐老师临时把开场交给你们。头顶那串没挂稳的雪花正好摇出三拍。","The music teacher leaves the opening to you. A loose string of flakes swings in triple time."],
 ["最后一次以学生身份参加冬舞会。低年级想学一支穿运动鞋也能跳的舞。","Your last winter ball as a student. The younger kids want a dance they can do in sneakers."],
 ["返场曲留给历届学生。新挂的纸雪花上，细细写着一届届毕业年份。","The encore belongs to past classes. Tiny graduation years cover the new snowflakes."]
],"routes":[
 [BEAT,35,1,["鞋尖三拍","Toe tap waltz"],["你先踩出两步，再把第三步让给全场。几排运动鞋齐刷刷跳出了白线。","You take two steps and leave the third to the room. Rows of sneakers hop over the line."],["舞池边的教学纸条把第三步标成了「大家一起」。","The dance chart labels your third step “everyone together.”"]],
 [LIGHTS,30,8,["镂空雪片","Paper crystal"],["你把雪花挂在灯前。球馆的旧号码牌上落了一整场不会融化的雪。","You hang the flakes by a lamp. Snow that cannot melt falls across the old scoreboard."],["旧号码牌上留着一片你投上去的雪花轮廓，有人用粉笔描了下来。","Someone traced the shadow of one of your flakes on the scoreboard in chalk."]]
]},
# 6 交换礼物
{"years":[
 ["广场的邮箱不收署名的信。围巾摊上，每条围巾都只织好了一半。","The square’s mailbox only takes unsigned cards. Every scarf on the stall is half knit."],
 ["今年的规则是给素未谋面的人留一句话，或是接着别人的线头往下织。","This year you can write to a stranger or pick up someone else’s loose yarn."],
 ["邮箱里多了一封写给「每次最后收摊的人」的卡。那个人今天请假了。","A card is addressed to “whoever packs up last.” That person has the day off."],
 ["摊主问起你明年的地址。你还没来得及回答，他就塞来一支铅笔。","The stall keeper asks where you’ll be next year and hands you a pencil before you can answer."],
 ["广场换了新的邮箱。旧邮箱的木板做成一排长凳，正好让你坐下来拆礼物。","The square has a new mailbox. Boards from the old one make a bench to sit and unwrap gifts on."]
],"routes":[
 [TRAIL,20,7,["无名邮戳","Nameless postmark"],["你写下「愿你的末班车永远晚到一分钟」。邮差读完，悄悄把自己的手表拨快了。","“May your last bus always be a minute late.” The mail carrier reads it and quietly sets a watch ahead."],["邮箱上方刻着你写的那句末班车祝福，落款处空了两格。","Your last-bus wish is carved above the box, with a blank where the name would go."]],
 [MIX,40,2,["接色围巾","Patchwork scarf"],["你用剩下的毛线补齐了一端。换来的围巾中间也有个结，摸起来像一颗纽扣。","You finish one end with scrap yarn. The scarf you get has a knot in the middle, just like a button."],["围巾摊挂出一块接色样片，结打得和你换到的那条一样。","The stall’s new sampler has a knot like the one in your scarf."],["红线/白线/蓝线","Red yarn/White yarn/Blue yarn"]]
]},
# 7 圣诞节
{"years":[
 ["妹妹披着毯子守在树下。她说星星和吐司都得趁热，谁先凉了谁就输了。","Your sister camps under the tree in a blanket. She says stars and toast must both be served warm."],
 ["树尖够不着天花板，妹妹偷偷垫了两本旧书。厨房里传来烤面包机的响声。","The tree falls short of the ceiling. Your sister slips two books under it as the toaster pops."],
 ["今年轮到孩子们安排圣诞节。爸妈真的坐在沙发上，连盘子都不肯先拿。","The kids are in charge. Your parents have actually sat down and won’t even get the plates out."],
 ["妹妹想量量你离家前的身高。她拿着丝带绕过餐桌，一直量到树顶。","Your sister wants one last height check before graduation. Her ribbon snakes round the table to the treetop."],
 ["家人等你到齐才开灯。妹妹提议不管几点，今天一起吃的第一顿都叫早餐。","The family waits for you to switch on the lights. Your sister declares the first meal together breakfast, whatever the hour."]
],"routes":[
 [LIGHTS,30,3,["树梢小星","Treetop star"],["妹妹把星星挪到了树腰。「这样坐在地毯上也看得见嘛。」她往旁边让了半个坐垫。","Your sister moves the star halfway down. “Now we can see it from the rug.” She scoots over half a cushion."],["妹妹把树腰的位置一直留给那颗坐着也看得见的星星。","Your sister saved a low branch for the star you can see from the rug."]],
 [MIX,35,8,["四角吐司","Four corners"],["你把吐司切成四个角，大家各挑一块蘸果酱。妈妈把中间那块也分成了四份。","Everyone dips a toast corner in jam. Mom cuts the middle into four more shares."],["妈妈把四角吐司画进了食谱，旁边注明「中间也要平分」。","Mom drew your toast in the recipe book with a note to share the center too."],["吐司/草莓/蜂蜜","Toast/Berries/Honey"]]
]},
# 8 冰雪日
{"years":[
 ["第一串脚印绕过长椅就消失了。雪地里剩下两个尖耳朵，旁边躺着一架空雪橇。","Tracks vanish behind the bench. Two pointed ears stick out of the snow beside an empty sled."],
 ["管理员拿来一把胡萝卜，问今天公园里会多出几只尖鼻子。","The keeper brings carrots and asks how many new pointed noses to expect in the park."],
 ["小朋友们要给雪橇道安一位守门员。图纸上画着一只尾巴比身子还长的狐狸。","The kids want a gatekeeper for the sled run. Their plans show a fox with a tail longer than its body."],
 ["公园要在春天换掉长椅。大家都想在雪化以前，多留一道从椅子出发的印子。","The bench will be replaced in spring. Everyone wants to leave one more track from its feet."],
 ["新长椅下钻出一辆小雪橇。把手刚好够小孩子抓，拉绳的另一头递给了你。","A tiny sled slides out from under the new bench. The handles are kid-sized. The other end of the rope is for you."]
],"routes":[
 [MIX,40,2,["雪狐脚印","Snow fox prints"],["你给雪狐狸捏出一条蓬松尾巴。回头一看，有人替它踩了一串去烘焙店的脚印。","You shape a fluffy tail. When you turn back someone has made fox tracks toward the bakery."],["从长椅到烘焙店的路牌上，新添了你那只雪狐狸的尾巴。","The sign to the bakery now sports your snow fox’s tail."],["雪球/松果/树枝","Snow/Pinecones/Twigs"]],
 [TRAIL,30,5,["双轨雪痕","Twin runners"],["你拉着雪橇在平地绕了个大圈。等你坐上去，一群小手也把绳子攥紧了。","You pull a wide loop over level snow. When you sit down a dozen small hands grab the rope."],["雪橇道特意留了你当初绕出来的大弯。","The sled run still follows the wide turn you made."]]
]},
# 9 心意日
{"years":[
 ["烘焙店的订单里有一行收件人写着「我」。妈妈说，那一格谁都可以填。","One bakery order is addressed to “me.” Mom says anyone can fill in that line."],
 ["烤盘上有一颗心裂成两半。店员摆了两张小盘子，问要不要让两边各有一种味道。","A heart cracks down the middle. The baker sets out two plates and offers a flavor for each half."],
 ["班里要给所有帮过忙的人送点心。名单抄到第三页，有人在最后一行写下了你的名字。","The class is thanking everyone who helped out. At the bottom of page three someone has written your name."],
 ["最后一批校服口袋里都塞得下同样大小的糖盒。柜台旁有张空白的毕业祝福卡。","The little candy boxes fit a uniform pocket exactly. A blank graduation card waits by the counter."],
 ["店里新增了寄给旧同桌的邮包。柜台上的样品盒写着「隔再远也能分一半」。","The shop now mails parcels to old desk mates. The sample reads “Never too far to go halves.”"]
],"routes":[
 [MIX,35,8,["给自己的糖","Just for me"],["你在巧克力上写下自己的名字。最后一笔歪了，尝起来比前面几笔还甜。","You write your own name in chocolate. The crooked last stroke tastes the sweetest."],["柜台添了块练习写自己名字的小糖板，最后一笔歪得很眼熟。","The practice slab for writing your own name ends with a familiar crooked stroke."],["可可/牛奶/榛子","Cocoa/Milk/Hazelnut"]],
 [TRAIL,25,3,["半颗饼干","Half a cookie"],["你把心形饼干沿中间掰开。有人拿两块拼出一只蝴蝶，邀请全桌的人都试试。","You split a heart cookie. Someone makes a butterfly with two halves and passes the idea around the table."],["烘焙店的分享装里，两半饼干都摆成了那天的蝴蝶。","The bakery’s sharing boxes now hold the butterfly made from your two halves."]]
]},
# 10 春假野餐
{"years":[
 ["野餐垫被风掀起一角。石滩上躺着一只风筝，线轴还在慢慢地转。","A blanket corner lifts in the wind. A kite lies on the stones, its spool still turning."],
 ["湖水退了一小截，露出好多带白线的石头。一根断掉的风筝线正好接上了其中一条。","The water has receded. A broken kite string lines up with a white stripe on a stone."],
 ["大家约好今天谁也不带手表。要是饿了，就看石头的影子和风筝的高度。","No watches at the picnic. Lunch is a matter of shadows on the stones and the height of the kite."],
 ["有人问大学的春假是不是也在这周。野餐垫上摊着几张日期各异的校历。","Will spring breaks still overlap? School calendars fan out over the blanket, each with different dates."],
 ["回到湖边，今天只凑得出一小块野餐垫。好在湖面的风一点也没少。","There’s only enough blanket for a small picnic this reunion. The lake has wind enough for everyone."]
],"routes":[
 [MIX,25,7,["白纹石圈","Ring of stones"],["你把石子上的白线拼成一圈。收垫子时，又把每一颗放回水边。","You join the white stripes into a ring. When the blanket is packed you put each stone back by the water."],["野餐垫上绣了一圈白线，和你当年摆的石子圈一样。","A white ring embroidered on the blanket matches the stones you laid out."],["圆石/扁石/花石","Round/Flat/Speckled"]],
 [TRAIL,35,4,["长尾风筝","Ribbon kite"],["风筝尾巴掠过水面的倒影。你把线轴递给下一个人，腾出手来鼓掌。","The kite’s tail brushes its reflection. You pass on the reel so you can clap."],["风筝线轴上刻着一句新规矩，「飞稳了就换手」。","There’s a rule on the reel now. “Pass it on when it flies steady.”"]]
]},
# 11 校园音乐节
{"years":[
 ["台前有支空麦克风。台后贴着张手写纸条，「哪怕只写了一句，也算原创」。","One free microphone. A backstage note says even one line counts as an original song."],
 ["电钢琴卡住了一个音。队友们决定把它留在伴奏里，谁能给这个长音找个去处？","One key sticks. The band wants to keep the note in the backing track. Can you find it a home?"],
 ["两个舞台只隔一面布帘。左边的和声不时跑到右边来，像在等一句回答。","Only a curtain divides the stages. Harmonies drift across from the left as if waiting for an answer."],
 ["节目单上给你们留了三分钟的空白。音响师说，刚好够唱完从校门走到车站的路。","Three minutes left blank on the bill. Just long enough, says the sound crew, to sing the walk to the bus stop."],
 ["学生把一叠空白谱纸交给校友。扩音器里传来试音的声音，还是熟悉的那句「听得见吗」。","Blank sheet music goes round the alumni. The speakers crackle with the familiar “Can you hear me?”"]
],"routes":[
 [BEAT,35,8,["未完副歌","Open chorus"],["你把放学铃写进副歌，最后一句空着。台下有人接了一句「等我系好鞋带」。","You work the last bell into the chorus. A voice fills in your missing line. “Wait while I tie my shoes.”"],["有人在你的副歌后面补上了鞋带那一句，连停顿都记得。","Someone wrote the shoelace line into your chorus, pause and all."]],
 [LIGHTS,30,1,["调音台灯","Mixer lights"],["你推起了最角落的通道。一直听不见的三角铁，终于在全场安静时响了一下。","You lift the fader in the corner. A triangle no one could hear gets one clear note in the silence."],["调音台最角落那路贴着三角形，提醒大家别再漏掉它。","A triangle marks the channel you rescued so no one misses it again."]]
]},
# 12 慈善赛
{"years":[
 ["每进一球，赞助人就给社区球场捐一盏灯的钱。场边的柠檬水也在替球场攒灯泡。","Each basket sponsors a light for the community court. The lemonade stand is saving up for bulbs too."],
 ["球场来信说想给矮篮筐换张网。小朋友在信纸上用铅笔画出了每一个网眼。","A letter asks for a net for the low hoop. A child has penciled in every single loop."],
 ["募捐箱上写着「给看台装顶棚」。纸杯还没摆好，就有人来问能不能先捐一把伞。","The box reads “Roof for the stands.” Before the cups are out someone offers to donate an umbrella."],
 ["小队员抱着掉皮的球来当志愿者。你们悄悄把筹款目标改成一车新球。","The little volunteers arrive with peeling basketballs. The new goal, kept secret from them, is a cart of new balls."],
 ["社区球场把整年的账本带回来了。最后一页留给今天，还有一车空球筐。","The community court brings its ledger. The last page is for today. A cartful of empty ball bins waits."]
],"routes":[
 [BEAT,35,0,["篮圈回声","Rim echo"],["你把球传给最矮的小队员，换来一次漂亮的回传。记分员把这回合记在两个人名下。","You feed the shortest player and get a perfect return pass. The scorer writes both names against the play."],["记分板给双人回合留了两格签名栏，像你和小队员那一回。","The scoreboard now has two spaces for names, just like your play with the little volunteer."]],
 [MIX,30,3,["柠檬杯套","Lemon sleeve"],["最后一杯装了满满的冰。买走它的教练把杯套撕开，里面是孩子们手写的收据。","The coach buys the last cup, heaped with ice. Inside the sleeve is a receipt in a child’s handwriting."],["小队员们记得你卖的那杯柠檬水，今天又来手写收据了。","The kids remember your lemonade and have come to write receipts again."],["柠檬/冰块/糖浆","Lemon/Ice/Syrup"]]
]},
# 13 毕业舞会
{"years":[
 ["新生负责传递相纸，最后一曲也可以下场。领队把一叠相纸和一双平底鞋放在你面前。","First-years pass out film and can join the last song. The lead sets down a stack of film and a pair of flats."],
 ["今年轮到你们布置合影角。白幕太窄，挤不下排练集体舞的整支队伍。","Your class runs the photo corner. The backdrop is too narrow for the whole group rehearsing the dance."],
 ["明年就轮到你们了。今年的毕业生先把相机借来，想让你们排练怎样跟镜头说再见。","Your turn next year. The seniors lend you the camera to practice saying goodbye to the lens."],
 ["相纸只够再拍一张，唱片还剩一面。散场之前，朋友们把舞池中央空了出来。","One exposure, one side of a record. Your friends clear the middle of the floor before the last song."],
 ["受邀回校帮忙的校友也领到了一张舞票。票面上印着「老朋友，欢迎归队」。","Even alumni helpers get a dance ticket. “Old friends, welcome back to the fold.”"]
],"routes":[
 [LIGHTS,25,8,["半格白边","White border"],["照片慢慢显影。你让大家把名字签到白边上，写不下的接着写到了背面。","The print develops. Everyone signs the white border. The names keep going on the back."],["相册里那张照片被装进了透明袋，两面的签名都看得见。","Your print is in a clear sleeve so the signatures on both sides show."]],
 [BEAT,40,3,["围圈舞票","Circle dance"],["朋友们手拉手围成一圈。每换一次拍子就换一个领舞，连负责放唱片的人也轮到了。","Friends form a circle and change leaders with the beat. Even the person spinning records gets a turn."],["节目单把你们的围圈舞列为保留曲目，领舞栏写着「轮流来」。","Your circle dance is on the program. Under leader it simply says “take turns.”"]]
]},
# 14 毕业典礼
{"years":[
 ["你第一次发现校门有那么宽。毕业生并排站满了，两边还各摆得下一桶花。","The gate seems enormous. A whole class stands shoulder to shoulder with space for flowers on both sides."],
 ["一个毕业生把帽子交给你，腾出双手整理花束。帽檐里写着四个不同教室的门牌。","A graduate hands you a cap to free both hands for flowers. Four classroom numbers line the brim."],
 ["老师请你站到毕业生旁边试试明年的机位。隔着镜头，校门忽然变得很近。","A teacher asks you to stand in for next year’s class. Through the lens the gate looks very close."],
 ["轮到你从门里走出来了。领口别着一朵小花，校门两边全是举起来的手。","It’s your turn to walk out. A flower on your collar, a sea of raised hands on either side of the gate."],
 ["旧校门刚刷过漆。新毕业生请你帮忙认一认，门柱下哪一年刻的是你们这届。","Fresh paint on the gate. The graduates ask you to point out your class year at the foot of the post."]
],"routes":[
 [LIGHTS,25,8,["门框剪影","Gate silhouettes"],["你把校门两边都留进了照片。最角落里，门卫也摘下帽子，朝镜头挥了挥。","You fit both posts into the frame. In the far corner the guard takes off a cap to wave."],["门卫把那张挥帽的照片夹进了值班簿。","The guard tucked your photo of the waving cap into the duty book."]],
 [TRAIL,30,3,["一束满天星","Baby’s breath"],["你把最大的一束拆成好多小束。队伍最后的毕业生也拿到一枝，别在了帽穗旁。","You divide the largest bouquet into sprays. Even the last graduate gets a sprig to tuck by the tassel."],["花摊照着你分花的办法，预先扎好了一人一枝的小束。","The stall has followed your lead and tied one small spray for each graduate."]]
]},
# 15 湖边派对
{"years":[
 ["湖边铺着一长溜格子布。第一声试音刚响，有人就把野餐篮当成了鼓。","Checkered blankets line the lake. At the first sound check someone drums on a picnic basket."],
 ["湖畔的长桌少了一条腿。大家把桌布铺在草地上，躺下正好看见整片天。","The long table is missing a leg. Everyone spreads the cloth on the lawn and lies back under an open sky."],
 ["有人带来一架旧收音机，说只要调准频道，烟花和音乐就能对上拍。","Someone brings an old radio. Tune it just right and the fireworks should match the music."],
 ["校服收起来以后的第一个夏天，野餐篮里还有半包没吃完的毕业糖。","The first summer without a uniform. Half a packet of graduation sweets remains in the hamper."],
 ["好久没坐得这么齐。有人提议先把来年的这一天圈起来，再打开野餐篮。","It’s been a while since so many could make it. Someone wants to circle next year’s date before opening the hamper."]
],"routes":[
 [BEAT,45,1,["水上花火","Lake sparks"],["你数着烟花和湖面亮起的间隔。最后一朵在湖里多停了一会儿，像在等掌声。","You count between each burst and its reflection. The last one lingers on the lake as if waiting for applause."],["湖边的小孩也学你数起天上和水里两朵花之间的间隔。","The kids have taken up your game of counting between the sky and the lake."]],
 [MIX,35,3,["格子餐巾","Gingham napkin"],["你让每张垫子传来一样吃的。最后连最怕生的小孩也知道，哪一桌有草莓。","You send a dish around from each blanket. Even the shyest kid knows where the berries are."],["格子布上画好了交换点心的路线，起点还是你的草莓那桌。","Snack routes are drawn on the cloth, starting at your strawberry blanket."],["草莓/面包/芝士","Berries/Bread/Cheese"]]
]},
# 16 夏日露营
{"years":[
 ["帐篷上留了块透明的天窗。营地故事会开始前，大家都想先替天窗里的星星起名。","A clear panel tops the tent. Before story hour everyone wants to name the stars in that little window."],
 ["营地发的星图印反了。隔壁帐篷里传来笑声，说这样正好能拿去照湖面。","The star charts are printed backwards. The next tent suggests using them to read the lake."],
 ["今年故事会有条规矩，谁也不能讲结局。要给听故事的人留一片天空。","Camp rule this year. Nobody tells the ending. Leave a patch of sky for the listener."],
 ["毕业那年夏天的营地来了好多新面孔。最小的孩子想知道，从前你们怕不怕黑。","New faces at camp the summer you graduate. The littlest camper asks if you used to be afraid of the dark."],
 ["你拿到了带队人才有的旧地图。背面全是铅笔画的星星，正中间留着一片空。","You get the old leaders’ map. Pencil stars cover the back except for a space in the center."]
],"routes":[
 [TRAIL,40,7,["星座车票","Star ticket"],["你把五颗星连成一辆校车，最亮的一颗坐在靠窗的位置。","You join five stars into a school bus and give the brightest one the window seat."],["营地地图边角印上了你的校车星座，靠窗那颗特别亮。","The camp map shows your bus constellation with the window star extra bright."]],
 [BEAT,35,8,["篝火停顿","Fireside pause"],["讲到林子里那串脚步声，你停了一拍。一颗松果正好落地，全圈人都笑了。","You pause after the footsteps in the woods. A pinecone drops right on cue and the circle laughs."],["今年有人专门带了一袋松果，等讲故事的人像你一样停下来。","Someone brought a bag of pinecones in case a storyteller pauses the way you did."]]
]},
# 17 体育集训
{"years":[
 ["教练把最后一个标志桩放在树荫底下。跑到那儿的人，可以先挑一片冰西瓜。","Coach puts the final cone in the shade. First one there gets first pick of the cold watermelon."],
 ["今年两人共用一块秒表。每次交接都得先念出对方的名字。","Two runners share each stopwatch. At every handoff you have to say the other person’s name."],
 ["教练悄悄撤掉了终点线。新人们低头找线的时候，已经多跑出去了好几步。","Coach quietly removes the finish line. Looking down for it, the rookies run several extra steps."],
 ["毕业后的最后一次暑假加练。新队员抱着一摞号码布，等你教他们怎么分组。","One last summer drill after graduation. The rookies carry a stack of bibs and wait for you to sort the groups."],
 ["校友组和新生组被排在了同一条道上。教练把计时板翻过来，背面写着「互相教」。","Alumni and rookies share a lane. Coach turns over the timing board. “Teach each other.”"]
],"routes":[
 [TRAIL,35,4,["绕桩折线","Slalom line"],["你放慢半步，把脚印留在沙地上。后面的人沿着那道折线，终于没再碰倒桩。","You ease up half a step, leaving prints in the sand. The next runner follows your zigzag and clears every cone."],["教练用白粉把你的折线画在起点旁边，给第一次跑的人看。","Coach chalked your zigzag beside the start for first-timers."]],
 [BEAT,30,1,["秒表分圈","Split time"],["你给每个新人记下第一圈和最后一圈的时间。最后一名发现自己快了两秒，跑回来又看了一遍。","You log each rookie’s first and last laps. The last finisher runs back to check a two-second improvement."],["新人计时表上照着你的办法，分开记第一圈和最后一圈。","The rookie sheet now has your two columns for first and last laps."]]
]}
]

# 隔天才会读到的票背。同行者写给你的便条，或自己留下的次日手记。
const POSTCARDS=[
 [
  ["今天仔细数了数，照片里有三个人闭着眼睛。先不说我是哪一个。","Counted three people with their eyes shut in the photo. I won’t say which one I am."],
  ["今天没有人再问路了。倒是有人问，那支红笔在哪儿买的？","No one needed directions today. Someone did ask where to get a red pen like that."]
 ],[
  ["手指上还留着球皮的纹路。今天试着转了转橡皮，飞出了两张桌子。","I can still feel the seams. Tried spinning an eraser today. It flew two desks away."],
  ["海报上的猫今天有名字了。五个社团投了五票，全都选了「队长」。","The cat has a name now. Five votes from five clubs, all for Captain."]
 ],[
  ["今天敲桌子试了试那两拍。隔壁桌果然有人接。","Tapped the two beats on my desk today. Got an answer from the next one."],
  ["刚收到消息，门框上那道线的主人后来又长高了八厘米。","Just heard back. The owner of the line on the doorframe grew another eight centimeters."]
 ],[
  ["昨天那个幽灵的袖扣掉了，失物招领处居然写着「幽灵来取」。","The ghost lost a cuff button. Lost and found has actually labeled it “For the ghost.”"],
  ["把糖纸蝙蝠挂在窗户上了。太阳照进来，地板上就有一只橙色的小影子。","Hung a wrapper bat in the window. There’s a tiny orange shadow on the floor now."]
 ],[
  ["查清楚了，那只手是外婆的。她说每张照片里都要留点面粉，才闻得到香味。","It was Grandma’s hand. She says you need flour in every photo so you can smell the baking."],
  ["烤盘边上还剩一小段辫子。我留到今天才吃，还是脆的。","Found a little bit of braid on the baking tray. Saved it for today. Still crisp."]
 ],[
  ["今天走楼梯走到第三阶，两只脚自己并到了一起。","On the third stair this morning my feet came together all by themselves."],
  ["场馆开灯了，地上还有雪。原来有人忘了拆最后一片。","The lights came on and there was still snow on the floor. Someone left the last flake up."]
 ],[
  ["今天的末班车时刻表上，有人把最后一分钟圈了起来。","Someone circled the last minute on today’s bus schedule."],
  ["今天起风了，围巾中间那个小结正好能认出哪边是正面。","It’s windy today. That little knot tells me which way round the scarf goes."]
 ],[
  ["这个角度真的看得到！我在地毯上躺了一会儿，星星刚好在鼻尖上面。","It works! I lay on the rug for a bit and the star was right over my nose."],
  ["今天有人专门点了吐司中间那一块。做四角吐司得烤两轮了。","Someone ordered just the middle piece today. We’ll need two rounds of toast."]
 ],[
  ["有人在烘焙店门口摆了只更小的雪狐狸。两只的鼻子都朝着店里。","A smaller snow fox appeared outside the bakery. Both noses point toward the shop."],
  ["今天长椅旁边多了个纸牌，上面写着「下一班雪橇从这里出发」。","A sign appeared beside the bench today. “Next sled leaves from here.”"]
 ],[
  ["今天在练习本上签了个名。最后一笔，不知怎么又想起了巧克力。","Signed a notebook today. That last stroke brought the chocolate back."],
  ["店里今天收到第一张蝴蝶饼干的订单。要两只，正好四个人分。","The bakery got its first butterfly cookie order. Two butterflies for four people."]
 ],[
  ["今天看见一颗带白纹的石头。少了它，那一圈大概就合不上了。","Saw a striped stone today. I think it was the one that closed the circle."],
  ["风筝线卷好了，最后一圈夹着一小片草叶。先留着吧。","The string is wound up. A blade of grass is caught in the last turn. I’ll leave it there."]
 ],[
  ["今天系鞋带时，竟然有人把昨天的副歌哼完了。","Someone hummed the rest of yesterday’s chorus while I was tying my shoes."],
  ["今天听了录音。三角铁响过以后，还能听见敲它的人松了一口气。","Listened to the recording. Right after the triangle you can hear the player sigh with relief."]
 ],[
  ["那个小队员今天来问，助攻也可以写进记分册吗？当然可以。","The little player came by to ask if assists count in the scorebook too. Of course they do."],
  ["教练把那张收据晾干了。纸上有个浅黄色的圈，正好套住了总数。","Coach dried the receipt. A pale yellow ring fits neatly round the total."]
 ],[
  ["今天翻过合照才发现，有人把最后两个名字连成了一条小路。","Turned the photo over today. Someone joined the last two names with a little road."],
  ["放唱片的人今天送来了曲目单。最后一支舞的歌名旁边画了一个大圈。","The record keeper sent the playlist. There’s a big circle around the last song."]
 ],[
  ["门卫想要一张小一点的照片。我量过了，刚好能放进他的证件套。","The guard asked for a smaller print. I measured. It will fit right in his badge holder."],
  ["帽穗边那枝小花已经压到书里了。夹在最后一页，合上书还能看见一点白。","The sprig from the tassel is pressed on the last page of a book. A speck of white still shows."]
 ],[
  ["今天的湖面很静。看了一会儿，总觉得水底还藏着最后一朵花。","The lake is quiet today. I keep thinking the last spark is still hiding down there."],
  ["还篮子的时候，底下滚出了一颗草莓。最小的孩子说这是留给蚂蚁的。","A berry rolled out when I returned the basket. The littlest kid said it was for the ants."]
 ],[
  ["今天补画了一个车站。想了半天，还是把它放在最亮那颗星旁边。","I added a bus stop today. After some thought I put it beside the brightest star."],
  ["收帐篷时才发现，昨天那颗松果落进了一只鞋里。难怪声音那么闷。","Found the pinecone in a shoe while packing up. No wonder it made such a soft thud."]
 ],[
  ["今天去收标志桩，有人绕着空地又跑了一遍，一步也没拐错。","Someone ran the route on the empty field as I put the cones away. Every turn was right."],
  ["快了两秒的那位今天自己带了块表来。第一件事是给别人计时。","The runner who gained two seconds brought a watch today. First thing they did was time someone else."]
 ]
]

# 票头上的 11 格小印记，与事件 ID 一一对应。只用界面画笔，不依赖字体符号或贴图。
const STAMPS=[
 [ # 校门
  ".....k.....",".....krrr..","....kkk....","..kkwwwkk..",".kkkkkkkkk.",
  "..kwwkwwk..","..kgwwwgk..","..kwwwwwk..","..kwkkkwk..","..kwktkwk..",".kkkkkkkkk."],
 [ # 篮球
  "....kkk....","..kkgggkk..",".krkgkggrk.",".kgrkkkrgk.","kggrgkgrgrk",
  "kkkkkkkkkkk","krgrgkgrgrk",".krgkkkgrk.",".krkrkrkrk.","..kkrrrkk..","....kkk...."],
 [ # 鼓
  "..k.....k..","...k...k...","....k.k....","...kkkkk...",".kkwwwwwkk.",
  "kwwgggggwwk","kkkkkkkkkkk","krgkrgrkgrk","kgrkgkgkrgk","kkrrrrrrrkk","..kkkkkkk.."],
 [ # 南瓜
  ".....kk....","....ktk....","..kkgkggk..",".kgggggggk.","kggkgggkggr",
  "kgkkkgkkkgr","kgggggggggr","krgkgggkgrk",".krgkkkgrk.","..krrgrrk..","...kkkkk..."],
 [ # 苹果派
  "....k.k....","...k.k.....","....k.k....","...kkkkk...",".kkgrgrgkk.",
  "kgrgrgrgrgk","kggrgrgrggk","kkkkkkkkkkk",".ktwwwwwtk.","..ktttttk..","...kkkkk..."],
 [ # 雪晶
  ".....t.....","..t.wtw.t..","..wtwtwtw..","...wtttw...",".wwtwtwtww.",
  "tttttwttttt",".wwtwtwtww.","...wtttw...","..wtwtwtw..","..t.wtw.t..",".....t....."],
 [ # 礼盒
  ".kk.....kk.","krgk...kgrk","krrgkkkgrrk",".kkrgggrkk.","kkkkkkkkkkk",
  "krwwkggkrwk","kkkkkkkkkkk",".ktwkggktk.",".ktwkggktk.",".kttkggktk.",".kkkkkkkkk."],
 [ # 松树
  ".....g.....","....ggg....",".....g.....","....ttt....","...tgrtt...",
  "..ttwtttt..","...ttttg...","..ttgtwrtt.",".ttwrttttt.","....kkk....","....krk...."],
 [ # 狐狸
  "k.........k","krk.....krk","kgrkkkkkrgk","kgggggggggk","krgggggggrk",
  "kwgkgggkgwk",".kwwgggwwk.","..kwwgwwk..","...kwkwk...","....kwk....",".....k....."],
 [ # 饼干
  "...........",".kkk...kkk.","kgggkkkgggk","kgwgggggrgk","kggrggggggk",
  ".kgggggrgk.",".krgggrggk.","..kggrrgk..","...kgrgk...","....krk....",".....k....."],
 [ # 风筝
  "....k......","...kgk.....","..kggwk....",".kgggwwk...","krrrrtttk..",
  ".krrrttk...","..krrtk....","...krk...g.","....k...kg.","....gk.k...","......k...."],
 [ # 双音
  "...........","......kkkk.","...kkktttk.","..ktttkkkk.","..kkkk..kk.",
  "..kk....kk.","..kk....kk.","..kk..kgrk.","kgrk..krrk.","krrk...kk..",".kk........"],
 [ # 柠檬水
  ".......rrr.","......r....","..kk..r....",".kggk.r....","kkkkkkkkkk.",
  ".kwgwwrwk..",".kwwggrwk..",".kggwgggk..","..kggggk...","..kwgggk...","..kkkkkk..."],
 [ # 拍立得
  ".kkkkkkkkk.",".kwwwwwwwk.",".kwttggtwk.",".kwttggtwk.",".kwtttttwk.",
  ".kwrktkrwk.",".kwrkrkrwk.",".kwwwwwwwk.",".kwwwwwwwk.",".kwrrrrrwk.",".kkkkkkkkk."],
 [ # 学士帽
  "...........",".....k.....","...kktkk...",".kktttttkk.","kkkkkkkkkkk",
  ".gkkttttkk.",".g.kkkkk...",".g.ktttk...",".g.kkkkk...","rrr........","..........."],
 [ # 花火
  ".....r.....",".g...r...g.","..t..g..t..","...r...r...","....g.g....",
  "rrg..w..grr","....g.g....","...r...r...","..t..g..t..",".g...r...g.",".....r....."],
 [ # 帐篷
  ".........g.","...k.k..ggg","....k....g.","...krk.....","...kgkk....",
  "..kggktk...","..kggkttk..",".kgkggkttk.",".kgkkgkttk.","kgkkkkgkttk","kkkkkkkkkkk"],
 [ # 秒表
  "....kkk....",".....k..kk.","...kkkkkk..","..kwwwwwk..",".kwwrwwwwk.",
  ".kwwrwwwwk.",".kwgwrrgwk.",".kwwwwwwwk.","..kwwwwwk..","...kkkkk...","..........."]
]
