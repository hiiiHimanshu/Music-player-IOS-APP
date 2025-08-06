import Foundation
import Combine

@available(iOS 14.0, macOS 11.0, *)
public final class PlaybackManager: ObservableObject {
    
    @MainActor public static let shared = PlaybackManager()
    
    @Published public private(set) var currentPlaylist: Playlist?
    @Published public private(set) var playerStatus: PlayerStatus = PlayerStatus()
    @Published public private(set) var currentSource: MusicSourceProtocol?
    
    private var cancellables = Set<AnyCancellable>()
    private let audioSessionManager = AudioSessionManager()
    
    private let localPlayer = LocalMusicPlayer()
    private let spotifyPlayer = SpotifyPlayerMock()
    
    public var statusPublisher: AnyPublisher<PlayerStatus, Never> {
        $playerStatus.eraseToAnyPublisher()
    }
    
    public var playlistPublisher: AnyPublisher<Playlist?, Never> {
        $currentPlaylist.eraseToAnyPublisher()
    }
    
    private init() {
        setupAudioSession()
        setMusicSource(.local) // Default to local player
    }
    
    
    public enum MusicSourceType {
        case local
        case spotify
    }
    
    public func setMusicSource(_ sourceType: MusicSourceType) {
        let newSource: MusicSourceProtocol
        
        switch sourceType {
        case .local:
            newSource = localPlayer
        case .spotify:
            newSource = spotifyPlayer
        }
        
        if currentSource != nil {
            stop()
                .sink(
                    receiveCompletion: { _ in },
                    receiveValue: { }
                )
                .store(in: &cancellables)
        }
        
        currentSource = newSource
        setupSourceBindings()
    }
    
    
    public func loadPlaylist(_ playlist: Playlist) {
        currentPlaylist = playlist
        
        if let currentSong = playlist.currentSong {
            loadSong(currentSong)
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            print("Failed to load song: \(error.localizedDescription)")
                        }
                    },
                    receiveValue: { }
                )
                .store(in: &cancellables)
        }
    }
    
    public func addSongToPlaylist(_ song: Song) {
        guard var playlist = currentPlaylist else {
            var newPlaylist = Playlist(name: "Queue", songs: [song])
            currentPlaylist = newPlaylist
            loadSong(song)
                .sink(
                    receiveCompletion: { _ in },
                    receiveValue: { }
                )
                .store(in: &cancellables)
            return
        }
        
        playlist.addSong(song)
        currentPlaylist = playlist
    }
    
    public func removeSongFromPlaylist(at index: Int) {
        guard var playlist = currentPlaylist else { return }
        
        let wasCurrentSong = index == playlist.currentIndex
        playlist.removeSong(at: index)
        currentPlaylist = playlist
        
        if wasCurrentSong, let newCurrentSong = playlist.currentSong {
            loadSong(newCurrentSong)
                .sink(
                    receiveCompletion: { _ in },
                    receiveValue: { }
                )
                .store(in: &cancellables)
        }
    }
    
    
    public func play() -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.play()
    }
    
    public func pause() -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.pause()
    }
    
    public func stop() -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.stop()
    }
    
    public func togglePlayPause() -> AnyPublisher<Void, Error> {
        switch playerStatus.state {
        case .playing:
            return pause()
        case .paused, .stopped:
            return play()
        case .loading:
            return Fail(error: MusicSourceError.playbackFailed("Song is still loading"))
                .eraseToAnyPublisher()
        case .error:
            return play() // Try to recover
        }
    }
    
    public func next() -> AnyPublisher<Void, Error> {
        guard var playlist = currentPlaylist else {
            return Fail(error: MusicSourceError.playbackFailed("No playlist available"))
                .eraseToAnyPublisher()
        }
        
        if playerStatus.repeatMode == .one {
            return seek(to: 0)
        }
        
        if playlist.hasNext || playerStatus.repeatMode == .all {
            if !playlist.moveToNext() && playerStatus.repeatMode == .all {
                _ = playlist.jumpToSong(at: 0)
            }
            
            currentPlaylist = playlist
            
            if let nextSong = playlist.currentSong {
                return loadAndPlay(nextSong)
            }
        }
        
        return Fail(error: MusicSourceError.playbackFailed("No next song available"))
            .eraseToAnyPublisher()
    }
    
    public func previous() -> AnyPublisher<Void, Error> {
        guard var playlist = currentPlaylist else {
            return Fail(error: MusicSourceError.playbackFailed("No playlist available"))
                .eraseToAnyPublisher()
        }
        
        if playerStatus.currentTime > 3.0 {
            return seek(to: 0)
        }
        
        if playlist.hasPrevious || playerStatus.repeatMode == .all {
            if !playlist.moveToPrevious() && playerStatus.repeatMode == .all {
                _ = playlist.jumpToSong(at: playlist.songs.count - 1)
            }
            
            currentPlaylist = playlist
            
            if let previousSong = playlist.currentSong {
                return loadAndPlay(previousSong)
            }
        }
        
        return Fail(error: MusicSourceError.playbackFailed("No previous song available"))
            .eraseToAnyPublisher()
    }
    
    public func seek(to time: TimeInterval) -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.seek(to: time)
    }
    
    public func setVolume(_ volume: Float) -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.setVolume(volume)
    }
    
    
    public func toggleShuffle() {
        guard var playlist = currentPlaylist else { return }
        
        if playerStatus.isShuffleEnabled {
            updatePlayerStatus(isShuffleEnabled: false)
        } else {
            playlist.shuffle()
            currentPlaylist = playlist
            updatePlayerStatus(isShuffleEnabled: true)
        }
    }
    
    public func toggleRepeatMode() {
        let modes = RepeatMode.allCases
        let currentIndex = modes.firstIndex(of: playerStatus.repeatMode) ?? 0
        let nextIndex = (currentIndex + 1) % modes.count
        let nextMode = modes[nextIndex]
        
        updatePlayerStatus(repeatMode: nextMode)
    }
    
    
    private func setupAudioSession() {
        audioSessionManager.setupAudioSession()
    }
    
    private func setupSourceBindings() {
        guard let source = currentSource else { return }
        
        cancellables.removeAll()
        
        source.statusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.handleStatusUpdate(status)
            }
            .store(in: &cancellables)
        
        source.statusPublisher
            .compactMap { status in
                status.state == .stopped && status.currentTime >= status.duration && status.duration > 0 ? () : nil
            }
            .sink { [weak self] _ in
                self?.handleSongCompletion()
            }
            .store(in: &cancellables)
    }
    
    private func loadSong(_ song: Song) -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.loadSong(song)
    }
    
    private func loadAndPlay(_ song: Song) -> AnyPublisher<Void, Error> {
        guard let source = currentSource else {
            return Fail(error: MusicSourceError.playbackFailed("No music source available"))
                .eraseToAnyPublisher()
        }
        
        return source.loadSong(song)
            .flatMap { source.play() }
            .eraseToAnyPublisher()
    }
    
    private func handleStatusUpdate(_ status: PlayerStatus) {
        let updatedStatus = PlayerStatus(
            state: status.state,
            currentSong: status.currentSong,
            currentTime: status.currentTime,
            duration: status.duration,
            isShuffleEnabled: playerStatus.isShuffleEnabled,
            repeatMode: playerStatus.repeatMode,
            volume: status.volume
        )
        
        playerStatus = updatedStatus
    }
    
    private func handleSongCompletion() {
        next()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Failed to advance to next song: \(error.localizedDescription)")
                    }
                },
                receiveValue: { }
            )
            .store(in: &cancellables)
    }
    
    private func updatePlayerStatus(
        isShuffleEnabled: Bool? = nil,
        repeatMode: RepeatMode? = nil
    ) {
        let updatedStatus = PlayerStatus(
            state: playerStatus.state,
            currentSong: playerStatus.currentSong,
            currentTime: playerStatus.currentTime,
            duration: playerStatus.duration,
            isShuffleEnabled: isShuffleEnabled ?? playerStatus.isShuffleEnabled,
            repeatMode: repeatMode ?? playerStatus.repeatMode,
            volume: playerStatus.volume
        )
        
        playerStatus = updatedStatus
    }
}


private class AudioSessionManager {
    func setupAudioSession() {
        print("🔊 Audio session configured for music playback")
    }
}
