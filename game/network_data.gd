extends RefCounted

# 仅供公开展示。此处不引用个人章节、家庭线索、私聊或手账。
# 公开简介 / 本人的动态 / 同伴的评论
const PEOPLE=[
 ["爱收集的邻居 · 老地图和纸船","Nostalgic neighbor · old maps and paper boats","把小镇地图折成船，结果最先下水的是图书馆。","Folded a town map into a boat. The library went in first.","下回折一艘让湖刚好在船底的。","Try to get the lake right under the hull next time."],
 ["好胜的篮球手 · 练远投，爱冰汽水","Competitive guard · long shots and cold soda","今天给篮圈起名叫「差一点」，好像它还挺喜欢。","Named the rim Almost. It seems to like it.","把球往左挪一指宽，明天就能改名了。","One finger to the left and we can rename it tomorrow."],
 ["热心的排球手 · 彩色鞋带","Helpful volleyball player · bright laces","左右鞋带换成不同颜色，终于不会在热身时转反了。","Two colors of laces. No more turning the wrong way at warmup.","我要抄这个办法，借我一根黄的。","Stealing this. Can I borrow a yellow one?"],
 ["细心的后卫 · 短诗和青草味","Reflective defender · short poems and cut grass","给角旗写了三行诗。起风，回头，还是原地。","Three lines for a corner flag. Wind rises. Turns around. Still here.","读到第三行才发现是首小笑话。","Got the joke on the last line."],
 ["慢热的网球手 · 动物速写","Quiet tennis player · wildlife sketches","速写挑战，画一只正在打哈欠的松鼠。刚画好嘴，它合上了。","Tried to sketch a yawning squirrel. Finished the mouth as it closed.","下次我帮你盯着另一棵树。","I’ll watch the next tree for you."],
 ["执着的篮球手 · 手绘战术图","Persistent guard · hand-drawn play maps","新战术板上有三种箭头。最粗的那条通往饮水机。","Three kinds of arrows on the new board. Thickest one leads to the water cooler.","这一条一定要保留。","That one has to stay."],
 ["直爽的前锋 · 街球和柠檬水","Outspoken forward · pickup games and lemonade","半场的底线边捡到了一个球，拍一下还会叫。原来是狗玩具。","Found a ball on the baseline. Bounced it once. Squeaky dog toy.","那真正的球员应该有四条腿。","Guess our missing player has four legs."],
 ["有条理的队长 · 清单和秒表","Organized captain · checklists and timers","我给清单加了最后一项，收起清单。试用了一天，挺好。","Added a final box to my checklist. Put the list away. Works so far.","给自己留五分钟发呆也写上吧。","Put five minutes of daydreaming on there too."],
 ["爱逗人笑 · 排球和冷笑话","Playful hitter · volleyball and terrible puns","统计一下，排球碰到天花板要不要算天花板一分？","Poll. If the ball hits the ceiling, does the ceiling get a point?","算的话今年冠军已经出来了。","If so, we have a champion already."],
 ["乐天的前锋 · 弧线球","Optimistic striker · curling shots","弧线球真的拐弯了。下一步是让它往另一个方向拐。","The ball curved! Next step is getting it to curve the other way.","先把刚才那条弧线描下来。","Trace that first curve before you forget."],
 ["果断的后卫 · 读比赛录像","Decisive defender · match footage","暂停录像的时候才发现，每个人起跳前都会做鬼脸。","Paused a match. Everyone pulls a face just before they jump.","给我留点面子，按播放。","Have mercy. Press play."],
 ["温和的橄榄球手 · 烘焙","Gentle football player · baking","面团涨到了碗外面。它好像比我更想出门。","The dough climbed out of its bowl. More eager to get outside than I am.","给它发一件小号球衣。","Give it a tiny jersey."],
 ["一丝不苟的四分卫 · 方格纸","Meticulous quarterback · graph paper","我把跑位画在方格纸上了，发现大家都在画一个巨大的问号。","Mapped our routes on graph paper. We make one giant question mark.","那我去当下面的点。","I’ll be the dot."],
 ["话少但认真 · 口令和节拍","Soft-spoken rookie · calls and rhythms","试了用拍手代替口令。好处是嗓子不累，坏处是手里不能拿球。","Tried clapping the calls. Saves my voice. Hard to hold the ball.","交给我拍，你拿球。","You hold it. I’ll clap."],
 ["体贴的网球手 · 观察风向","Considerate player · reading the wind","在拍柄上系了根短线，想知道是我手抖，还是风太大。","Tied thread to my racket to tell a breeze from a shaky hand.","能也给我的拍子系一根吗？","Can mine have one too?"],
 ["幽默的网球手 · 双打和薄荷","Wry tennis player · doubles and mint","双打最有用的技术，捡球的时候能忍住不偷笑。","Essential doubles skill. Keeping a straight face while retrieving the ball.","我得单独加练这一项。","I’ll need extra practice for that."],
 ["随性的滑板手 · 找平坦的路","Free-spirited skater · smooth pavement","新发现，一条平得可以边滑边哼完副歌的小路。","Found pavement smooth enough to hum a whole chorus while rolling.","给那段路起个歌名吧。","Name the route after the song."],
 ["安静的摄影爱好者 · 光影","Observant photographer · light and shadow","冲出来一张完全失焦的照片，所有路灯都变成了小月亮。","Developed a blurry frame. Every streetlight turned into a little moon.","这张千万别删。","Please keep that frame."],
 ["认真的学生会成员 · 现场音乐","Diligent council member · live music","把会议记录念成四拍，居然刚好能配吉他。","Read the minutes in four beats. A guitar would fit perfectly.","下次表决用和声吧。","Let’s vote in harmony."],
 ["随和的吉他手 · 采集街头声音","Easygoing guitarist · street sounds","铅笔落地、椅子挪开、汽水开盖。今天的前奏有了。","Pencil drop, chair scrape, soda fizz. Today’s intro sorted.","我报名负责汽水。","I volunteer for soda duty."],
 ["有感染力的啦啦队员 · 自编动作","Energetic cheerleader · choreography","给最后一个动作留了两拍的空位，谁站在哪儿都能接上。","Left two beats open at the end. You can join in from anywhere.","我在最后一排试了一遍，接住了。","Tried it from the back row. It works!"],
 ["爱想象的画手 · 调色和云朵","Imaginative artist · pigments and clouds","新调的颜色介于汽水瓶底和雨后的天空之间。没想好名字。","Mixed a shade between a soda bottle and the sky after rain. Needs a name.","我投「喝剩的星期天」一票。","I vote for Leftover Sunday."],
 ["风趣的游戏迷 · 双人合作","Quick-witted gamer · co-op","合作过关最难的部分，是决定谁先按开始。","Hardest part of co-op is deciding who presses start.","数到三，一起按。","Both of us on three."],
 ["好奇的校报记者 · 校对和采访","Curious reporter · interviews and proofreading","采访录到一半，旁边的鸽子回答了三个问题。","Halfway through an interview a pigeon answered three questions.","请在署名里给它留个位子。","Save a spot for it in the byline."],
 ["谨慎的同学 · 画路线图","Careful observer · route maps","画地图时多画了条路，实地走了走，居然真的有。","Drew an extra lane on a map. Walked over and found it was real.","这就是我愿意用纸地图的原因。","That’s why I still use paper maps."]
]

