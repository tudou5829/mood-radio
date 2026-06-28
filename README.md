# 心情电台 - Mood Radio

Mac 菜单栏情绪音景工具。通过感知用户的应用使用行为、时间、天气等上下文，自动播放匹配的情绪音景。

## 快速开始

1. 阅读 `DESIGN.md` 了解完整设计
2. 按照 MVP 路线图分三个阶段实现

## 技术栈

- Swift + SwiftUI
- macOS 13+ (Ventura)
- MenuBarExtra (菜单栏)
- AVAudioEngine (音频混合)
- NSWorkspace (应用感知)
- CGEvent Tap (活跃度感知)

## 项目结构（目标）

```
MoodRadio/
├── MoodRadioApp.swift              # App 入口
├── Info.plist
├── Assets.xcassets/
│
├── UI/
│   ├── MenuBarView.swift           # 菜单栏图标和状态
│   ├── PopoverView.swift           # 弹出面板
│   ├── SoundscapeCard.swift        # 音景卡片组件
│   ├── DailyTimelineView.swift     # 今日音景时间线
│   └── SettingsView.swift          # 设置页面
│
├── Perception/
│   ├── AppMonitor.swift            # 前台应用监听（NSWorkspace）
│   ├── ActivityTracker.swift       # 键盘/鼠标活跃度（CGEvent Tap）
│   ├── WeatherService.swift        # 天气感知（WeatherKit）
│   └── PowerStateMonitor.swift     # 电源状态监听（IOKit）
│
├── Engine/
│   ├── MoodStateMachine.swift      # 情绪状态机
│   ├── DecisionMatrix.swift        # 决策矩阵
│   ├── SoundscapeSelector.swift    # 音景选择器
│   └── TransitionManager.swift     # 平滑过渡管理
│
├── Audio/
│   ├── AudioEngine.swift           # AVAudioEngine 封装
│   ├── SoundscapePlayer.swift      # 音景播放器（基础层+纹理层+偶发层）
│   ├── CrossFader.swift            # 交叉淡入淡出
│   └── VolumeController.swift      # 音量控制
│
├── Soundscape/
│   ├── Soundscape.swift            # 音景数据模型
│   ├── BuiltInSoundscapes.swift    # 内置 8 个音景定义
│   ├── MusicPackManager.swift      # 开源音乐包管理
│   └── LocalMusicScanner.swift     # 本地音乐扫描和分类
│
├── Models/
│   ├── AppCategory.swift           # 应用分类枚举
│   ├── MoodPhase.swift             # 情绪阶段枚举
│   ├── MoodState.swift             # 情绪状态模型
│   ├── MusicTrack.swift            # 音乐轨道模型
│   ├── MusicMood.swift             # 音乐情绪分类
│   └── DailyLog.swift              # 每日音景记录
│
└── Resources/
    ├── sounds/                     # 内置音景音频文件
    │   ├── rain/
    │   ├── cafe/
    │   ├── campfire/
    │   ├── forest/
    │   ├── ocean/
    │   ├── convenience-store/
    │   ├── starry/
    │   └── library/
    ├── music-pack/                  # 开源音乐包
    │   ├── calm/
    │   ├── energetic/
    │   └── atmospheric/
    └── credits.json                # 音频版权信息
```

## 开发顺序

### Phase 1：能听
- [ ] 菜单栏图标 + 弹出面板（MenuBarView + PopoverView）
- [ ] 音频播放引擎（AudioEngine + SoundscapePlayer）
- [ ] 内置 3-5 个音景（BuiltInSoundscapes）
- [ ] 手动切换 + 音量控制
- [ ] 开机自启

### Phase 2：会听
- [ ] 前台应用感知（AppMonitor）
- [ ] 活跃度感知（ActivityTracker）
- [ ] 状态机自动切换（MoodStateMachine）
- [ ] 防抖和语义聚合（ActivityTracker 防抖逻辑）
- [ ] 平滑过渡（CrossFader）

### Phase 3：懂你
- [ ] 天气感知（WeatherService）
- [ ] 本地音乐扫描（LocalMusicScanner）
- [ ] 开源音乐包集成（MusicPackManager）
- [ ] 一天音景回顾（DailyTimelineView）
- [ ] 用户偏好学习

## 设计文档

详见 [DESIGN.md](./DESIGN.md) — 包含完整的架构设计、API 示例、竞品分析、音景描述等。
