# 心情电台 - MVP 产品需求文档

## Overview
- **Summary**: 心情电台是一个 Mac 菜单栏工具，MVP 阶段实现基础的音景播放功能，包括菜单栏 UI、音景播放控制、音量调节、手动切换和开机自启，为后续智能感知功能打下基础。
- **Purpose**: 验证产品核心概念——通过菜单栏提供情绪陪伴式音景体验，先让用户"能听"，再逐步实现"会听"和"懂你"。
- **Target Users**: Mac 用户，特别是需要背景音陪伴工作的开发者、写作者、创意工作者。

## Goals
- 实现 macOS 菜单栏应用基础框架
- 支持内置音景的播放、暂停、切换功能
- 提供音量控制和音景选择 UI
- 支持开机自启动
- 音景之间平滑过渡（交叉淡入淡出）
- 项目结构清晰，为后续 Phase 2/3 的智能感知功能预留扩展空间

## Non-Goals (Out of Scope)
- 前台应用感知、活跃度感知等智能感知功能（Phase 2）
- 时间、天气感知（Phase 2/3）
- 状态机自动切换逻辑（Phase 2）
- 本地音乐扫描和导入功能
- Apple Music 集成
- 用户偏好学习
- 一天音景回顾时间线
- 本地音乐智能分类

## Background & Context
- 项目使用 Swift + SwiftUI 开发，最低支持 macOS 13 (Ventura)
- UI 使用 SwiftUI 的 MenuBarExtra API 实现原生菜单栏体验
- 音频播放使用 AVAudioEngine 实现多轨道混合和淡入淡出效果
- 参考设计文档中的架构分层：感知层、决策引擎、音景库、菜单栏 UI
- MVP 阶段仅实现音频引擎基础和菜单栏 UI，决策引擎先使用手动模式

## Functional Requirements
- **FR-1**: 菜单栏显示应用图标，点击弹出控制面板
- **FR-2**: 支持播放/暂停当前音景
- **FR-3**: 支持切换到下一个/上一个音景
- **FR-4**: 支持音量调节（0-100%），默认音量 40%，允许用户调整至最大 100%
- **FR-5**: 显示当前播放音景名称和描述
- **FR-6**: 支持从音景列表中手动选择任意音景
- **FR-7**: 音景切换时实现平滑的交叉淡入淡出效果（15-45秒）
- **FR-8**: 支持设置开机自启动（设置项集成在弹出面板中）
- **FR-9**: 支持暂停自动感知（预留开关，MVP 阶段始终为手动模式）
- **FR-10**: 内置至少 5 个基础音景，使用 AVAudioSourceNode 程序化生成不同音色的噪音（白噪、粉噪、棕噪等）作为占位音源

## Non-Functional Requirements
- **NFR-1**: 应用启动时间 < 2秒
- **NFR-2**: 菜单栏图标点击响应时间 < 100ms
- **NFR-3**: 音景切换过渡自然，无爆音或突兀感
- **NFR-4**: 内存占用 < 100MB
- **NFR-5**: CPU 使用率在播放时 < 5%
- **NFR-6**: 代码结构遵循设计文档的分层架构，各模块职责清晰
- **NFR-7**: 使用 Swift 并发 async/await 进行异步操作

## Constraints
- **Technical**: 
  - 必须使用 Swift + SwiftUI
  - 最低支持 macOS 13 (Ventura)
  - 音频使用 AVAudioEngine
  - 菜单栏使用 MenuBarExtra
- **Business**: 
  - MVP 阶段不需要真实音源，可使用程序生成的测试音
  - 不需要开发者账号（WeatherKit、定位等 Phase 3 功能暂不实现）
- **Dependencies**:
  - 无第三方依赖，全部使用系统原生框架

## Assumptions
- 用户使用 macOS 13 或更高版本
- 用户允许应用在菜单栏运行
- 所有音频通过 AVAudioSourceNode 程序化生成，应用打包后可直接运行，**用户无需安装任何额外环境、依赖或音频文件**
- 开机自启使用 ServiceManagement 框架的 SMAppService API（macOS 13+）
- 分发形式为原生 `.app` 应用，拖入 Applications 文件夹即可使用

## Acceptance Criteria

### AC-1: 菜单栏应用正常启动
- **Given**: 应用已安装
- **When**: 用户双击启动应用
- **Then**: 菜单栏显示 🎵 图标，Dock 栏不显示应用图标（Agent 模式）
- **Verification**: `programmatic` + `human-judgment`
- **Notes**: 应用应为菜单栏专用 app，不在 Dock 显示

### AC-2: 弹出面板 UI 完整展示
- **Given**: 应用正在运行
- **When**: 用户点击菜单栏图标
- **Then**: 弹出面板显示当前音景名称、描述、音量滑块、播放控制按钮、音景列表、设置选项
- **Verification**: `human-judgment`

### AC-3: 播放/暂停功能正常
- **Given**: 音景已加载
- **When**: 用户点击播放/暂停按钮
- **Then**: 音景开始/暂停播放，按钮图标相应切换
- **Verification**: `programmatic` + `human-judgment`

### AC-4: 音量调节功能正常
- **Given**: 音景正在播放
- **When**: 用户拖动音量滑块
- **Then**: 音量实时变化，音量不超过 100%，默认音量为 40%
- **Verification**: `programmatic` + `human-judgment`

### AC-5: 音景切换功能正常
- **Given**: 有多个可用音景
- **When**: 用户点击上一个/下一个按钮，或从列表选择音景
- **Then**: 音景平滑过渡到新选择的音景，过渡期间无突兀感
- **Verification**: `programmatic` + `human-judgment`

### AC-6: 交叉淡入淡出效果
- **Given**: 当前正在播放一个音景
- **When**: 切换到另一个音景
- **Then**: 当前音景音量逐渐降低至 0，新音景音量从 0 逐渐升高至目标音量，整个过程持续约 15-45 秒
- **Verification**: `human-judgment`
- **Notes**: 可通过耳朵判断过渡是否自然

### AC-7: 开机自启设置
- **Given**: 应用正在运行
- **When**: 用户在设置中开启/关闭开机自启
- **Then**: 设置被保存，重启 Mac 后应用自动启动/不启动
- **Verification**: `programmatic`

### AC-8: 内置音景列表
- **Given**: 应用首次启动
- **When**: 用户打开音景选择列表
- **Then**: 至少显示 5 个预设音景，每个都有名称、emoji 图标和描述
- **Verification**: `programmatic` + `human-judgment`

### AC-9: 代码架构清晰
- **Given**: 项目代码完成
- **When**: 审查代码结构
- **Then**: 分为 Models（数据模型）、Audio（音频引擎）、UI（界面）、Services（服务）等模块，为后续智能感知功能预留扩展点
- **Verification**: `human-judgment`

## Resolved Decisions
- [x] 音源方案：使用 AVAudioSourceNode 程序化生成不同音色的噪音（白噪、粉噪、棕噪等）作为占位音源，无需额外音频文件
- [x] 设置界面：所有设置项集成在弹出面板中，无需独立设置窗口
- [x] 音量策略：默认音量 40%，允许用户拖动滑块调整至最大 100%