# 公开合作记录，独立于玩家与两人的好感。一轮中每个人都有自己的两条关系。
const DUOS=[
 [0,17,"把老地图上的地点一一拍成了照片。","Photographed the places on an old map."],
 [17,16,"第一次用滑板拍出了平稳的跟拍镜头。","Got a smooth tracking shot from a skateboard."],
 [16,9,"给轮子和足球各画了一条绕桩线。","Mapped one slalom for wheels and one for a ball."],
 [9,3,"把传球节奏编成了一首短诗。","Turned a passing pattern into a short poem."],
 [3,21,"用草尖上的露珠做了一张诗配画。","Illustrated a poem with dew on grass."],
 [21,4,"一起给动物速写配上颜色。","Colored a set of animal sketches together."],
 [4,15,"给双打队友试了一套新的换位手势。","Tried new doubles signals for switching sides."],
 [15,14,"把飞到场外的网球按风向分了组。","Sorted stray tennis balls by wind direction."],
 [14,7,"给借用的计时器逐个贴了号码。","Numbered the loaner timers together."],
 [7,2,"给热身写了一套左右脚的颜色提示。","Color-coded the feet in a warmup chart."],
 [2,8,"给练习球画了一组表情。","Put faces on a set of practice balls."],
 [8,22,"用三枚瓶盖发明了一种桌面排球。","Invented tabletop volleyball with three bottle caps."],
 [22,13,"测试了一局只能靠手势过关的双人游戏。","Tested a two-player game played in gestures."],
 [13,12,"给三种跑位配上了短口令。","Wrote short calls for three routes."],
 [12,5,"拿两本战术本换着看，找到了同一种空当。","Swapped playbooks and spotted the same opening."],
 [5,1,"把一次传切拆成了六格小漫画。","Drew a give-and-go as a six-panel comic."],
 [1,6,"轮流给对方捡球，直到两个人都连续投进五个。","Rebounded for each other until both made five in a row."],
 [6,11,"试出了适合放在场边分享的柠檬饼干。","Tested lemon cookies to share on the sidelines."],
 [11,20,"给每一盘点心编了一个加油动作。","Made up a cheer for each tray of treats."],
 [20,19,"用两把折椅给新编的舞步打拍子。","Kept time for a new routine with two folding chairs."],
 [19,18,"把开会前的铃声改编成了一段吉他前奏。","Turned the meeting bell into a guitar intro."],
 [18,23,"把公告栏上的日期核对了两遍。","Double-checked the dates on the noticeboard."],
 [23,10,"一帧一帧看完了有争议的那次出界。","Reviewed a disputed line call frame by frame."],
 [10,24,"画了一张能看清两边底线的座位图。","Mapped the seats with a clear view of both end lines."],
 [24,0,"在手绘地图上标出了沿途能坐下的地方。","Marked every resting spot on a hand-drawn map."]
]

