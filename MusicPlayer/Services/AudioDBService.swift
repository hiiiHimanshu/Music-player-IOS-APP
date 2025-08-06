import Foundation
import Combine

/// Service for interacting with TheAudioDB API
@available(iOS 14.0, macOS 11.0, *)
public final class AudioDBService: ObservableObject {
    
    // MARK: - Properties
    private let baseURL = "https://www.theaudiodb.com/api/v1/json"
    private let apiKey: String?
    private let session = URLSession.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(apiKey: String? = nil) {
        self.apiKey = apiKey
    }
    
    // MARK: - Private Helper Methods
    private func buildURL(endpoint: String) -> URL? {
        let keyPath = apiKey ?? "1" // Use test key if no API key provided
        return URL(string: "\(baseURL)/\(keyPath)/\(endpoint)")
    }
    
    private func performRequest<T: Codable>(_ url: URL, responseType: T.Type) -> AnyPublisher<T, AudioDBError> {
        return session.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return AudioDBError.decodingError
                } else {
                    return AudioDBError.networkError(error.localizedDescription)
                }
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Public API Methods
    
    /// Search for artists by name
    public func searchArtist(name: String) -> AnyPublisher<[AudioDBArtist], AudioDBError> {
        guard let url = buildURL(endpoint: "search.php?s=\(name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBSearchResponse.self)
            .map { $0.artists ?? [] }
            .eraseToAnyPublisher()
    }
    
    /// Get artist details by ID
    public func getArtist(id: String) -> AnyPublisher<AudioDBArtist?, AudioDBError> {
        guard let url = buildURL(endpoint: "artist.php?i=\(id)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBSearchResponse.self)
            .map { $0.artists?.first }
            .eraseToAnyPublisher()
    }
    
    /// Get all albums for an artist
    public func getAlbums(artistId: String) -> AnyPublisher<[AudioDBAlbum], AudioDBError> {
        guard let url = buildURL(endpoint: "album.php?i=\(artistId)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBAlbumResponse.self)
            .map { $0.album ?? [] }
            .eraseToAnyPublisher()
    }
    
    /// Get album details by ID
    public func getAlbum(id: String) -> AnyPublisher<AudioDBAlbum?, AudioDBError> {
        guard let url = buildURL(endpoint: "album.php?m=\(id)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBAlbumResponse.self)
            .map { $0.album?.first }
            .eraseToAnyPublisher()
    }
    
    /// Get all tracks for an album
    public func getTracks(albumId: String) -> AnyPublisher<[AudioDBTrack], AudioDBError> {
        guard let url = buildURL(endpoint: "track.php?m=\(albumId)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBTrackResponse.self)
            .map { $0.track ?? [] }
            .eraseToAnyPublisher()
    }
    
    /// Get track details by ID
    public func getTrack(id: String) -> AnyPublisher<AudioDBTrack?, AudioDBError> {
        guard let url = buildURL(endpoint: "track.php?h=\(id)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBTrackResponse.self)
            .map { $0.track?.first }
            .eraseToAnyPublisher()
    }
    
    /// Get artist discography (album names and years only)
    public func getDiscography(artistName: String) -> AnyPublisher<[AudioDBDiscography], AudioDBError> {
        guard let url = buildURL(endpoint: "discography.php?s=\(artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBDiscographyResponse.self)
            .map { $0.album ?? [] }
            .eraseToAnyPublisher()
    }
    
    /// Get music videos for an artist
    public func getMusicVideos(artistId: String) -> AnyPublisher<[AudioDBMusicVideo], AudioDBError> {
        guard let url = buildURL(endpoint: "mvid.php?i=\(artistId)") else {
            return Fail(error: AudioDBError.invalidURL).eraseToAnyPublisher()
        }
        
        return performRequest(url, responseType: AudioDBMusicVideoResponse.self)
            .map { $0.mvids ?? [] }
            .eraseToAnyPublisher()
    }
}

// MARK: - Error Types
public enum AudioDBError: Error, LocalizedError {
    case invalidURL
    case networkError(String)
    case decodingError
    case noData
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let message):
            return "Network error: \(message)"
        case .decodingError:
            return "Failed to decode response"
        case .noData:
            return "No data available"
        }
    }
}
