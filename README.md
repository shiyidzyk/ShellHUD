# ShellHUD — 恶魔轮盘赌弹仓统计 / 顺序揭示

适用版本：Buckshot Roulette **v2.2.0.6**（Steam / Windows）
引擎：Godot 4.1.1　｜　不修改 exe、不修改存档、不打包资源
协议：**GPL-3.0**　｜　非官方作品，与游戏开发者无任何关联

---

## 〇、免责声明（使用前必读）

本项目是一个**第三方、非官方、未获授权**的游戏模组。下载、安装或使用它，即表示你已阅读并接受以下全部内容。

**1. 与游戏官方无关。** 本项目由个人开发者独立编写，与 Buckshot Roulette 的开发者 Mike Klubnika、其发行方以及 Steam 平台**没有任何隶属、合作、赞助或背书关系**。游戏名称及相关商标归其各自权利人所有，本项目仅在“说明兼容对象”的意义上提及它们。

**2. 不含游戏本体，也不含游戏源码。** 仓库内只有本项目自己编写的脚本、批处理与文档。**不包含**任何游戏本体文件、美术资源、音频、文本、存档，也**不包含**任何从游戏安装包中反编译、解包或提取出的代码。使用本项目必须自行持有通过正规渠道购买的正版游戏。

**3. 使用风险完全由你承担。** 本项目通过只读方式访问游戏进程内的数据来工作，但它仍然是一个注入式模组，可能（包括但不限于）导致：游戏崩溃或卡死、存档异常、与其他模组冲突、被游戏或平台的反作弊机制识别、多人对局中被其他玩家或房间管理员判定为作弊、账号被限制或封禁。**上述任何后果，包括数据丢失、账号损失、时间与金钱损失，作者均不承担任何责任。**

**4. 不提供任何担保。** 本项目按“现状”提供，不附带任何明示或默示的担保，包括但不限于适销性、特定用途适用性与不侵权担保。作者不承诺持续维护、不承诺适配游戏未来版本、不承诺修复任何缺陷。

**5. 多人对局请自觉。** 在多人大厅中，本工具会给出其他玩家看不到的信息（房主可看完整弹序，客机可看游戏已公开的弹位）。**请在同桌玩家知情同意的前提下使用，或仅用于单机、私人房间与好友局。** 拿它去公共房间获取对陌生人的不公平优势，不符合本项目的目的，由此引发的纠纷与作者无关。

**6. 法律合规。** 若你所在国家或地区的法律、或你与平台之间的协议不允许此类修改，请勿下载、安装或使用本项目，也请勿分发。

