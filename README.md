# ShellHUD — 恶魔轮盘赌弹仓统计 / 顺序揭示

![License](https://img.shields.io/badge/license-GPL--3.0-blue)
![Version](https://img.shields.io/badge/version-1.1.1-green)
![Requires](https://img.shields.io/badge/requires-ShellMods%20API%20v1-3A70FF)
![Game](https://img.shields.io/badge/Buckshot%20Roulette-2.2.0.6-lightgrey)

适用版本：Buckshot Roulette **v2.2.0.6**（Steam / Windows）　｜　引擎：Godot 4.1.1
协议：**GPL-3.0**　｜　非官方作品，与游戏开发者无任何关联

简体中文　｜　[English](README.en.md)

> **这是 [ShellMods](https://github.com/shiyidzyk/ShellMods) 框架下的 mod，不能单独安装。**
> 它声明依赖 ShellMods API v1，必须由框架（ModCore 1.1.0 及以上）加载才会出现在游戏里。
>
> 仍想用不依赖框架的 1.0.0 独立版：代码在 [`v1.0.0`](https://github.com/shiyidzyk/ShellHUD/tree/v1.0.0) tag，页面在 [Nexus Mods](https://www.nexusmods.com/buckshotroulette/mods/16)。两版**不要同时装**，会重复绘制两份 HUD。

---

## 〇、免责声明（使用前必读）

本项目是一个**第三方、非官方、未获授权**的游戏模组。下载、安装或使用它，即表示你已阅读并接受以下全部内容。

**1. 与游戏官方无关。** 本项目由个人开发者独立编写，与 Buckshot Roulette 的开发者 Mike Klubnika、其发行方以及 Steam 平台**没有任何隶属、合作、赞助或背书关系**。游戏名称及相关商标归其各自权利人所有，本项目仅在「说明兼容对象」的意义上提及它们。

**2. 不含游戏本体，也不含游戏源码。** 仓库内只有本项目自己编写的脚本与文档，**不包含**任何游戏本体文件、美术资源、音频、文本、存档，也**不包含**任何从游戏安装包中反编译、解包或提取出的代码。使用本项目必须自行持有通过正规渠道购买的正版游戏。

**3. 使用风险完全由你承担。** 本项目通过只读方式访问游戏进程内的数据，但它仍然是一个注入式模组，可能（包括但不限于）导致：游戏崩溃或卡死、存档异常、与其他模组冲突、被反作弊机制识别、多人对局中被其他玩家或房主判定为作弊、账号被限制或封禁。**上述任何后果，包括数据丢失、账号损失、时间与金钱损失，作者均不承担任何责任。**

**4. 不提供任何担保。** 本项目按「现状」提供，不附带任何明示或默示的担保。作者不承诺持续维护、不承诺适配游戏未来版本、不承诺修复任何缺陷。

**5. 多人对局请自觉。** 在多人大厅中，本工具会给出其他玩家看不到的信息。**请在同桌玩家知情同意的前提下使用，或仅用于单机、私人房间与好友局。**

**6. 法律合规。** 若你所在国家或地区的法律、或你与平台之间的协议不允许此类修改，请勿下载、安装或使用本项目，也请勿分发。

**7. 完整条款。** 上述内容是对 [GPL-3.0 第 15、16 条](https://www.gnu.org/licenses/gpl-3.0.html#section15)免责与责任限制的中文说明，两者不一致时以 `LICENSE` 中的英文原文为准。

---

## 一、这个版本是什么

从 1.1.0 起，ShellHUD 从「自己写 `override.cfg` 的 autoload 脚本」改成「ShellMods 框架下的一个 mod」：

| | v1.0.0 独立版 | v1.1.x（本仓库 main） |
| --- | --- | --- |
| 装法 | 把文件夹放进游戏目录，双击 `install.cmd` 写 `override.cfg` | 装好 ShellMods，把 mod 放进 `_shellmods\mods\shellhud\`（管理器里可导入） |
| 游戏内部数据 | 自己找节点、读字段 | 全部通过 ShellMods API，本仓库不出现游戏节点名 |
| 日志 | `ShellHUD\shell_hud_debug.log` | 统一进 `_shellmods\modcore.log` |
| 启用 / 停用 | 删文件夹 | 管理器里一个开关，写 `mods.json` |
| 掉字段时 | HUD 自己提示 | 框架标记「加载失败 + 原因」，`last_session.json` 里可查 |

好处很直接：游戏更新改内部结构时，只要 ShellMods 的 `api.gd` 有人修，HUD 本身不用动；坏处是多了一个前置依赖。

## 二、依赖与安装

**依赖：ShellMods（ModCore 1.1.0+ / ShellMods API v1），必须先行安装。**

本 mod 在 `mod.json` 里声明了它真正用到的三项 API 能力：

```json
"api_version": 1,
"requires": ["health", "shell", "item"]
```

- `health` —— 双方血量（判命中、画血量变化）
- `shell` —— 弹仓长度与序列（实弹 / 空包 / 剩余数、顺序揭示）
- `item` —— 道具事件（啤酒退膛计数、逆变器）

框架加载前会校验这三项：缺任何一项不会崩溃，但会在 `last_session.json` 里写明「加载失败 + 原因」。多人对局还会用到 `mp_read`，它是可选的——拿不到就只显示本地这份数据，不影响加载。

**安装**

1. 先按 [ShellMods 的说明](https://github.com/shiyidzyk/ShellMods#readme) 装好框架（跑它的 `install.cmd`）。
2. 把本仓库这三个文件放进 `_shellmods\mods\shellhud\`：`hud.gd`、`mod.json`、`mod.api.json`。
3. 启动一次游戏，或打开管理器 `_shellmods\manager\manager.cmd`，在 Mod 列表里确认 ShellHUD 显示「已启用 · 运行正常」。

目录长这样：

```
Buckshot Roulette_windows\
├─ Buckshot Roulette.exe
├─ override.cfg                       ← 由 ShellMods 的 install.cmd 写成唯一一行 ModCore=
└─ _shellmods\
   ├─ core.gd  api.gd  mods.json  modcore.log
   ├─ mods\
   │  └─ shellhud\                    ← 本 mod
   │     ├─ hud.gd
   │     ├─ mod.json                  ← id、版本、入口、requires 能力
   │     ├─ mod.api.json              ← 声明按 ShellMods API 写
   │     └─ shell_hud_config.cfg      ← 首次运行自动生成，记模式
   └─ manager\                        ← 管理器（可选）
```

**从独立版迁移**：删掉游戏目录里的 `ShellHUD\` 文件夹，再跑一次 ShellMods 的 `install.cmd`（它会清掉 `override.cfg` 里旧的 `ShellHUD=` autoload 行）。两版同时存在会叠出两份 HUD。

## 三、功能

**统计行（常显）**
- `弹仓　实弹 3　空包 1　共 4 发` —— 当前弹仓剩余实弹 / 空包 / 总数

**累计行（常显）**
- `已打 实5/空4`、`你挨 2`、`恶魔挨 1`、`逆变 1`、`啤酒 2`（多人时「恶魔挨」自动改成「对手挨」）

**语言与字体**：跟随游戏当前语言实时切换（游戏里改语言立刻生效，不用重启），覆盖游戏全部 16 种语言，识别不到按英文显示；字体优先取游戏自己正在用的主题字体，取不到再回退对应语言字体与系统字体。

清零时机：普通模式从第 1 回合装填算起，到你死或赢为止；Double or Nothing 到死为止；退出游戏不保存。

**揭示行（受模式控制）**

| 模式 | 显示内容 | 单机 | 多人房主 | 多人客机 |
|---|---|---|---|---|
| OFF | 无 | √ | √ | √ |
| PROB | `下一发实弹概率 75%` | 常显 | 常显 | 常显 |
| NEXT | `下一发：实弹` / `下一发：空包` | 按 `F` 触发，3 秒，次数无限 | 按 `F`，3 秒，**整场 3 次** | 常显，第 0 发已知时给答案、未知写「未知」，**不消耗次数** |
| FULL | 整条弹仓的方块序列 | 常显 | 常显 | 常显，已知画实心 / 空心，未知画灰框带点 |

```
┌┐
│■│ □ ■ □ □     ← 第一个带金色外框的是「下一发」
└┘
■ 实心 = 实弹（LIVE）　□ 空心 = 空包（BLANK）　· 灰框带点 = 未知（仅多人客机）
```

底板宽度按三行里最长那行自动收缩，整体只占左下角一小块（约 200×45 像素），底色 24% 透明黑，亮场景里也能看清。

## 四、按键

| 键 | 作用 |
|---|---|
| `F7` | 轮询切换 OFF → PROB → NEXT → FULL → OFF |
| `F8` | 直切 OFF |
| `F9` | 直切 PROB |
| `F10` | 直切 NEXT |
| `F11` | 直切 FULL |
| `F` | NEXT 模式下触发一次揭示（多人客机不消耗次数） |
| `F5` | 光标救援：重设游戏自己的自定义光标 + 强制可见 |
| `F6` | 整块 HUD 开关（不影响计数） |

模式写入 mod 目录下的 `shell_hud_config.cfg`，下次启动记得住；多人模式下 `F` 的次数每局重置为 3。

热键与其它 mod 冲突时，ShellMods 会记进 `last_session.json` 的 `hotkey_conflicts`，管理器里也会提示。

## 五、日志与排查

- 统一日志：`_shellmods\modcore.log`（HUD 每行带 `[shellhud]` 前缀），管理器能直接看尾部 + 关键词过滤。
- 上次运行快照：`_shellmods\last_session.json` —— 版本、能力（`features`）、每个 mod 的加载结果与失败原因、热键冲突。
- 结构变化：游戏更新后若 API 找不到某个字段，HUD 不会崩游戏，但会提示一次「游戏结构已变」，并在日志里写明缺哪个字段；`last_session.json` 里对应能力会变成 `false`。

## 六、已知限制

- 绑定 v2.2.0.6 + Godot 4.1.1；游戏更新需要先等 ShellMods 的 `api.gd` 适配。
- 多人模式只显示本地玩家这一份数据（其他三人的弹仓不在本地进程里）。
- 多人客机的弹序是**部分**的：只有放大镜、逆变器、燃烧电话、以及已经打出去的那几发能被确定，其余位置一直是「未知」——游戏把真实顺序留在房主进程内，这是游戏本身的设计。
- 多人客机的数量靠事件推算，极端卡顿跨过整个互动时实 / 空各可能差 1，下一发打出会用锚点纠正。
- 只读游戏数据，不修改存档、不改游戏逻辑。

## 七、反馈

走 [Issues](https://github.com/shiyidzyk/ShellHUD/issues)，有 Bug 与功能建议两个模板。请附上：`_shellmods\modcore.log` 末尾约 30 行、游戏版本、你是单机还是多人（房主 / 客机）、当时的 HUD 模式与游戏语言。不处理与游戏本体、破解、激活工具相关的任何请求。

## 八、开源协议

以 **GNU General Public License v3.0**（SPDX：`GPL-3.0-only`）发布，全文见 [`LICENSE`](LICENSE)。版权归作者所有，协议只是授权，不是版权转让。

**你可以**：使用、复制、修改、分发，也可以收费分发（但不得对下游增加额外限制）。

**一旦分发修改版**（上传 GitHub、发压缩包、整合包、出售都算），你必须：继续以 GPL-3.0 授权；向接收者提供完整可运行的对应源码（含你的全部修改）；保留原有版权与协议声明并附 `LICENSE` 全文；明确标注你改过什么、什么时候改的。

只在本地自用、不发给任何人，则不受上述约束。GPL-3.0 第 11 条含明示专利授权与「就本项目发起专利诉讼即失去授权」条款；第 15、16 条是免责与责任限制的依据；协议授出**不可撤销**。

**署名请求（非强制）**：基于本项目做衍生版时，希望 README 里保留一行指向本仓库的链接。

---

## English

见 [README.en.md](README.en.md)。
