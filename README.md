# ShellHUD — 弹仓统计与顺序揭示

![License](https://img.shields.io/badge/license-GPL--3.0-blue)
![Version](https://img.shields.io/badge/version-1.1.2-green)
![Requires](https://img.shields.io/badge/requires-ShellMods%20API%20v1-3A70FF)
![Game](https://img.shields.io/badge/Buckshot%20Roulette-2.2.0.6-lightgrey)

适用游戏：Buckshot Roulette **2.2.0.6**（Steam / Windows）　｜　引擎：Godot 4.1.1
协议：**GPL-3.0**　｜　非官方作品，与游戏开发者无关联

简体中文　｜　[English](README.en.md)

> 这是 [ShellMods](https://github.com/shiyidzyk/ShellMods) 框架下的 mod，不能单独安装。`mod.json` 声明 ShellMods API v1，需由框架（ModCore 1.2.0+）加载才会出现在游戏里。
>
> 不依赖框架的 1.0.0 独立版仍在 [`v1.0.0`](https://github.com/shiyidzyk/ShellHUD/tree/v1.0.0) tag 与 [Nexus Mods](https://www.nexusmods.com/buckshotroulette/mods/16)。**两版不要同时安装**，会叠出两份 HUD。

---

## 免责声明

- 第三方非官方作品，与 Buckshot Roulette 的开发者 Mike Klubnika、发行方及 Steam 无隶属、合作或背书关系，未获授权。游戏名称与商标归各自权利人所有，此处仅用于说明兼容对象。
- 只读游戏进程内存中的数据，不修改存档、不改游戏逻辑；但它仍是注入式 mod，可能导致崩溃、卡死、与其他 mod 冲突，或在对局中被判定为作弊。后果由使用者承担。
- 多人对局会显示同桌玩家看不到的信息。请在同桌知情同意的前提下使用，或仅用于单机与好友局。
- 按现状提供，不附带任何明示或默示担保。

---

## 依赖

`mod.json` 中声明的能力：

```json
"api_version": 1,
"requires": ["health", "shell", "item"]
```

| 能力 | 用途 |
| --- | --- |
| `health` | 双方血量（命中判定、血量变化） |
| `shell` | 弹仓长度与序列（实弹 / 空包 / 剩余数、顺序揭示） |
| `item` | 道具事件（啤酒退膛计数、逆变器） |

多人对局额外使用 `mp_read`，不列入 `requires`：它是可选的，拿不到时只显示本地这份数据，不影响加载。

缺任一必需能力时，mod 不会被加载，`last_session.json` 中会写明原因；能力之后出现会自动重试。

「逆变」计数依赖框架的 `item_count()`：只有带这个方法的构建（v1.2.0 及以后）才能按道具数量判断。旧框架上会自动退回「弹仓第 0 发是否翻转」的判定，手铐、手锯这类会重排弹仓的操作可能被误计为一次逆变。

## 安装

1. 先按 [ShellMods](https://github.com/shiyidzyk/ShellMods#readme) 的说明装好框架（跑它的 `install.cmd`）。
2. 把 `hud.gd`、`mod.json`、`mod.api.json` 放进 `_shellmods\mods\shellhud\`；或在管理器里导入这个仓库的 zip。
3. 启动游戏，或打开管理器 `_shellmods\manager\manager.cmd`，确认 ShellHUD 为「已启用 · 运行正常」。

```
Buckshot Roulette_windows\
├─ Buckshot Roulette.exe
├─ override.cfg                       ← 由 ShellMods 的 install.cmd 写成唯一一行 ModCore=
└─ _shellmods\
   ├─ core.gd  api.gd  mods.json  modcore.log
   ├─ mods\
   │  └─ shellhud\
   │     ├─ hud.gd
   │     ├─ mod.json                  ← id、版本、入口、requires
   │     ├─ mod.api.json              ← 声明按 ShellMods API 写
   │     └─ shell_hud_config.cfg      ← 首次运行生成，记录当前模式
   └─ manager\                        ← 管理器（可选）
```

**从 1.0.0 独立版迁移**：删掉游戏目录里的 `ShellHUD\` 文件夹，再跑一次 ShellMods 的 `install.cmd`（它会清掉 `override.cfg` 里旧的 `ShellHUD=` 行）。

## 功能

**统计行（常显）**

`弹仓　实弹 3　空包 1　共 4 发` —— 当前弹仓剩余实弹、空包与总数。

**累计行（常显）**

`已打 实5/空4`、`你挨 2`、`恶魔挨 1`、`逆变 1`、`啤酒 2`；多人对局中「恶魔挨」显示为「对手挨」。

「逆变」按玩家侧逆变器的数量减少计数：每少一个 `+1`。手铐、手锯这类会重排弹仓的操作不再计入。

**语言与字体**：跟随游戏当前语言实时切换，无需重启；覆盖游戏使用的 15 种语言，未识别的语言按英文显示。

**清零时机**：普通模式从第 1 回合装填开始计，到你死亡或获胜为止；Double or Nothing 计到死亡为止；退出游戏不保存。

**揭示行（按模式显示）**

| 模式 | 显示内容 | 单机 | 多人房主 | 多人客机 |
| --- | --- | --- | --- | --- |
| OFF | 无 | √ | √ | √ |
| PROB | `下一发实弹概率 75%` | 常显 | 常显 | 常显 |
| NEXT | `下一发：实弹` / `下一发：空包` | `F` 触发，3 秒，次数不限 | `F` 触发，3 秒，整场 3 次 | 常显；第 0 发已知时给出答案，未知写「未知」，不消耗次数 |
| FULL | 整条弹仓的方块序列 | 常显 | 常显 | 常显；已知画实心/空心，未知画灰框带点 |

```
┌┐
│■│ □ ■ □ □     ← 金色外框标记的是「下一发」
└┘
■ 实心 = 实弹　□ 空心 = 空包　· 灰框带点 = 未知（仅多人客机）
```

底板宽度取三行中最长一行的宽度，整体占左下角约 200×45 像素，底色 24% 透明黑。

## 按键

| 键 | 作用 |
| --- | --- |
| `F7` | 循环切换 OFF → PROB → NEXT → FULL → OFF |
| `F8` / `F9` / `F10` / `F11` | 直接切到 OFF / PROB / NEXT / FULL |
| `F` | NEXT 模式下揭示一次（多人客机不消耗次数） |
| `F5` | 光标救援：重设游戏自定义光标并强制可见 |
| `F6` | 开关整块 HUD（计数继续进行） |

模式写入 mod 目录下的 `shell_hud_config.cfg`，下次启动保留；多人对局中 `F` 的次数每局重置为 3。
热键与其他 mod 冲突时，ShellMods 会记进 `last_session.json` 的 `hotkey_conflicts`。

## 日志与排查

- 统一日志：`_shellmods\modcore.log`，本 mod 的行带 `[shellhud]` 前缀；管理器可查看尾部并按关键词过滤。
- 上次运行快照：`_shellmods\last_session.json` —— 版本、能力表、各 mod 的加载结果与原因、热键冲突。
- 游戏更新导致字段缺失时，HUD 不会崩溃游戏，会提示一次「游戏结构已变」并在日志中写明缺失字段；对应能力在 `last_session.json` 中变为 `false`。

## 已知限制

- 绑定 2.2.0.6 + Godot 4.1.1；游戏更新后需等 ShellMods 的 `api.gd` 适配。
- 多人对局只显示本机数据，其他玩家的弹仓不在本地进程中。
- 多人客机的弹序是部分的：只有放大镜、逆变器、燃烧电话与已打出的弹丸可确定，其余位置始终为「未知」，真实顺序保留在房主进程内。
- 多人客机的数量由事件推算，极端卡顿跨过整个互动时实弹/空包可能各差 1，下一发打出时以长度锚点纠正。

## 相关项目

- [ShellMods](https://github.com/shiyidzyk/ShellMods) — 本 mod 所依赖的框架。
- [ShellHUD Trainer](https://github.com/shiyidzyk/ShellHUD-Trainer) — 同作者的调试用修改器。

## 反馈

走 [Issues](https://github.com/shiyidzyk/ShellHUD/issues)，有 Bug 与功能建议两个模板。请附上：`_shellmods\modcore.log` 末尾约 30 行、游戏版本、单机还是多人（房主/客机）、当时的 HUD 模式与游戏语言。

## 许可

GPL-3.0-only，全文见 [`LICENSE`](LICENSE)。分发修改版时须继续使用 GPL-3.0、提供完整对应源码、保留版权与协议声明，并说明改动内容与时间。
