import SwiftUI
import Combine

/// 用户偏好设置
/// 使用 @AppStorage 实现 UserDefaults 持久化，ObservableObject 支持 SwiftUI 响应式更新
@MainActor
final class UserPreferences: ObservableObject {
    static let shared = UserPreferences()
    
    private init() {}
    
    /// 默认播放音量，范围 0.0 - 1.0
    @AppStorage("defaultVolume") var defaultVolume: Double = 0.4
    
    /// 上一次选择的音景索引
    @AppStorage("lastSoundscapeIndex") var lastSoundscapeIndex: Int = 0
    
    /// 是否暂停自动情绪感知（预留 Phase 2）
    @AppStorage("autoSensingPaused") var autoSensingPaused: Bool = false
    
    /// 是否启用菜单栏图标动画
    @AppStorage("menuBarAnimationEnabled") var menuBarAnimationEnabled: Bool = true
}
