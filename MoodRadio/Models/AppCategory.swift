import Foundation

/// 应用分类枚举
/// 预留用于 Phase 2 根据当前活动应用自动推荐合适音景
enum AppCategory: String, CaseIterable, Identifiable {
    /// 编程开发 - IDE、编辑器、终端等
    case coding
    
    /// 写作创作 - 文档编辑器、笔记应用等
    case writing
    
    /// 浏览阅读 - 浏览器、阅读器等
    case browsing
    
    /// 沟通交流 - 聊天、邮件、会议应用等
    case communicating
    
    /// 娱乐休闲 - 视频、音乐、游戏等
    case entertainment
    
    /// 设计创作 - 设计工具、图片处理等
    case design
    
    /// 空闲状态 - 无前台应用或桌面状态
    case idle
    
    var id: String { rawValue }
    
    /// 用户界面显示的中文名称
    var displayName: String {
        switch self {
        case .coding: return "编程"
        case .writing: return "写作"
        case .browsing: return "浏览"
        case .communicating: return "沟通"
        case .entertainment: return "娱乐"
        case .design: return "设计"
        case .idle: return "空闲"
        }
    }
    
    /// 该分类推荐的默认情绪阶段
    var recommendedMoodPhase: MoodPhase {
        switch self {
        case .coding, .design: return .flow
        case .writing: return .deep
        case .browsing: return .ambient
        case .communicating: return .breathe
        case .entertainment: return .ambient
        case .idle: return .breathe
        }
    }
}
