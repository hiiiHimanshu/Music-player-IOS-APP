import Foundation
import Combine

/// Protocol defining the interface for music sources
@available(iOS 14.0, macOS 11.0, *)
public protocol MusicSourceProtocol {
    /// The name identifier for this music source
    var sourceName: String { get }
    
    /// Publisher that emits the current playback status
    var statusPublisher: AnyPublisher<PlayerStatus, Never> { get }
    
    /// Publisher that emits playback time updates
    var progressPublisher: AnyPublisher<TimeInterval, Never> { get }
    
    /// Load a song for playback
    /// - Parameter song: The song to load
    /// - Returns: A publisher that completes when the song is loaded or fails with an error
    func loadSong(_ song: Song) -> AnyPublisher<Void, Error>
    
    /// Start playback
    /// - Returns: A publisher that completes when playback starts or fails with an error
    func play() -> AnyPublisher<Void, Error>
    
    /// Pause playback
    /// - Returns: A publisher that completes when playback is paused or fails with an error
    func pause() -> AnyPublisher<Void, Error>
    
    /// Stop playback
    /// - Returns: A publisher that completes when playback is stopped or fails with an error
    func stop() -> AnyPublisher<Void, Error>
    
    /// Seek to a specific time position
    /// - Parameter time: The time position to seek to
    /// - Returns: A publisher that completes when seeking is done or fails with an error
    func seek(to time: TimeInterval) -> AnyPublisher<Void, Error>
    
    /// Set the playback volume
    /// - Parameter volume: Volume level between 0.0 and 1.0
    /// - Returns: A publisher that completes when volume is set or fails with an error
    func setVolume(_ volume: Float) -> AnyPublisher<Void, Error>
}

/// Errors that can occur with music sources
public enum MusicSourceError: Error, LocalizedError {
    case songNotLoaded
    case playbackFailed(String)
    case networkError(String)
    case invalidURL
    case unsupportedFormat
    case permissionDenied
    
    public var errorDescription: String? {
        switch self {
        case .songNotLoaded:
            return "No song is currently loaded"
        case .playbackFailed(let reason):
            return "Playback failed: \(reason)"
        case .networkError(let reason):
            return "Network error: \(reason)"
        case .invalidURL:
            return "Invalid song URL"
        case .unsupportedFormat:
            return "Unsupported audio format"
        case .permissionDenied:
            return "Permission denied to access audio"
        }
    }
}
