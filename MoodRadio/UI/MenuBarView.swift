import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var audioManager: AudioManager
    @EnvironmentObject private var launchAtLogin: LaunchAtLoginService
    @AppStorage("autoSensingPaused") private var autoSensingPaused: Bool = false
    @State private var isSoundscapeListExpanded = false
    @State private var isSettingsExpanded = false
    
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            currentSoundscapeSection
            volumeControlSection
            playbackControlsSection
            soundscapeListSection
            settingsSection
            Divider()
            footerSection
        }
        .padding(20)
        .frame(width: 280)
    }

    // MARK: - 当前音景区

    private var currentSoundscapeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let soundscape = audioManager.currentSoundscape {
                Text(soundscape.emoji)
                    .font(.system(size: 48))
                Text(soundscape.name)
                    .font(.headline)
                    .fontWeight(.bold)
                Text("\"\(soundscape.description)\"")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .italic()
            } else {
                Text("🎵")
                    .font(.system(size: 48))
                Text("MoodRadio")
                    .font(.headline)
                    .fontWeight(.bold)
                Text("选择一个音景开始")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // 加载中提示
            if audioManager.isLoading {
                HStack(spacing: 6) {
                    ProgressView()
                        .controlSize(.small)
                    Text("正在连接电台...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // 错误提示
            if let error = audioManager.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if audioManager.isTransitioning {
                Text("切换中...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 音量控制区

    private var volumeIcon: String {
        if audioManager.volume <= 0.01 {
            return "speaker.slash.fill"
        } else if audioManager.volume < 0.33 {
            return "speaker.fill"
        } else if audioManager.volume < 0.66 {
            return "speaker.wave.1.fill"
        } else {
            return "speaker.wave.2.fill"
        }
    }

    private var volumeControlSection: some View {
        HStack(spacing: 10) {
            Image(systemName: volumeIcon)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(width: 20)

            Slider(
                value: Binding(
                    get: { audioManager.volume },
                    set: { audioManager.setVolume($0) }
                ),
                in: 0...1,
                onEditingChanged: { editing in
                    if !editing {
                        audioManager.saveVolume()
                    }
                }
            )
            .controlSize(.small)

            Text("\(Int(audioManager.volume * 100))%")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
                .monospacedDigit()
        }
    }

    // MARK: - 播放控制区

    private var playbackControlsSection: some View {
        HStack(spacing: 12) {
            Spacer()

            Button {
                audioManager.previousSoundscape()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 14))
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(HoverButtonStyle())
            .help("上一个音景")

            Button {
                if audioManager.isPlaying {
                    audioManager.pause()
                } else {
                    audioManager.play()
                }
            } label: {
                Image(systemName: audioManager.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18))
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(PlayButtonStyle())
            .help(audioManager.isPlaying ? "暂停" : "播放")
            .keyboardShortcut(.space, modifiers: [])

            Button {
                audioManager.shuffleStation()
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 14))
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(HoverButtonStyle())
            .help("换一个电台")
            .disabled(!audioManager.isPlaying || audioManager.isTransitioning)

            Button {
                audioManager.nextSoundscape()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 14))
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(HoverButtonStyle())
            .help("下一个音景")

            Spacer()
        }
    }

    // MARK: - 音景列表区

    private var soundscapeListSection: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isSoundscapeListExpanded.toggle()
                }
            } label: {
                HStack {
                    if isSoundscapeListExpanded {
                        Text("🎵 选择音景")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    } else {
                        Text("\(Soundscape.allSoundscapes.count) 个音景可选")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isSoundscapeListExpanded ? -180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, 8)

            if isSoundscapeListExpanded {
                VStack(spacing: 2) {
                    ForEach(Soundscape.allSoundscapes) { soundscape in
                        SoundscapeListItem(
                            soundscape: soundscape,
                            isSelected: audioManager.currentSoundscape == soundscape,
                            isTransitioning: audioManager.isTransitioning
                        ) {
                            audioManager.transitionTo(soundscape)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    // MARK: - 设置区

    private var settingsSection: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isSettingsExpanded.toggle()
                }
            } label: {
                HStack {
                    Text("⚙️ 设置")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isSettingsExpanded ? -180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, 8)

            if isSettingsExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(isOn: Binding(
                        get: { launchAtLogin.isEnabled },
                        set: { _ in launchAtLogin.toggle() }
                    )) {
                        Text("开机自启")
                            .font(.system(size: 13))
                    }
                    .toggleStyle(.switch)
                    .controlSize(.small)

                    Toggle(isOn: $autoSensingPaused) {
                        Text("暂停自动感知")
                            .font(.system(size: 13))
                    }
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .disabled(true)
                    
                    Text("（即将推出）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 4)

                    Divider()
                        .padding(.vertical, 4)

                    Text("心情电台 v\(appVersion)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.top, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    // MARK: - 底部

    private var footerSection: some View {
        HStack {
            Button("退出") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .keyboardShortcut("q", modifiers: .command)

            Spacer()
        }
    }
}

// MARK: - 按钮样式

/// 导航按钮样式：hover 时圆形背景高亮
private struct HoverButtonStyle: ButtonStyle {
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Circle()
                    .fill(isHovered ? Color.secondary.opacity(0.15) : Color.clear)
            )
            .foregroundStyle(.primary)
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isHovered)
            .animation(.easeInOut(duration: 0.08), value: configuration.isPressed)
            .onHover { hovering in
                isHovered = hovering
            }
            .contentShape(Circle())
    }
}

/// 播放按钮样式：带圆形背景，hover 时加深
private struct PlayButtonStyle: ButtonStyle {
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Circle()
                    .fill(isHovered ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.1))
            )
            .foregroundStyle(.primary)
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isHovered)
            .animation(.easeInOut(duration: 0.08), value: configuration.isPressed)
            .onHover { hovering in
                isHovered = hovering
            }
            .contentShape(Circle())
    }
}

/// 音景列表项
private struct SoundscapeListItem: View {
    let soundscape: Soundscape
    let isSelected: Bool
    let isTransitioning: Bool
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(soundscape.emoji)
                    .font(.system(size: 20))

                Text(soundscape.name)
                    .font(.system(size: 13))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
                    .fontWeight(isSelected ? .medium : .regular)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(backgroundColor)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isSelected && isTransitioning ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    private var backgroundColor: Color {
        if isSelected {
            return Color.accentColor.opacity(0.1)
        } else if isHovered {
            return Color.secondary.opacity(0.1)
        } else {
            return Color.clear
        }
    }
}
