import Foundation

/// 音景模型
/// 定义一个完整的音频场景，对应多个网络电台流，播放时随机选择
struct Soundscape: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let description: String
    let emoji: String
    /// 该音景可选的网络电台流地址列表，播放时随机选择一个
    let streamURLs: [URL]
    /// 基础音量，范围 0.0 - 1.0
    let volume: Double

    /// 从多个电台中随机选一个
    func randomStreamURL() -> URL {
        streamURLs.randomElement() ?? streamURLs[0]
    }

    /// 所有内置预设音景，使用 SomaFM 免费无广告网络电台
    static let allSoundscapes: [Soundscape] = [
        Soundscape(
            name: "午后雨声",
            description: "轻松惬意的 ambient/downtempo 节拍，适合放松和小憩",
            emoji: "🌧️",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/groovesalad-128-mp3")!,
                URL(string: "https://ice1.somafm.com/gsclassic-128-mp3")!,
                URL(string: "https://ice1.somafm.com/groovesalad2-128-mp3")!,
                URL(string: "https://ice1.somafm.com/beatblender-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "街角咖啡馆",
            description: "温暖人声与电子乐交织，仿佛置身于熟悉的咖啡馆角落",
            emoji: "☕",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/lush-128-mp3")!,
                URL(string: "https://ice1.somafm.com/gsclassic-128-mp3")!,
                URL(string: "https://ice1.somafm.com/bossabeyond-128-mp3")!,
                URL(string: "https://ice1.somafm.com/indiepoprocks-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "篝火之夜",
            description: "深夜 deep-house 与 downtempo 的混合，温暖而沉浸",
            emoji: "🔥",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/beatblender-128-mp3")!,
                URL(string: "https://ice1.somafm.com/groovesalad-128-mp3")!,
                URL(string: "https://ice1.somafm.com/secretagent-128-mp3")!,
                URL(string: "https://ice1.somafm.com/blackrockfm-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "森林清晨",
            description: "折衷前卫的爵士乐，带来林间清新空气般的自由感",
            emoji: "🌲",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/sonicuniverse-128-mp3")!,
                URL(string: "https://ice1.somafm.com/lush-128-mp3")!,
                URL(string: "https://ice1.somafm.com/folkforward-128-mp3")!,
                URL(string: "https://ice1.somafm.com/seveninch-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "海浪",
            description: "迷幻的太空 ambient 与中速电子乐，如同海浪般起伏",
            emoji: "🌊",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/spacestation-128-mp3")!,
                URL(string: "https://ice1.somafm.com/deepspaceone-128-mp3")!,
                URL(string: "https://ice1.somafm.com/missioncontrol-128-mp3")!,
                URL(string: "https://ice1.somafm.com/sf1033-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "星空",
            description: "深沉的 ambient 电子乐与太空音乐，适合内省与冥想",
            emoji: "🌌",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/deepspaceone-128-mp3")!,
                URL(string: "https://ice1.somafm.com/dronezone-128-mp3")!,
                URL(string: "https://ice1.somafm.com/doomed-128-mp3")!,
                URL(string: "https://ice1.somafm.com/n5md-128-mp3")!,
            ],
            volume: 0.5
        ),
        Soundscape(
            name: "图书馆",
            description: "大气纹理与极简节拍，适合阅读和深度思考",
            emoji: "📚",
            streamURLs: [
                URL(string: "https://ice1.somafm.com/dronezone-128-mp3")!,
                URL(string: "https://ice1.somafm.com/deepspaceone-128-mp3")!,
                URL(string: "https://ice1.somafm.com/defcon-128-mp3")!,
                URL(string: "https://ice1.somafm.com/cliqhop-128-mp3")!,
            ],
            volume: 0.5
        ),
    ]
}
