extends RefCounted

# Small habits, in roster order. These are fallbacks, never claims that a
# particular interaction took place. Only the finished, unsigned text is saved.
const VOICE=[
	[["我把纸角折成了船头。","I folded the corner into the bow of a boat."],["纸背透着一条蓝线，像条河。","That blue line on the back looks like a river."]],
	[["写到第三张才没把纸揉成球。","This is the first sheet I didn’t ball up. Took three tries."],["投纸条也算投篮吧？这次进了。","Does tossing a note count as a shot? Made it."]],
	[["我想用彩笔给这张纸系个蝴蝶结。","I want to draw a bright bow around this note."],["写到一半，鞋带又开了。","My shoelace came undone halfway through this."]],
	[["操场的草刚剪过。我想了两行，划掉一行。","Cut grass. Two lines came to me. I crossed one out."],["纸上只剩半行，够写一句真话了。","Half a line left. Just enough for the truth."]],
	[["角落画了一只松鼠，橡皮擦不干净。","I couldn’t quite erase the squirrel in the corner."],["要是字太轻，把纸斜过来对着光。","If this is too faint, tilt it toward the light."]],
	[["画了三个箭头，最后一个才指到正题。","It took three arrows to get to the point."],["草稿写在方框里，真话写在框外。","My draft fit in the box. The truth didn’t."]],
	[["不绕弯了，铃快响了。","I’ll be straight with you. Bell’s about to go."],["柠檬水洒了两滴，字还能看。","Two drops of lemonade. Still legible."]],
	[["今天清单上最后一格，写句真心话。","Last box on my list today. Say what I mean."],["给自己十秒钟，写完就不改。","Ten seconds to write this. No edits."]],
	[["本来想写个笑话。算了，这回认真。","I had a joke ready. I’ll be serious this once."],["别把纸翻过来。背面也没谜底。","Don’t turn it over. No punch line on the back."]],
	[["这行字写着写着就拐弯了。","Even my handwriting curves halfway across."],["纸团弹出盒子一次。我又投了一回。","My note bounced out of the box. I tried again."]],
	[["我在脑子里把这学期倒带了一遍。","I ran this term backwards in my head."],["要是今天能按暂停，我就多写几句。","If today had a pause button, I’d write more."]],
	[["纸上那一点是面包屑，别当成句号。","That dot’s a breadcrumb, not a full stop."],["等面团发起来的时候，想好了这几句。","I found the words while the dough was rising."]],
	[["数了下，一行刚好十二个格子。","I counted. Exactly twelve squares to a line."],["这回不打草稿，错字也留着。","No draft this time. I’m leaving the mistakes in."]],
	[["我说话太小声。写出来也好。","My voice is quiet. Paper helps."],["数了四拍才落笔。","I counted four beats before I started."]],
	[["风把纸掀起来两次，差点就飞走了。","The wind lifted this twice. Nearly lost it."],["我拿水瓶压着纸，腾出一只手写。","I pinned this under my bottle to write."]],
	[["嘴里含着薄荷糖，写出来的话可能有点凉。","Mint in my mouth. The words might come out cool."],["纸折成了两半，两边意见还不一样。","I folded this in two. The halves disagree."]],
	[["回家的路挺长，够我想好怎么写。","The long way home gave me time to think."],["路上颠了一下，最后一笔飞出去了。","One bump in the road and my pen went flying."]],
	[["光正好落在这张纸上。","The light falls just right on this page."],["窗户映着半个教室，我看了好久。","Half the classroom in the window. I watched it a while."]],
	[["这一句不放进会议记录。","This bit stays out of the minutes."],["散会后，空教室里只剩笔尖在响。","After the meeting, all I heard was my pen."]],
	[["走廊有点吵，我却在这儿想好了开头。","Funny how the noisy hall gave me my first line."],["句号点了两下，听着像个尾奏。","I tapped the last dot twice. A little outro."]],
	[["这回不用喊，悄悄写给你看。","No shouting this time. Just a quiet note for you."],["大家都散了，我还多站了两拍。","Everyone left. I stood there two more beats."]],
	[["要给这学期调个颜色，我还差一点蓝。","To mix the color of this term I need a little more blue."],["我给纸边描了朵还没下雨的云。","I drew a cloud in the margin, just before rain."]],
	[["匿名这关居然不能读档。","No reload button on the anonymous level."],["按下开始之前，容我说一句。","One thing before we press start."]],
	[["标题空着。这一回只写正文。","I left the headline blank. Just the story today."],["这句我校对过三遍，一个字也没改。","Three proofreads. Didn’t change a word."]],
	[["我把这张纸折得刚好能放进口袋。","I folded this to fit in a pocket."],["下笔前，我用笔尖走了一遍回家的路。","I traced the way home with my pen first."]]
]