# 发起、接话、两种提议、分别对应的稍后回信。课表中的八门课直接索引前八项。
const THREADS=[
 ["谁有开头那段的另一种读法？|我总觉得最后一个逗号是故意的。|大家分角色读|标出那次停顿|分开念才知道有两个人在说话。|停了一拍，原来是个问句。","Another way to read the opening?|That last comma feels deliberate.|Read it in parts|Mark the pause|Two voices! We heard it when we split the lines.|One beat of silence made it a question."],
 ["第三步怎么少了一个负号？|我的草稿上也不见了。|两个人换草稿|代入零验算|交换完才发现我们都漏了括号。|代入就看出那项不可能是正的。","Where did the minus go in step three?|Missing on my page too.|Swap drafts|Try zero|We traded pages. Both missed brackets.|Zero caught it. That term can’t be positive."],
 ["观察图上的叶脉要全部描出来吗？|我这里分叉太多了。|合画一张大图|按粗细分层|拼好才发现两片叶子并不一样。|最细那层终于能单独看清了。","Do we trace every leaf vein?|Mine branches everywhere.|Make a shared chart|Sort by thickness|Putting them together showed how different they are.|We can finally see the finest layer."],
 ["两张老照片里的车站真是同一个吗？|站牌的字倒是一样。|两人各查一张|核对钟楼方位|对好时间了，差了整整三十年。|从钟楼看，是车站的另一边。","Same depot in both old photos?|The signs match.|Take a photo each|Check the tower|We dated both. Thirty years apart!|The tower puts us on the opposite side."],
 ["折返跑计数老对不上。|我转身的时候总多报一趟。|两个人互相记|只数回到起点|这次两张表对上了。|只认起点那条白线就没再错过。","Our shuttle counts don’t match.|I count an extra lap at the turn.|Count for each other|Count returns only|Both sheets agree now.|The white line at the start fixed it."],
 ["静物里的白瓷杯怎么画都像纸。|窗边那只杯子有点蓝。|换个座位对照|试一层冷灰|从另一边看才发现桌布反光。|加了灰色，白边反而亮了。","My cup looks like paper.|The one by the window looks blue.|Trade seats|Try cool gray|The other seat showed the cloth reflecting.|The gray made that white edge brighter."],
 ["第二小节我总抢半拍。|是第一小节末尾少等了一下吧？|一个唱一个拍|圈出休止符|分开打拍子居然合上了。|看到圈就记得先吸口气。","I rush the second bar.|Maybe we cut the first short?|Sing and clap in pairs|Circle the rest|One voice and one pair of hands fixed it.|That circle reminds me to breathe."],
 ["等高线密的地方我不敢下笔。|我把湖面涂成山了。|拼起两页地图|先标最低点|两页接上才看见山谷的出口。|从水面往上标就清楚了。","I’m stuck on these contours.|I colored a lake like a hill.|Join the two sheets|Mark the low point|The valley exit appears across the fold.|Starting at water level made it clear."],
 # 8 四季
 ["这一片枫叶有四种颜色，夹在哪一页好？|别夹借来的书！|合做一张色卡|写上采集日期|色卡排出来像一条从夏天走来的路。|下次可以比较哪年先变红。","Four colors on one maple leaf. Where do I press it?|Not in a library book!|Make a color chart|Add the date|Our chart looks like a path out of summer.|We can compare when the red came in."],
 ["窗上起雾了，谁画了一串脚印？|我只画了开头两只。|一人添一双|描下图案|脚印绕了一圈回到了起点。|雾散了，还有一张图留下来。","Who drew tracks in the fogged window?|I only did the first pair.|Add a pair each|Trace the pattern|They made it all the way around.|The fog is gone but we have a copy."],
 ["小镇第一棵开花的树是哪棵？|我看到两处花苞了。|各看一条街|比一下照片日期|不同街上的花差了两天。|日期最早那张竟然在车站。","Which tree blooms first in town?|Buds in two places already.|Take a street each|Check photo dates|Two days between streets.|Earliest shot was at the bus stop."],
 ["长椅的阴影只够坐一个人。|再过一会儿应该会长一点。|轮班坐一会儿|在地上标个点|最后一轮居然够坐两个人了。|一支粉笔就做了个日晷。","Only one shady spot on the bench.|It should grow a little.|Take turns|Mark the shadow|Room for two by the last turn.|One piece of chalk made a sundial."],
 # 12 天气
 ["阳光把车窗投成了一排方格。|走过去像在跳格子。|约大家轮流跳|把格子数下来|最后一格被树影抢走了。|两排格子刚好能排成一副棋盘。","Sunlit windows make a row of squares.|Like hopscotch.|Take turns hopping|Count squares|A tree stole the last square.|Two rows would make a chessboard."],
 ["灰云底下的照片都像旧报纸。|白墙反倒特别好拍。|互拍一张|调亮半档|两张照片像一组连环画。|这回看得清墙上的粉笔字了。","My photos look like old newsprint under these clouds.|White walls look good though.|Trade portraits|Brighten a little|The two shots make a comic strip.|Now I can read the chalk on the wall."],
 ["门口的伞又排得一模一样。|我拿到第三把才找到自己的。|大家系不同色带|给伞架标号|不用再挨个翻看伞柄了。|这次拿到的第一把就是我的。","All the umbrellas look alike.|Third try to find mine.|Tie colored ribbons|Number the stand|We can skip checking every handle now.|Right one on my first try."],
 ["雨声太响，室内活动听不见口令了。|窗边只能看见手势。|两人一组示范|画一张指示牌|从第一组传到最后一组都没错。|坐在后面也看清了。","Heavy rain is drowning out the indoor calls.|Only gestures reach the window.|Demonstrate in pairs|Draw a cue card|The last pair got it right too.|Readable from the back!"],
 ["雾里看出去只剩半座钟楼。|钟面像挂在天上。|拼两边的照片|记下雾散的时间|另一边能看见屋顶了。|原来雾散只用了半首歌。","Half the tower is lost in fog.|A clock in the sky.|Join both views|Time the clearing|The roof shows from the other side.|Cleared in half a song."],
 ["雪把长椅盖成了一块蛋糕。|连奶油边都有了。|一起扫出空位|留张前后对比|现在能放下两只书包了。|雪竟然有一本书那么厚。","Snow turned the bench into a cake.|Icing and all.|Clear it together|Take before and after|Room for two bags now.|The snow was a book deep."],
 # 18 四年与毕业后
 ["谁还在用手指给教室编号？|我已经数到第三根手指了。|结伴认路|画走廊草图|这次没走进同一扇门两次。|第一张班级地图诞生了。","Anyone still counting rooms on their fingers?|I’m up to three.|Explore together|Sketch the hall|No more going through the same door twice.|First class map ready."],
 ["新生来问午餐在哪儿排队。|我去年也跟错过队。|找两人带路|标出队尾|我们把两条队伍分开了。|这个箭头真的有用。","New kids need the lunch line.|I joined the wrong one last year.|Pair up guides|Mark the end|We split the lines successfully.|That arrow works."],
 ["选修课介绍单太长，谁看完了？|我只读了前两页。|一人读一半|标出试听日期|两份笔记合在一起刚好一页。|日期抄齐了，这回不会错过。","Has anyone finished the electives guide?|Two pages in.|Split the reading|Mark trial dates|Two sets of notes fit one page.|Got all the dates now."],
 ["班级相册扉页留白多少？|至少够每人签个名字。|大家合写一句|排一下签名格|那一句写了整整三行。|最后一格留给接手相册的人。","How much space for the class album opening?|Room for everyone to sign.|Write a line together|Lay out the spaces|Our one line became three.|Saved a box for the next keeper."],
 ["校友留言簿又翻到我们这一届了。|我想知道老座位现在朝哪边。|合写近况|拼一张座位图|原来大家还在听同一首歌。|把靠窗的那排也补齐了。","It’s our turn in the alumni book.|I wonder which way our desks face now.|Write a group update|Rebuild the seat map|We still listen to the same song.|All the window seats are in."],
 ["节目单只剩最后一张了。|背面也印着集合点。|两人抄两面|圈出集合点|正反两份都传到群里了。|我看见那个圈，没走错地方。","One program left.|Meeting point on the back too.|Copy a side each|Circle the meeting spot|Both sides made it into the group.|The circle saved me a wrong turn."],
 ["这次复习，错题要怎么分？|别把大家的分数贴出来就好。|交换匿名例题|按题型做索引|只看解法，讨论轻松多了。|翻到那类题只用了几秒。","How do we share revision problems?|Leave the grades out, please.|Swap anonymous examples|Index by type|Much easier to discuss just the method.|Found the question in seconds."]
]

