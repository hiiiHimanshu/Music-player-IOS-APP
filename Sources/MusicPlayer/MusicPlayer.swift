

public enum MusicPlayer {
    @MainActor public static var shared: PlaybackManager {
        return PlaybackManager.shared
    }
    
    @MainActor
    public static func createPlayerViewModel() -> PlayerViewModel {
        return PlayerViewModel()
    }
    
    @MainActor
    public static func createPlaylistViewModel() -> PlaylistViewModel {
        return PlaylistViewModel()
    }
    
    public static func createLocalPlayer() -> LocalMusicPlayer {
        return LocalMusicPlayer()
    }
    
    public static func createSpotifyMockPlayer() -> SpotifyPlayerMock {
        return SpotifyPlayerMock()
    }
}

public extension MusicPlayer {
    static let version = "1.0.0"
    static let buildDate = "2025-08-05"
    
    static var info: String {
        return """
        MusicPlayer Library v\(version)
        Built on: \(buildDate)
        
        A modular music player service for iOS using MVVM architecture and Combine framework.
        
        Features:
        • Multiple music sources support
        • Reactive UI with Combine
        • Clean MVVM architecture
        • Singleton playback management
        • SwiftUI interface components
        """
    }
}
