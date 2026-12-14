extends RefCounted

# Each notebook page has a title, a question and two [choice, scene, later reply] paths.
# Saves keep only page numbers and choices so every page can be reread in either language.
const PAGES=[
 [
  [["九号的旧哨子","Number nine’s whistle"],
   ["旧馆要开周末班。他们问我能不能带孩子。光站在门外，我手心就出汗。","The old gym needs a Saturday coach. My hands were sweating just standing outside."],
   [["陪他试吹开场哨","Rehearse the tip-off"],["爸爸吹得太轻。妹妹从楼上探头，吹了一声比他响的口哨。第二次，窗框都震了。","Dad barely makes a sound. Your sister whistles back from upstairs. His second try rattles the window."],["第一堂课我吹了两声。小个子们都学你妹妹，吹回来。","I blew twice at my first practice. The little ones whistled back just like your sister."]],
   [["先去帮忙修球网","Start with the nets"],["你托着线团，爸爸一格一格穿。最后一结教给了站在门边、一直没敢进来的孩子。","You hold the twine. Dad leaves the last knot for a kid hovering in the doorway."],["那孩子现在管球网。我也没闲着，他说总得有人教他投吧。","That kid’s in charge of the nets now. He hired me to teach him to shoot."]]],
  [["不肯上场的队长","The reluctant captain"],
   ["小队长一到比赛就说鞋里有石头。我摸过，什么也没有。","Our captain finds a pebble in her shoe before every game. I checked. Nothing."],
   [["让她画第一球","Let her draw the play"],["爸爸递过去一支蜡笔。她在纸上画了六个人，多出来的那个站在场边，是爸爸。","Dad passes her a crayon. She draws six players. The extra one on the sideline is Dad."],["她每次都给我画个位置，叮嘱我别乱跑。","She draws a spot for me every game. Says I’ve got to stay put."]],
   [["陪她系鞋带","Sit and tie laces"],["爸爸把自己的鞋带也解了。两个人背靠着墙，听完一整节球鞋摩擦地板的声音。","Dad undoes his own laces. For a whole quarter they lean against the wall and listen to sneakers squeak."],["她昨天自己跑上场了。我那只鞋还没系好呢。","Yesterday she ran on before I could finish tying my shoe."]]],
  [["关灯之前","Before lights out"],
   ["老馆只够付三晚的电费。要是周三熄灯，夜班家长就赶不上看球了。","We can afford three evenings of lights. Lose Wednesdays and the late shift misses every game."],
   [["录一场带解说的球","Record commentary"],["爸爸在厨房补录球员名字。念错一个，你就用勺子敲一下杯子。","Dad records the roster in the kitchen. You tap a glass with a spoon every time he trips over a name."],["夜班休息室里都在听。有人来信问，那个叮叮响的裁判是谁。","They play it in the break room. Someone wrote to ask about the referee who goes ‘ding’."]],
   [["改成周日早餐赛","Try a breakfast game"],["爸爸擦掉黑板上的七点，又写了个七点。旁边添了一个冒热气的杯子。","Dad rubs out the seven, writes it again and adds a steaming mug beside it."],["天刚亮，第一排就坐满了，还有人穿着工服。","The front row fills up at sunrise. Some still have their work shirts on."]]],
  [["空着的那把椅子","The empty chair"],
   ["你毕业那周，小队也有决赛。我不想让谁一直往门口看。","The kids’ final is the week you graduate. I don’t want anyone staring at a door."],
   [["请小队带着奖状来","Invite the whole team"],["爸爸给每个小队员发了一张路线图。终点是一把椅子，背后画着你的脸。","Dad hands out maps. At the finish is a chair with your face on the back."],["他们排练过给你鼓掌。馆长说楼上的钟都走快了。","They rehearsed your applause. The caretaker says the upstairs clock sped up."]],
   [["让队长试着当教练","Give the captain a turn"],["他把战术板递过去。小队长第一道指令是，教练现在回家熨衬衫。","He hands over the clipboard. Her first order is for coach to go home and iron his shirt."],["她说下一次我可以当助教。试用期三个月。","She offered me an assistant job next season. Three months’ probation."]]],
  [["周日的钥匙","Sunday keys"],
   ["老馆给了我两把钥匙。你毕业了，第二把该交给谁？","I’ve got two gym keys now. You’ve graduated. Who gets the spare?"],
   [["挂在家门口","Hang it by our door"],["你们拧上一枚矮挂钩。钥匙牌上写着周日，背面写着随时。","You put in a low hook. The tag says Sunday on one side and Any time on the other."],["这周日我开门，下周你来？老规矩，最后到的带早餐。","I’ll open up this Sunday. Your turn next week? Last one in brings breakfast."]],
   [["交给当年的小队长","Give it to the captain"],["爸爸把手摊开。她先接了钥匙，又把自己的哨子塞进他手里。","Dad opens his hand. She takes the key and leaves her whistle in its place."],["今天她教我坐替补席。坐你旁边，好像不难。","She taught me how to sit on the bench today. Easy enough next to you."]]]
 ],
 [
  [["狐狸招牌下","Under the fox sign"],
   ["第一炉面包出炉时，街上只有一辆早班车。你说我该把门打开吗？","The first loaf is out before anyone’s up except the early bus driver. Should I open the door?"],
   [["给司机留一扇小窗","Make a pickup window"],["妈妈把旧窗台擦得发亮。第一只纸袋递出去，换回来两声短短的喇叭。","Mom polishes the sill. The first paper bag goes out. Two quick honks come back."],["早班车每天按两下喇叭。我闭着眼都能把纸袋递出去。","Two honks every morning. I could hand that bag out with my eyes closed."]],
   [["开门前一起吃早饭","Have breakfast first"],["妈妈把牌子翻到休息那面。你们坐在台阶上，用手掰开还烫的面包。","Mom turns the sign to Closed. You sit on the steps tearing apart a loaf too hot to hold."],["每天第一只面包我都先掰一半。有时你不在，我就慢慢吃两份。","I still split the first loaf. When you’re out I take my time eating both halves."]]],
  [["写错的价签","A funny price tag"],
   ["新来的店员把昨天的面包写成了『明天的面包』，急得要哭。","Our new helper labeled yesterday’s bread ‘tomorrow’s bread’. She’s close to tears."],
   [["做成明早的布丁","Plan a bread pudding"],["你切面包丁，她打蛋。妈妈画了张明早才生效的布丁券。","You cut cubes, she whisks eggs. Mom draws a pudding coupon good from tomorrow."],["现在一到周五，客人就来问明天的布丁还剩几份。","Every Friday they ask how many of tomorrow’s puddings are left."]],
   [["请她写张新卡片","Ask for a new card"],["新卡片上写着『带我回家，明天烤脆』。妈妈给每条面包都配了一个表情。","‘Take me home. Toast me tomorrow.’ Mom gives every loaf a different face."],["你还记得那张卡吗？现在连不识字的孩子都能点一条困面包。","Remember that card? Even the toddlers can order a sleepy loaf now."]]],
  [["没有分量的配方","No measurements"],
   ["外婆的笔记上只有一句『揉到像耳垂那样软』。我想教店员，怎么写才好？","Grandma only wrote ‘knead until soft as an earlobe’. How do I teach that to the staff?"],
   [["称出每一步的分量","Weigh each step"],["妈妈报数，你记录。最后一栏，她写了『下雨天少倒一小口水』。","Mom calls out weights. In the margin she adds ‘a sip less water on rainy days’."],["他们把你那张表贴在秤上，还加了一栏，今天下雨了吗？","They pinned your chart above the scale and added a box for rain."]],
   [["带大家摸一次面团","Teach it by touch"],["四双手依次按下去。最后一双最小，妹妹坚持自己也算半个学徒。","Four pairs of hands press down in turn. The smallest pair insists she’s half an apprentice."],["新学徒听到耳垂都会笑。可一个也没揉过头。","The apprentices all laugh at the earlobe bit. Nobody overworks the dough."]]],
  [["第三十份订单","Order thirty"],
   ["毕业季的单子排到了半夜。我答应过，这次要和你们一起吃晚饭。","Graduation orders could keep me till midnight. I promised I’d be home for dinner."],
   [["一起写限量告示","Post a daily limit"],["妈妈把最后一格涂成一张餐桌。有人问那一份卖给谁，她说已经订了。","Mom draws a table in the last slot. A customer asks who bought that one. ‘Already reserved.’"],["我现在给自己也留一格。今天那格写着散步。","I keep a slot for myself now. Today it says Walk."]],
   [["把店交给徒弟一晚","Let the apprentice close"],["妈妈在街角停了三次。第三次，橱窗里的学徒朝她做了个快走的手势。","Mom stops three times on the corner. The third time the apprentice waves her away through the window."],["昨晚连店钥匙都没进我的口袋。我睡了八个小时。","The shop keys stayed out of my pocket last night. I slept eight hours."]]],
  [["周日歇业","Closed Sundays"],
   ["我把每周日都空出来了。毕业以后，你想在哪儿见我？","I’ve taken Sundays off. Now school’s out for good, where should we meet?"],
   [["在空店里学新菜","Cook in the quiet shop"],["你们把狐狸招牌翻面，第一次在店里煮了两碗面。","You turn the fox sign around and cook two bowls of noodles in the bakery for the first time."],["周日带两双筷子来。我买了一本没写过面包的食谱。","Bring chopsticks on Sunday. I got a cookbook without a single loaf in it."]],
   [["轮流挑一条散步的街","Take turns picking a street"],["第一条路是妈妈选的。走到尽头是一家她开店以来没进去过的花店。","Mom picks first. At the end is a florist she hasn’t stepped into since opening the bakery."],["下条街你挑。上次花店那束薄荷，我养活了。","Your pick next time. That mint from the florist took root."]]]
 ],
 [
  [["最矮的计分员","Little scorekeeper"],
   ["体育课他们让我记分。我也想上场，可我还碰不到篮网。","They let me keep score in PE. I want to play too, but I can’t even touch the net."],
   [["用洗衣篮当篮筐","Use the laundry basket"],["她抱着袜子投进第一球，又把篮子往远处推了半块地砖。","She lands her first pair of socks and nudges the basket another half tile away."],["我现在能隔着三块砖投进去了。袜子都配好了对！","I can score from three tiles away now. All the socks are paired too!"]],
   [["画一张传球路线图","Draw a passing map"],["你在纸上画五颗圆点。她把线连成星星，说每一颗都得摸到球。","You draw five dots. She joins them into a star so everybody touches the ball."],["我们试了星星战术。最后连平常躲在边上的人都接到球了！","We tried the star play. Even the kid hiding on the sideline got a pass!"]]],
  [["换牙的照片","A gap-toothed photo"],
   ["队里要拍照。我笑的时候缺一颗牙，看着像少了一分。","Team photo tomorrow. When I smile there’s a gap. Like I’m a point short."],
   [["给缺口起个名字","Name the gap"],["她把那颗牙叫暂停。拍照前她大喊暂停，整队都跟着笑了。","She names it Timeout. She yells it before the photo and the whole team laughs."],["教练把照片贴在门上了。谁不高兴就去叫个暂停。","Coach put our photo on the door. If you’re gloomy you go call Timeout."]],
   [["让她也拍一张","Give her a turn behind the lens"],["她蹲在地上拍了一排球鞋。她说一看鞋带就知道谁是谁。","She crouches to photograph sneakers. She can tell everyone apart by their laces."],["我做了一张鞋带名册。新来的队员自己选了亮黄色。","I made a shoelace roster. The new kid picked bright yellow."]]],
  [["借来的十分钟","Ten borrowed minutes"],
   ["大孩子让给我们十分钟半场。全队七个人，怎么分才公平？","The big kids gave us half a court for ten minutes. There are seven of us. What’s fair?"],
   [["每次进球就换人","Rotate after a basket"],["妹妹试着排轮次，排到自己时划掉了名字。你帮她重新写回去。","She draws up the rotation and crosses herself out. You write her back in."],["今天轮到我时，所有人都喊我的名字。没白把我写回去。","Everyone called my name when my turn came. Good thing you wrote me back in."]],
   [["七个人共用一个球","Share one ball"],["她把规则改成七人接力。传到第六次，原本在旁边计时的人也跑起来了。","She makes it a seven-person relay. By pass six even the timekeeper is running."],["后来大孩子也想玩。现在是十三人接力！","The big kids wanted in. Now it’s a thirteen-person relay!"]]],
  [["最后一排的座位","Back row seats"],
   ["你下学期就不来学校了。我比赛那天，能不能把第一排留空？","You won’t be at school next term. Could we leave the front row empty at my game?"],
   [["约好坐在最后一排","Take the back row"],["她把手搭在眉毛上眯着眼试了试。『坐远一点，我就敢自己拿主意。』","She squints under her hand. ‘If you sit way back I might make my own calls.’"],["一着急我就找最后一排，想起你说的，先看场上。","When I panic I look for the back row. Then I remember to look at the court first."]],
   [["赛后再碰头","Meet after the buzzer"],["她撕下一截方格纸，写了两个时间。赢球和输球，碰头时间一模一样。","She writes two times on graph paper. Win or lose, you’ll meet at exactly the same time."],["我把那张约定贴在柜门里了。输的时候特别管用。","I taped our plan inside my locker. It helps most when we lose."]]],
  [["这回换我教","My turn to teach"],
   ["你毕业了，我也带上新人了。有个孩子只肯记分。是不是很眼熟？","You graduated and now I’m mentoring rookies. One kid only wants to keep score. Sound familiar?"],
   [["把旧招数交给她","Pass down our old trick"],["她在练习单顶上写好你的名字，又在旁边端端正正签了自己的。","She writes your name at the top of the practice sheet and signs her own beside it."],["新人也带了个朋友来。你那套办法，够教好几届了。","The rookie brought a friend. We can use that trick for years."]],
   [["让新人设计训练","Let the rookie plan practice"],["她把笔递出去。新人的第一条规则，是大孩子也得轮流去记分。","She hands over her pencil. First rule from the rookie is that the big kids keep score too."],["我今天当了一节计分员。和小时候不一样，这次我自己选的。","I kept score for a quarter. This time I got to choose."]]]
 ]
]

