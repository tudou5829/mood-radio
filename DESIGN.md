# 心情电台 - 自适应情绪音景菜单栏工具

## 项目概述

心情电台是一个 Mac 菜单栏工具，通过感知用户的当前应用使用行为、时间、天气等上下文信息，自动播放与之匹配的情绪音景。它不是传统的白噪音工具，而是一个**情绪陪伴系统**——通过声音为用户的 Mac 使用体验注入情感温度。

### 核心价值主张
- **不是解决问题，而是创造感受**
- **卖的不是功能，是情绪价值**
- **通过声音让 Mac 使用体验更有温度**

### 差异化定位
与现有竞品（Endel、Brain.fm、Noizio等）不同，心情电台：
1. **感知用户行为**：通过前台应用、活跃度、时间等信号推断用户情绪状态
2. **菜单栏原生体验**：存在但不侵入，轻量级交互
3. **情绪陪伴定位**：不卖"专注"、"助眠"等功能性概念，卖"午后雨声"、"深夜便利店"等场景感受

## 整体架构

```
┌─────────────────────────────────────────────────┐
│                   菜单栏 UI                       │
│          🎵 正在播放 · 午后咖啡馆 · 12:34         │
│     ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐      │
│     │ 暂停 │  │ 切换 │  │ 模式 │  │ 设置 │      │
│     └──────┘  └──────┘  └──────┘  └──────┘      │
├─────────────────────────────────────────────────┤
│               决策引擎（状态机）                    │
│   输入：用户状态 + 时间 + 天气 + 历史偏好          │
│   输出：当前播放的音景组合                          │
├─────────────────────────────────────────────────┤
│                  感知层                           │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌────────┐ │
│  │前台应用  │ │键盘活动 │ │时间/天气 │ │电源状态│ │
│  │监听     │ │频率     │ │获取     │ │监听    │ │
│  └─────────┘ └─────────┘ └─────────┘ └────────┘ │
├─────────────────────────────────────────────────┤
│                  音频引擎                         │
│  ┌──────────────┐  ┌──────────────┐             │
│  │ 本地音景库    │  │ Apple Music  │             │
│  │ (内置白噪音)  │  │ (可选集成)   │             │
│  └──────────────┘  └──────────────┘             │
└─────────────────────────────────────────────────┘
```

## 第一层：感知层 - 用户正在做什么

### 1.1 前台应用感知

```swift
// NSWorkspace 监听当前活跃应用
NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didActivateApplicationNotification
) { notification in
    if let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
        let bundleId = app.bundleIdentifier ?? ""
        let category = self.categorizeApp(bundleId)
        // category: .coding / .browsing / .writing / .communicating / .entertainment / .idle
    }
}
```

**应用分类映射表：**

| 类别 | Bundle ID 关键词 | 情绪推断 |
|------|-----------------|---------|
| 编码 | Xcode, VSCode, IntelliJ, Terminal, iTerm | 专注 / 深度思考 |
| 写作 | Pages, Word, Obsidian, Typora | 沉浸 / 安静 |
| 浏览 | Chrome, Safari, Arc | 漫游 / 轻度 |
| 沟通 | Slack, WeChat, DingTalk, Feishu | 社交 / 紧张 |
| 娱乐 | Spotify, YouTube, Bilibili | 放松 / 游离 |
| 设计 | Figma, Sketch, Photoshop | 创造 / 灵感 |

### 1.2 活跃度感知

```swift
// 通过 Quartz Event Tap 监听键盘/鼠标活动频率
let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue) | 
                              (1 << CGEventType.mouseMoved.rawValue)

let tap = CGEvent.tapCreate(
    tap: .cghidEventTap,
    place: .headInsertEventTap,
    options: .listenOnly,  // 只监听，不拦截
    eventsOfInterest: eventMask,
    callback: { proxy, type, event, refcon -> Unmanaged<CGEvent>? in
        // 统计每分钟按键/鼠标次数，判断活跃度
        return Unmanaged.passRetained(event)
    },
    userInfo: nil
)
```