const DISTANT=[
	["我讨厌你。分组时请别来找我。","I really dislike you. Please pick another group."],
	["我看见你就想换条路走。先别追上来。","I take a different route when I see you. Don’t follow."],
	["我现在连招呼都不想跟你打。","I don’t even want to say hi to you right now."],
	["说实话，我讨厌你。别把这当玩笑。","Honestly, I can’t stand you. I mean it."],
	["我宁愿一个人做完，也不愿跟你一组。","I’d do the whole project alone before pairing up with you."],
	["我不想跟你同桌，连一天都不想。","I don’t want to sit beside you, even for a day."],
	["我对你的反感，放个假也消不掉。","One break won’t fix how much I dislike you."],
	["我还在生你的气。请离我远一点。","I’m still angry with you. Give me space."],
	["要我装作喜欢你，我做不到。","I can’t pretend to like you."]
]
const COOL=[
	["我跟你说话，总要先在心里练一遍。挺累的。","I rehearse every word around you. It’s tiring."],
	["我有点怕跟你独处。人多的时候再说吧。","I’m uneasy alone with you. Let’s talk in a group."],
	["咱俩做同学就好，坐远一点的那种。","Classmates is fine. A few seats apart."],
	["我还不太信你。给我点时间。","I don’t quite trust you yet. Give me time."],
	["我不大喜欢你说话的方式。","I don’t much like the way you talk."],
	["我不想在你面前说心事，起码现在不想。","I’d keep my secrets to myself around you for now."],
	["我跟你不太合拍。硬凑在一起会更别扭。","We’re out of step. Forcing it makes it worse."],
	["我对你还有点意见，等我想好怎么说。","Something about you bothers me. I need to find the words."],
	["要是碰见我，点个头就行。","If we meet, a nod is enough."],
	["你一靠近，我就下意识把本子合上。","I close my notebook without thinking when you come near."],
	["放假这几天，我想和你保持点距离。","I’d like some distance from you over break."],
	["我对你还有戒心。先各走各的吧。","My guard’s still up. Let’s go our own ways for now."],
	["我不太喜欢你。以后怎么样，以后再说。","I don’t really like you. Maybe that’ll change."]
]
const CURIOUS=[
	["我还没想好怎么形容你。可以先留白吗？","I can’t describe you yet. Can I leave that part blank?"],
	["我有点好奇，放学以后你最想去哪儿？","I wonder where you most want to go after school."],
	["我对你的印象还很浅，倒是记住了你的名字。","I’m still getting a sense of you. Your name stuck."],
	["不知道你愿不愿意跟我换一本书看。","Would you trade books with me sometime?"],
	["我还想听听你眼里的这个班是什么样的。","I’d like to hear what this class looks like to you."],
	["我对你说不上喜欢，也说不上讨厌。","I can’t say I like or dislike you yet."],
	["我猜不出你心情好的时候会哼哪首歌。","I wonder what you hum on a good day."],
	["我想跟你多说两句，又怕打断你。","I’d talk to you more, but I hate interrupting."],
	["要是哪天坐同桌，咱们再好好认识吧。","If we share a desk, let’s get to know each other."],
	["我想知道，你也会盯着秒针等放学吗？","Do you watch the second hand until the bell too?"],
	["我还分不清你是慢热，还是喜欢独处。","Are you slow to warm up, or do you like being alone?"],
	["想听你讲件小事，随便哪件都行。","Tell me one small thing about your day sometime."],
	["我不想凭别人几句话给你打分。","I’d rather form my own opinion of you."],
	["我想知道你在食堂最爱排哪一队。","Which lunch line do you like best?"],
	["有机会一起值日吧，扫地时好聊天。","Let’s do cleanup together sometime. Sweeping is good for talking."],
	["我想跟你聊点成绩以外的事。","I’d like to talk to you about something besides grades."],
	["我对你还有一大把问号。先存着。","I have a pocketful of questions about you. I’ll save them."],
	["我有时会想，你是怎么记住大家名字的？","I wonder how you keep everyone’s names straight."],
	["要是下次遇见，我试着先打招呼。","I’ll try to say hi first next time."],
	["你给我的感觉很难猜。我想慢慢看。","You’re hard to read. I’ll take my time."],
	["我还不知道跟你开什么玩笑合适。","I’m still figuring out which jokes you’d like."],
	["我想问问你，靠窗好还是靠走廊好？","I’d like your verdict. Window seat or aisle?"],
	["我很好奇，你会把这张纸留下来吗？","I wonder if you’ll keep this slip of paper."],
	["我对你的印象还在变，先写到这儿。","My impression of you keeps changing. I’ll stop here."],
	["如果学校再多放一天假，你会怎么过？","What would you do with one more day off?"]
]
const WARM=[
	["我挺喜欢你的。碰见你那天，课间好像长一点。","I like you. Breaks feel longer when I see you."],
	["要是能自己选同桌，我想选你。","If I could pick a desk mate, I’d pick you."],
	["我看到好笑的事，会想讲给你听。","When something funny happens, I want to tell you."],
	["你挺招人喜欢的。至少我这么觉得。","You’re easy to like. At least I think so."],
	["我愿意给你留个位置，就靠窗那个。","I’d save you a seat. The one by the window."],
	["想和你多走一站，聊到下一班车来。","I’d walk an extra stop with you and talk till the next bus."],
	["我喜欢跟你待在一块儿，不说话也行。","I like being around you, even in silence."],
	["你让我觉得，明天来学校也挺好。","You make coming back to school sound good."],
	["跟你一组的话，我会先把手举起来。","I’d put my hand up first to be on your team."],
	["我对你很有好感。下次见面我会笑的。","I’m fond of you. Expect a smile next time."],
	["下次有两份点心，我想分一份给你。","If I get two snacks, I’d like you to have one."],
	["我挺喜欢你，写下这几个字没想象中难。","I like you. Easier to write than I thought."],
	["见到你，我心里会轻快一点。","I feel a little lighter whenever I see you."]
]
const CLOSE=[
	["我喜欢你。写完又描了一遍，纸都压出了印。","I really like you. I traced that twice. Feel the dent?"],
	["一有好消息，我最想先告诉的人就是你。","You’re the first person I want to tell good news."],
	["要我把最重要的人写下来，第一行就有你。","You’d be on the first line of my list of favorite people."],
	["跟你一起走，再远的路我都嫌短。","Even the long way home feels too short with you."],
	["我真的很喜欢你，匿名才敢这么写。","I like you a whole lot. I can say it without signing this."],
	["我最舍不得的，就是放学后和你在一起的时间。","What I’d miss most is our time together after school."],
	["我愿意把不敢给别人看的那一页翻给你看。","I’d show you the page I keep hidden from everyone else."],
	["要是能把一个人装进暑假和寒假，我选你。","If I could pack one person for every school break, it’d be you."],
	["我信你。连我写坏的那两张，也敢交给你。","I trust you enough to give you the two bad drafts too."]
]
const ENDINGS=[DISTANT,COOL,CURIOUS,WARM,CLOSE]

