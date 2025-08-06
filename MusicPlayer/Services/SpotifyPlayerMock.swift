import Foundation
import Combine

/// Mock Spotify player implementation that simulates Spotify API integration
@available(iOS 14.0, macOS 11.0, *)
public final class SpotifyPlayerMock: MusicSourceProtocol {
    public let sourceName = "Spotify Mock"
    
    // MARK: - Private Properties
    private let statusSubject = CurrentValueSubject<PlayerStatus, Never>(PlayerStatus())
    private let progressSubject = PassthroughSubject<TimeInterval, Never>()
    private var progressTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    private var currentSong: Song?
    private var currentTime: TimeInterval = 0
    private var isPlaying = false
    private var isConnected = false
    
    // MARK: - Public Publishers
    public var statusPublisher: AnyPublisher<PlayerStatus, Never> {
        statusSubject.eraseToAnyPublisher()
    }
    
    public var progressPublisher: AnyPublisher<TimeInterval, Never> {
        progressSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Initialization
    public init() {
        simulateSpotifyConnection()
    }
    
    deinit {
        progressTimer?.invalidate()
    }
    
    // MARK: - MusicSourceProtocol Implementation
    
    public func loadSong(_ song: Song) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            guard self.isConnected else {
                promise(.failure(MusicSourceError.networkError("Not connected to Spotify")))
                return
            }
            
            // Update status to loading
            self.updateStatus(state: .loading)
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate API call delay
                Thread.sleep(forTimeInterval: 1.0)
                
                // Simulate occasional network failures
                if Int.random(in: 1...10) == 1 {
                    DispatchQueue.main.async {
                        promise(.failure(MusicSourceError.networkError("Failed to load song from Spotify")))
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    self.currentSong = song
                    self.currentTime = 0
                    self.updateStatus(state: .stopped)
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func play() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            guard self.isConnected else {
                promise(.failure(MusicSourceError.networkError("Not connected to Spotify")))
                return
            }
            
            guard self.currentSong != nil else {
                promise(.failure(MusicSourceError.songNotLoaded))
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate API call
                Thread.sleep(forTimeInterval: 0.3)
                
                DispatchQueue.main.async {
                    self.isPlaying = true
                    self.updateStatus(state: .playing)
                    self.startProgressTimer()
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func pause() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            guard self.isConnected else {
                promise(.failure(MusicSourceError.networkError("Not connected to Spotify")))
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate API call
                Thread.sleep(forTimeInterval: 0.2)
                
                DispatchQueue.main.async {
                    self.isPlaying = false
                    self.updateStatus(state: .paused)
                    self.stopProgressTimer()
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func stop() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            DispatchQueue.main.async {
                self.isPlaying = false
                self.currentTime = 0
                self.updateStatus(state: .stopped)
                self.stopProgressTimer()
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func seek(to time: TimeInterval) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            guard self.isConnected else {
                promise(.failure(MusicSourceError.networkError("Not connected to Spotify")))
                return
            }
            
            guard let song = self.currentSong else {
                promise(.failure(MusicSourceError.songNotLoaded))
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate API call
                Thread.sleep(forTimeInterval: 0.2)
                
                DispatchQueue.main.async {
                    self.currentTime = max(0, min(time, song.duration))
                    self.updateStatus()
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func setVolume(_ volume: Float) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(MusicSourceError.playbackFailed("Player deallocated")))
                return
            }
            
            guard self.isConnected else {
                promise(.failure(MusicSourceError.networkError("Not connected to Spotify")))
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate API call
                Thread.sleep(forTimeInterval: 0.1)
                
                DispatchQueue.main.async {
                    let clampedVolume = max(0.0, min(1.0, volume))
                    self.updateStatus(volume: clampedVolume)
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    
    private func simulateSpotifyConnection() {
        // Simulate connection delay
        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 2.0) {
            DispatchQueue.main.async {
                self.isConnected = true
                print("🎵 Mock Spotify connection established")
            }
        }
    }
    
    private func startProgressTimer() {
        stopProgressTimer()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateProgress()
        }
    }
    
    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }
    
    private func updateProgress() {
        guard isPlaying, let song = currentSong else { return }
        
        currentTime += 0.1
        
        // Check if song has ended
        if currentTime >= song.duration {
            currentTime = song.duration
            isPlaying = false
            updateStatus(state: .stopped)
            stopProgressTimer()
        } else {
            updateStatus()
        }
        
        progressSubject.send(currentTime)
    }
    
    private func updateStatus(
        state: PlaybackState? = nil,
        volume: Float? = nil
    ) {
        let currentStatus = statusSubject.value
        let newStatus = PlayerStatus(
            state: state ?? currentStatus.state,
            currentSong: currentSong,
            currentTime: currentTime,
            duration: currentSong?.duration ?? 0,
            isShuffleEnabled: currentStatus.isShuffleEnabled,
            repeatMode: currentStatus.repeatMode,
            volume: volume ?? currentStatus.volume
        )
        statusSubject.send(newStatus)
    }
}
