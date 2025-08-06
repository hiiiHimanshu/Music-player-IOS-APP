import SwiftUI
import MusicPlayer

@available(iOS 15.0, macOS 12.0, *)
@main
struct MusicPlayerExampleApp: App {
    var body: some Scene {
        WindowGroup {
            MusicPlayerApp()
                .onAppear {
                    printLibraryInfo()
                    setupSampleData()
                }
        }
    }
    
    private func printLibraryInfo() {
        print(MusicPlayer.info)
    }
    
    private func setupSampleData() {
        print("🎵 MusicPlayer Example App Started")
        print("📱 UI: SwiftUI with MVVM + Combine")
        print("🎼 Sources: Local Player & Spotify Mock")
        print("🎛️ Features: Play/Pause/Skip, Shuffle, Repeat, Volume Control")
    }
}
