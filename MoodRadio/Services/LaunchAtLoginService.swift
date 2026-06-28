import SwiftUI
import ServiceManagement
import os.log

/// 开机自启服务
/// 使用 SMAppService.mainApp 管理 macOS 13+ 登录项，系统负责持久化状态
final class LaunchAtLoginService: ObservableObject {
    private let logger = Logger(subsystem: "com.moodradio", category: "LaunchAtLogin")
    
    @Published private(set) var isEnabled: Bool = false
    
    init() {
        isEnabled = Self.currentStatus()
    }
    
    /// 切换开机自启状态
    func toggle() {
        let targetState = !isEnabled
        
        do {
            if targetState {
                try SMAppService.mainApp.register()
                logger.info("开机自启已启用")
            } else {
                try SMAppService.mainApp.unregister()
                logger.info("开机自启已禁用")
            }
            isEnabled = targetState
        } catch {
            logger.error("切换开机自启失败: \(error.localizedDescription)")
            isEnabled = Self.currentStatus()
        }
    }
    
    /// 读取当前系统中的开机自启状态
    private static func currentStatus() -> Bool {
        return SMAppService.mainApp.status == .enabled
    }
}