static func tone(score:int) -> int:
	if score<=-5:return 0
	if score<0:return 1
	if score==0:return 2
	return 3 if score<5 else 4

static func write(who:int,term:int,score:int,memory:Array) -> Array:
	var start:Array=memory if memory else VOICE[who][term%2]
	var lines:Array=ENDINGS[tone(score)]
	var end:Array=lines[(who*7+term*11)%lines.size()]
	return [score,start[0]+end[0],start[1]+" "+end[1]]

const PLANS={
	1:["约好的那天，你真的来了。等人的时候，我一直在看表。","You showed up as promised. I’d been watching the clock."],
	2:["你提前说要改期，我就没在原地傻等。谢谢。","Thanks for telling me plans changed. I didn’t have to wait around."],
	3:["那天你失约了。我等到连脚下的影子都换了方向。","You didn’t show up. I waited until my shadow pointed the other way."],
	4:["那次失约，后来我们终于谈开了。我把那页的折角抚平了。","We finally talked through that missed meeting. I smoothed out the folded page."],
	5:["一起度过的那个下午，我在日历上画了个圈。","I circled the afternoon we spent together on my calendar."],
	6:["说好做朋友那天，我轻轻松了口气。","I breathed a little easier when we agreed to be friends."],
	10:["能重新做朋友，我练了好久才敢把这句话说出口。","I practiced for ages before I could say we could be friends again."],
	11:["交换纪念品的那天，我连包装纸也留了下来。","The day we traded keepsakes, I saved the wrapping too."],
	12:["聊起毕业以后的事，我才发现日历快翻完了。","Talking about life after graduation made me notice how few pages were left."]
}
const REACTIONS=[
	["那次打招呼很短，我倒记到了现在。","It was just a hello. I still remember it."],
	["我停下来找词的时候，你肯等我说完。","When I ran out of words, you waited for the rest."],
	["那回你搭了把手。我当时忘了说声谢谢。","You lent a hand. I forgot to thank you then."],
	["你那句伤人的话，隔了好几天还在我耳边。","Those hurtful words of yours kept ringing in my ears."],
	["那句对不起，我听见了。","I heard you say you were sorry."],
	["你鼓励我的那句话，我悄悄抄在了本子里。","I copied your words of encouragement into my notebook."],
	["那段一起度过的时间，我没忘。","I haven’t forgotten the time we spent together."],
	["收到礼物那天，回家的路上我又看了一遍。","I took another look at your gift on the way home."],
	PLANS[3],["原来只说给你听的事，也会传出去。","I thought what I told you would stay between us."],
	["我们配合的那一刻，周围好像突然安静了。","When we fell into step, everything else went quiet."],
	["意见不合那回，我把后半句咽回去了。","When we disagreed, I swallowed the rest of my sentence."],
	[],[],["上次的误会，终于有机会和你说开了。","We finally got to clear up that misunderstanding."],
	["你把界限说清楚了。我会记住的。","You told me where the line was. I’ll remember."]
]
const STORY=[
	[["一起练第十个球的时候，鞋底把地板擦得吱吱响。","Our shoes squeaked through practice for shot ten."],
	["你稳住了第十个球。落地那声响，我还记得。","You steadied that tenth shot. I still hear the bounce."],
	["你把第十个球的功劳还给了画战术的人。","You gave the person who drew the play credit for shot ten."],
	["你抢走第十个球时，我伸出去的手还悬在半空。","When you took shot ten, my hand was still in the air."],
	["第十个球落地那天，你没来。看台空了一个位置。","You missed shot ten. There was a gap in the stands."]],
	[["一起给木屋装窗板那天，袖口里全是木屑。","We fitted shutters together. I found sawdust in my cuffs."],
	["你照着旧照片修了木屋，连那抹蓝都留住了。","You restored the cabin from the photo, right down to that blue."],
	["你选的观鸟窗，刚好框住一小片湖面。","The birdwatching window you chose frames a piece of the lake."],
	["你让大家都能进木屋。现在，敲门声比鸟叫还多。","You opened the cabin to everyone. More knocks than birdsong now."],
	["湖边木屋收工那天没见到你，合影里空了一块。","You missed the day at the cabin. There’s a gap in the photo."]],
	[["礼堂合练时，我们一起等过那一拍。","We waited for the same beat at rehearsal in the hall."],
	["你选了原声演出。那晚，连换气都听得清。","You chose the acoustic set. We could hear every breath."],
	["你选了摇滚。演出结束，地板好像还在震。","You chose rock. The floor still hummed after the show."],
	["是你让幕后那几幅画也上了台。","You brought those backstage paintings into the spotlight."],
	["你没赶上演出。开场前，我朝门口多看了一眼。","You missed the show. I checked the door one last time."]]
]
const LATE=[
	["错过了第十个球，后来你还是回来教了新人。","You missed shot ten, then came back for the rookies."],
	["错过了木屋收工那天，你还是回来补上了另一扇窗。","You missed the cabin day but came back for the other shutter."],
	["演出那天你不在，补录时倒是听见你的声音了。","You missed the live set. I heard you at the recording."]
]
const INVITE=[
	["放学后那次邀约，你来了。我把那天圈在了课表上。","You came to our after-school meetup. I circled the day on my timetable."],
	["放学铃一响，你真来帮我了。那天我们一起把事情做完了。","You turned up after school. We finished the whole thing together."],
	["放学后的事本来要一个人做，还好你应了邀。","I expected to do it alone. Thanks for accepting my invitation after school."]
]