**活跃度等级：**
- 🟢 高活跃（每分钟 > 50 次交互）→ 深度专注
- 🟡 中活跃（每分钟 10-50 次）→ 正常工作
- 🔴 低活跃（每分钟 < 10 次）→ 发呆 / 离开
- ⚫ 无活跃（> 5 分钟无操作）→ 可能在开会或休息

### 1.3 时间 + 环境感知

```swift
import CoreLocation
import WeatherKit  // macOS 13+

// 时间段
enum TimeOfDay {
    case dawn       // 5:00 - 8:00
    case morning    // 8:00 - 12:00
    case afternoon  // 12:00 - 18:00
    case evening    // 18:00 - 22:00
    case night      // 22:00 - 5:00
}

// 天气（可选，需要定位权限）
enum WeatherMood {
    case sunny     // 开朗
    case rainy     // 忧郁 / 安静
    case cloudy    // 平静
    case stormy    // 戏剧性
}
```

### 1.4 充电状态

```swift
// IOKit 检测电源状态
let isCharging = IOPSCopyPowerSourcesInfo()
    .flatMap { IOPSCopyPowerSourcesList($0)?.takeRetainedValue() }
    // ... 判断是否在充电
```

- 接电源 → 可能长时间使用，适合长音景
- 用电池 → 可能移动中，推荐轻量音景

## 第二层：决策引擎 - 现在应该放什么

### 2.1 状态模型

```swift
struct MoodState {
    let appCategory: AppCategory      // 前台应用类别
    let activityLevel: ActivityLevel  // 活跃度
    let timeOfDay: TimeOfDay          // 时间段
    let weather: WeatherMood?         // 天气（可选）
    let isCharging: Bool              // 电源状态
    let sessionDuration: TimeInterval // 本次使用时长
    let lastInteraction: Date         // 最后一次交互时间
}
```

### 2.2 决策矩阵

核心逻辑：**不是根据"功能需求"（如助眠、专注）选音乐，而是根据"情绪状态"选音景。**

```
                    │ 早晨      │ 下午      │ 晚上      │ 深夜
────────────────────┼───────────┼───────────┼───────────┼──────────
编码（高活跃）       │ 咖啡馆    │ 键盘雨    │ 篝火      │ 夜雨
写作（高活跃）       │ 森林鸟鸣  │ 图书馆    │ 烛光      │ 深夜电台
浏览（中活跃）       │ 阳台微风  │ 雨声      │ 窗外车流  │ 便利店
沟通（高活跃）       │ —（不打扰）│ —        │ —         │ —
无操作              │ 朝阳      │ 午后阳光  │ 夕阳      │ 星空
```

**关键设计决策：沟通类应用活跃时不播放**——你不想在跟老板视频会议的时候突然听到雨声。

### 2.3 状态机

```
┌──────────┐    用户打开编码工具    ┌──────────┐
│   空闲    │ ─────────────────→ │   专注    │
│ (ambient) │ ←───────────────── │ (deep)    │
└──────────┘    用户切回浏览器      └──────────┘
      │                                   │
      │ 用户 5 分钟无操作                   │ 活跃度持续高 > 30 分钟
      ↓                                   ↓
┌──────────┐                      ┌──────────┐
│   沉睡    │                      │   心流    │
│ (sleep)   │                      │ (flow)    │
└──────────┘                      └──────────┘
      │                                   │
      │ 用户回来操作                        │ 用户突然停顿
      ↓                                   ↓
┌──────────┐                      ┌──────────┐
│   唤醒    │                      │   喘息    │
│ (wake up) │                      │ (breathe) │
└──────────┘                      └──────────┘
```

每个状态对应一组音景参数：

