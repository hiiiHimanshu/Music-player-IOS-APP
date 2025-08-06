import Foundation
import Combine

@available(iOS 14.0, macOS 11.0, *)
public final class MusicSearchService: ObservableObject {
    
    @Published public private(set) var searchResults: [Song] = []
    @Published public private(set) var isSearching = false
    @Published public private(set) var searchError: String?
    @Published public private(set) var featuredArtists: [AudioDBArtist] = []
    @Published public private(set) var popularAlbums: [AudioDBAlbum] = []
    
    private let audioDBService: AudioDBService
    private var cancellables = Set<AnyCancellable>()
    
    public init(apiKey: String? = nil) {
        self.audioDBService = AudioDBService(apiKey: apiKey)
        loadFeaturedContent()
    }
    
    
    public func searchSongs(artistName: String) {
        guard !artistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        searchError = nil
        
        audioDBService.searchArtist(name: artistName)
            .flatMap { [weak self] artists -> AnyPublisher<[Song], AudioDBError> in
                guard let self = self, let artist = artists.first else {
                    return Just([]).setFailureType(to: AudioDBError.self).eraseToAnyPublisher()
                }
                
                return self.getArtistSongs(artistId: artist.id)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isSearching = false
                    if case .failure(let error) = completion {
                        self?.searchError = error.localizedDescription
                        self?.searchResults = []
                    }
                },
                receiveValue: { [weak self] songs in
                    self?.searchResults = songs
                    self?.searchError = nil
                }
            )
            .store(in: &cancellables)
    }
    
    public func getArtistSongs(artistId: String) -> AnyPublisher<[Song], AudioDBError> {
        return audioDBService.getAlbums(artistId: artistId)
            .flatMap { [weak self] albums -> AnyPublisher<[Song], AudioDBError> in
                guard let self = self else {
                    return Fail(error: AudioDBError.noData).eraseToAnyPublisher()
                }
                
                let trackPublishers = albums.prefix(5).map { album in // Limit to first 5 albums
                    self.audioDBService.getTracks(albumId: album.id)
                        .map { tracks in tracks.map { $0.toSong() } }
                        .catch { _ in Just([Song]()).setFailureType(to: AudioDBError.self) } // Continue even if some albums fail
                        .eraseToAnyPublisher()
                }
                
                let initialPublisher = Just([Song]()).setFailureType(to: AudioDBError.self).eraseToAnyPublisher()
                
                return trackPublishers.reduce(initialPublisher) { combined, publisher in
                    combined.combineLatest(publisher) { songs1, songs2 in
                        songs1 + songs2
                    }
                    .eraseToAnyPublisher()
                }
            }
            .eraseToAnyPublisher()
    }
    
    public func getAlbumSongs(albumId: String) -> AnyPublisher<[Song], AudioDBError> {
        return audioDBService.getTracks(albumId: albumId)
            .map { tracks in tracks.map { $0.toSong() } }
            .eraseToAnyPublisher()
    }
    
    public func searchAlbums(artistName: String) -> AnyPublisher<[AudioDBAlbum], AudioDBError> {
        return audioDBService.searchArtist(name: artistName)
            .flatMap { [weak self] artists -> AnyPublisher<[AudioDBAlbum], AudioDBError> in
                guard let self = self, let artist = artists.first else {
                    return Just([]).setFailureType(to: AudioDBError.self).eraseToAnyPublisher()
                }
                
                return self.audioDBService.getAlbums(artistId: artist.id)
            }
            .eraseToAnyPublisher()
    }
    
    public func getTrendingSongs() -> AnyPublisher<[Song], AudioDBError> {
        let popularArtists = ["Coldplay", "Queen", "The Beatles", "Led Zeppelin", "Pink Floyd"]
        let randomArtist = popularArtists.randomElement() ?? "Queen"
        
        return audioDBService.searchArtist(name: randomArtist)
            .flatMap { [weak self] artists -> AnyPublisher<[Song], AudioDBError> in
                guard let self = self, let artist = artists.first else {
                    return Just([]).setFailureType(to: AudioDBError.self).eraseToAnyPublisher()
                }
                
                return self.getArtistSongs(artistId: artist.id)
            }
            .eraseToAnyPublisher()
    }
    
    public func clearSearch() {
        searchResults = []
        searchError = nil
        isSearching = false
    }
    
    
    private func loadFeaturedContent() {
        let featuredArtistNames = ["Queen", "The Beatles", "Coldplay", "Ed Sheeran", "Adele"]
        
        Publishers.MergeMany(
            featuredArtistNames.map { name in
                audioDBService.searchArtist(name: name)
                    .map { $0.first }
                    .catch { _ in Just(nil) }
                    .eraseToAnyPublisher()
            }
        )
        .collect()
        .map { artists in artists.compactMap { $0 } }
        .receive(on: DispatchQueue.main)
        .sink { [weak self] artists in
            self?.featuredArtists = artists
        }
        .store(in: &cancellables)
        
        audioDBService.searchArtist(name: "Queen")
            .flatMap { [weak self] artists -> AnyPublisher<[AudioDBAlbum], AudioDBError> in
                guard let self = self, let artist = artists.first else {
                    return Just([]).setFailureType(to: AudioDBError.self).eraseToAnyPublisher()
                }
                return self.audioDBService.getAlbums(artistId: artist.id)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] albums in
                    self?.popularAlbums = Array(albums.prefix(10))
                }
            )
            .store(in: &cancellables)
    }
}


extension MusicSearchService {
    public func createPlaylistFromSearch(name: String) -> Playlist {
        return Playlist(name: name, songs: searchResults)
    }
    
    public func addSearchResultsToPlaylist(_ playlist: inout Playlist) {
        for song in searchResults {
            playlist.addSong(song)
        }
    }
}
