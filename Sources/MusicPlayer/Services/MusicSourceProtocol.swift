import Foundation
import Combine

@available(iOS 14.0, macOS 11.0, *)
public protocol MusicSourceProtocol {
    var sourceName: String { get }
    
    var statusPublisher: AnyPublisher<PlayerStatus, Never> { get }
    
    var progressPublisher: AnyPublisher<TimeInterval, Never> { get }
    
    func loadSong(_ song: Song) -> AnyPublisher<Void, Error>
    
    func play() -> AnyPublisher<Void, Error>
    
    func pause() -> AnyPublisher<Void, Error>
    
    func stop() -> AnyPublisher<Void, Error>
    
    func seek(to time: TimeInterval) -> AnyPublisher<Void, Error>
    
    func setVolume(_ volume: Float) -> AnyPublisher<Void, Error>
}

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
