import Foundation

/// 噪音类型枚举
/// 不同频率特性的噪音用于营造不同的音景氛围
enum NoiseType: String, CaseIterable, Identifiable {
    /// 白噪音 - 全频率均匀分布，声音明亮，适合屏蔽突发干扰
    case white
    
    /// 粉噪音 - 低频能量略高，声音更柔和自然，适合专注工作
    case pink
    
    /// 棕噪音 - 低频能量更高，声音低沉温暖，类似远处雨声/海浪
    case brown
    
    var id: String { rawValue }
    
    /// 用户界面显示的中文名称
    var displayName: String {
        switch self {
        case .white: return "白噪音"
        case .pink: return "粉噪音"
        case .brown: return "棕噪音"
        }
    }
}
