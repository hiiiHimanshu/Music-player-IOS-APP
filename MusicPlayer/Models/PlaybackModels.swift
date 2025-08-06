import Foundation

/// Represents the current playback state of the music player
public enum PlaybackState: Equatable {
    case stopped
    case playing
    case paused
    case loading
    case error(String)
}

/// Represents repeat modes for the player
public enum RepeatMode: CaseIterable {
    case off
    case all
    case one
    
    public var displayName: String {
        switch self {
        case .off: return "Off"
        case .all: return "Repeat All"
        case .one: return "Repeat One"
        }
    }
}

/// Represents the current player status with all relevant information
public struct PlayerStatus: Equatable {
    public let state: PlaybackState
    public let currentSong: Song?
    public let currentTime: TimeInterval
    public let duration: TimeInterval
    public let isShuffleEnabled: Bool
    public let repeatMode: RepeatMode
    public let volume: Float
    
    public init(
        state: PlaybackState = .stopped,
        currentSong: Song? = nil,
        currentTime: TimeInterval = 0,
        duration: TimeInterval = 0,
        isShuffleEnabled: Bool = false,
        repeatMode: RepeatMode = .off,
        volume: Float = 1.0
    ) {
        self.state = state
        self.currentSong = currentSong
        self.currentTime = currentTime
        self.duration = duration
        self.isShuffleEnabled = isShuffleEnabled
        self.repeatMode = repeatMode
        self.volume = volume
    }
    
    public var progress: Double {
        guard duration > 0 else { return 0.0 }
        return currentTime / duration
    }
    
    public static func == (lhs: PlayerStatus, rhs: PlayerStatus) -> Bool {
        return lhs.state == rhs.state &&
               lhs.currentSong == rhs.currentSong &&
               lhs.currentTime == rhs.currentTime &&
               lhs.duration == rhs.duration &&
               lhs.isShuffleEnabled == rhs.isShuffleEnabled &&
               lhs.repeatMode == rhs.repeatMode &&
               lhs.volume == rhs.volume
    }
}