# 每个社团两套轮换练习，保留真实赛后复盘和天气延期。
const TEAMS=[
 ["篮板弹到另一侧的时候谁补？|我卡住位置就看不到球了。|轮换卡位|标出落点|底线和罚球线的人终于接上了。|原来最常落到弱侧。","Who covers the far rebound?|Boxing out blocks my view.|Rotate coverage|Mark the bounces|We linked baseline and free throw line.|Most went to the weak side."],
 ["一传和二传之间总有空当。|喊名字来不及。|搭档轮换|约一个手势|轮了一圈，谁都能接上。|一抬手就知道谁要球了。","Gap between pass and set again.|No time for names.|Rotate partners|Agree on a signal|Now everyone can connect.|Raised hand means mine."],
 ["边线球发给谁最稳？|前面都被盯住了。|两人交叉接应|试试短传|一交叉就空出了位置。|短传稳住了节奏。","Safest throw-in option?|Everyone up front is marked.|Cross runs|Try a short pass|Crossing opened a lane.|The short pass settled us."],
 ["跑到拐点就听不见四分卫。|我在后排只看到一只手。|分两组传口令|标一个折返点|最后一排也接到信号了。|那条线比喊话还清楚。","I lose the quarterback at the turn.|Only see a hand from the back.|Relay calls in pairs|Mark a turning point|The signal reached the back row.|That line beats shouting."],
 ["双打都去追中路，拍子差点碰了。|我总习惯往右迈。|搭档换边试试|划分中线责任|换边后才知道对方有多难。|这一分两边都没犹豫。","Both chased the middle in doubles.|I step right by habit.|Swap sides|Assign the middle|Now we know how it feels.|No hesitation this point."],
 ["今天练罚球，围观的人反而比投的人紧张。|先把计分板关掉？|轮流给人捡球|试统一运球次数|篮下有人等着就安心了。|拍三下再抬头，很稳。","The crowd looks more nervous than our free throw shooters.|Hide the score?|Take rebound turns|Count dribbles|A friend under the hoop helps.|Three bounces, eyes up. Steady."],
 ["新网挂好了，边线看着有点歪。|我这边的绳子紧。|一起拉直|从端线对齐|两头一起调，网就平了。|从那儿看最清楚。","New net looks crooked.|Tight on my end.|Pull together|Check from end line|Both ends even now.|Best view by far."],
 ["门将说今天的回传太轻。|草皮吃掉了不少速度。|轮流守门体验|找一块参照草皮|现在知道门将为什么着急了。|比完才知道该加多少力。","Back passes keep dying.|The turf eats speed.|Take turns in goal|Test a grass patch|Now we get the keeper’s worry.|We know how much to add."],
 ["训练背心还差一件。|箱子里只剩号码贴。|两组错开轮换|核对发放表|两组都按时练完了。|找到了，夹在两件中间。","One practice vest short.|Only number labels left.|Stagger groups|Check the list|Both groups finished on time.|Found it between two others."],
 ["训练用球滚满半场，谁有快点的收法？|我只拿得下四颗。|排队接力收球|按小格清点|接力居然比训练还热闹。|每个角落都检查过了。","Practice balls everywhere.|I can only carry four.|Make a relay|Count by section|The relay was louder than practice.|Every corner checked."],
 ["这场赢了，大家想回看哪一段？|我想看得分前那两次配合。|给搭档留掌声|拆解关键一分|片尾加上了每个人的名字。|慢放才看见那下让位。","We won! Which bit should we replay?|The two plays before the point.|Credit the partners|Study the key point|Everyone made the credits.|Slow motion caught the move aside."],
 ["这场输了。复盘从哪儿开始？|从一个差一点的回合开始吧。|先说队友做对的|找一个可改的细节|大家终于肯开口了。|下次就练那半步。","We lost. Where do we start?|A point we nearly had?|Praise a teammate|Pick one small fix|People started talking again.|We’ll practice that half step."],
 ["露天联赛天气不合适，今天先不排比赛。|还有一块白板可以用。|分组排战术|复盘上次跑位|白板上挤满了人名和箭头。|没出门也找到了一处空当。","Weather has outdoor league play on hold.|We still have a whiteboard.|Plan in pairs|Review positioning|Names and arrows cover the board.|We found an opening indoors."],
 # 13 队内训练讨论，选项和球队的两项训练属性顺序一致。
 ["下一轮抢篮板，有人想带大家练一组吗？|我把篮板两侧贴了不同颜色的胶带。|双人模拟起跳|看颜色指方向|看见搭档屈膝再起跳，终于没撞到一起。|看到颜色马上指，果然比喊出来快。","Ideas for our next rebounding drill?|I put different tape on each side of the board.|Time jumps in pairs|Point to the color|Waiting for bent knees kept us from colliding.|Pointing to a color beat shouting."],
 ["对面假扣真吊，每次都把我骗起来。|我们的起跳信号可能太早了。|搭档轮流做假动作|慢放看起跳点|这次我等手腕动了才扑出去。|定格在弯膝那一下，原来还有半拍。","I keep falling for the fake spike.|Maybe our jump cue is early.|Trade feints|Study the takeoff|I waited for the wrist before moving.|Freeze on the bent knees. Half a beat left!"],
 ["最后十分钟，两边回防速度差了不少。|我们得想个能坚持到最后的办法。|两人轮流领跑|画分段配速表|有人领一小段，脚步确实快了。|按段分配体力，最后还能加速。","One wing trails in the last ten minutes.|We need something we can finish.|Take turns setting pace|Chart the splits|Short turns in front made us quicker.|Even splits left a little in reserve."],
 ["室内练习只剩一条软垫跑道，怎么轮？|别让后排光站着等就行。|两人做力量练习|分段练起跑|等候的两个人轮流计数，一轮都没落。|每次只跑开头三步，大家都轮到了。","One padded lane indoors. How do we rotate?|Keep the back row busy too.|Pair strength drills|Practice starts|Partners counted for each other. No missed sets.|Three steps each. Everyone got a turn."],
 ["对面变线时，我们俩都会先看对方。|来定个办法？|轮流模拟变线|盯紧触球点|换了几次位置，现在能马上反应了。|把注意力留给球，反倒不慌了。","We both look across when the shot changes direction.|How do we fix that?|Trade direction changes|Watch the contact point|After swapping it’s almost automatic.|Focusing on contact calmed me down."]
]

