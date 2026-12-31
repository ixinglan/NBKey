# NBKey

> 在系统快捷键之上，再加一层自定义组合。

macOS 的键盘快捷键只能绑「键盘组合」。但有些操作，用**鼠标 + 修饰键**触发才是最顺手的 ——
比如「按住 Control 点一下鼠标左键就切到上一个桌面」。

NBKey 是一个纯菜单栏（不出现在 Dock）的小工具，它**拦截**你指定的组合键/鼠标键，
然后代为执行一个系统快捷键。不替代系统设置，只是补上系统本身组合不出来的那些操作。

## 下载

**[v1.0.2 更新说明](docs/release-notes/v1.0.2.md)** · 优化 Ctrl + 鼠标左右键切换桌面的响应速度，修复快速反向和连续点击时的漏切、排队问题。

到 [Releases](https://github.com/ixinglan/NBKey/releases/latest) 下载 `NBKey-x.y.z.dmg`，
打开后把 **NBKey.app** 拖进「应用程序」即可。

安装包为**通用二进制**（Apple Silicon + Intel），已用 Developer ID 签名并完成 Apple 公证，
双击即可打开。DMG 附带 `.sha256` 校验文件。

要求 **macOS 14.0 (Sonoma)** 或更高。

---

## 目录

- [一、功能](#一功能)
- [二、安装与首次使用](#二安装与首次使用)
- [三、界面导览](#三界面导览)
- [四、配置示例](#四配置示例)
- [五、快捷键](#五快捷键)
- [六、常见问题](#六常见问题)
- [七、技术实现](#七技术实现)
- [八、构建与自检](#八构建与自检)
- [九、发布流程](#九发布流程)

---

## 一、功能

| 能力 | 说明 |
|---|---|
| **自定义触发组合** | 支持键盘组合（任意键 + ⌃⌥⇧⌘fn）与鼠标组合（左/右/中/侧键 + 修饰键）；也可以直接「录制」 |
| **映射到系统快捷键** | 命中后模拟按下目标快捷键；目标键覆盖方向键、F1–F12、Esc、Tab、Return、Home/End、PageUp/Down 等 |
| **真正「拦截」原事件** | 命中时原始事件会被吃掉 —— 例如 ⌃+鼠标右键不会再弹出右键菜单，而是直接切换桌面 |
| **切换桌面** | ⌃← / ⌃→ 优先走系统快捷键。单击和同向连点立即投递，系统控制过渡动画。改绑或停用对应系统快捷键时改走 Dock 手势 |
| **多显示器** | 系统快捷键遵循 macOS 的显示器和空间设置。手势校验和边界反向处理会检查鼠标所在屏幕 |
| **边界不循环** | 已经在最左/最右桌面时不会绕回另一端 |
| **规则开关 / 冲突提示** | 每条规则可单独停用；触发组合重复时会明确标出「冲突」 |
| **规则持久化** | 保存在 `~/Library/Application Support/NBKey/rules.json` |

---

## 二、安装与首次使用

1. 下载 DMG（见上），打开后把 `NBKey.app` 拖进「应用程序」并启动。
   - 正式版已签名并公证，双击即可打开。
   - **若提示「无法验证开发者」**（自行构建、或拿到未公证的包），执行一次
     `xattr -dr com.apple.quarantine /Applications/NBKey.app`，
     或按住 Control 点击图标 → 「打开」。
2. 首次启动会请求**辅助功能（Accessibility）权限** —— 这是 macOS 对「监听并拦截全局键鼠事件」的硬性要求，
   没有它任何组合都拦不住。
   - 路径：**系统设置 › 隐私与安全性 › 辅助功能** → 勾选 NBKey。
   - 授权后**切回 NBKey 窗口**，它会自动重试启动引擎，不需要手动重启应用。
3. 菜单栏出现 NBKey 图标即表示已就绪。状态栏会显示「引擎运行中」。

> 应用没有 Dock 图标。所有操作都从菜单栏图标进入：**设置…** / **检查权限并重试引擎** / **打开诊断日志** / **退出**。

> ⚠️ **权限是跟签名绑定的**。换了签名方式（例如从自行构建的开发签名换成正式版签名、
> 或换了证书重新签名）之后，辅助功能里会认成一个「新的」应用，需要重新勾选一次。

---

## 三、界面导览

打开设置（菜单栏图标 → 设置…，或窗口内按 ⌘,）：

![设置界面](docs/images/settings-main.png)

自上而下五层：

1. **头部栏** —— 产品标识 + 副标题，右侧是全局主动作「新增规则」（⌘N）。
2. **状态区** —— 引擎与权限状态胶囊，右侧「重新检测」可强制重新检查权限并拉起引擎。
   未授权时会额外出现一条橙色横幅，内含「去开启权限 / 我已开启，重试」两个按钮。
3. **规则区** —— 每条规则一张卡片，左侧是「**触发 → 动作**」的键帽对照，右侧是开关与编辑/删除。
   - 卡片标题旁的灰色胶囊表示「已停用」，红色胶囊表示「触发组合重复」。
   - 规则为空时显示引导空态，不会留一块白板。
4. **应用快捷键区** —— 列出本应用自己的四个快捷键（⌘, / ⌘N / ⌘W / ⌘Q），
   省得「装完就忘了还能这么关窗口」。
5. **帮助区**（钉在窗口底部）—— 「没生效？先检查这两处」，点开就是两条最常踩的排查项。

界面全部使用系统语义色，深色模式自动跟随，无需单独设置：

![深色模式](docs/images/settings-dark.png)

新增/编辑规则时弹出编辑面板：

![规则编辑](docs/images/rule-editor.png)

面板分三块：**名称与启用** / **触发组合** / **执行动作**。两个组合区块的右上角都有实时键帽预览，
勾选修饰键时立刻能看到最终组合长什么样。触发组合重复时，面板底部会出现红色警示。

空态：

![空态](docs/images/settings-empty.png)

---

## 四、配置示例

### 示例 1：⌃ + 鼠标左键 → 切换上一个桌面（默认已带）

| 项 | 值 |
|---|---|
| 名称 | `Ctrl+鼠标左键 → 切换上一个桌面` |
| 触发组合 | 类型选「鼠标组合」，修饰键勾 **⌃**，按键 **左键** |
| 执行动作 | 修饰键勾 **⌃**，目标键选 **← 左方向键** |

作用：按住 Control 点鼠标左键 = 上一个桌面。原本的右键菜单不会再弹出（事件被吃掉了）。

### 示例 2：⌃ + 鼠标右键 → 切换下一个桌面（默认已带）

同上，把「左键」换成「右键」，「←」换成「→」。

### 示例 3：鼠标中键 → 调度中心

| 项 | 值 |
|---|---|
| 触发组合 | 类型「鼠标组合」，**不勾任何修饰键**，按键 **中键** |
| 执行动作 | 修饰键勾 **⌃**，目标键选 **↑ 上方向键** |

作用：按一下鼠标中键等于按 ⌃↑，弹出调度中心 / 显示所有窗口。
（中键、侧键允许不配修饰键单独使用；左/右键必须至少配一个修饰键，
否则会把所有普通点击都劫持掉。）

### 示例 4：⌃ + 鼠标中键 → 「应用窗口」

| 项 | 值 |
|---|---|
| 触发组合 | 修饰键 **⌃**，按键 **中键** |
| 执行动作 | 修饰键 **⌃**，目标键 **↓ 下方向键** |

### 自己加一条的步骤

1. 点右上角「**新增规则**」（或按 ⌘N）。
2. 填**名称**（必填，保存按钮在名称为空时是禁用的）。
3. 在「触发组合」里选类型：
   - **键盘快捷键** → 点「录制组合」然后按下你想要的键，或直接在下方勾修饰键 + 选目标键；
   - **鼠标组合** → 勾修饰键，再选左/右/中键。
4. 在「执行动作」里选目标键与修饰键 —— 右上角的键帽预览就是最终会发出去的组合。
5. 点「保存」。规则立即生效，无需重启。

> 想临时停用某条规则，直接用卡片右侧的开关，不用删掉。

---

## 五、快捷键

| 快捷键 | 作用 |
|---|---|
| ⌘N | 新增规则 |
| ⌘W | 关闭设置窗口 |
| ⌘Q | 退出 NBKey（设置窗口关闭状态下也可用） |
| ⌘, | 打开设置窗口（应用处于激活状态时） |
| ↩ / Esc | 编辑面板内：保存 / 取消 |

> NBKey 是后台菜单栏应用，系统不会自动为它挂标准快捷键，这些是应用自己注册的。
> 它们是**本地**快捷键：只在你正与 NBKey 交互时生效，不会去抢其它 App 的 ⌘W / ⌘Q。

---

## 六、常见问题

**Q：按了组合键，原来的右键菜单不弹了，但桌面没切换？**

先在鼠标所在屏打开调度中心，确认该方向还有桌面。再直接按 ⌃← 或 ⌃→，对照菜单栏「打开诊断日志」中的记录。

- `已投递系统快捷键` 表示 NBKey 已发出方向键。实际切换由 macOS 执行，边界处不会循环。
- 若想获得和实体键盘相同的连按行为，在「系统设置 › 键盘 › 键盘快捷键 › 调度中心」确认向左、向右移动一个空间分别启用 ⌃←、⌃→。
- 停用、改绑或无法识别某个方向的系统设置时，NBKey 对该方向使用 Dock 手势。此时连点可能需要等待动画结束。
- 多显示器下，「显示器具有单独的空间」会影响切换范围。

**Q：什么反应都没有？**

1. 看菜单栏图标 → 状态是否显示「引擎运行中」。若不是，点「检查权限并重试引擎」。
2. 确认 **系统设置 › 隐私与安全性 › 辅助功能** 里 NBKey 已勾选。改完系统设置**必须切回 NBKey 窗口**让它重试。
3. 菜单栏 →「打开诊断日志」，看 `engine.log`：
   - 完全没有新行 → 事件没进到 NBKey，多半是权限问题；
   - 有 `HIT sig=... ` → 拦截成功，问题在执行侧；
   - 频繁出现 `RECV sig=... 无匹配规则` → 引擎正常，但你的组合没匹配上，检查规则的修饰键是否勾对。

**Q：桌面切换没有动画，或者开了台前调度后「桌面没切、应用却换了」？**

先看系统的「减少动态效果」设置，再检查是否走到了 CGS 私有 API 直切的兜底路径。
请把 `engine.log` 里出现 `已用 CGS 兜底` 的前后几行一起提供，用于定位。

**Q：能映射到 ⌘C 这类字母键吗？**

当前版本的动作目标键限定在一组「常用系统键」（方向键、F1–F12、Esc/Tab/Return/Home/End/翻页键等），
原因是这组键的系统语义最稳定。字母/数字键在后续版本再考虑放开。

---

## 七、技术实现

### 7.1 整体结构

```
KeyLayer/
├── KeyLayer.xcodeproj
├── KeyLayer/
│   ├── main.swift              入口；自检分发；界面离屏快照
│   ├── AppDelegate.swift       启动、激活时重新检查权限
│   ├── AppState.swift          全局状态；窗口；⌘W/⌘Q 与主菜单
│   ├── Models.swift            规则/触发器/动作模型
│   ├── RuleStore.swift         规则持久化（JSON）
│   ├── EventTapEngine.swift    事件拦截、动作分发、空间读取、手势兼容和自检
│   ├── SpaceShortcut.swift     系统绑定识别、方向键事件和边界反向处理
│   ├── DesignSystem.swift      设计令牌与基础视觉组件
│   ├── SettingsView.swift      设置界面与规则编辑面板
│   ├── MenuBarController.swift 菜单栏图标与菜单
│   ├── Permissions.swift       辅助功能权限
│   ├── KeyCodes.swift          键名/键位符号映射
│   ├── Info.plist
│   └── NBKey.entitlements
└── tools/                      一次性验证探针（独立编译，不参与 App 构建）
```

### 7.2 桌面切换流程与方案演进

#### 旧方案（v1.0.1）· 模拟 Dock 滑动手势

```mermaid
flowchart TD
    A["CGEventTap 收到 Ctrl + 鼠标左键或右键"] --> B["命中桌面切换规则，拦截原事件"]
    B --> C{"已有切换正在进行？"}
    C -->|是| D["按顺序排队，最多 4 次，队满忽略本次"]
    C -->|否| E{"指针所在屏幕已到该方向的边界？"}
    E -->|是| F["停止本次切换，不绕回另一端"]
    E -->|否| G["记录当前桌面 ID"]
    G --> H["异步发送 Dock 手势<br/>Began → Changed × 3 → Ended<br/>4 次间隔各 40 ms，共约 160 ms"]
    H --> I{"每 60 ms 查询 WindowServer<br/>桌面 ID 已变化？"}
    I -->|是| J{"队列中还有请求？"}
    I -->|1.8 秒内未确认| K["重试短手势<br/>Began → Changed → Ended"]
    K --> L{"每 60 ms 再查一次<br/>桌面 ID 已变化？"}
    L -->|是| J
    L -->|再过 1.2 秒仍未确认| M["尝试用 CGS 直接切换"]
    M --> J
    F --> J
    J -->|否| N["结束"]
    J -->|是| O["取出最早的请求，等待 120 ms"]
    O --> E
```

#### 新方案（v1.0.2）· 优先使用系统快捷键

```mermaid
flowchart TD
    A["CGEventTap 收到键盘或鼠标按下"] --> B{"带 NBKey 标记？"}
    B -->|是| C["放行，避免递归"]
    B -->|否| D{"匹配启用规则？"}
    D -->|否| C
    D -->|是| E["拦截原事件，配对处理鼠标抬起"]
    E --> F{"目标是 ⌃← 或 ⌃→？"}
    F -->|否| G["通用键盘组合"]
    F -->|是| H{"对应方向启用默认绑定？"}
    H -->|否| I["Dock 手势，按空间 ID 校验"]
    H -->|是| J{"快速反向且仍处在原边界？"}
    J -->|否| K["投递方向键按下和抬起"]
    J -->|是| L{"原屏已离开边界？"}
    L -->|是| K
    L -->|超时、换屏或重排| M["取消尚未发出的回程键"]
    K -->|成功投递| N["macOS 处理连按、方向和动画"]
    K -->|创建事件失败| I
```

**当前实现**（macOS 27.2 已验证）

默认规则由 `RuleStore` 提供，`AppState` 将启用的规则交给 `EventTapEngine` 建立键盘和鼠标两份索引。
按住 Ctrl 点击左、右键时，命中签名分别为 `256`、`257`。只有动作恰好为 Ctrl 加左右方向键时，`HotkeyAction.spaceDirection` 才选择桌面切换路径。

1. 读取 `com.apple.symbolichotkeys` 的 79（向左）或 81（向右）。`enabled = 1` 且没有 `value` 代表内建绑定。若有显式设置，校验键码和修饰键。
2. 用 `.hidSystemState` 生成方向键按下、抬起事件，设置 `[.maskControl, .maskNumericPad, .maskSecondaryFn]`，写入防回灌标记，经 `.cghidEventTap` 投递。附加标志来自实体方向键，用户只需按住 Ctrl。NBKey 不额外按下或释放用户的 Ctrl。
3. 首次输入和同向连点直接交给系统。旧版每一格要发送四段间隔各 40 ms 的手势，再等待桌面 ID 变化。队列中还有请求时另外等待 120 ms。新路径没有这些等待。投递成功后也不按超时再发手势，以免重复切换。
4. 从最左或最右桌面刚向内移动时，系统可能仍按原来的边界判断快速回程键。仅在一秒内反向且仍处于该边界时，暂存尚未发出的回程键。每 16 ms 检查原屏的桌面位置，离开边界后放行。超时、桌面重排或换屏则取消。

以下保留早期方案和手势兼容路径的实现背景。

#### 阶段 0：全局 NSEvent 监听 —— 不行，因为它只能"旁听"

最初的直觉是用 `NSEvent.addGlobalMonitorForEvents`。但全局监听**只能观察事件，不能拦截** ——
事件照样会传给目标应用。于是 ⌃+鼠标右键会「既切换桌面、又弹出右键菜单」，
而「吃掉原始事件」正是这个产品最核心的诉求。

**结论：必须用 `CGEventTap` 的 active tap。** 命中时 `return nil` 即可吃掉事件，
这是唯一能同时做到「感知 + 拦截」的机制。

#### 阶段 1：旧版方向键事件缺少标志

早期 macOS 26 测试比较了多个事件源、Control 标志和用户标记。当时的测试未包含实体方向键自带的 `numericPad` 和 `secondaryFn`，因此未能证明系统拒绝所有合成的桌面快捷键。

在 macOS 27.2 的同一台 Mac 上，仅设 `.maskControl` 没有切换。保留相同的事件源和防回灌标记，补齐两个方向键标志后，左右均能切换。历史测试的结果仅适用于当时的事件构造方式。

#### 阶段 2：CGS 私有 API 直切 —— 能切，但行为不一致

早期版本尝试直接调用 WindowServer 的私有接口切换空间。

```swift
dlopen("SkyLight.framework")
CGSMainConnectionID()
CGSCopyManagedDisplaySpaces(cid)
CGSManagedDisplaySetCurrentSpace(cid, displayUUID, spaceID)   // CGSSetWorkspace 在 macOS 26 已移除
```

这条路径有两个限制。

1. **不经过 Dock**。它只更新 WindowServer 的记账。开启台前调度时观感就是
   **「桌面没切、应用却换了」** —— 正是用户一眼就能看出不对的那种错位。
2. **没有动画**，与系统行为不一致。

还发现了一个更隐蔽的副作用：它会让 Dock 的手势状态与真实空间**脱节**。
在「连续行走测试」里，8 步中有 7 步精确位移 ±1，**唯一跳 2 格的那一步，
正好紧跟在一次 CGS 直切之后**。也就是说 CGS 会污染紧接着的下一次手势操作。

（顺带一提：Hardened Runtime 下 `dlopen` 私有框架需要 entitlement
`com.apple.security.cs.disable-library-validation`，否则 library validation 会直接拦下。）

#### 阶段 3：合成 Dock 手势事件 —— 让系统走自己的手势管线

手势兼容路径通过合成「触控板三指横滑」的 Dock 手势事件切换空间。

```swift
// 私有 CGEvent 字段编号（来源：andrewyur/iss 与 WebKit 私有头文件，多年稳定）
kCGSEventTypeField = 55, GestureHIDType = 110, SwipeMotion = 123,
SwipeProgress = 124, SwipeVelocityX = 129, GesturePhase = 132, ...
事件类型：kCGSEventDockControl = 30，伴随 kCGSEventGesture = 29
HID 类型：kIOHIDEventTypeDockSwipe = 23，水平方向 = 1
相位：Began = 1 / Changed = 2 / Ended = 4（注意不是 1/2/3）
```

这些只是传给公开函数 `CGEventSetIntegerValueField` 的整数，**无需关闭 SIP、无需任何代码注入**。

事件流与真实手势保持一致：`Begin → Changed × N → End`，并且每个 Dock 事件都配一个伴随手势事件，
成对投递到 `.cgSessionEventTap`。

**结果**：系统按原生路径完成切换 —— 带动画、台前调度正确重排，与用户手指三指滑动完全等价。
CGS 直切退居「两道手势都失败之后」的最后兜底，正常路径完全不碰它。

#### 阶段 4（macOS 27 适配）：Dock 改读 IOHIDEvent 载荷

升级到 macOS 27 后，阶段 3 的做法**整套失效**：事件依然投递到位、系统也确实收到了，
但 Dock 一点反应都没有，日志里只剩「等待 1828ms 仍未变化，降级到下一策略」，
最后靠 CGS 兜底勉强能用（于是动画和台前调度都不对了）。

原因不在本项目：**macOS 27 改了 Dock 读取手势事件的方式** —— 它不再只看 CGEvent 上的私有字段，
而是改为读**挂在事件上的 `IOHIDEvent`（type = 23 DockSwipe）载荷**；只设字段、没挂载荷的事件会被
**静默丢弃**（没有任何错误返回，这是最难查的一点）。开源社区的 Mac Mouse Fix macOS 27 修复补丁
走的正是补挂载荷这条路。

实现方式是 dlopen SkyLight 私有框架，用 `SLEventSetIOHIDEvent` 把载荷挂上去，
**同样不需要关闭 SIP、不需要任何代码注入**：

```swift
// 载荷自身的关键字段（编号 = (type << 16) | index）
type = 23(DockSwipe)，motion = 1(水平)，flavor = 3(DockPrimary)
progress = 累计滑动距离（带方向符号）
phase 不放字段，塞进 options 的高 8 位：options = phase << 24
End 相位还要追加一个 type = 9 的 Velocity 子事件，Dock 靠它判定收尾惯性
```

**踩到的坑：方向是反的。** 挂上载荷后手势动了，但 progress 为正时空间往**左**走。
矩阵实测把变量隔离得很干净（7 变体 × 2 方向 = 14 次投递，零例外）：

| 变体 | 手势 R（progress>0） | 手势 L（progress<0） | 说明 |
|---|---|---|---|
| A 仅字段（对照） | ❌ 不动 | ❌ 不动 | 确认 macOS 27 真的不认字段了 |
| B 挂载荷·不取反 | 位移 **-1** | 位移 **+1** | 生效，但方向反 |
| **G 挂载荷·取反** | 位移 **+1** | 位移 **-1** | **方向正确 ← 采用** |
| G2 同 G 复跑 | +1 | -1 | 与 G 逐格相同，排除运气 |
| H 在 G 上再反「方向提示位 135」 | +1 | -1 | 与 G 相同 → **135 对方向毫无作用** |
| J/K 在 G 上改时间戳（置 0 / 取当前钟） | +1 | -1 | 与 G 相同 → **时间戳也不影响** |

结论：**方向由载荷 progress 的符号唯一决定，且 macOS 27 的符号约定与旧字段相反。**
实现上只翻载荷的 progress，CGEvent 字段保持 macOS 26 验证过的原样 —— 两层各用各自系统认的约定。

> 顺带纠正一条社区流传的说法：参考实现强调「必须保留源事件时间戳」，
> 但 J/K 变体证明**在这套投递方式下时间戳无关紧要**。选「原样不动」只是因为它与 macOS 26 最接近。
>
> 该轮测试中测得的空间 ID 变化时间落在 **742~762 ms**，与 macOS 26 时代正常路径的 700~780 ms 吻合。

代码按系统版本分岔：`macOS ≥ 27` 走「挂载荷 + 取反」，`macOS 26 及以前` 保持纯字段路径
（那条路是实测验证过的，没有理由去动它）。

### 7.3 兼容路径的手势参数

合成手势不是"发出去就行"，参数直接决定切一格还是切三格。以下都是实测标定：

| 参数 | 结论 |
|---|---|
| `progress` | **≈ 0.30 才稳定切一格**。参考实现原档的 `2.0` 会被 Dock 判为"用力甩动"而跨 2 格 |
| `velocity` | **必须为 0**。非 0 会放大位移 |
| 相位间隔 | **必须按真实节奏分次投递**（各相位间 `usleep(40ms)`）。把 Begin/Changed/End 挤在同一微秒内投递，同一组参数会出现「有时 1 格、有时 2 格」的不稳定结果 —— Dock 的状态机需要时间推进相位 |

### 7.4 可靠性设计

四道防线，都是被真实故障逼出来的：

**① 防合成事件回灌（防递归卡死）**

引擎合成的按键事件会再次进入事件 tap，如果不加识别，一旦用户配了「键盘触发 → 键盘动作」
就会无限递归。做法是给合成事件打上 `kCGEventSourceUserData` 标记，回调见到标记直接放行、不参与匹配。

```swift
private static let syntheticMarker: Int64 = 0x4E42_4B59   // "NBKY"
```

> 曾经还有一个布尔标志 `suppressingFeedback` 作为"兜底"，后来删掉了 ——
> 它包住的是同步执行段，而 tap 回调不会重入，读取时恒为 false，是个永远不会生效的**死代码**，
> 留着只会让人误以为多了一层防护。

**② 仅串行化兼容手势**

两轮 Dock 手势的相位交错可能导致跳格。手势执行期间最多排队 4 次，等待 Dock 复位的 120 ms 内也保持独占，避免新输入抢在已出队的手势前。每次执行前重新检查边界。

**③ 兼容手势的结果校验**

每 60 ms 查一次当前桌面，上限分别为 1.8 s（带动画）和 1.2 s（缩短手势）。起点不可读时仅投递一次手势。切换显示器、桌面顺序改变或读取失败时停止重试。两次手势均无效后，才重新核对起点并尝试 CGS 直切。

**④ 多显示器与边界**

`SpaceSnapshot` 在同一次查询中读取显示器标识、空间顺序和当前空间 ID。多屏下用鼠标所在显示器的 UUID 匹配 CGS。边缘处没有相邻桌面时不循环。普通系统快捷键由 macOS 自行控制边界。

### 7.5 排查技巧

如果出现「切换结果不符合预期」或「应用窗口杂乱交织」，**先查系统设置，别只盯代码**：

```bash
defaults read com.apple.dock | grep mru-spaces
# =1 → 「根据最近使用自动重排空间」开启。空间顺序会动态变化，切换目标与预期不符。

defaults read com.apple.WindowManager
# GloballyEnabled=1 → 台前调度开启。非当前窗口会收进左侧堆叠，观感是「应用杂乱交织」。
```

这两项是 macOS 空间行为不可预测最常见的根因。

### 7.6 快捷键与窗口的实现说明

NBKey 是 `LSUIElement` 应用，**系统不会自动为它挂标准快捷键** —— 没有菜单栏就没有"菜单项快捷键"可用。
所以 ⌘W / ⌘Q 是应用自己注册的，用**本地**事件监听器
（`NSEvent.addLocalMonitorForEvents`，而不是全局监听）：

- 本地监听只在本应用激活时收到事件 —— 绝不抢别的应用的 ⌘Q；
- 判定前会先剔除 `capsLock` / `numericPad` / `function` 等与语义无关的标志位，
  否则「大写锁定开着时 ⌘W 失灵」这种间歇故障会极难排查；
- 另外还补了一份最小 `NSApp.mainMenu`（⌘, / ⌘W / ⌘Q）作为保险。

### 7.7 界面设计

界面样式收敛在 `DesignSystem.swift` 里的设计令牌，两条硬规则：

- **颜色只用系统语义色**（`NSColor.controlBackgroundColor` / `secondaryLabelColor` / `separatorColor` …）——
  浅色 / 深色模式与用户自定义强调色全部自动跟随，不需要维护两套配色；
- **间距只用刻度值**（4 的倍数），避免 7 / 13 这类随手值导致卡片对不齐。

信息设计上最关键的一处：规则卡片把「触发 → 动作」渲染成**两组键帽**而不是一行文本。
用户核对的是「我按的组合」和「实际执行的操作」是否一致，两个视觉块比一行 `Ctrl+鼠标左键 → Ctrl+←` 好读得多。

---

## 八、构建与自检

### 构建

日常开发（Debug，只编本机架构；**必须用开发签名，不要用 ad-hoc** ——
辅助功能权限是按签名绑定的，adhoc 签名每次构建都会让授权失效）：

```bash
cd KeyLayer
xcodebuild -project KeyLayer.xcodeproj -target KeyLayer -configuration Debug build \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=YES \
  CODE_SIGN_IDENTITY=<你的开发证书 SHA> \
  CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM=<你的 Team ID>
```

> 本机（Xcode 26 / macOS SDK 26 / Apple Silicon）完整的多架构 Debug 构建会因 `ONLY_ACTIVE_ARCH` 冲突失败，
> 上面这组参数是验证过的可用组合。

打发布包（Release + 通用二进制 + 签名 + 公证 + DMG）不用记这一长串命令，用脚本：

```bash
# 只签名（ad-hoc，任何人可跑；用户首次打开需去隔离）
./scripts/build-release.sh 1.0.0 ./dist

# 用 Developer ID 正式签名
SIGN_IDENTITY="Developer ID Application: <你的名字> (<TEAMID>)" \
  ./scripts/build-release.sh 1.0.0 ./dist

# 正式签名 + 公证（需要 Apple ID 与 App 专用密码）
SIGN_IDENTITY="Developer ID Application: <你的名字> (<TEAMID>)" \
  APPLE_ID=you@example.com APPLE_APP_PASSWORD=xxxx-xxxx-xxxx-xxxx APPLE_TEAM_ID=<TEAMID> \
  ./scripts/build-release.sh 1.0.0 ./dist
```

脚本按「构建 → 校验 → 签名 → 公证 App → 打 DMG → 公证 DMG → 校验」的顺序执行，**任一步失败即中止**，
且带了几条断言，专防「静默发出一个坏包」：

- 产物里的版本号必须等于传入的版本号（防注入链路断掉后带着旧版本号发布）；
- 架构切片必须齐全（`lipo -archs` 实查，不是看参数）；
- 签名必须带 Hardened Runtime 标志与安全时间戳（缺任一项公证必失败，但 `codesign` 不会报错）；
- entitlements 必须写入产物（否则 dlopen SkyLight 会被 library validation 拦死，
  表现是「能装、但一切都不工作」）；
- DMG 要**真挂载一次**，确认里面确实有 app 和 `Applications` 软链，且版本号正确。

### 空间快捷键回归

在仓库根目录运行以下离线测试。它只构造事件和桌面快照，不会切换桌面或修改系统设置。

```bash
mkdir -p KeyLayer/build
xcrun swiftc KeyLayer/KeyLayer/{SpaceShortcut,KeyCodes,Models,RuleStore}.swift \
  tools/space_shortcut_tests.swift -o KeyLayer/build/space-shortcut-tests
KeyLayer/build/space-shortcut-tests
```

### 自检

以下应用内自检通过**请求文件**触发（不用启动参数：实测经 LaunchServices 启动时
`--args` 不一定能透传到 `CommandLine.arguments`，自检会静默不执行）。
注意必须用 `open -n` 启动，让自检继承 NBKey 自己的辅助功能授权；
直接从终端跑 bundle 内的二进制，责任进程是终端、`AXIsProcessTrusted()` 为 false，
合成事件全部失效 —— 那是**环境假阴性**，不能据此判断功能坏了。

```bash
L=~/Library/Application\ Support/NBKey

# 空间切换端到端（推荐）：**按磁盘上用户真实配的规则**合成触发 → 由运行中的实例处理 → 读真实空间 ID 判位移
printf 'e2euser' > "$L/selftest.request" && open -n /tmp/nbkeydevid/NBKey.app

# 空间切换端到端（旧版）：写死合成 Ctrl+鼠标点击（规则不是 Ctrl 时测不到东西，仅作兼容保留）
printf 'e2e'   > "$L/selftest.request" && open -n KeyLayer/build/Debug/NBKey.app

# Dock 手势载荷矩阵（macOS 27 定位用：一次跑完所有载荷变体，用「空间 ID 真的变了没有」挑出可用那个）
printf 'swipe' > "$L/selftest.request" && open -n /tmp/nbkeydevid/NBKey.app

# 防回灌标记验证（带阳性对照：不带标记应切一格、带标记应完全不动）
printf 'guard' > "$L/selftest.request" && open -n KeyLayer/build/Debug/NBKey.app

# 快速连按压测（从边缘开始，按可用空间连按 2 或 3 下，记录目标空间 ID 的到达时间）
printf 'burst' > "$L/selftest.request" && open -n KeyLayer/build/Debug/NBKey.app

# 快捷键验证（合成真实 ⌘W / ⌘Q，观察窗口是否关闭、进程是否退出）
printf 'keys'  > "$L/selftest.request" && open -n KeyLayer/build/Debug/NBKey.app

# 设置界面离屏快照（浅色/深色 + 空态 + 帮助展开 + 编辑面板）
printf 'ui'    > "$L/selftest.request" && open -n KeyLayer/build/Debug/NBKey.app
```

> **`e2euser` 为什么比 `e2e` 可信**：`e2e` 里写死合成「Ctrl+鼠标」。
> 用户一旦把规则改成 Shift+鼠标，写死的事件**没有任何规则会响应**，
> 自检却照样跑完并输出一段像模像样的日志 —— 那是在测一个不存在的东西。
> `e2euser` 改为直接读 `rules.json`，挑出一条「启用中 + 鼠标触发 + 切换桌面动作」的规则，
> 合成**用户真正要按的那个组合**，并带**阴性对照**（去掉修饰键的裸点击 → 期望空间完全不动，
> 以证明后面那次移动确实是规则驱动的）。

### 在受限 shell 里构建（`-disable-sandbox`）

如果构建环境本身处在 macOS 沙箱里（例如被 IDE / 宿主进程包着跑），Xcode 27 的工具链会失败：

```
error: external macro implementation type 'SwiftUIMacros.StateMacro' could not be found
       for macro 'State()'; 'swift-plugin-server' produced malformed response
sandbox-exec: sandbox_apply: Operation not permitted
```

真实原因是 **Swift 编译器要把宏插件服务放进自己的沙箱里运行，而沙箱不能嵌套** ——
所有 `@State` 之类宏展开都会失败，报错看起来却像代码写错了。加一个开关即可绕过：

```bash
# 只影响「编译器怎么给宏插件开沙箱」，不改变产物
xcodebuild ... OTHER_SWIFT_FLAGS="-disable-sandbox"
```

在普通终端或 Xcode 图形界面里构建**不需要**这个开关（那里没有外层沙箱）。

打包脚本已经把这件事做进去了：`scripts/build-release.sh` 先按标准参数构建，**识别出上面这个症状**
（日志里出现 `produced malformed response` 或 `sandbox_apply: Operation not permitted`）就自动加上
`-disable-sandbox` 重试一次，并把首次失败的原始日志另存为
`dist/xcodebuild-release.sandbox-attempt.log`。所以在沙箱 shell 里跑发布流程**不用记着加参数**，
而普通终端与 CI runner 不会命中这条分支，走的是与人工操作逐字相同的原始路径。
需要强制关闭插件沙箱时设 `SWIFT_DISABLE_SANDBOX=1`。

这样做的理由和脚本本身一样：**不能让"本地能不能构建"取决于某个人记不记得加一个参数** ——
一旦依赖人的记忆，本地跑通的和 CI 跑的就又变成两套东西了。

最小复现可以脱离整个工程验证：

```bash
printf 'import SwiftUI\nstruct V: View { @State var x = 1; var body: some View { Text("\\(x)") } }\n' > /tmp/m.swift
xcrun swiftc -typecheck -target arm64-apple-macos14.0 /tmp/m.swift            # 沙箱内：报宏错误
xcrun swiftc -disable-sandbox -typecheck -target arm64-apple-macos14.0 /tmp/m.swift   # 通过
```

### 让自检跑在「有辅助功能授权」的进程里

自检必须 `open -n` 经 LaunchServices 启动才能继承授权。麻烦的是：**重建一次二进制，
授权就可能失效**（TCC 对开发签名的应用按二进制指纹校验），于是每改一行代码都要去系统设置里重新勾一次。

绕开的办法是**重签一份副本、用 Developer ID 身份**——TCC 对 Developer ID 是按
「bundle id + 团队」校验的，所以只要 `/Applications` 里那份已授权，新副本直接继承：

```bash
cp -R KeyLayer/build/Release/NBKey.app /tmp/nbkeydevid/
codesign --force --options runtime --timestamp \
  --entitlements KeyLayer/NBKey.entitlements \
  --sign 5B2A7D0E419B7AD397294B243EB84F2F748A761B \
  /tmp/nbkeydevid/NBKey.app                # ← 用完整 SHA-1，短哈希会报 "no identity found"
open -n /tmp/nbkeydevid/NBKey.app          # AXIsProcessTrusted() == true，无需再授权
```

自检日志第一行都会打印 `AXIsProcessTrusted`：**它是 false 时下面所有结论都是环境假阴性**，
不要据此判断功能坏了。

结果写 `~/Library/Application Support/NBKey/selftest.log`，界面快照写到同目录的 `ui-snapshots/`。

**为什么值得这么做**：这些验证量的是**最下游的真实状态**，而不是"我发出了什么"。
- 空间切换 → 读 WindowServer 报告的当前空间 ID；
- 快捷键 → 看窗口的 `isVisible` 与进程是否真的退出；
- 界面 → 让 App 自己把视图树渲染成 PNG（`cacheDisplay(in:to:)`，**不需要「屏幕录制」权限**）。

其中「防回灌标记验证」特意配了**阳性对照**：先证明不带标记的事件确实能生效（说明实例在跑、链路是通的），
再验证带标记的事件确实被跳过。缺少阳性对照的话，"什么都没发生"既可能是标记生效，
也可能是实例压根没运行 —— 两种完全相反的解释会得出同一个结论。

> **⚠️ 界面快照必须自己补窗口底色。** `cacheDisplay(in:to:)` 只捕获**视图自己画的像素**，
> 窗口底色是 WindowServer 画的、不在视图绘制内容里。不补底就会留下大片 `alpha=0` 的透明像素，
> 后果非常隐蔽：看图器会把透明区按它自己的底色合成，深色快照看起来就像「文字整片消失了」。
> 修法是在视图内容下面铺一层当窗口底色（`windowBackgroundColor` 在该外观下的实际值）再合成，
> 并且**用 `NSImage.draw(from:operation:.sourceOver)` 显式指定合成方式** ——
> `NSImageRep.draw(in:)` 是替换式绘制，源图的透明像素会把底色一起擦掉（表现是"补底代码跑了、产物依然透明"）。
> 自检里会打印"残留透明像素=N/总数"，只有 `0` 才算真的补上了。
> 这个坑值得单独记一笔：仅凭"某个角落像素是 255"会得出**假阳性**结论 ——
> sheet 那张整幅都被内容覆盖，角落自然不透明，看着就像补底生效了。

### 本机实测结果

macOS 27.2，双显示器，鼠标所在屏有三个桌面，台前调度开启。通过系统事件流合成 Ctrl + 鼠标按下和抬起，由运行中的 NBKey 处理已有规则。计时从首次鼠标按下开始，到 WindowServer 报告目标空间 ID 为止，采样间隔约 8 ms。该指标包含系统过渡时间，不能衡量动画首帧或帧率。

| 操作 | v1.0.1 手势路径 | v1.0.2 系统快捷键路径 |
| --- | --- | --- |
| Ctrl + 右键，单次向右一格（同两段路径） | 734、758 ms | 597、604 ms |
| Ctrl + 左键，间隔 120 ms 连点两次，从最右到最左 | 1,629 ms | 680 ms |
| Ctrl + 右键，间隔 120 ms 连点两次，从最左到最右 | 未测 | 704 ms |
| 两端继续向外点击 | 未测 | 两侧均停在原桌面 |
| 两端向内点击，120 ms 后反向 | 未测 | 两侧均先离开再返回，分别用时 1,162 和 1,164 ms |

这些数据来自单机的少量样本。系统可能合并连续输入的过渡动画，连按应按最终位移判断。


macOS 26（阶段 3 落地时）：

| 验证项 | 结果 |
| --- | --- |
| 空间切换端到端 | ✅ 位移正好 1 格，首个变化 +711 ms，走「原生手势管线」 |
| 连按 3 下 | ✅ 位移正好 3 格（不丢不重） |
| 防回灌标记（带阳性对照） | ✅ 不带标记切 1 格 / 带标记完全不动 |
| ⌘W / ⌘, / ⌘N / Esc | ✅ 窗口关闭 / 重新打开 / 面板弹出 / 面板取消 |
| ⌘Q | ✅ 进程真实退出（日志无失败行 + 无崩溃报告 + 仅剩用户自己的实例） |
| 界面快照 | ✅ 6 组 14 张，补底后残留透明像素 0 |
| 规则文件未被自检污染 | ✅ `rules.json` md5 前后一致 |

macOS 27（阶段 4 适配后，26A428）：

| 验证项 | 结果 |
| --- | --- |
| 载荷矩阵（7 变体 × 2 方向） | ✅ 14 次投递零例外；A 对照组两方向全 ❌（证明诊断成立） |
| 载荷矩阵成功率 | ✅ 14/14 生效，首个变化 742~762 ms |
| 测量装置阳性对照 | ✅ CGS 直切确实被检出（说明上面的 ❌ 是真不动，不是读不出） |
| 真实规则端到端（⇧ + 鼠标左键 → ⌃←） | ✅ 空间 4→3，位移 -1，+684 ms，走「原生手势管线（带动画）」 |
| 真实规则端到端（⇧ + 鼠标右键 → ⌃→） | ✅ 空间 3→4，位移 +1，+708 ms，走「原生手势管线（带动画）」 |
| 阴性对照（去掉修饰键的裸点击） | ✅ 两条规则下空间都完全未动 |
| `engine.log` 路径 | ✅ 修复后不再出现「手势管线未生效，已用 CGS 兜底」 |

---

## 九、发布流程

发布会话：推一个 `v*` 标签，GitHub Actions 自动构建、签名、公证、打包 DMG 并创建 Release。

```bash
git tag v1.0.0 && git push origin v1.0.0
```

### 流水线做了什么

`.github/workflows/release.yml` 在 **`macos-26`** runner 上跑（默认 Xcode 26.6，与本机同版本），
步骤：检出 → 脚本编码预检 → 存档工具链信息 → 解析版本号 → 导入证书 → 准备公证凭据 →
调用 `scripts/build-release.sh` → 上传 artifact → 创建/更新 Release。

几个刻意的选择：

- **版本号来自 tag**：`CFBundleShortVersionString` 由 tag 注入（`v1.0.0` → `1.0.0`），
  `CFBundleVersion` 用 CI 的运行序号（单调递增）。不依赖手改文件，也就不会出现「tag 是 1.2.0、app 里写着 1.0」。
- **签名挪出 xcodebuild**：工程里是 `CODE_SIGN_STYLE=Automatic`，CI 上没有开发者账号会直接失败。
  改成构建时 `CODE_SIGNING_ALLOWED=NO`、构建完自己 `codesign`，本地与 CI 因此能跑**同一份脚本**。
- **App 与 DMG 都公证 + staple**：只公证 DMG 的话，用户把 app 拖出来之后那张票据并不跟随，
  离线环境下 Gatekeeper 仍会拦。
- **用系统自带 `hdiutil` 而不是 `create-dmg`**：少一个 brew 依赖、少一两分钟，换来确定性。
- **没签名就不发 Release**：读不到 `BUILD_CERTIFICATE_BASE64` 时照常构建、上传 DMG artifact，
  但**跳过创建 Release** —— ad-hoc 包用户下载后要手动 `xattr` 去隔离，不该当正式版发出去。
- **构建前先跑脚本编码预检**（`scripts/check-shell-encoding.sh`，0.2 秒）：见下面「踩过的坑」。

### 需要配置的 Secrets

不配也能跑（自动降级为 ad-hoc 签名 + 不创建 Release）。配齐后产物双击即开：

| Secret | 说明 |
| --- | --- |
| `BUILD_CERTIFICATE_BASE64` | `Developer ID Application` 证书导出的 `.p12`，base64 后的内容 |
| `P12_PASSWORD` | 导出 `.p12` 时设的密码 |
| `KEYCHAIN_PASSWORD` | 任意随机串，仅用于 CI 里的临时钥匙串 |
| `APPLE_ID` | Apple ID 邮箱 |
| `APPLE_APP_PASSWORD` | [appleid.apple.com](https://appleid.apple.com) 生成的 App 专用密码 |
| `APPLE_TEAM_ID` | 团队 ID（本仓库为 `3RW8JYPKDG`） |

> **⚠️ 别配错仓库。** Secrets 是**仓库级**的：配在别的仓库（比如 `ixinglan/CrossTerminal`）里，
> 本仓库一点都读不到 —— 流水线里 `CERT_BASE64` 会是空字符串，然后**静默**降级成 ad-hoc 签名，
> 只在日志里留一句"未配置 BUILD_CERTIFICATE_BASE64"。配完务必核对一次：
>
> ```bash
> gh secret list -R ixinglan/NBKey    # 应该看到 6 个
> ```

用 gh CLI 配（比在网页上点选更不容易配错仓库）：

```bash
R=ixinglan/NBKey

# 1) 导出 Developer ID 证书（含私钥）。**指定证书名**，否则会把 Apple Development /
#    Apple Distribution 一起导进去。全名用下面这条查：
#      security find-identity -v -p codesigning
security export -t identities -f pkcs12 -P '<给p12设的密码>' \
  -o /tmp/nbkey-devid.p12 \
  "Developer ID Application: jianqiang zhao (3RW8JYPKDG)"

# 2) 写入 6 个 Secret（不加 -b 会交互式读取输入，粘进去即可；值不会回显）
gh secret set BUILD_CERTIFICATE_BASE64 -R "$R" -b "$(base64 -i /tmp/nbkey-devid.p12)"
gh secret set P12_PASSWORD            -R "$R"   # 上一步 p12 的密码
gh secret set KEYCHAIN_PASSWORD       -R "$R"   # 任意随机串，仅 CI 临时钥匙串用
gh secret set APPLE_ID                -R "$R"
gh secret set APPLE_APP_PASSWORD      -R "$R"   # App 专用密码
gh secret set APPLE_TEAM_ID           -R "$R" -b 3RW8JYPKDG

# 3) 核对，然后销毁本地私钥
gh secret list -R "$R"
rm -P /tmp/nbkey-devid.p12
```

<details>
<summary>也可以改用 App Store Connect API Key（不受双重认证影响）</summary>

用这三项代替 `APPLE_ID` / `APPLE_APP_PASSWORD` / `APPLE_TEAM_ID`（签名证书那三项仍然需要）：

- `APPLE_API_KEY_P8`（`.p8` 文件 base64 后的内容）
- `APPLE_API_KEY_ID`
- `APPLE_API_ISSUER_ID`

</details>

### 踩过的坑：变量后面紧跟中文标点

`scripts/build-release.sh` 里有一处 `step "1/7 构建（Release, $ARCHS）"` —— 变量 `$ARCHS`
后面**直接跟了一个全角右括号**。在 **UTF-8 区域**下 bash 会把那个多字节标点吞进变量名，
于是去找一个叫 `ARCHS）` 的变量；配合 `set -u` 就是一句 `unbound variable` 直接把脚本中止在那一行。

阴险的地方在于：**本机 shell 默认没有 `LANG`/`LC_*`（C 区域）时完全正常**，
而 CI runner 会给步骤注入 UTF-8 区域 —— 本地跑一百遍都不会重现，
症状还只是日志里一句乱码（曾经整个 run 只花 18 秒就"红"了，看着像哪一步都没跑）。

修法是给变量加花括号明确边界（`${ARCHS}）`）或把变量挪到句尾；另外补了
`scripts/check-shell-encoding.sh` 做静态扫描，CI 每次构建前先跑它，让这类写法进不了主干。

> 同一批修掉的还有一个孪生问题：脚本最后那行 `AUTHORITY=$(codesign -dvvv … | grep '^Authority' …)`。
> ad-hoc 签名**没有 `Authority=` 行**，`grep` 零匹配返回 1，`set -o pipefail` 会让脚本在
> **已经成功产出 DMG 之后**把整条流水线判为失败。判据用退出码，所以这种"假失败"同样致命。

### 重发同一个版本

改了说明、或先发了 ad-hoc 版之后补上证书想重签，不用删 tag：
到 Actions 手动触发 `Release` 工作流、填上目标 tag，脚本会切到该 tag 的代码重新构建，
并以 `--clobber` 覆盖 Release 资产。

---

## 已知限制

- 动作目标键限定在「常用系统键」集合内（方向键 / F1–F12 / Esc / Tab / Return / Home / End / 翻页键等），
  暂不支持映射到字母数字键。
- 系统快捷键路径需要启用对应方向的 ⌃← / ⌃→ 默认绑定。无法识别、停用或改绑时使用手势兼容路径，连续操作可能较慢。
- 使用了 WindowServer 的私有接口（Dock 手势字段编号、SkyLight 的 CGS 接口），
  仅适用于本地自用，**不能上架 App Store**；系统大版本升级后需要重新验证。
- 签名更换（重装、换证书）后，之前授予的辅助功能权限会失效，需要重新授权。
