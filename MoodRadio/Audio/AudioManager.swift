import AVFoundation
import AppKit
import Combine
import Foundation
import OSLog

/// 音频管理器
/// 使用 AVPlayer 播放网络电台流，支持平滑交叉淡入淡出切换
@MainActor
final class AudioManager: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var currentSoundscape: Soundscape?
    @Published var volume: Double = UserPreferences.shared.defaultVolume {
        didSet { updatePlayerVolume() }
    }
    @Published var isTransitioning: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let logger = Logger(subsystem: "com.moodradio.audio", category: "AudioManager")
    private let preferences = UserPreferences.shared

    /// 当前播放器与下一个播放器，用于交叉淡入淡出
    private var currentPlayer: AVPlayer?
    private var nextPlayer: AVPlayer?

    /// 淡入淡出控制
    private var fadeTimer: Timer?
    private var fadeStartTime: Date?
    private var fadeDuration: TimeInterval = 3.0
    private var fadeCompletion: (() -> Void)?

    /// 切换防抖
    private var lastTransitionTime: Date = .distantPast
    private let transitionDebounceInterval: TimeInterval = 0.5

    /// KVO 观察者
    private var currentItemStatusObservation: NSKeyValueObservation?

    init() {
        loadLastSoundscape()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillTerminate),
            name: NSApplication.willTerminateNotification,
            object: nil
        )
    }

    // MARK: - 公共接口

    func play() {
        guard !isPlaying else { return }

        if currentSoundscape == nil {
            let savedIndex = preferences.lastSoundscapeIndex
            if savedIndex >= 0 && savedIndex < Soundscape.allSoundscapes.count {
                currentSoundscape = Soundscape.allSoundscapes[savedIndex]
            } else {
                currentSoundscape = Soundscape.allSoundscapes[0]
                saveCurrentSoundscapeIndex()
            }
        }

        guard let soundscape = currentSoundscape else { return }

        isLoading = true
        errorMessage = nil

        let player = createPlayer(for: soundscape)
        currentPlayer = player
        player.volume = 0
        player.play()

        isPlaying = true
        startFadeIn(duration: 1.5)
    }

    func pause() {
        guard isPlaying else { return }

        stopFade()
        currentPlayer?.pause()
        currentPlayer = nil
        nextPlayer?.pause()
        nextPlayer = nil
        isLoading = false
        isPlaying = false
    }

    func setVolume(_ volume: Double) {
        self.volume = max(0, min(1, volume))
    }

    func saveVolume() {
        preferences.defaultVolume = volume
        logger.debug("音量已保存: \(self.volume)")
    }

    func transitionTo(_ soundscape: Soundscape, duration: TimeInterval = 3.0) {
        let now = Date()
        guard now.timeIntervalSince(lastTransitionTime) >= transitionDebounceInterval else {
            logger.debug("切换操作被防抖忽略")
            return
        }
        lastTransitionTime = now

        guard isPlaying else {
            currentSoundscape = soundscape
            saveCurrentSoundscapeIndex()
            play()
            return
        }

        guard currentSoundscape != soundscape else { return }

        isTransitioning = true
        errorMessage = nil

        // 创建新播放器
        let newPlayer = createPlayer(for: soundscape)
        nextPlayer = newPlayer
        newPlayer.volume = 0
        newPlayer.play()

        // 交叉淡入淡出
        startCrossFade(duration: duration) { [weak self] in
            guard let self = self else { return }
            // 旧播放器淡出完成，清理并切换
            self.currentPlayer?.pause()
            self.currentPlayer = self.nextPlayer
            self.nextPlayer = nil
            self.currentSoundscape = soundscape
            self.isTransitioning = false
            self.saveCurrentSoundscapeIndex()
        }
    }

    func nextSoundscape() {
        guard let current = currentSoundscape,
              let index = Soundscape.allSoundscapes.firstIndex(of: current) else {
            transitionTo(Soundscape.allSoundscapes[0])
            return
        }
        let nextIndex = (index + 1) % Soundscape.allSoundscapes.count
        transitionTo(Soundscape.allSoundscapes[nextIndex])
    }

    func previousSoundscape() {
        guard let current = currentSoundscape,
              let index = Soundscape.allSoundscapes.firstIndex(of: current) else {
            transitionTo(Soundscape.allSoundscapes[0])
            return
        }
        let prevIndex = (index - 1 + Soundscape.allSoundscapes.count) % Soundscape.allSoundscapes.count
        transitionTo(Soundscape.allSoundscapes[prevIndex])
    }

    /// 同音景内随机换一个电台
    func shuffleStation() {
        guard isPlaying else { return }
        guard let soundscape = currentSoundscape else { return }
        guard soundscape.streamURLs.count > 1 else { return }

        // 防抖
        let now = Date()
        guard now.timeIntervalSince(lastTransitionTime) >= transitionDebounceInterval else { return }
        lastTransitionTime = now

        isTransitioning = true
        errorMessage = nil

        // 排除当前正在播放的 URL，确保换到不同的电台
        let candidates = soundscape.streamURLs.filter { $0 != currentStreamURL }
        let url = candidates.randomElement() ?? soundscape.randomStreamURL()
        currentStreamURL = url
        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        nextPlayer = newPlayer
        newPlayer.volume = 0
        newPlayer.play()

        // 监听新播放项状态
        currentItemStatusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if item.status == .readyToPlay {
                    self.isLoading = false
                } else if item.status == .failed {
                    self.isLoading = false
                    self.errorMessage = "无法加载电台: \(item.error?.localizedDescription ?? "未知错误")"
                    self.logger.error("播放项加载失败: \(item.error?.localizedDescription ?? "未知")")
                }
            }
        }

        startCrossFade(duration: 3.0) { [weak self] in
            guard let self = self else { return }
            self.currentPlayer?.pause()
            self.currentPlayer = self.nextPlayer
            self.nextPlayer = nil
            self.isTransitioning = false
        }
    }

    // MARK: - 内部实现

    private func loadLastSoundscape() {
        let savedIndex = preferences.lastSoundscapeIndex
        if savedIndex >= 0 && savedIndex < Soundscape.allSoundscapes.count {
            currentSoundscape = Soundscape.allSoundscapes[savedIndex]
        }
    }

    private func saveCurrentSoundscapeIndex() {
        guard let soundscape = currentSoundscape,
              let index = Soundscape.allSoundscapes.firstIndex(of: soundscape) else { return }
        preferences.lastSoundscapeIndex = index
    }

    /// 当前正在播放的电台 URL，用于换台时避免重复选到同一个
    private var currentStreamURL: URL?

    /// 创建 AVPlayer 并监听播放状态
    private func createPlayer(for soundscape: Soundscape) -> AVPlayer {
        let url = soundscape.randomStreamURL()
        currentStreamURL = url
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)

        // 监听播放项状态，更新加载指示器
        currentItemStatusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if item.status == .readyToPlay {
                    self.isLoading = false
                } else if item.status == .failed {
                    self.isLoading = false
                    self.errorMessage = "无法加载电台: \(item.error?.localizedDescription ?? "未知错误")"
                    self.logger.error("播放项加载失败: \(item.error?.localizedDescription ?? "未知")")
                }
            }
        }

        return player
    }

    /// 更新当前播放器的音量（用户调节音量时调用）
    private func updatePlayerVolume() {
        let vol = Float(volume)
        if isTransitioning {
            // 交叉淡入淡出中，音量由 fade 定时器控制
            return
        }
        currentPlayer?.volume = vol
    }

    // MARK: - 淡入淡出

    /// 淡入新播放器
    private func startFadeIn(duration: TimeInterval) {
        stopFade()
        fadeStartTime = Date()
        fadeDuration = duration
        fadeCompletion = nil

        let targetVolume = Float(volume)
        fadeTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            Task { @MainActor [weak self] in
                guard let self = self else {
                    timer.invalidate()
                    return
                }
                let elapsed = Date().timeIntervalSince(self.fadeStartTime ?? Date())
                var progress = elapsed / self.fadeDuration
                progress = min(1.0, max(0.0, progress))

                self.currentPlayer?.volume = targetVolume * Float(progress)

                if progress >= 1.0 {
                    timer.invalidate()
                    self.fadeTimer = nil
                }
            }
        }
    }

    /// 交叉淡入淡出：旧播放器淡出，新播放器淡入
    private func startCrossFade(duration: TimeInterval, completion: @escaping () -> Void) {
        stopFade()
        fadeStartTime = Date()
        fadeDuration = duration
        fadeCompletion = completion

        let targetVolume = Float(volume)

        fadeTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            Task { @MainActor [weak self] in
                guard let self = self else {
                    timer.invalidate()
                    return
                }
                let elapsed = Date().timeIntervalSince(self.fadeStartTime ?? Date())
                var progress = elapsed / self.fadeDuration
                progress = min(1.0, max(0.0, progress))

                // 旧播放器音量递减，新播放器音量递增
                self.currentPlayer?.volume = targetVolume * Float(1.0 - progress)
                self.nextPlayer?.volume = targetVolume * Float(progress)

                if progress >= 1.0 {
                    timer.invalidate()
                    self.fadeTimer = nil
                    let done = self.fadeCompletion
                    self.fadeCompletion = nil
                    done?()
                }
            }
        }
    }

    private func stopFade() {
        fadeTimer?.invalidate()
        fadeTimer = nil
        fadeStartTime = nil
    }

    // MARK: - 生命周期

    @objc private func applicationWillTerminate() {
        stopFade()
        currentPlayer?.pause()
        nextPlayer?.pause()
    }

    deinit {
        fadeTimer?.invalidate()
        currentItemStatusObservation?.invalidate()
    }
}