# The first choice in each story changes what comes back on graduation day.
const RETURNS=[
 [["爸爸用试吹那晚的哨绳串起钥匙。妹妹在楼上吹了一声，还是比他响。","Dad threads the keys onto that first whistle cord. A whistle from upstairs is still louder."],["钥匙圈上多了个网结。那年在门边看你们修球网的孩子，已经比门框上的刻度高了。","There’s a net knot on the keyring. The kid who watched you mend that net is taller than the last mark on the door."]],
 [["窗外响了两声喇叭。早班司机送来一张周日线路图，背面写着『轮到我带早饭』。","Two honks outside. The early driver brings a Sunday route map. ‘My turn to bring breakfast.’"],["妈妈掰开第一只面包，像你们第一次坐在台阶上那样，把还冒热气的半只递给你。","Mom breaks the first loaf and hands you the steaming half, just like that morning on the steps."]],
 [["妹妹带走了那个洗衣篮，篮底还粘着你们当初量距离用的方格胶带。","Sis takes the laundry basket. The tape you used to mark out the tiles is still stuck underneath."],["旧战术图展开时，五颗星星之间又多了一条线，连到了画外的计分台。","She unfolds the star play. One new line reaches past the edge of the court to the scorer’s table."]]
]

# The first ending keeps something in the kitchen. The other leaves time to rest.
const MONTHS=[
 [2,["窗上的冰花","Frost on the glass"],["妹妹在玻璃上哈了一口气。早饭前，窗上的小镇还缺什么？","Your sister fogs up the window. What’s missing from the town on the glass?"],
  [["用牛奶瓶盖印车轮","Stamp bottle-cap wheels"],["校车开到一半，太阳就把路晒没了！","The school bus got halfway before the sun melted the road!"]],
  [["用手指画回家的路","Trace our street"],["雾散了以后，斜着看还能找到咱家。","Tilt your head. You can still see our house through the clear glass."]]],
 [1,["心形饼干的边角","Cookie cuttings"],["压完一盘心形，妈妈把剩下的面团推给你。","Mom slides you the scraps after cutting a tray of hearts."],
  [["烤成小小的逗号","Bake tiny commas"],["把逗号放在两颗心中间，像有人说话前深吸了一口气。","A comma between two hearts looks like a breath before someone speaks."]],
  [["捏出全家人的脸","Sculpt four faces"],["爸爸没舍得吃掉自己的鼻子。","Dad couldn’t bear to eat his own nose."]]],
 [0,["春训的第一滴雨","First rain of practice"],["爸爸摊开旧馆的屋顶图。去年漏水的地方，今年得做个记号。","Dad unfolds the gym roof plan. Last spring’s leaks need marking."],
  [["用苹果核当路标","Mark with apple cores"],["妹妹说图上看着像果园。下回带她去看看修好的屋顶。","Your sister says it looks like an orchard. I’ll show her the new roof."]],
  [["把接水桶排成鼓阵","Make a bucket drum kit"],["最想念的是底线那只铁桶，下雨就敲两拍。","I’ll miss that tin bucket on the baseline. Two beats every shower."]]],
 [1,["狐狸的雨衣","A raincoat for the fox"],["妈妈把店招带回来了。新漆要干一夜，狐狸尾巴还是空白的。","Mom brings the shop sign home. The paint needs a night to dry. The tail’s still blank."],
  [["点上奶白的斑点","Dab cream spots"],["客人以为我们换了一条长着奶泡的尾巴。","They think our fox has milk foam on its tail."]],
  [["画一圈彩虹","Paint a rainbow"],["太阳出来以后，隔壁橱窗里还有半截彩虹。","When the sun comes out the shop next door gets half a rainbow."]]],
 [2,["义卖的小金库","Bake sale tin"],["妹妹把去年的零钱倒在桌上。够做一块新的义卖招牌。","Your sister empties last year’s change onto the table. Enough for a new fundraiser sign."],
  [["把招牌做成曲奇","Make a cookie sign"],["第一个客人问我，招牌卖不卖？","Our first customer wanted to buy the sign!"]],
  [["留一面给大家签名","Leave room for signatures"],["有人在背后写，明年我也来帮忙。","Someone wrote ‘I’ll help next year’ on the back."]]],
 [0,["毕业照之外","Outside the frame"],["爸爸在翻校门口的合照。照片里谁都在，只有拍照的人没出现。","Dad looks through graduation photos. Everybody’s there except the person holding the camera."],
  [["拍玻璃里的倒影","Catch the reflection"],["原来玻璃里连我口袋的苹果都看得见。","You can even see the apple in my pocket in the reflection."]],
  [["把相机放在长凳上","Set a timer on the bench"],["跑进画面那几步，比整场球还累。","Running into that picture wore me out more than a game."]]],
 [1,["停电的十分钟","Ten minutes without power"],["电扇停了。妈妈推开纱窗，楼下也传来开窗声。","The fan stops. Mom slides up the screen. Another window opens down the street."],
  [["分掉快化的奶冰","Share the milk pops"],["整条街一起吃完了。还剩一瓶牛奶，明天再冻。","The whole street helped finish them. One bottle left for tomorrow."]],
  [["坐在窗边听蝉","Listen for cicadas"],["灯亮起来那一刻，大家都轻轻叹了口气。","Everybody sighed a little when the lights came back."]]],
 [2,["旧书包的夹层","Inside an old schoolbag"],["妹妹翻出一张暑假愿望单。最后一行被橡皮擦破了。","Your sister finds a summer wish list. An eraser wore through the last line."],
  [["补上一次夜宵","Add a midnight snack"],["我把曲奇藏进夹层了。这次别告诉爸爸。","I hid the cookies in the lining. Don’t tell Dad this time."]],
  [["让那一行空着","Keep a blank line"],["空着的那天，我躺在地上看了一小时云。","On my blank day I watched clouds from the floor for an hour."]]],
 [1,["新学年的纸袋","First lunch bag"],["妈妈在纸袋上画了个迷路的箭头。明天轮到谁收到午饭？","Mom draws a wandering arrow on a lunch bag. Who gets lunch tomorrow?"],
  [["给妹妹多装个苹果","Pack Sis an extra apple"],["她把果核拿回来，问我能不能种出一棵午饭树。","She brought back the core and asked if it would grow a lunch tree."]],
  [["给妈妈写张午休券","Write Mom a lunch break pass"],["我真用了那张券。就在店门口晒了会儿太阳。","I took that break. Sat in the sun on the shop step."]]],
 [0,["会响的南瓜","A noisy pumpkin"],["爸爸抱着空南瓜。门铃坏了，万圣节来讨糖的孩子怎么叫门？","Dad holds a hollow pumpkin. The doorbell’s broken. How will trick-or-treaters get in?"],
  [["用瓶盖做摇铃","Rattle bottle caps"],["有人摇完又排了一次队，光为听那个声音。","One kid lined up twice just to hear it rattle again."]],
  [["教他们吹口哨","Teach a whistle"],["我还没开门，楼上就有人吹回去了。","Someone upstairs whistled back before I got to the door."]]],
 [2,["给空椅子的谢意","Thanks to an empty chair"],["妹妹要给餐桌边的空椅子也写张感谢卡。","Your sister wants to write a thank-you to the empty chair at the table."],
  [["谢谢它替我们留座","Thank it for saving a seat"],["椅子回信啦！信封里有一块曲奇，字有点像妈妈。","It wrote back! A cookie in the envelope and handwriting a lot like Mom’s."]],
  [["谢谢它听完了秘密","Thank it for listening"],["我只说给椅子听。你别去挠它痒痒。","I only told the chair. Don’t you dare tickle it."]]],
 [0,["圣诞袜里的一张纸","A note in a stocking"],["爸爸抽出一张全家都能兑现的愿望券。今年许个什么愿？","Dad draws a wish slip from a stocking. It has to be something the whole family can do."],
  [["谁先醒谁煮热牛奶","First one up warms the milk"],["四个人都在装睡。最后还是你妹妹没忍住笑。","All four of us pretended to be asleep. Your sister cracked first."]],
  [["一起挤在沙发上守夜","Stay up on the couch"],["我数到第三颗灯就睡着了。醒来时身上有三条毯子。","I got to the third light. Woke up under three blankets."]]]
]
const STOCK=[12,13,5,12,13,5,12,13,5,12,13,12]
const BIRTHDAYS=[[10,18],[4,12],[8,3]]
const THANKS=[
 [["生日曲奇我掰成了四份。中间那块巧克力算你的。","I split the birthday cookie four ways. You get the chocolate center."],["那条腕带正好盖住旧表的印子。今天我试着不看时间。","Your wristband covers my watch mark. Today I’m trying not to check the time."],["本子第一页我记了个比分。咱俩在客厅用纸团打的那场。","First page of your notebook has our score from that paper-ball game in here."],["小徽章别在教练包里面。每次拿哨子都能摸到。","I pinned it inside my coaching bag. I feel it whenever I reach for my whistle."],["生日卡上的九写反了。我照着它练了一遍左手签名。","The nine on your card is backwards. I practiced signing left-handed to match."]],
 [["这块曲奇不用我洗烤盘。好像特别香。","A cookie with no tray for me to wash. Tastes especially good."],["腕带挡住了往袖子里钻的面粉。你怎么知道我需要它？","The wristband keeps flour out of my sleeve. How did you know?"],["你的手账本里，我先写了十件想在休息日做的事。","I filled your notebook with ten plans for my days off."],["那枚徽章别在围裙上。店里的孩子说狐狸也想要。","I wear your pin on my apron. The kids say the fox wants one too."],["你画的生日卡放进了食谱。翻到这一页就得休息一天。","Your card’s tucked in my cookbook. Every time I find it I take a day off."]],
 [["我的生日曲奇是圆的。你看，我咬成了一个半月！","My birthday cookie was round. Look, now it’s a half moon!"],["这条腕带现在有点松。等它刚刚好时，你得再来跟我比。","Your wristband’s a bit big. When it fits we’re having a rematch."],["我在你送的本子里画了第一套战术。别偷看！","I drew my first play in your notebook. No peeking!"],["我把徽章别在书包带上了。这样跑起来会闪一下。","Your pin’s on my backpack strap. It flashes when I run."],["我把你的卡片折成了一张季票。每场比赛都算数。","I folded your birthday card into a season ticket. It’s good for every game."]]
]
