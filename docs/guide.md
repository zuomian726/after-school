[← 放学以后 · After School](../README.md)　·　[图册 · Yearbook](gallery/README.md)

# 枫木高中新生手册　·　The transfer student's field guide

## 先记住三件小事　·　Three things to try

1. **在 17 号柜附近停一下。** 有人头顶冒出金色气泡，就点一下。赶课没顾上回？当天打开「手机 → 留言」看看。<br>
   **Stop by locker 17.** Tap a gold speech bubble to answer. If the bell cuts you off, check your phone for messages later that day.
2. **把同一个问题问两个人。** 问伊森和诺亚「今天过得怎么样？」，再追问「后来呢？」。交情不同，愿意多讲的那一句也不一样。<br>
   **Ask two people the same question.** Try “How was your day?” with Ethan and Noah. Follow up with “And then?” and see what each one is willing to tell you.
3. **给明天留点事做。** 用泉水浇花，第二天再回来，挑一朵送给你想认识的人。<br>
   **Leave yourself a reason to come back.** Water the flowers with spring water. Tomorrow, pick one for someone you'd like to know better.

## 课表和按键　·　Classes and controls

第一节 08:15–09:45，第二节 13:30–15:00。迟到时先看看铃铛里的课表。想慢慢看风景，可以在设置里调低时间流速。<br>
Classes run from 08:15 to 09:45 and 13:30 to 15:00. Check the bell icon for today's schedule. Slow the clock in Settings if you want a longer walk.

| 输入 · Input | 功能 · Action |
| --- | --- |
| WASD / ↑ ↓ ← → | 移动 · Move |
| Shift / R | 按住跑步 / 切换走跑 · Hold to run / toggle running |
| E / Esc | 互动 / 返回 · Interact / Back |
| M / P / Tab | 地图 / 手机 / 背包 · Map / Phone / Bag |
| J / G | 共同故事 / 成长目标 · Shared stories / Goals |
| Space / E / Shift | 球场主动作 / 配合 / 冲刺 · Main action / Assist / Dash |

手机横屏，点地面或拖摇杆移动，点人物和物件互动。摇杆大小可以调。<br>
On mobile, use landscape mode. Tap to walk or drag the adjustable stick. Tap people and objects to interact.

## 选版本　·　Before you install

- 安卓标准版可选 AI。纯离线版使用独立包名，两版存档互不覆盖。升级 1.3.4 前，建议先导出一份 JSON。<br>
  Standard Android supports optional AI. Offline uses a separate app ID and save area. Export a JSON backup before upgrading from 1.3.4.
- Windows 和 Linux 请解压整个文件夹。Linux 如未保留执行权限，在解压目录运行 `chmod +x AfterSchool.x86_64`。macOS 版为通用架构，未经 Apple 公证，系统可能提示无法验证开发者。<br>
  Extract all files on Windows and Linux. If needed, run `chmod +x AfterSchool.x86_64` on Linux. The universal Mac build is not notarized, so macOS may flag an unverified developer.
- 网页离线版在本机 `127.0.0.1` 启动。保留终端窗口，在同一个浏览器打开，玩完按 Ctrl+C。详见[随包说明](../tools/PLAY.txt)。<br>
  The Web edition serves its own files on `127.0.0.1`. Keep the terminal open and use the same browser. Press Ctrl+C when done. [Startup instructions](../tools/PLAY.txt).

<a id="privacy"></a>
## 存档、联网与隐私　·　Saves, online play and privacy

**存档。** 自动档和三个手动槽都留在本机。新周目会更新自动档。想保留上一周目，请先在「设置 → 存档管理」或「手机 → 存档」另存或导出 JSON。换设备后可以手动导入。请勿同时运行共用存档的多个实例。网页存档跟随浏览器、用户配置和本机地址。清除网站数据或退出隐私窗口可能丢失进度。

**Saves.** One autosave and three manual slots live on your device. Starting over replaces the autosave. Use Settings or the in-game phone to save separately or export JSON, then import it on your next device. Avoid running two copies against the same save. Browser data is tied to the browser profile and local address. Clearing site data or closing a private session can erase progress.

**只玩本地。** 什么都不用填。聊天、角色日程、课程和社团都能正常玩。标准版每次启动都回到本地，即使旧设置里曾经打开过 AI。

**Staying local.** Leave the fields empty. Conversations, routines, classes and clubs work offline. Even if you previously enabled AI, the next launch starts in local mode.

