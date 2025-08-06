import Foundation
import Combine

@available(iOS 14.0, macOS 11.0, *)
@MainActor
public final class PlaylistViewModel: ObservableObject {
    
    @Published public private(set) var playlist: Playlist?
    @Published public private(set) var availableSongs: [Song] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var searchResults: [Song] = []
    @Published public private(set) var isSearching = false
    @Published public var searchQuery = ""
    
    public var songs: [Song] {
        playlist?.songs ?? []
    }
    
    public var currentSongIndex: Int {
        playlist?.currentIndex ?? -1
    }
    
    public var playlistName: String {
        playlist?.name ?? "No Playlist"
    }
    
    public var songCount: Int {
        songs.count
    }
    
    public var totalDuration: TimeInterval {
        songs.reduce(0) { $0 + $1.duration }
    }
    
    public var formattedTotalDuration: String {
        TimeFormatter.formatTime(totalDuration)
    }
    
    private let playbackManager = PlaybackManager.shared
    private let musicSearchService = MusicSearchService()
    private var cancellables = Set<AnyCancellable>()
    
    public init() {
        setupBindings()
        loadAvailableSongs()
    }
    
    
    public func createPlaylist(name: String, songs: [Song] = []) {
        let newPlaylist = Playlist(name: name, songs: songs)
        playbackManager.loadPlaylist(newPlaylist)
    }
    
    public func addSong(_ song: Song) {
        playbackManager.addSongToPlaylist(song)
    }
    
    public func removeSong(at index: Int) {
        guard index >= 0 && index < songs.count else { return }
        playbackManager.removeSongFromPlaylist(at: index)
    }
    
    public func moveSong(from source: IndexSet, to destination: Int) {
        guard var currentPlaylist = playlist else { return }
        
        var newSongs = currentPlaylist.songs
        newSongs.move(fromOffsets: source, toOffset: destination)
        
        let sourceIndex = source.first ?? 0
        let currentIndex = currentPlaylist.currentIndex
        
        var newCurrentIndex = currentIndex
        
        if sourceIndex == currentIndex {
            newCurrentIndex = destination > sourceIndex ? destination - 1 : destination
        } else if sourceIndex < currentIndex && destination > currentIndex {
            newCurrentIndex = currentIndex - 1
        } else if sourceIndex > currentIndex && destination <= currentIndex {
            newCurrentIndex = currentIndex + 1
        }
        
        var updatedPlaylist = Playlist(
            id: currentPlaylist.id,
            name: currentPlaylist.name,
            songs: newSongs,
            currentIndex: newCurrentIndex
        )
        
        playbackManager.loadPlaylist(updatedPlaylist)
    }
    
    public func jumpToSong(at index: Int) {
        guard var currentPlaylist = playlist else { return }
        guard index >= 0 && index < currentPlaylist.songs.count else { return }
        
        if currentPlaylist.jumpToSong(at: index) {
            playbackManager.loadPlaylist(currentPlaylist)
            
            if let song = currentPlaylist.currentSong {
                isLoading = true
                
                playbackManager.loadAndPlay(song)
                    .receive(on: DispatchQueue.main)
                    .sink(
                        receiveCompletion: { [weak self] completion in
                            self?.isLoading = false
                            if case .failure(let error) = completion {
                                self?.handleError(error)
                            }
                        },
                        receiveValue: { [weak self] _ in
                            self?.isLoading = false
                        }
                    )
                    .store(in: &cancellables)
            }
        }
    }
    
    public func shufflePlaylist() {
        playbackManager.toggleShuffle()
    }
    
    public func clearPlaylist() {
        let emptyPlaylist = Playlist(name: "Empty Playlist")
        playbackManager.loadPlaylist(emptyPlaylist)
    }
    
    public func loadSamplePlaylist() {
        let samplePlaylist = Playlist.samplePlaylist
        playbackManager.loadPlaylist(samplePlaylist)
    }
    
    public func searchSongs(query: String) -> [Song] {
        guard !query.isEmpty else { return availableSongs }
        
        return availableSongs.filter { song in
            song.title.localizedCaseInsensitiveContains(query) ||
            song.artist.localizedCaseInsensitiveContains(query) ||
            song.album.localizedCaseInsensitiveContains(query)
        }
    }
    
    
    public func searchOnline(artistName: String) {
        guard !artistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        errorMessage = nil
        
        musicSearchService.searchSongs(artistName: artistName)
        
        musicSearchService.$searchResults
            .receive(on: DispatchQueue.main)
            .assign(to: \.searchResults, on: self)
            .store(in: &cancellables)
        
        musicSearchService.$isSearching
            .receive(on: DispatchQueue.main)
            .assign(to: \.isSearching, on: self)
            .store(in: &cancellables)
        
        musicSearchService.$searchError
            .receive(on: DispatchQueue.main)
            .assign(to: \.errorMessage, on: self)
            .store(in: &cancellables)
    }
    
    public func addSearchResult(_ song: Song) {
        addSong(song)
    }
    
    public func createPlaylistFromSearchResults(name: String) {
        guard !searchResults.isEmpty else { return }
        let newPlaylist = Playlist(name: name, songs: searchResults)
        playbackManager.loadPlaylist(newPlaylist)
        clearSearchResults()
    }
    
    public func addAllSearchResults() {
        for song in searchResults {
            addSong(song)
        }
        clearSearchResults()
    }
    
    public func clearSearchResults() {
        searchResults = []
        searchQuery = ""
        isSearching = false
        musicSearchService.clearSearch()
    }
    
    public func loadTrendingSongs() {
        isLoading = true
        errorMessage = nil
        
        musicSearchService.getTrendingSongs()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] songs in
                    self?.searchResults = songs
                    self?.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
    
    public func clearError() {
        errorMessage = nil
    }
    
    
    private func setupBindings() {
        playbackManager.playlistPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: \.playlist, on: self)
            .store(in: &cancellables)
    }
    
    private func loadAvailableSongs() {
        availableSongs = Song.mockSongs + [
            Song(
                title: "Thunderstruck",
                artist: "AC/DC",
                album: "The Razors Edge",
                duration: 292.0,
                artworkURL: URL(string: "https://example.com/acdc-artwork.jpg")
            ),
            Song(
                title: "Smells Like Teen Spirit",
                artist: "Nirvana",
                album: "Nevermind",
                duration: 301.0,
                artworkURL: URL(string: "https://example.com/nirvana-artwork.jpg")
            ),
            Song(
                title: "Black",
                artist: "Pearl Jam",
                album: "Ten",
                duration: 343.0,
                artworkURL: URL(string: "https://example.com/pearljam-artwork.jpg")
            ),
            Song(
                title: "November Rain",
                artist: "Guns N' Roses",
                album: "Use Your Illusion I",
                duration: 537.0,
                artworkURL: URL(string: "https://example.com/gnr2-artwork.jpg")
            ),
            Song(
                title: "Comfortably Numb",
                artist: "Pink Floyd",
                album: "The Wall",
                duration: 382.0,
                artworkURL: URL(string: "https://example.com/pinkfloyd-artwork.jpg")
            )
        ]
    }
    
    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        print("Playlist error: \(error.localizedDescription)")
    }
}


private extension PlaybackManager {
    func loadAndPlay(_ song: Song) -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.loadSong(song)
            .flatMap { source.play() }
            .eraseToAnyPublisher()
    }
}