```swift
enum MoodPhase {
    case ambient    // 空闲：轻柔环境音
    case deep       // 专注：稳定节奏
    case flow       // 心流：渐入佳境，音量微微降低不打扰
    case breathe    // 喘息：短暂的旋律片段
    case sleep      // 沉睡：极轻的白噪音
    case wakeUp     // 唤醒：温暖的过渡音
}
```

### 2.4 过渡逻辑（关键！）

**音景之间不能突然切换**，需要平滑过渡：

```swift
// 交叉淡入淡出，持续 10-30 秒
func transition(from current: Soundscape, to next: Soundscape, duration: TimeInterval = 15) {
    // 当前音景淡出
    animateVolume(of: current.player, from: currentVolume, to: 0, duration: duration)
    // 新音景淡入
    animateVolume(of: next.player, from: 0, to: targetVolume, duration: duration)
}
```

## 第三层：音景库 - 听什么

### 3.1 内置音景（离线可用，无需版权）

每个音景由 **基础层 + 纹理层 + 偶发层** 混合而成：

```swift
struct Soundscape {
    let name: String                          // "午后咖啡馆"
    let description: String                   // "阳光从窗户洒进来，远处有人在低声交谈"
    let baseLayer: AudioTrack                 // 咖啡馆环境底噪（循环）
    let textureLayer: [AudioTrack]            // 咖啡机声、翻书声（随机触发）
    let accentLayer: [AudioTrack]             // 偶尔的杯碟碰撞声（低概率触发）
    let tempo: Double                         // BPM 范围
    let warmth: Double                        // 0-1，越高越温暖（EQ 调整）
}
```

**音景清单（MVP 版本）：**

| 音景名 | 基础层 | 纹理层 | 偶发层 | 适用场景 |
|--------|--------|--------|--------|---------|
| 🌧️ 午后雨声 | 连续雨声 | 窗外雷声（远） | 雨滴打窗 | 下午写作 |
| ☕ 街角咖啡馆 | 咖啡馆底噪 | 咖啡机、翻书 | 杯碟声、低语 | 早晨编码 |
| 🔥 篝火之夜 | 木柴噼啪 | 蟋蟀声 | 夜风 | 晚上编码 |
| 🌲 森林清晨 | 鸟鸣 | 溪流 | 风吹树叶 | 写作/阅读 |
| 🌊 海浪 | 海浪循环 | 海鸥 | 远处汽笛 | 放松/冥想 |
| 🌃 深夜便利店 | 便利店底噪 | 收银机 | 门铃声 | 深夜工作 |
| 🌌 星空 | 极轻白噪音 | 偶尔风声 | — | 深夜空闲 |
| 📚 图书馆 | 寂静底噪 | 翻页声、键盘 | 椅子移动 | 白天写作 |