**自选 AI。** 在标准版的「设置 → AI 模式」输入服务商的 HTTPS Base URL、模型名和 API Key，选择「仅本次启用」。例如，使用以 `/v1` 结尾的地址时，游戏会请求 `/v1/chat/completions`，也可填完整接口路径。模型和密钥必须来自你选择且信任的服务商。不要将某个服务商的密钥交给其他站点。启用后，游戏可以自动请求当天的自由活动安排。对话和日程合计每次启动最多请求 60 次，服务商可能计费。请求失败或额度用完后继续本地游玩。

**Optional AI.** In Standard, go to Settings → AI mode. Enter your provider's HTTPS base URL, model and key, then choose Enable for this session. A base ending in `/v1` resolves to `/v1/chat/completions`. The complete endpoint also works. Use a key issued for that trusted provider only. Enabling AI can trigger a daily activity request, even before chatting. Plans and chats share a 60-request cap per launch. Provider fees may apply. Failures and exhausted budgets fall back to local play.

**发送范围。** 密钥放在请求头里，只在运行期间使用，切回本地或退出即清除，不写入存档或设置。聊天会发送当前输入、虚构人物资料和关系等场景信息，玩家姓名会替换成称呼。日程会发送游戏状态摘要。旧聊天全文、存档文件都不会随请求上传。玩家主动输入的其他个人信息仍可能随当前消息发送。导出的存档含玩家姓名、对话和进度，提交反馈请勿附上未脱敏的存档或密钥截图。

**What leaves the device.** Your key goes in the authorization header. It stays out of saves and preferences and clears on exit or return to local mode. Chat requests include your current message and fictional character and relationship context. The player name is replaced by a generic label. Planning uses a game-state summary. The game does not attach old chat logs or save files. Personal details you type can still reach your provider. Exported saves include your character name, conversations and progress. Keep them and key screenshots out of public issues.

[查看设置画面 · See the settings](gallery/13-settings.md)

<a id="development"></a>
## 开发和验证　·　Development and testing

- Godot 4.8，入口 `scenes/main.tscn`。使用相应的官方导出模板和 [export_presets.cfg](../export_presets.cfg)。安卓发布签名需在本机配置，仓库不包含签名文件。Web 导出后把 `tools/play.py` 和 `tools/PLAY.txt` 放入 `index.html` 所在目录。<br>
  Open the project in Godot 4.8. The main scene is `scenes/main.tscn`. Use matching export templates and the included presets. Supply your own Android signing configuration locally. For Web, copy the two files in `tools/` beside the exported `index.html`.
- 在工程根目录运行 `bash quality/run.sh`，可用 `GODOT` 环境变量指定编辑器。默认使用无窗口测试、独立测试存档和模拟请求。`--full` 会额外启动图形测试。<br>
  Run `bash quality/run.sh` from the project root. Set `GODOT` to your editor path if necessary. The default suite runs headlessly using test saves and simulated requests. The optional `--full` suite opens graphical test windows.
- 1.4.0 已通过 49 项无窗口回归、macOS 签名与启动自检、安卓双版本签名及权限检查、网页版开局检查。另以本机 HTTPS 模拟服务验证了请求、返回与失败处理。尚未完成安卓、Windows、Linux 真机试玩或付费 AI 服务验证。<br>
  Version 1.4.0 passed 49 headless checks, a macOS signature and launch check, Android signing and permission checks, and a Web startup check. A local HTTPS test service exercised the network client. Gameplay on Android, Windows and Linux devices and paid AI services remains unverified.

<a id="credits"></a>
## 美术、音乐与引擎　·　Credits

游戏美术采用像素绘制、AI 辅助绘图和实时动画。配乐与环境声由游戏合成。新预告使用实机录像剪辑、新版菜单截图和重新编排的游戏主题音乐。历史视频有少量涉及旧联网提示的画面经过处理。<br>
Pixel artwork, AI-assisted illustrations and real-time animation bring Maplewood to life. The game synthesizes its score and ambience. The trailer combines captured gameplay, current settings screens and a new arrangement of the game's theme. Outdated connection details were removed from the archival footage.

[Godot Engine](https://godotengine.org/license/) · [Noto Sans CJK SC / SIL Open Font License](../art/OFL-Noto.txt) · 游戏内许可见「设置 → 关于游戏」 / See Settings → About for in-game notices.
