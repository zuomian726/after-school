extends RefCounted

# Sequence: first contact, private clue, teamwork, decision, aftermath,
# first meeting after the original event. Each speaker has their own stakes.
const LINES=[
	[[1,5,"捡球可以，别在边上数。我听得见。","You can fetch the ball. Quit counting out loud. I can hear you."],
	 [5,6,"你也看到第九球了？他一紧张就往右挤。数学本最后一页……别让他知道我画了他九次。","You saw the ninth one too? He drifts right when he's nervous. Back of my math book. Don't tell him I drew him nine times."],
	 [5,7,"我跑左边，把人带走。你看他空出来了就传。或者……你自己能进吗？","I'll cut left and draw the guard. Get it to him when he's open. Unless you think you can sink it?"],
	 [1,9,"最后一攻。教练问这是谁的战术。你看我干吗？快发球！","Last possession. Coach wants to know who drew this play. Why look at me? Inbound it!"],
	 [5,2,"球砸在筐沿上。大家都走了，我去捡球才发现，替补席上还留着一页没署名的战术。","It hit the rim. Everyone left. I found an unsigned play on the bench when I picked up the ball."],
	 [5,7,"那场球已经结束了。可明天新生来试训，能不能跟我把那一页演给他们看？","That game is over. New kids are trying out tomorrow. Help me show them how that play works?"]],
	[[0,6,"别踩！……对不起。那张照片上是我外婆，她说湖边以前有一扇蓝窗户。","Don't step on it! Sorry. That's my grandma in the picture. She said there used to be a blue window here."],
	 [17,7,"照片晒反了。你看门牌，倒过来是 17。窗框底下那些歪歪扭扭的字，你认得吗？","The print is backwards. Flip the number and it's 17. Do you recognize the crooked writing under the sill?"],
	 [0,1,"是她和朋友们的名字。我想留住那块木板。奥利弗想开一扇更大的窗，方便拍鸟。","It's her friends' names. I'd like to save that board. Oliver wants a bigger window so he can photograph birds."],
	 [17,4,"钥匙只有一把。我能拍照留念，可这扇门以后让谁开？","There's only one key. I can take a picture, but who gets to open this door?"],
	 [0,2,"风把蓝窗吹开了。我们勉强钉好门，窗板还搁在门廊上。","The wind caught the blue window. We patched the door. The shutters are still out on the porch."],
	 [17,1,"我洗出了第二张照片。背面还有半扇窗。来，趁雨季前把它补上。","A second print came through. There's another shutter in the reflection. Help us fit it before the rains come?"]],
	[[19,9,"三、二、一！……掌声就免了。台下三个书包，有两个是我的。","Three, two, one! Hold the applause. Three bags in the audience, and two are mine."],
	 [21,2,"我连夜画了四十张海报。可贴出来那张被人改了日期。我差点以为是我写错了。","I painted forty posters overnight. Somebody changed the date on the one in the hall. I almost believed I'd got it wrong."],
	 [18,5,"是我把场地让给辩论队的。我改了海报，没通知乐队。我怕他们去找老师。钥匙给你，彩排只剩一小时。","I gave the hall to debate. I changed the date without telling the band. I was scared they'd tell a teacher. Here's the key. You have one hour."],
	 [19,7,"走廊里有人停下来了。再给我一个开场的机会，这次你来打手势。","Somebody stopped in the hall. One more chance at an opening. You give the cue."],
	 [21,2,"我们对着空座位唱完了整首歌。收拾的时候才发现，门外有人留了一束纸花。","We played the whole song to empty seats. When we packed up there were paper flowers outside the door."],
	 [21,4,"折纸花的人说，午休不能进礼堂。我们想补录一场给他们，能帮我打光吗？","Whoever folded those flowers couldn't get in at lunch. We're recording a set for them. Could you run lights?"]]]
const CUES=[
	[["留下捡球","Stay and rebound"],["替梅森保密","Keep Mason's secret"],["画战术，跑配合","Draw and run a play"]],
	[["捡起照片","Save the print"],["翻看反光里的门牌","Read the reflection"],["一起装窗板","Fit the shutters"]],
	[["留下听完一首歌","Stay for one song"],["揭开重贴的日期","Peel off the date"],["一起排练","Run the rehearsal"]]]
const CHOICES=[
	[["传给伊森","Pass to Ethan"],["说出战术作者是梅森","Credit Mason"],["自己投最后一球","Take the shot"]],
	[["留住旧窗框","Keep the frame"],["开一扇观鸟窗","Make a bird hide"],["钥匙挂在门外","Share the key"]],
	[["不插电小场","Unplugged set"],["把音箱搬到门边","Turn it up"],["把海报投上幕布","Project the posters"]]]
const ENDS=[
	[[1,1,"你传过来的时候我还在想第九个球。接住了，反倒什么都不想了。明天，老地方？","I was thinking about number nine right up until I caught your pass. Same time tomorrow?"],
	 [5,4,"教练管这招叫‘梅森跑位’。等一下，我得给我妈打个电话。","Coach called it the Mason cut. Hang on. I need to call my mom."],
	 [1,5,"你抢了我的球。行，明天单挑，别说我没提前通知你。","You took my shot. Fine. One on one tomorrow. Consider yourself warned."]],
	[[0,1,"外婆说，还能挤下我们的名字。你想刻在哪儿？","Grandma says there's room for our names too. Where do you want yours?"],
	 [17,4,"别动。窗边那只翠鸟……我等它两年了。","Hold still. That kingfisher on the sill… I've waited two years for that."],
	 [0,1,"有人借走了钥匙，回来时还带了一本留言簿。第一行留给你了。","Somebody returned the key with a guest book. They left the first line for you."]],
	[[19,1,"我停下来的时候，最后一排还在唱。你听见了吧？","When I stopped, the back row kept singing. You heard that too, right?"],
	 [18,6,"我向他们道了歉。这回投诉音量的表格，我自己去填。","I apologized to the band. I'll handle the noise complaints myself."],
	 [21,1,"灯一灭，四十张画铺满了幕布。有人看见角落里我的签名了。","The lights went down and forty paintings filled the screen. Somebody noticed my signature."]]]
const LESSON=[
	["梅森的数学本上有九个叉。把坐标连起来，是伊森每次失手的位置。","Nine crosses in Mason's notebook. Join the coordinates and you have every one of Ethan's misses."],
	["地方史旧照里，莉莉的外婆站在一座木屋前。窗户里映出一块门牌。","In the town archive, Lily's grandma stands by a cabin. A house number is reflected in the window."],
	["乐谱背面印着演出时间。米娅的海报上，日期被另一张纸挡住了。","The score has a printed date. The date on Mia's poster is covered with a slip of paper."]]
const LATE=[
	["给试训新生演示","Show the rookies"],["补好第二扇窗","Repair the other shutter"],["补录一场演出","Record a new set"]]
const SKILLS=[["观察","Eye"],["运动","Sport"],["动手","Craft"],["创造","Art"],["沟通","Social"],["知识","Study"]]
const THEMES=[["找到愿意一起留下的人","Find someone who stays"],["让喜欢的事成为习惯","Make time for what you love"],["把一件事交给伙伴","Trust someone to lead"],["留下些什么给后来的人","Leave something behind"],["回枫木看看老朋友","Meet old friends again"]]
