import Foundation

/// 情绪阶段枚举
/// 预留用于 Phase 2 自动情绪感知与音景适配
enum MoodPhase: String, CaseIterable, Identifiable {
    /// 环境音阶段 - 刚进入工作状态，轻柔背景音
    case ambient
    
    /// 深度专注阶段 - 进入深度工作，需要更稳定的音景
    case deep
    
    /// 心流阶段 - 高度专注，音景保持稳定无干扰
    case flow
    
    /// 呼吸调整阶段 - 短暂休息，音景变得更舒缓
    case breathe
    
    /// 睡眠/休息阶段 - 准备休息，低频柔和音景
    case sleep
    
    /// 唤醒阶段 - 休息结束，逐渐恢复明快的音景
    case wakeUp
    
    var id: String { rawValue }
    
    /// 用户界面显示的中文名称
    var displayName: String {
        switch self {
        case .ambient: return "环境"
        case .deep: return "专注"
        case .flow: return "心流"
        case .breathe: return "呼吸"
        case .sleep: return "休息"
        case .wakeUp: return "唤醒"
        }
    }
}