# 每条传闻有两个可实地核对的来源。新闻只涉及公共设施和活动。
# 题目、第一站、第二站、第一条证据、第二条证据、可发布的核实结果
const LEADS=[
 [["图书馆要取消借书卡？","Library dropping cards?"],15,17,["柜台有个「旧卡回收」盒，底下压着半张通知。","A box for old cards sits on half a notice."],["校园海报下半截写着「破损换新」。","The school copy ends with “replace damaged cards.”"],["只回收破损卡，旧卡仍能借书。","Only damaged cards are being replaced. Old cards still work."]],
 [["车站的长椅要拆了？","Bus stop bench coming out?"],24,31,["椅背上贴着一张木工编号。","The bench has a carpenter’s label."],["广场的维修单上，编号旁画了两块新靠背。","The repair sheet lists two replacement slats."],["长椅会留下，只换靠背。","The bench stays. Only the back is changing."]],
 [["电影院要开无声场？","Silent cinema shows?"],26,25,["门口的新海报只画了一个打叉的音符。","The poster shows a crossed-out note."],["商业街印刷店橱窗里放着整张节目单，钢琴伴奏就在下一行。","A complete program in the print shop lists live piano."],["是默片专场，有钢琴现场伴奏。","Silent films, with a live pianist."]],
 [["篮球馆换成双层篮圈了？","Double rims in the gym?"],18,17,["器材车上放着两个叠起来的篮圈。","Two rims sit stacked on an equipment cart."],["校内器材表写着「一只备用」。","The inventory lists one spare."],["一只更换，一只备用。","One replacement and one spare."]],
 [["烘焙店要停卖面包？","Bakery dropping bread?"],30,32,["面包架上只剩一排写着号码的纸袋。","Only numbered paper bags remain on the shelf."],["餐厅柜台摆着同样的袋子，写着「午餐预订」。","Matching bags at the diner say “lunch preorder.”"],["面包提前分装给午餐客人，照常烘焙。","Bread is packed for lunch orders. Baking continues."]],
 [["公园要禁止风筝？","Kite ban in the park?"],19,12,["入口地图上，一只风筝被圈了红线。","A red circle surrounds a kite on the entrance map."],["湖边同款地图的图例写着「避开鸟巢的区域」。","The lakeside map shows a protected nesting area."],["只有鸟巢周围限制放飞。","Only the nesting area is off limits."]],
 [["球场草地要换成沙地？","Sand replacing the pitch?"],10,11,["边线有一排小沙袋，全都印着另一个球场的标志。","Sandbags on the sideline bear another field’s logo."],["器材借还表写着「固定活动标牌用」。","The loan sheet says “weights for portable signs.”"],["沙袋用来压标牌，草皮会保留。","The sand anchors signs. The grass stays."]],
 [["游戏厅的双人机要撤掉？","Co-op cabinet leaving?"],33,25,["空位下面有两道新轮印。","Fresh wheel tracks mark the empty spot."],["商业街展窗里摆着那台机器，牌子上写着「临时借展」。","The cabinet on Main Street is marked “on loan.”"],["只是周末借展，机器会回来。","A weekend loan. The cabinet will return."]],
 [["排球馆要把网降一半？","Half-height nets?"],16,18,["较低的网旁边有几只软球。","A few foam balls sit beside a low net."],["球馆共用的课表把那段时间标成儿童体验。","The shared timetable lists a kids’ session."],["低网只用在儿童体验课。","Only the kids’ session uses the low net."]],
 [["广场钟楼走慢了五分钟？","Clock tower five minutes slow?"],31,24,["钟楼和广场电子屏显示的时间一致。","The tower agrees with the square’s display."],["站牌的五分钟是候车间隔。","The five minutes on the bus sign is the wait between buses."],["钟没走慢，站牌标的是发车间隔。","The clock is right. The sign shows bus intervals."]],
 [["网球场只留给校队？","Tennis courts for teams only?"],9,19,["预约单上整列写着「校队」。右侧折进了夹板。","A folded booking sheet shows a full team column."],["公园公告栏有摊开的版本，旁边两列是自由时段。","The unfolded copy has two more columns of open hours."],["仍有两列公众场次可预约。","Two columns of public slots remain."]],
 [["湖边要建一座新舞台？","New stage at the lake?"],12,31,["岸边立着一排标了数字的木板。","Numbered planks stand by the shore."],["广场展览的拼图清单上也有这些号码。","The square’s exhibition puzzle lists those numbers."],["木板拼成湖岸全景画，并非舞台。","The planks make a lakeside panorama. No stage planned."]]
]