**7. 完整条款。** 上述内容是对 [GPL-3.0 第 15、16 条](https://www.gnu.org/licenses/gpl-3.0.html#section15)免责与责任限制的中文说明，两者不一致时以 LICENSE 文件中的英文原文为准。

---

## 一、安装位置（mod 目录自包含）

整个 mod 就是一个 `ShellHUD` 文件夹，放在游戏目录里。除了一个 55 字节的 `override.cfg`，所有文件都在这个文件夹内，删文件夹就等于删干净。

```
Buckshot Roulette_windows\
├─ Buckshot Roulette.exe
├─ steam_api64.dll
├─ override.cfg          ← 安装脚本生成，唯一在文件夹外的文件
└─ ShellHUD\             ← 整个 mod
   ├─ shell_hud.gd          主逻辑（约 45 KB）
   ├─ shell_hud_config.cfg  记忆模式（首次运行自动生成）
   ├─ shell_hud_debug.log   调试日志（自动生成）
   ├─ install.cmd           安装：自动写 override.cfg
   ├─ uninstall.cmd         卸载：自动删 override.cfg
   ├─ LICENSE               GPL-3.0 全文
   └─ README.md             本文件
```

**安装**：把 `ShellHUD` 文件夹放到 `Buckshot Roulette_windows\` 里（或放在游戏根目录 `Buckshot Roulette\` 下也行），双击文件夹里的 `install.cmd`，提示 `[OK] 安装完成` 就好了。

**卸载**：双击 `uninstall.cmd` 删掉 `override.cfg`，然后把 `ShellHUD` 文件夹整个删除。

**移动游戏目录后**：重跑一次 `install.cmd` 即可，因为它要重新写一份指向新位置的绝对路径。

> 为什么要靠绝对路径：这版 exe 把资源包内嵌了（796 MB 的 exe 尾部是一块 `GDPC` pck），Godot 的 `res://` 只指向 exe 内部虚拟文件系统，不回落到 exe 所在目录——实测报 `Attempt to open script 'res://shell_hud/shell_hud.gd' resulted in error 'File not found'`。所以 autoload 只能写绝对路径（已实测可行，日志会打印 `[ShellHUD] loaded`）。绝对路径是机器相关的，这就是必须有 `install.cmd` 的原因：它用 `%~dp0` 算出自己所在位置再生成 cfg，换电脑、换盘符都能用。
>
> 配置和日志也跟着脚本走——运行时读脚本自身的 `resource_path` 取所在目录，所以全在 `ShellHUD\` 里，不会往 `%APPDATA%` 里丢东西。


## 二、功能

**统计行（常显）**
- `弹仓　实弹 3　空包 1　共 4 发` —— 当前弹仓剩余实弹 / 空包 / 总数

**累计行（常显）**
- `已打 实5/空4` 本局已打出的实弹 / 空包
- `你挨 2` 你吃了几发实弹
- `恶魔挨 1` 恶魔吃了几发实弹
- `逆变 1` 逆变器改了几发
- `啤酒 2` 啤酒退了几发

**语言与字体（跟随游戏动态切换）**

每帧读 `TranslationServer.get_locale()`，游戏在设置里换语言后 HUD 立刻跟着变，不用重启。支持游戏全部 16 种语言：EN / ZHS / ZHT / JA / KO / RU / UA / PL / DE / FR / IT / ES / ES LATAM / PT / TR / EE，识别不到的语言按 EN 显示。

字体同理：每次语言变化都把字体缓存清掉重新解析——先扫描游戏自己的 UI 取它当前在用的主题字体（中文是 `NotoSansSC`、日文 `NotoSansJP`、韩文 `NotoSansKR`），取不到再回退资源包内对应语言字体，最后回退系统字体。

清零时机：普通模式从第 1 回合装填开始算，到你死或赢为止；Double or Nothing 到死为止；退出游戏不保存。

**揭示行（受模式控制）**

| 模式 | 显示内容 | 单机 | 多人房主 | 多人客机 |
|---|---|---|---|---|
| OFF | 无 | √ | √ | √ |
| PROB | `下一发实弹概率 75%` | 无限制，常显 | 无限制，常显 | 无限制，常显 |
| NEXT | `下一发：实弹` / `下一发：空包` | 按 `F` 触发，显示 3 秒，次数无限 | 按 `F` 触发，显示 3 秒，**整场 3 次** | 常显，第 0 发已知时给答案、未知时写「未知」，**不消耗次数** |
| FULL | 整条弹仓的方块序列 | 常显 | 常显 | 常显，已知弹位画实心/空心，未知画灰框带点 |

**方块样式（与游戏内“主持本桌”一致）**

```
┌┐
│■│ □ ■ □ □     ← 第一个带金色外框的是“下一发”
└┘
■ 实心 = 实弹（LIVE）
□ 空心 = 空包（BLANK）
· 灰框带点 = 未知（只在多人客机出现）
```

布局是**贴着内容自动收缩**的：底板宽度按三行里最长那行算，不固定尺寸，整体只占左下角一小块（约 200×45 像素，字体 12/11/10）。底色是 24% 透明黑，亮场景里也能看清。

切到 FULL 时屏幕上方会提示一次「实心=实弹　空心=空包」。


## 三、按键

| 键 | 作用 |
|---|---|
| `F7` | 轮询切换 OFF → PROB → NEXT → FULL → OFF |
| `F8` | 直切 OFF |
| `F9` | 直切 PROB |
| `F10` | 直切 NEXT |
| `F11` | 直切 FULL |
| `F` | NEXT 模式下触发一次揭示（房主/单机直接给答案；多人客机不消耗，因为它只报游戏已公开的弹位） |
| `F5` | 光标救援：重设游戏自己的自定义光标 + 强制可见 |
| `F6` | 整块 HUD 开关（不影响计数） |

按键冲突已实测：游戏输入表里绑了 `0`–`9`、`m`、`u`、`y`、`h`、`k` 等，`F1`–`F12` 一个都没绑，所以功能键安全；换掉 `M` 是因为 `m` 已被占用。

模式会写入 `shell_hud_config.cfg` 记忆下次启动，但每次进对局时 `F` 的次数（多人）会重置为 3。

## 四、卸载

双击 `ShellHUD\uninstall.cmd`，它会：

1. 删掉游戏目录里的 `override.cfg`
2. 顺手清掉旧版可能残留在 `%APPDATA%` 里的副本
3. 自己退出后用独立进程把整个 `ShellHUD` 文件夹删掉（脚本运行时删不掉自己所在目录，所以要“退出去再删”，2 秒延迟）

看到 `[OK] 2 秒后自动删除本文件夹` 就不用管了。若提示“拒绝访问”，说明有程序正占用该文件夹（一般是游戏没关），关掉后重跑一次即可。

## 五、实现原理（便于日后维护）

- 弹仓真值来自 `ShellSpawner.sequenceArray`（`Array[String]`，值是 `"live"` / `"blank"`），`[0]` 就是下一发。因此剩余数、顺序都是直接读，不自己维护计数，啤酒退膛 / 逆变器 / 换弹全部天然同步。
- 消耗判定：数组长度减少；逆变判定：长度不变但 `[0]` 类型变了。
- 啤酒判定：`PlayerData.stat_beerDrank` 的增量为玩家啤酒；`ShellEjectManager.animator.current_animation == "eject shell beer"` 为恶魔啤酒；其余消耗计为射击。
- 命中判定：`RoundManager.health_player` / `health_opponent` 下降即为吃实弹（手锯双倍伤害仍算一次命中事件）。
- 多人检测：场景树里同时存在 `MP_GameStateManager` + `MP_RoundManager` 即走多人分支（单机的 `RoundManager` 文件名精确匹配，不会被 `MP_RoundManager` 误认）。

## 五之二、多人模式（v1.0.0 起支持）

多人对局的数据权限和单机不一样，所以逻辑分两条路：

| 身份 | 数据源 | 能看什么 |
|---|---|---|
| 房主 | `MAIN_active_sequence_dict.sequence_in_shotgun` | 真实弹序，四档模式全可用（与单机一致） |
| 客机 | 只有 `sequence_visible`（数量）+ 逐发广播 + 已被公开的弹位 | 完整数量与概率；**弹序只能拿到游戏自己公开过的那几发** |

真实弹序拿不到，是游戏本身的设计：`MP_RoundManager.GenerateRandomSequence()` 在发包前执行了 `dict_send.erase("sequence_in_shotgun")`，洗牌用的是房主进程的私有 RNG，客机既收不到也复算不出来。

所以客机的单发/完整顺序改成"**已公开弹位**"模型（`mp_known`）：长度与弹仓等长，元素是 `live` / `blank` / 空（未知）。会往里面写数据的只有游戏自己公开过的通道：

| 通道 | 已知信息 |
|---|---|
| 放大镜（道具 2） | 第 0 发是什么（`current_shell_in_chamber`） |
| 逆变器（道具 9） | 翻转前的第 0 发是已知的 → 翻转后第 0 发也确定 |
| 燃烧电话（道具 6） | 广播里的 `phone_verbal_index` + `phone_verbal_shell`，即第 k 发 |
| 开枪 / 啤酒退膛 | 打出去的那一发被公开，随后整体左移一格 |

表现出来就是：NEXT 只在第 0 发已知时报「下一发：实弹/空包」，否则写「下一发：未知」；FULL 把已知的弹位画成实心/空心，未知画成**灰框带一个点**。这些都不额外消耗次数（客机看到的就是游戏本来已经透露给所有人的信息）。

客机的数量仍按事件扣减：总长锚点 `MAIN_sequence_length_on_outcome`、这一发的类型 `MAIN_shooter_shell`、啤酒 `active_id == 5`、逆变 `active_id == 9`（按 `MAIN_shell_to_eject` 的翻转方向挪 1）。

**啤酒统计（房主）**：房主只看到数组少一发，分不清是开枪还是啤酒。现在改成先扫道具事件，命中 `active_id == 5` 就挂一个 1.5 秒的标记，随后的那次缩水记为啤酒，不再算进「已打实弹/空包」。

命中统计按座位比 `health_current`：自己座位（`is_active`）减血记「你挨」，其他座位记「对手挨」（多人时文案自动从「恶魔挨」换成「对手挨」）。

## 六、已知限制

- 绑定 v2.2.0.6。游戏更新后若数组或节点改名，HUD 会自动停止显示而不会报错崩游戏，需要重新适配。
- 多人模式下只显示本地玩家这一份数据（其他三人的弹仓不在本地进程里）。
- 多人客机的数量靠事件推，理论上如果某次道具事件没被观测到（例如极端卡顿跨过了整个互动），实/空各可能差 1；下一发打出会用锚点把总数纠正回来。
- 多人客机的弹序是**部分**的：只有放大镜、逆变器、燃烧电话、以及已经打出去的那几发能被确定，其余位置一直是「未知」。这是游戏把真实顺序留在房主进程内导致的，不是 mod 偷懒；要完整顺序只能自己当房主。
- 版本号 `v1.0.0`，未做递增。

## 七、开源协议

本项目以 **GNU General Public License v3.0**（SPDX：`GPL-3.0-only`）发布，协议全文见仓库根目录的 [`LICENSE`](LICENSE)。版权归作者所有，协议只是授权，不是版权转让。

**你可以自由地**：使用、复制、修改、分发本项目，也可以收费分发（但不得因此对下游增加额外限制）。

**一旦你把修改版分发出去**（上传到 GitHub、发压缩包、发布整合包、出售都算），你必须：

1. 让整部作品继续以 GPL-3.0 授权，不能改成闭源或换成不兼容的协议；
2. 向接收者提供**完整、可编译运行的对应源码**，包含你的全部修改；
3. 保留原有的版权声明与协议声明，附带 `LICENSE` 全文；
4. 明确标注你修改过（改了哪些、什么时候），不能让人误以为是原版。

**只在本地自己用、不发给任何人**，则不受上述约束，无需公开你的改动。

另外几条值得知道的：GPL-3.0 第 11 条包含明示的专利授权，以及“一旦就本项目发起专利诉讼即自动失去授权”的条款；第 15、16 条即上文免责与责任限制的法律依据；协议一旦授出**不可撤销**，作者未来也不能收回已发布的版本。

**关于署名（请求，非强制）**：如果你基于本项目做了衍生版，希望你在 README 里保留一行指向本仓库的链接。这是请求而非协议条款，不遵守也不构成违约，但会让改动链路更容易追溯。

**关于贡献**：欢迎提 Issue 与 PR。提交 PR 即表示你同意自己的贡献同样以 GPL-3.0 授权，本项目不要求签署额外的 CLA。

---

## English summary

ShellHUD is an **unofficial, fan-made** HUD overlay for *Buckshot Roulette* (v2.2.0.6, Steam/Windows). It shows the remaining live/blank shells in the chamber, cumulative shot statistics, and — depending on mode — the next shell or the whole sequence. It reads game memory read-only and never modifies game files, saves, or resources.

It is **not affiliated with, endorsed by, or authorized by** the game's developer or publisher. It contains **no game assets and no decompiled game code**; a legitimately purchased copy of the game is required.

Licensed under the **GNU General Public License v3.0** (`GPL-3.0-only`). If you distribute a modified version, you must release the complete corresponding source under the same license and keep the original notices. See [`LICENSE`](LICENSE).

**Use entirely at your own risk**, including the risk of crashes, save corruption, anti-cheat or platform action, and account restrictions. In multiplayer, please only use it with the informed consent of the other players at the table — using it to gain an advantage over strangers is contrary to the project's purpose. Provided "as is", without warranty of any kind.

