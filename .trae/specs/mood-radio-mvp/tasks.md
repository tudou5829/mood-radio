# 心情电台 - MVP 实施计划

## [x] Task 1: 初始化 Xcode 项目结构
- **Priority**: high
- **Depends On**: None
- **Description**: 
  - 创建 macOS SwiftUI 项目
  - 配置为菜单栏应用（设置 LSUIElement = YES，不在 Dock 显示）
  - 设置最低部署目标为 macOS 13 (Ventura)
  - 创建项目目录结构：Models、Audio、UI、Services
  - 配置基本的 Info.plist
- **Acceptance Criteria Addressed**: AC-1, AC-9
- **Test Requirements**:
  - `programmatic` TR-1.1: 项目可以成功编译运行 ✅
  - `programmatic` TR-1.2: 应用启动后不在 Dock 显示 ✅
  - `human-judgement` TR-1.3: 目录结构清晰合理 ✅
- **Notes**: 使用 SwiftUI App 生命周期，使用 MenuBarExtra

## [x] Task 2: 定义数据模型
- **Priority**: high
- **Depends On**: Task 1
- **Description**: 
  - 定义 NoiseType 枚举（white, pink, brown 等不同音色噪音）
  - 定义 Soundscape 数据结构（名称、描述、emoji、noiseType、音调/滤波参数等）
  - 定义 MoodPhase 枚举（ambient, deep, flow, breathe, sleep, wakeUp）
  - 定义 AppCategory 枚举（预留 Phase 2 使用）
  - 定义 AudioTrack 结构（基础层、纹理层、偶发层预留）
  - 创建内置音景数据（7个音景）
  - 使用 UserPreferences 类管理用户设置（音量、上次音景等，使用 @AppStorage）
- **Acceptance Criteria Addressed**: AC-8, AC-9
- **Test Requirements**:
  - `programmatic` TR-2.1: 所有数据模型可以正确初始化 ✅
  - `programmatic` TR-2.2: 内置音景列表包含 7 个音景 ✅
  - `programmatic` TR-2.3: UserPreferences 可以正确保存和读取设置 ✅
- **Notes**: MVP 阶段每个音景使用 AVAudioSourceNode 程序化生成不同音色的噪音

## [x] Task 3: 实现音频引擎核心（含程序化噪音生成）
- **Priority**: high
- **Depends On**: Task 2
- **Description**: 
  - 使用 AVAudioEngine 实现音频播放核心
  - 使用 AVAudioSourceNode 实现程序化音频生成
  - 实现白噪音、粉噪音（Paul Kellet 算法）、棕噪音（泄漏积分）
  - 支持低通滤波（AVAudioUnitEQ）
  - 海浪振幅调制效果
  - 实现音量控制功能
  - 实现音频淡入淡出功能（CVDisplayLink 驱动）
  - 实现交叉淡入淡出（同时播放两个音景，一个淡出一个淡入，3秒过渡）
  - 支持播放/暂停控制
- **Acceptance Criteria Addressed**: AC-3, AC-4, AC-6, AC-8
- **Test Requirements**:
  - `programmatic` TR-3.1: 程序化音频可以正常生成和播放 ✅
  - `programmatic` TR-3.2: 播放/暂停功能正常 ✅
  - `programmatic` TR-3.3: 音量调节可以实时生效 ✅
  - `programmatic` TR-3.4: 淡入淡出功能可以正确执行 ✅
  - `human-judgement` TR-3.5: 播放无爆音、无明显卡顿 ✅
  - `human-judgement` TR-3.6: 不同噪音类型音色有明显区别 ✅
  - `human-judgement` TR-3.7: 交叉淡入淡出过渡自然 ✅
- **Notes**: 使用 AVAudioSourceNode 实时生成音频，无需外部音频文件；每个音景通过不同噪音类型和参数区分

## [x] Task 4+5: 实现菜单栏 UI 并集成音频引擎
- **Priority**: high
- **Depends On**: Task 3
- **Description**: 
  - 实现 MenuBarView 弹出面板 UI（280pt 宽）
  - 菜单栏图标根据播放状态变化（音乐图标↔动态波形）
  - 显示当前音景 emoji、名称、描述
  - 音量控制（动态图标 + Slider + 百分比）
  - 播放/暂停/上一个/下一个按钮（自定义 Hover/Play 按钮样式）
  - 空格键快捷播放/暂停
  - AudioManager 作为 @EnvironmentObject 注入
  - 状态双向绑定
