extends RefCounted

# Each scene is anchored to a month/day of the school year, not to a visit counter.
# [month, day, minutes, title, question, [choice, consequence] ...]
const PAGES=[
 [9,7,15,["第一张课表","A pocket timetable"],
  ["蓝柜上有两道旧胶带印，正好够贴一张课表。给不认路的自己留个记号吧。","Two tape marks on the blue locker are just far enough apart for a timetable. Leave yourself a wayfinder."],
  [["在教室旁画窗户","Sketch the windows"],["你按窗外的景色认教室。实验室看得见湖，音乐教室只能看见一棵树的树梢。","You learn the rooms by their views. The lab looks out over the lake. Music gets the top of a single tree."]],
  [["标出每一声铃","Mark the bells"],["你在午休那格画了一只空碗。后来，隔壁柜子上也多了一只。","You draw an empty bowl in the lunch slot. The next locker soon sports one too."]]],
 [1,4,15,["写给四年后的信","Dear older me"],
  ["新年第一封信只能写一个愿望。写给未来的自己，可以改主意。","One wish on the first letter of the new year. Your older self is allowed to change their mind."],
  [["去大学问个究竟","Follow a question to college"],["你在信封上留了个问号。第一个问题是，湖面为什么会一夜之间变白？","A question mark goes on the envelope. How does the lake turn white overnight?"]],
  [["在社区球队做点事","Find a place with the team"],["你把看台也画进球场。或许有一天，你会坐在话筒后面，叫出每个人的名字。","You draw the stands too. One day you might be the voice behind a microphone calling every name."]],
  [["在镇里开一扇门","Open a door in town"],["信纸背面是个店面，门口的长凳足够坐下两个刚搬来的孩子。","On the back is a storefront with a bench big enough for two kids new to town."]]],
 [4,12,25,["春季校刊的空格","One blank column"],
  ["印厂快关门了，头版还差一小格。你想让谁在明天的早班车上看见自己？","The printer closes soon. Who should see themselves on tomorrow’s front page?"],
  [["留下实验的错题","Print the failed experiment"],["你把涂改的地方也印了出来。第二天，讲台上压着三张不同的解法。","Even the cross-outs make it into print. Three other solutions appear on the teacher’s desk."]],
  [["记下最后一排的掌声","Count the back row’s applause"],["整篇报道没有写比分。把校刊贴上布告栏的人在旁边画了两只拍红的手。","There isn’t a score in your story. Whoever pins it up adds a pair of hands clapped red."]],
  [["画出夜班车的灯","Draw the late bus"],["司机把那张小画夹进了遮阳板。等车的孩子一眼就认出了自己的帽子。","The driver tucks the picture into the visor. A kid at the stop recognizes their hat."]]],
 [9,7,20,["带路人的折页","A guide for new arrivals"],
  ["去年的课表还在柜门里。今年你得替新生想一条不容易走丢的路线。","Last year’s timetable is still inside the door. This time the new students need a route they can follow."],
  [["画一条雨天路线","Trace a rainy-day route"],["你标出能躲雨的门廊。第一次下雨，门廊下面多了一桶可以借走的旧伞。","You mark every covered porch. At the first rain a bucket of loaner umbrellas appears."]],
  [["画一条慢慢走的路","Trace the slow route"],["你给每条长凳编了号。有个孩子每天都在三号凳上把早饭吃完。","You number the benches. Someone finishes breakfast on bench three every morning."]]],
 [1,8,35,["十二枚筹码","Twelve tokens"],
  ["班里只有十二枚筹码办冬天的阅读角。先布置好，再决定把最后的空位留给谁。","Twelve tokens for the winter reading room. Once it’s furnished, who gets the last spot?"],
  [["留一张安静的桌子","Save a quiet desk"],["桌面有一块浅浅的凹痕。有人把第一首诗沿着它写成一弯月亮。","Someone follows a dent in the desk with a first poem shaped like a crescent moon."]],
  [["留一个朗读的台阶","Make a reading step"],["第一个上台的人只念了书名。大家鼓了掌，第二天他又来念了第一行。","The first reader only manages the title. After the applause, they come back the next day with the first line."]]],
 [4,18,30,["第一件署名的作品","My first byline"],
  ["辅导老师把空文件夹交给你。找一件愿意写上自己名字的作品，哪怕它还很小。","Your adviser hands you an empty folder. Put your name on one small piece of work."],
  [["十天的水温表","A ten-day lake chart"],["你把日出前后的水温画成两条线。它们在一个阴天短暂地碰了头。","Water temperatures before and after sunrise meet on the graph for one cloudy morning."]],
  [["替补席的声音","Voices from the bench"],["你录下递水、挪椅子和拉上外套的声音。闭上眼也能知道比赛结束了。","Passing bottles, scraping chairs, jackets zipping. You can hear the game end with your eyes closed."]],
  [["一张无台阶地图","A step-free map"],["你拿推车试走了每个转角，最陡的那段换成了穿过花店的近路。","You test each turn with a cart. A shortcut through the florist replaces the steepest slope."]]],
 [9,14,40,["跟岗的下午","An afternoon on the job"],
  ["镇上的三封邀请只够选一封。想看看谁收工前最后做的那件事？","Three invitations for the same afternoon. Whose last task of the day do you want to see?"],
  [["跟实验员校准温度计","Calibrate a thermometer"],["实验员把你的名字签在记录旁边。最重要的一格写着「今天的数据不能用」。","The lab assistant signs beside your name. The most important entry reads ‘Discard today’s data’."]],
  [["跟播音员核对名单","Check the announcer’s roster"],["你们给每个姓氏注了音。等到散场，第一次听见名字被念对的队员特地折回来道谢。","You mark every pronunciation. A player comes back to say it was the first time anyone got their name right."]],
  [["给镇图书馆排送书路线","Plan a library delivery"],["最后一本书送到码头。等船的人说，他终于能在下一班船来前读完结尾了。","The last book reaches the pier in time for a passenger to finish the story before the ferry."]]],
 [1,11,20,["开放日的提问","Open house questions"],
  ["参观快结束了。有人收起宣传册，问你想在下一年学会什么。","The brochures are going back in the box. What would you like to learn next year?"],
  [["学会把错误讲清楚","Explain a mistake"],["你留下一张改过三次的图。老师在旁边写「最初那张也带来」。","You leave a diagram revised three times. The teacher asks you to bring the original as well."]],
  [["给新人一次开口的机会","Let a newcomer speak"],["你把讲稿最后一段让了出去。散场前多出了一个以前从没人问过的问题。","You give away your last paragraph. Someone asks a question nobody has asked before."]]],
 [4,20,20,["铅笔写的志愿","Pencil in a plan"],
  ["先选第一志愿，再决定要不要留一个备选。这里只用铅笔，交申请时还能改。","Pick a first choice and an optional backup. You can still change your mind when you apply."],
  [["大学","College"],["你在意向表上写了想追下去的问题，旁边留了一整页空白。","One question goes on the form. You leave a whole page for the answer."]],
  [["社区球队","Town league"],["广播室、记录台、场上，都在这张意向表的同一栏里。","The booth, the scorer’s desk and the field all share a box on the form."]],
  [["枫木镇","Maplewood"],["你沿着镇子的轮廓描了一圈。学校只占很小的一块。","You trace the edge of town. School takes up such a small part."]]],
 [9,21,35,["寄出申请","Send an application"],
  ["申请信只有一页。挑出一件事来说明，为什么是你，为什么是这里。","One page for your application. Pick an example that says why you belong here."],
  [["附上春季校刊","Enclose the spring paper"],["信封鼓起一个小角，正好是你那篇短文的位置。","The envelope bulges just where your column sits."]],
  [["附上署名作品","Enclose the portfolio piece"],["你把自己的名字重描了一遍，这次笔尖没有停。","You trace your name again. This time the pen doesn’t stop."]],
  [["附上跟岗记录","Enclose the work diary"],["你保留了第一天手忙脚乱的那一行。那也是你。","You keep the line about fumbling on your first day. That was you too."]]],
 [1,15,20,["回信到达","Letters back"],
  ["两只手都沾着拆信时蹭到的蓝墨水。先回哪一封，由你决定。毕业当天仍可自由选择。","Blue ink on both hands. Choose how to answer. Your graduation choice stays open."],
  [["回信确认","Accept the place"],["你在回执上签名。签完才发现，笔帽一直攥在另一只手里。","You sign the slip. The pen cap is still pressed into your other palm."]],
  [["去备选的地方","Take the other offer"],["你把第二封信放到最上面。排在第二次写下的地方，原来也可以最想去。","You put the second letter on top. The place you wrote down second can still come first."]],
  [["先给自己留点时间","Ask for time"],["你写清了还想弄懂的事。信封封好，心里终于安静了一点。","You write down what you still need to find out. Sealing the envelope finally settles you."]]],
 [5,18,25,["给毕业演出选一段声音","Choose a closing sound"],
  ["毕业演出还缺最后四拍。把四年里的一个日常声音带上台吧。","Four beats missing from the finale. Bring an everyday school sound onto the stage."],
  [["走廊的铃声","Hallway bells"],["你把最后一声铃拖长一拍，让赶楼梯的人也有时间进来。","You hold the last bell an extra beat for anyone still running up the stairs."]],
  [["翻书的沙沙声","Turning pages"],["你打开高一的旧课表。全班跟着你翻了一页，像一小阵风。","You unfold the first timetable. A whole class turns a page with you, like a gust of wind."]],
  [["放学的脚步","Going-home footsteps"],["脚步声从礼堂最后一排传到台口。有人走得很慢，大家等到了最后。","Footsteps travel from the back row to the stage. Someone walks slowly. Everyone waits."]]]
]

