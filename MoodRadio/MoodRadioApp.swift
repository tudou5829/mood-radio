import SwiftUI
import AppKit

@main
struct MoodRadioApp: App {
    @StateObject private var audioManager = AudioManager()
    @StateObject private var launchAtLogin = LaunchAtLoginService()
    
    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(audioManager)
                .environmentObject(launchAtLogin)
                .onAppear {
                    // 延迟设置 activation policy，确保 NSApplication 已完成初始化
                    // （Info.plist 中 LSUIElement=YES 已确保不显示 Dock 图标，此处作为兜底）
                    DispatchQueue.main.async {
                        NSApp.setActivationPolicy(.accessory)
                    }
                }
        } label: {
            if audioManager.isPlaying {
                if #available(macOS 14.0, *) {
                    Image(systemName: "waveform")
                        .symbolEffect(.variableColor.iterative, options: .repeating)
                } else {
                    Image(systemName: "waveform")
                }
            } else {
                Image(systemName: "music.note")
                    .foregroundStyle(.secondary)
            }
        }
        .menuBarExtraStyle(.window)
    }
}
