import Foundation
import Combine

@available(iOS 14.0, macOS 11.0, *)
@MainActor
public final class PlayerViewModel: ObservableObject {
    
    @Published public private(set) var playerStatus: PlayerStatus = PlayerStatus()
    @Published public private(set) var currentPlaylist: Playlist?
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?
    
    public var isPlaying: Bool {
        playerStatus.state == .playing
    }
    
    public var isPaused: Bool {
        playerStatus.state == .paused
    }
    
    public var canPlayNext: Bool {
        guard let playlist = currentPlaylist else { return false }
        return playlist.hasNext || playerStatus.repeatMode == .all
    }
    
    public var canPlayPrevious: Bool {
        guard let playlist = currentPlaylist else { return false }
        return playlist.hasPrevious || playerStatus.repeatMode == .all || playerStatus.currentTime > 3.0
    }
    
    public var formattedCurrentTime: String {
        TimeFormatter.formatTime(playerStatus.currentTime)
    }
    
    public var formattedDuration: String {
        TimeFormatter.formatTime(playerStatus.duration)
    }
    
    public var progressPercentage: Double {
        playerStatus.progress
    }
    
    private let playbackManager = PlaybackManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    public init() {
        setupBindings()
    }
    
    
    public func togglePlayPause() {
        isLoading = true
        clearError()
        
        playbackManager.togglePlayPause()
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
    
    public func playNext() {
        isLoading = true
        clearError()
        
        playbackManager.next()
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
    
    public func playPrevious() {
        isLoading = true
        clearError()
        
        playbackManager.previous()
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
    
    public func seek(to progress: Double) {
        let time = progress * playerStatus.duration
        
        playbackManager.seek(to: time)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
    }
    
    public func setVolume(_ volume: Float) {
        playbackManager.setVolume(volume)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
    }
    
    public func toggleShuffle() {
        playbackManager.toggleShuffle()
    }
    
    public func toggleRepeatMode() {
        playbackManager.toggleRepeatMode()
    }
    
    public func switchMusicSource(to sourceType: PlaybackManager.MusicSourceType) {
        playbackManager.setMusicSource(sourceType)
    }
    
    public func clearError() {
        errorMessage = nil
    }
    
    
    private func setupBindings() {
        playbackManager.statusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.playerStatus = status
                
                if case .error(let error) = status.state {
                    self?.handleError(MusicSourceError.playbackFailed(error))
                }
            }
            .store(in: &cancellables)
        
        playbackManager.playlistPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: \.currentPlaylist, on: self)
            .store(in: &cancellables)
    }
    
    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        print("Player error: \(error.localizedDescription)")
    }
}