const LETTERS=[
 [["你给一个问题留出了再试的余地。秋天来实验室，把第一张草稿也带上。","You left room to try again. Bring that first draft to the lab in the fall."],["新生写作课想用你的经历作开场。我们给你留了一个座位。","The first-year writing class wants to open with your story. There’s a seat for you."]],
 [["名单里缺一个听得见场边声音的人。揭幕日，播音间的钥匙交给你。","We need someone who listens to the sidelines. On opening day the booth key is yours."],["我们需要能看见每个人的人。欢迎先来参加社区日的筹备。","We need people who notice others. Come help us plan community day."]],
 [["我们按你的线索走了一遍小镇。下次更新社区地图，请你一起来。","We followed your trail through town. Join us for the next neighborhood map."],["社区阅览室腾出一张桌子。带着你的故事来，周一开门。","The reading room has a desk for you. Bring your story when we open on Monday."]]
]
const ENDINGS=[
 [[["问号去了远方","The traveling question"],["开学第一天，你把那封愿望信放在大学实验台边。窗外的水面很陌生，那个问号还是原来的样子。","On day one your old letter sits by a college lab bench. A different lake outside, the very same question mark."]],
  [["第二张车票","The second ticket"],["换乘时你把旧志愿表折成书签。第一堂课讲的恰好是，河流怎样在中途改变方向。","You fold the old form into a bookmark on the connecting train. Your first lecture is about rivers changing course."]],
  [["没有题目的第一页","An untitled page"],["报到处问你想学什么。你借了支铅笔，翻开新本子，和旁边同样没想好的人一起去试听。","At registration you borrow a pencil and go sample a class with someone else who hasn’t decided yet."]]],
 [[["麦克风亮了","On air"],["揭幕日，红灯亮起。你先念出了替补、志愿者和守门人，才报出今天第一组比分。","The red light goes on. You name the bench, the volunteers and the gatekeeper before the opening score."]],
  [["走进另一扇门","A different entrance"],["你绕过更衣室，推开社区球队的广播间。那张改过的志愿表成了新赛季的第一张提示卡。","You pass the locker room and push open the booth. Your amended form becomes the first cue card of the season."]],
  [["空着的耳机","Spare headphones"],["社区球队还缺一个人记下每场的声音。你戴上那副空着的耳机，听见整座球场在做深呼吸。","The league needs someone to record each game. Through a spare headset you hear the whole field breathe in."]]],
 [[["门前的长凳","The bench by the door"],["社区阅览室开门了。你把长凳往门边挪了一点，恰好能让两个刚搬来的孩子坐下。","The reading room opens. You move a bench closer to the door. Just enough space for two kids new to town."]],
  [["折回来的路","The road back"],["你把去远方的计划收进抽屉。下午，你带着第一次来镇里的人，走了一条从没注意过的小路。","You file away the plan to leave. That afternoon a visitor takes you down a road you never noticed."]],
  [["先住下的春天","A season to stay"],["有人问你打算留下多久。你指指刚认领的花圃，说至少要等这一季的花开。","How long are you staying? You point to your new garden plot. At least until the first bloom."]]]
]