# The same afternoon leaves different details with each member of the group.
const OTHER_ANGLES={
	5:[
		["那次合练，我把你跑过的路线画了两遍。","I drew your route twice after that practice."],
		["你帮着稳住那一球，我总算敢把空格填上了。","You steadied that shot. I finally filled in the empty square."],
		["你说出战术是谁画的那一刻，我把本子抱紧了点。","When you said who drew the play, I held my notebook tighter."],
		["最后一球你自己投了。那支没用上的箭头，我没擦。","You took the final shot. I kept the unused arrow."],
		["那场球你没赶上。战术本的末页还夹着一张票。","You missed the game. There’s still a ticket in the playbook."],
		["你回来教新人的那天，旧战术图又派上了用场。","Our old diagram came in handy when you came back to coach."]],
	17:[
		["一起修木屋时，我隔着没装好的窗框看了看湖。","As we fixed the cabin, I looked through the unfinished frame."],
		["你把木屋修回了旧模样。两张照片终于能叠在一起了。","You restored the cabin. The two photos finally line up."],
		["多亏你选了那扇窗，拍鸟再也不用趴在草里了。","Thanks to your window, no more lying in the grass to photograph birds."],
		["木屋开放以后，我的照片里多了好多双沾着泥的鞋。","Since you opened the cabin, muddy shoes keep turning up in my photos."],
		["那天你没来湖边。收工具时，窗框里的光特别好。","You missed the lake that day. Lovely light as we packed up."],
		["等到你来补窗板，我才把相册里空着的那格填上。","I filled the gap in my album when you came back for the shutter."]],
	21:[
		["合练那天，你打的拍子让我想到一种新颜色。","Your beat gave me an idea for a new color at rehearsal."],
		["你选了原声。我最喜欢那一小块照着琴弦的光。","You chose acoustic. I loved that patch of light on the strings."],
		["你选的摇滚一响，海报上的闪电像是活了。","When your rock set started, the lightning on the poster came alive."],
		["那天你让画也上了台。散场后，居然有人来问画的事。","You put the art onstage. Someone asked about it after the show."],
		["你没来听演出。我把门口那张海报好好卷起来了。","You missed the concert. I rolled up the poster from the door."],
		["原先以为海报用不上了。你来补录，我们又把它展开。","We unrolled the poster again when you came back to record."]],
	18:[
		["我们在礼堂排过的那段，我现在还会拿笔敲出来。","I can still tap out the part we rehearsed in the hall."],
		["选原声的那晚，你听见台下那声轻轻的咳嗽了吗？","Did you hear that tiny cough in the crowd during your acoustic set?"],
		["你选的摇滚版，第一拍就把我的表格震下了桌。","The first beat of your rock set shook my papers off the table."],
		["你让画也上台。我头一次觉得换景能比谢幕还热闹。","You put the paintings up. Each scene change felt like a curtain call."],
		["演出散场，你始终没来。锁门前我又等了一小会儿。","You missed the show. I waited an extra minute before locking up."],
		["你来补录那天，我特意把礼堂的门多开了一会儿。","I kept the hall open a little longer when you came back to record."]]
}

static func story_line(who:int,story:int,choice:int) -> Array:
	if OTHER_ANGLES.has(who):return OTHER_ANGLES[who][choice]
	return LATE[story] if choice==5 else STORY[story][choice]