**音源获取方案：**
- [freesound.org](https://freesound.org) — CC0 协议免费音效
- 自己录制 — iPhone 录制真实咖啡馆/雨声
- AI 生成 — Stable Audio 或 MusicGen 生成无缝循环音景

### 3.2 本地音乐支持（MVP 优先）

支持用户导入本地音乐文件夹，让心情电台播放用户自己收藏的音乐。

```swift
// 扫描用户音乐库
class LocalMusicScanner {
    let supportedFormats: [String] = ["mp3", "aac", "wav", "flac", "m4a", "aiff"]
    
    func scanDirectory(_ url: URL) -> [MusicTrack] {
        // 1. 递归扫描目录下所有音频文件
        // 2. 使用 AVFoundation 提取元数据（标题、艺术家、专辑、时长）
        // 3. 按文件夹/专辑自动分组
        // 4. 返回可播放的音轨列表
    }
    
    func extractMetadata(from fileURL: URL) -> MusicTrack? {
        let asset = AVURLAsset(url: fileURL)
        // 提取 ID3 标签、封面图等
        return MusicTrack(url: fileURL, metadata: ...)
    }
}
```

**本地音乐的智能分类：**

用户导入的本地音乐需要自动分类到合适的播放场景：

```swift
enum MusicMood {
    case calm          // 安静/舒缓 → 适合写作、阅读
    case energetic     // 活力/节奏感 → 适合编码、工作
    case atmospheric   // 氛围/器乐 → 适合专注、冥想
    case vocal         // 有歌词 → 适合休闲、浏览
    case unknown       // 未分类 → 默认归入 calm
}

// 分类策略（按优先级）：
// 1. 文件夹命名（如 "专注音乐"、"工作BGM"）→ 用户自定义分类
// 2. 标签/流派元数据（如 Genre: Ambient, Classical）→ 自动分类
// 3. BPM 分析 → 低BPM(< 100) 归 calm，中BPM(100-130) 归 energetic，高BPM(> 130) 归 vocal
// 4. 无法判断 → 归 unknown，由用户手动标记
```

**UI 交互：**
```
┌─────────────────────────────────────┐
│  📁 本地音乐                        │
│                                     │
│  当前文件夹：~/Music/My Playlist     │
│  已扫描：127 首 · 8.2 小时           │
│                                     │
│  智能分类结果：                      │
│  ├─ 🌿 舒缓 (45首)  → 写作/阅读     │
│  ├─ ⚡ 活力 (38首)  → 编码/工作     │
│  ├─ 🎹 氛围 (32首)  → 专注/冥想     │
│  └─ 🎤 人声 (12首)  → 休闲          │
│                                     │
│  [更换文件夹]  [重新扫描]            │
└─────────────────────────────────────┘
```

### 3.3 开源音乐库（免费，无版权风险）

内置一批精选的 CC 协议/公共领域音乐，作为内置音景的补充：

| 来源 | 协议 | 内容类型 | 说明 |
|------|------|---------|------|
| [Free Music Archive](https://freemusicarchive.org) | CC BY / CC0 | 氛围、电子、器乐 | 最大的免费音乐库 |
| [Incompetech](https://incompetech.com) | CC BY | 背景音乐、配乐 | Kevin MacLeod 的海量作品 |
| [Bensound](https://bensound.com) | 免费版(需署名) | 商务、科技、氛围 | 适合工作场景 |
| [Pixabay Music](https://pixabay.com/music/) | Pixabay License | 全品类 | 免费商用，无需署名 |
| [Uppbeat](https://uppbeat.io) | 免费版 | 创意、科技、vlog | 质量高，有免费额度 |
| [ccMixter](http://ccmixter.org) | CC | 混音、器乐、人声 | 社区创作 |

**推荐的内置音乐包（MVP 版本）：**

精选 20-30 首适合工作场景的音乐，按情绪分类：

```
/music-pack
  /calm          — 安静舒缓（钢琴、原声吉他、弦乐）
    calm_01.mp3  — "雨后窗边" - 轻柔钢琴
    calm_02.mp3  — "午后散步" - 原声吉他
    calm_03.mp3  — "深夜书店" - 环境弦乐
    ...
  /energetic     — 活力节奏（电子、轻摇滚、节拍）
    energy_01.mp3 — "代码之舞" - Lo-fi 电子
    energy_02.mp3 — "晨间冲刺" - 轻快节拍
    energy_03.mp3 — "灵感闪现" - 创意电子
    ...
  /atmospheric   — 氛围空间（环境音、太空感、冥想）
    atmos_01.mp3  — "星际漂流" - 太空氛围
    atmos_02.mp3  — "森林深处" - 自然环境
    atmos_03.mp3  — "深海回响" - 水下氛围
    ...
```

**获取方案：**
1. 从 Pixabay Music / Free Music Archive 下载 CC0 音乐
2. 筛选 BPM 60-120 的工作友好型音乐
3. 统一转码为 256kbps AAC，控制包体大小（约 150-200MB）
4. 版权信息写入 `credits.json`

### 3.4 Apple Music 集成（后续迭代）

```swift
import MediaPlayer

// 请求 Apple Music 授权
SKCloudServiceController.requestAuthorization { status in
    if status == .authorized {
        // 可以搜索和播放 Apple Music 中的氛围音乐
        // 搜索关键词：ambient, lo-fi, focus, rain sounds
    }
}
```

Apple Music 集成作为后续迭代功能，需要用户有 Apple Music 订阅。

### 3.5 音乐来源优先级

心情电台的音乐来源按以下优先级加载：

```
1. 内置音景（白噪音/环境音）    → 始终可用，零配置
2. 开源音乐库（CC 协议音乐）    → 内置，开箱即用
3. 本地音乐文件夹（用户自选）   → 用户主动导入，个性化
4. Apple Music（后续迭代）      → 需要订阅，未来扩展
```

**播放策略：**
- 默认使用内置音景 + 开源音乐库混合播放
- 用户导入本地音乐后，优先播放本地音乐中匹配当前情绪的曲目
- 本地音乐不足时，回退到内置音景
- 支持用户设置偏好（"只播放本地音乐" / "混合播放" / "只播放音景"）

## 第四层：菜单栏 UI - 怎么呈现

### 4.1 菜单栏状态

```
默认状态：    🎵
正在播放：    🎵 · 午后雨声
切换中：      🎵 · · ·（三个点动画）
```

### 4.2 弹出面板

```
┌─────────────────────────────────┐
│                                 │
│   🌧️ 午后雨声                   │
│   "阳光从窗户洒进来"             │
│                                 │
│   ──●──────── 40%    🔊         │
│                                 │
│   ⏸️    ⏭️                      │
│                                 │
│   ────────────────────────────  │
│   📊 你今天的音景                │
│                                 │
│   09:00 ☕ 街角咖啡馆    45min   │
│   10:30 🌲 森林清晨     1h20m   │
│   13:15 🌧️ 午后雨声    进行中   │
│                                 │
│   ────────────────────────────  │
│   ⚙️ 设置                       │
│   🔄 手动切换                    │
│   🚫 暂停自动感知               │
│                                 │
└─────────────────────────────────┘
```

### 4.3 手动切换模式

自动感知是核心，但用户也可以手动选择：

```swift
// 用户手动选择后，暂停自动感知 30 分钟
@Published var autoMode: Bool = true
@Published var manualOverride: Soundscape? = nil
@Published var overrideExpiry: Date? = nil
```

## 第五层：技术栈选择

| 组件 | 技术选型 | 理由 |
|------|---------|------|
| 语言 | Swift | 与 CaffeineBar 一致，复用经验 |
| UI | SwiftUI + MenuBarExtra | macOS 13+ 原生菜单栏 API |
| 音频播放 | AVAudioEngine | 支持多轨道混合、淡入淡出、实时 EQ |
| 应用感知 | NSWorkspace | 系统 API，无额外依赖 |
| 活动感知 | CGEvent Tap | 低开销，只监听不拦截 |
| 天气 | WeatherKit | macOS 13+，需开发者账号 |
| 定位 | CoreLocation | 获取天气用，可选 |
| 数据持久化 | SwiftData / UserDefaults | 记录偏好和使用历史 |
| 最低系统 | macOS 13 (Ventura) | MenuBarExtra + WeatherKit |

## MVP 路线图

### Phase 1：能听（1-2 周）
- 菜单栏图标 + 弹出面板
- 内置 3-5 个音景（纯音频循环）
- 手动切换 + 音量控制
- 开机自启

### Phase 2：会听（1-2 周）
- 接入前台应用感知
- 接入活跃度感知
- 实现状态机自动切换
- 平滑过渡动画

### Phase 3：懂你（1-2 周）
- 接入时间 + 天气
- 一天音景回顾（时间线）
- 用户偏好学习（哪种音景你手动跳过 = 不喜欢）
- Apple Music 集成（可选）

## 设计原则

### "不打扰"是最高优先级

这个工具的价值在于"它在那里，但你几乎感觉不到它"。具体表现：

1. **音量永远不超过系统音量的 40%** —— 它是背景，不是主角
2. **检测到视频会议自动静音** —— 不能在 Zoom 里突然放雨声
3. **检测到用户播放音乐自动停止** —— Spotify 在播了，你就不需要音景
4. **状态切换频率有上限** —— 最短 5 分钟才能自动切换一次，避免"来回跳"

### 前台应用防抖设计

**绝对不能跟着前台应用实时切换，否则就是灾难。**

```swift
class ActivityTracker {
    var currentCategory: AppCategory = .idle
    var categoryStartTime: Date = Date()
    var pendingCategory: AppCategory? = nil
    var pendingStartTime: Date? = nil
    
    // 最短停留时间：决定是否真的切换了"状态"
    let minDwellTime: TimeInterval = 3 * 60  // 3 分钟
    
    func onAppChanged(to newCategory: AppCategory) {
        if newCategory == currentCategory {
            // 切回来了（比如代码→微信→代码），取消待定切换
            pendingCategory = nil
            pendingStartTime = nil
            return
        }
        
        // 新类别出现，开始计时
        if pendingCategory != newCategory {
            pendingCategory = newCategory
            pendingStartTime = Date()
        }
    }
    
    // 定时器每 30 秒检查一次
    func checkState() {
        guard let pending = pendingCategory,
              let startTime = pendingStartTime else { return }
        
        if Date().timeIntervalSince(startTime) >= minDwellTime {
            // 确认真的切换了，更新状态
            currentCategory = pending
            categoryStartTime = Date()
            pendingCategory = nil
            pendingStartTime = nil
            // 此时才触发音景过渡
            triggerSoundscapeTransition(to: currentCategory)
        }
    }
}
```

### 语义聚合设计

用户在 Xcode → Chrome → Terminal 之间频繁切换，表面是三个应用，实际意图是**同一个——写代码**。

```swift
enum AppCategory {
    case coding      // Xcode, VSCode, Terminal, iTerm, Chrome中的GitHub
    case writing     // Pages, Word, Obsidian, Typora
    case browsing    // Chrome(非开发), Safari, Arc
    case communicating // Slack, WeChat, DingTalk
    case entertainment // Spotify, YouTube, Bilibili
    case idle        // 无操作
}

// 关键：同类应用之间切换不算状态变化
func categorizeApp(_ bundleId: String) -> AppCategory {
    // Xcode → Terminal → Chrome(GitHub) → iTerm
    // 这四个切换来切换去，都是 .coding，音景不变
    let codingApps = ["com.apple.Xcode", "com.microsoft.VSCode", 
                      "com.apple.Terminal", "com.googlecode.iterm2"]
    if codingApps.contains(bundleId) { return .coding }
    // ...
}
```

### 渐进过渡设计

即使确认了状态真的变了，音景也不是瞬间切换，而是**缓慢漂移**：

```swift
func triggerSoundscapeTransition(to category: AppCategory) {
    let newSoundscape = selectSoundscape(for: category)
    
    // 过渡不是 0→1，而是渐进
    // 比如：当前"咖啡馆"音量从 40% → 20%，同时"雨声"从 0% → 30%
    // 整个过程持续 30-60 秒，用户几乎感觉不到切换点
    
    crossFade(
        from: currentSoundscape,
        to: newSoundscape,
        duration: 45.seconds,
        curve: .easeInOut
    )
}
```

### 稳定性窗口设计

一天中某些时段不应该切换音景，即使用户行为变了：

```swift
// 以下情况锁定当前音景，不响应状态变化
func isTransitionBlocked() -> Bool {
    // 1. 用户手动选择了音景 → 锁定 30 分钟
    if manualOverrideActive { return true }
    
    // 2. 当前音景播放不足 10 分钟 → 不切换
    if currentSoundscape.playDuration < 10.minutes { return true }
    
    // 3. 深夜时段（23:00-6:00）→ 降低切换灵敏度
    if isLateNight { return true }
    
    // 4. 用户过去 30 分钟内已经切换过 2 次 → 不再切换
    if recentTransitionCount >= 2 { return true }
    
    return false
}
```

## 竞品分析

### 直接竞品：Endel
- **相似点**：AI 自适应音景，根据时间、天气、心率等输入生成个性化声音
- **差异点**：
  1. Endel 定位功能性（专注/放松/睡眠），心情电台定位情绪陪伴
  2. Endel 需要 Apple Watch 发挥最大价值，心情电台通过前台应用感知零门槛
  3. Endel 是独立 App 窗口，心情电台是菜单栏原生体验
  4. Endel 订阅制 $72/年，心情电台可考虑免费开源或一次性买断

### 间接竞品
- **Noizio/Dark Noise**：手动白噪音，不智能
- **Apple 背景音**：系统内置，功能极简，藏在设置深处
- **Brain.fm**：功能性音乐，科学背书但订阅制

### 竞争优势
1. **唯一感知用户行为的音景工具**：Endel 用心率，但不知道你在写代码还是在开会
2. **场景语言命名**：用"午后雨声"而非"Focus"，更有画面感
3. **情绪陪伴定位**：不卖功能卖感受，避免用户算账
4. **菜单栏原生体验**：存在但不侵入，轻量级

## 风险评估

### 技术风险
- **CGEvent Tap 权限**：需要辅助功能权限，用户可能拒绝
- **音频播放延迟**：AVAudioEngine 在低延迟场景下可能有性能问题
- **电池消耗**：持续监听应用和活动可能增加功耗

### 市场风险
- **Endel 跟进**：如果 Endel 加上应用感知功能，差异化优势减弱
- **用户习惯**：用户可能习惯手动选择音景，不信任自动切换
- **音景质量**：内置音景如果质量不高，影响用户体验

### 缓解策略
- 提供详细权限说明和引导
- 优化音频播放性能，提供低功耗模式
- 持续迭代音景库，提供用户反馈机制
- 强化情绪陪伴定位，与 Endel 形成差异化

## 成功指标

### 用户参与度
- 日活跃用户数（DAU）
- 平均每日使用时长
- 音景切换频率（手动 vs 自动）

### 情绪价值
- 用户留存率（7日/30日）
- App Store 评分和评论情感分析
- 社交媒体提及和分享

### 技术性能
- 音景切换延迟 < 100ms
- 电池消耗 < 5%/天
- 崩溃率 < 0.1%

## 附录

### A. 音景详细描述

#### 🌧️ 午后雨声
- **基础层**：连续的雨声，音量适中，带有轻微的雷声
- **纹理层**：偶尔的雨滴打窗声、远处雷声
- **偶发层**：窗户被风吹动的声音
- **适用场景**：下午写作、阅读、安静工作
- **情绪效果**：平静、专注、略带忧郁

#### ☕ 街角咖啡馆
- **基础层**：咖啡馆环境底噪，人声嘈杂但不刺耳
- **纹理层**：咖啡机运作声、翻书声、键盘敲击声
- **偶发层**：杯碟碰撞声、低语交谈
- **适用场景**：早晨编码、创意工作
- **情绪效果**：温暖、社交感、轻度专注

#### 🔥 篝火之夜
- **基础层**：木柴噼啪声，火焰燃烧声
- **纹理层**：蟋蟀声、远处虫鸣
- **偶发层**：夜风吹过、火星迸溅
- **适用场景**：晚上编码、深度思考
- **情绪效果**：温暖、安心、专注

#### 🌲 森林清晨
- **基础层**：鸟鸣声，清晨森林环境音
- **纹理层**：溪流声、风吹树叶声
- **偶发层**：远处动物叫声、树枝断裂声
- **适用场景**：写作、阅读、冥想
- **情绪效果**：清新、自然、平静

#### 🌊 海浪
- **基础层**：海浪循环声，有节奏的波浪声
- **纹理层**：海鸥叫声、海风声
- **偶发层**：远处汽笛声、贝壳碰撞声
- **适用场景**：放松、冥想、午休
- **情绪效果**：广阔、放松、治愈

#### 🌃 深夜便利店
- **基础层**：便利店环境底噪，空调声、冰柜声
- **纹理层**：收银机声、脚步声
- **偶发层**：门铃声、顾客交谈声
- **适用场景**：深夜工作、学习
- **情绪效果**：孤独感、陪伴、轻度焦虑缓解

#### 🌌 星空
- **基础层**：极轻的白噪音，几乎无声
- **纹理层**：偶尔的风声、远处城市噪音
- **偶发层**：无
- **适用场景**：深夜空闲、冥想、睡前
- **情绪效果**：宁静、孤独、广阔

#### 📚 图书馆
- **基础层**：寂静底噪，图书馆环境音
- **纹理层**：翻页声、键盘敲击声、椅子移动声
- **偶发层**：脚步声、低语声
- **适用场景**：白天写作、学习、专注工作
- **情绪效果**：安静、专注、学术氛围

### B. 技术实现细节

#### 音频混合引擎
```swift
class AudioMixer {
    let engine = AVAudioEngine()
    let mixer = AVAudioMixerNode()
    
    // 多轨道混合
    var tracks: [AudioTrack] = []
    
    func play(_ track: AudioTrack, volume: Float, fadeIn duration: TimeInterval) {
        // 实现淡入逻辑
    }
    
    func crossFade(from current: AudioTrack, to next: AudioTrack, duration: TimeInterval) {
        // 交叉淡入淡出实现
    }
}
```

#### 状态机实现
```swift
class MoodStateMachine {
    @Published var currentPhase: MoodPhase = .ambient
    var phaseStartTime: Date = Date()
    
    func update(state: MoodState) {
        // 根据当前状态和输入决定是否转换阶段
        let newPhase = determinePhase(from: state)
        if newPhase != currentPhase && shouldTransition(to: newPhase) {
            transitionTo(newPhase)
        }
    }
    
    private func determinePhase(from state: MoodState) -> MoodPhase {
        // 决策矩阵逻辑
        switch (state.appCategory, state.activityLevel, state.timeOfDay) {
        case (.coding, .high, .night): return .deep
        case (.coding, .high, .afternoon): return .flow
        case (.idle, _, _): return .sleep
        // ... 其他组合
        }
    }
}
```

### C. 用户场景示例

#### 场景1：早晨编码
- **时间**：9:00 AM
- **应用**：Xcode 打开
- **活跃度**：高（频繁键盘输入）
- **音景**：☕ 街角咖啡馆
- **过渡**：从夜间星空缓慢淡入咖啡馆声音，持续45秒

#### 场景2：下午写作
- **时间**：2:30 PM
- **应用**：Obsidian 打开
- **活跃度**：中（偶尔打字）
- **音景**：🌧️ 午后雨声
- **过渡**：从早晨咖啡馆平滑过渡到雨声，用户几乎感觉不到切换

#### 场景3：深夜工作
- **时间**：11:45 PM
- **应用**：VSCode 打开
- **活跃度**：高（专注编码）
- **音景**：🔥 篝火之夜
- **过渡**：从傍晚海浪声缓慢过渡到篝火声，营造温暖夜晚氛围

#### 场景4：微信聊天
- **时间**：4:00 PM
- **应用**：微信打开
- **活跃度**：高（频繁打字）
- **音景**：无（沟通类应用不播放）
- **行为**：音景自动暂停，避免干扰对话

#### 场景5：用户手动切换
- **时间**：3:00 PM
- **应用**：任意
- **操作**：用户手动选择🌊海浪
- **行为**：自动感知暂停30分钟，播放用户选择的音景

---

**文档版本**：v1.0  
**创建日期**：2026-06-28  
**作者**：tudou & Nomi  
**项目状态**：设计阶段