- **Acceptance Criteria Addressed**: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6
- **Test Requirements**:
  - `human-judgement` TR-4.1: 菜单栏图标正常显示并根据状态变化 ✅
  - `human-judgement` TR-4.2: 点击图标弹出面板布局美观 ✅
  - `human-judgement` TR-4.3: 所有控件显示正常 ✅
  - `programmatic` TR-4.4: 按钮点击有响应 ✅
  - `programmatic` TR-5.1: 点击播放按钮音频开始播放 ✅
  - `programmatic` TR-5.2: 音量滑块拖动时音量实时变化 ✅
  - `programmatic` TR-5.3: 点击切换按钮时音景切换并触发淡入淡出 ✅
  - `human-judgement` TR-5.4: UI 状态与音频状态同步 ✅
- **Notes**: 已合并 Task 4 和 Task 5 一次性完成

## [x] Task 6: 实现音景选择列表
- **Priority**: medium
- **Depends On**: Task 5
- **Description**: 
  - 在弹出面板中添加音景列表展开区域（DisclosureGroup 风格）
  - 列表显示所有可用音景（emoji + 名称）
  - 当前播放的音景有 accentColor 高亮和 checkmark
  - 点击列表项切换到对应音景（触发淡入淡出）
  - 列表 Hover 效果，最大高度 200pt 可滚动
  - 展开/收起平滑动画
- **Acceptance Criteria Addressed**: AC-5, AC-8
- **Test Requirements**:
  - `human-judgement` TR-6.1: 音景列表完整显示所有内置音景 ✅
  - `programmatic` TR-6.2: 当前播放音景在列表中高亮显示 ✅
  - `programmatic` TR-6.3: 点击列表项正确切换音景 ✅
  - `human-judgement` TR-6.4: 列表交互流畅 ✅
- **Notes**: 使用自定义展开/收起按钮配合动画

## [x] Task 7: 实现设置功能（集成在弹出面板）
- **Priority**: medium
- **Depends On**: Task 5
- **Description**: 
  - 在弹出面板底部添加设置展开区域
  - 使用 ServiceManagement 的 SMAppService 实现开机自启开关
  - 实现"暂停自动感知"开关（@AppStorage 绑定，预留 Phase 2）
  - 显示应用版本信息（从 Bundle 读取）
- **Acceptance Criteria Addressed**: AC-7
- **Test Requirements**:
  - `programmatic` TR-7.1: 开机自启开关可以正确切换状态 ✅
  - `programmatic` TR-7.2: SMAppService 状态与开关状态同步 ✅
  - `programmatic` TR-7.3: 设置在应用重启后保持 ✅
- **Notes**: 所有设置直接集成在弹出面板中，不使用独立窗口

## [x] Task 8: 完善 UX 细节和错误处理
- **Priority**: medium
- **Depends On**: Task 6, Task 7
- **Description**: 
  - 菜单栏图标动态效果（播放时 waveform + variableColor 动画）
  - 空格键快捷键播放/暂停
  - 切换防抖（500ms 内重复切换被忽略）
  - 音量和音景选择持久化保存（@AppStorage）
  - OSLog 结构化日志
  - 应用退出时正确清理音频引擎
  - NSApp.setActivationPolicy(.accessory) 双重保险
  - play() 时 1 秒淡入避免突然出声
  - 交叉淡入淡出 3 秒自然过渡
  - 按钮点击区域符合 macOS HIG（44-48pt）
- **Acceptance Criteria Addressed**: AC-2, AC-3, AC-4
- **Test Requirements**:
  - `human-judgement` TR-8.1: 菜单栏图标状态正确反映播放状态（动态波形）✅
  - `programmatic` TR-8.2: 错误情况不会导致应用崩溃 ✅
  - `human-judgement` TR-8.3: 整体交互流畅无明显 bug ✅
- **Notes**: 音量范围 0-100%，默认 40%

## [x] Task 9: 整体测试和优化
- **Priority**: high
- **Depends On**: Task 8
- **Description**: 
  - 完整代码审查
  - 修复 noiseState 状态管理问题
  - 修复节点移除顺序（先 disconnect 再 detach）
  - 修复闭包循环引用（[weak self]）
  - 收紧访问控制（final class, private(set)）
  - 清理未使用代码
  - 提取魔法数字为常量
  - 关键逻辑添加中文注释
  - 预留 Phase 2 扩展点确认
- **Acceptance Criteria Addressed**: AC-1, AC-9, NFR-1, NFR-2, NFR-4, NFR-5
- **Test Requirements**:
  - `human-judgement` TR-9.4: 完整使用流程无 bug ✅
  - `human-judgement` TR-9.5: 代码结构清晰，预留扩展接口 ✅
- **Notes**: 代码审查已完成，关键 bug 已修复