const KEEPSAKES=[
 [["折旧的课表","Creased timetable"],["窗边那道折痕刚好穿过周五最后一节。","A crease runs through Friday’s last class."],["隔年有人在背面画了另一张课表。","Someone draws next year’s timetable on the back."]],
 [["只剩半截的铅笔","Pencil stub"],["把手指往前挪一点，还能再写一个名字。","Move your fingers up a little and there is room for one more name."],["后来，它签下了一个新生的名字。","A first-year signs their name with it."]],
 [["旧校刊的一角","Clipping from the paper"],["这小块纸比新印出来时更黄，字却还清楚。","The paper has yellowed. You can still read every word."],["有人把空白的边角变成了连载漫画的第一格。","The blank margin becomes the first panel of a comic."]]
]
const ENCORE=[
 [["回头看一眼","Look back"],["教学楼玻璃映着你。隔着四年的光，那个抱着书包找不到班级的人也朝你看过来。","The windows reflect you. For a moment a kid hugging a schoolbag, lost on day one, looks back."]],
 [["替后面的人扶门","Hold the door"],["你扶住门，直到身后的人都走出去。最后一个人转过身来，又替你扶了一次。","You hold the door until everyone is through. The last person turns around and holds it for you."]]
]

# Venue, opening, closing, duration; 4..6 are the three pathway projects.
const HOURS=[[17,900,1050,35],[15,600,1020,40],[19,540,1080,50],[31,840,1170,60],[15,600,1080,45],[18,900,1170,45],[31,600,1080,45]]
const ALUMNI=[
 [["陪新生认路","Mentor a freshman"],["新生把课表拿反了，站在十七号柜前假装看表。","A freshman has an upside-down timetable and pretends to check the time at locker 17."],
  [["跟着铃声走一遍","Walk the bell route"],["最后一次转弯时，新生抢先了一步。","The freshman leads you around the last corner."]],
  [["用铅笔画路标","Draw directions"],["铅笔递回来时，纸上多了一条去饮水机的近路。","You get the pencil back and a shortcut to the fountain."]]],
 [["寒假的借书灯","Winter reading light"],["图书馆要为早班车上的学生备一只流动书箱。","The library needs a traveling book box for students on the early bus."],
  [["装薄薄的诗集","Pack slim poetry books"],["车开过大桥以前，第一首就能读完。","One poem fits between the stop and the bridge."]],
  [["装可以接龙的故事","Pack a relay story"],["返程时你发现，空着的最后一页已经写满了。","On the return trip the blank last page is full."]]],
 [["暑假的湖岸线","Summer shoreline"],["校友们在记录夏天的水位，孩子们在岸边等一堂户外课。","Graduates mark the waterline while children wait for a lesson by the lake."],
  [["量一量树的倒影","Measure reflections"],["一阵风把树吹短了半截。孩子们把风也写进了记录。","A gust cuts the tree in half. The children add wind to their notes."]],
  [["铺开石子地图","Make a pebble map"],["有一粒石子被悄悄移到校门口。那是集合点。","A pebble moves to the school gate. It marks the meeting point."]]],
 [["广场的长桌","Town reunion"],["聚会的长桌两头各空着一张椅子，旧同学和新邻居还不太熟。","An empty chair at each end of the table. Graduates and new neighbors don’t know one another yet."],
  [["交换第一天的故事","Swap first-day stories"],["三个人都曾经坐错同一班车。笑过以后，椅子也挪近了。","Three people took the same wrong bus. They laugh and move their chairs closer."]],
  [["合画一张街区图","Sketch the block together"],["图上那条没有名字的小巷第一次有了名字，叫「长桌」。","The nameless alley gets a name. They call it Long Table Lane."]]],
 [["大学的社区课","College field seminar"],["大学研究小组借了镇图书馆的桌子。怎么把调查结果还给街坊？","Your college group borrows a library table. How will you share the survey with residents?"],
  [["做一本折页","Fold a field guide"],["返校的车还没来，最后一份折页就被借走了。","The last guide goes before your bus back to campus arrives."]],
  [["请街坊改稿","Invite corrections"],["一条被你画错的小路改了方向，地图终于对上了脚步。","One corrected path finally brings the map in step with the town."]]],
 [["社区联赛的直播间","League broadcast booth"],["直播还差一段开场。助理把话筒推到你手边。","The broadcast needs an opening. An assistant slides you the microphone."],
  [["读志愿者名单","Read the volunteer roll"],["记分员举起两支笔，和你隔着球场打招呼。","The scorer waves two pencils across the court."]],
  [["收录开场前的十秒","Record ten seconds of hush"],["第一声哨响以前，所有人一起吸了一口气。","Just before the whistle, everyone takes the same breath."]]],
 [["小镇的新门牌","A new address in town"],["社区阅览室收到第一批捐书，门牌还没做好。","The reading room has its first donated books but no sign yet."],
  [["请孩子们写门牌","Ask children to letter it"],["最后一个字写出了木板。你找来一块更长的。","The last letter spills over the edge. You find a longer board."]],
  [["把长凳刷成蓝色","Paint the bench blue"],["新邻居说，一眼就知道这是可以坐下来的地方。","A new neighbor recognizes a place to sit down at first sight."]]]
]
const MENTOR=[
 [["新生收起课表，问你第一次举手时紧不紧张。","The freshman folds the map. Did your hand shake the first time you raised it?"],
  [["一起练习提问","Rehearse a question"],["这次伸得最高的手，在教室的最后一排。","The highest hand in class is in the very back row."]],
  [["把问题投进信箱","Use the question box"],["午休时，黑板上写出了匿名问题的三种答案。","By lunch the board has three answers to the anonymous question."]]],
 [["当年的新生已经会带路了。你来当一次迷路的人。","Your student knows the way now. It’s your turn to get lost."],
  [["请对方带你去礼堂","Ask for the auditorium"],["对方领你去了后台，还指了指你们留下的灯光表。","Your guide finds the backstage entrance and points to a lighting chart."]],
  [["问十七号柜在哪","Ask for locker 17"],["「这里呀。」门一开，新课表和旧胶带印刚刚合上。","‘Right here.’ A new timetable fits the old tape marks exactly."]]]
]
