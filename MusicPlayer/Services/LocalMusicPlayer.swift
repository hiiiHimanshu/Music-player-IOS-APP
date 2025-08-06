import Foundation
import Combine

/// Local music player implementation that simulates playing local files
@available(iOS 14.0, macOS 11.0, *)
public final class LocalMusicPlayer: MusicSourceProtocol {
    public let sourceName = "Local Player"
    
    // MARK: - Private Properties
    private let statusSubject = CurrentValueSubject<PlayerStatus, Never>(PlayerStatus())
    private let progressSubject = PassthroughSubject<TimeInterval, Never>()
    private var progressTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    private var currentSong: Song?
    private var currentTime: TimeInterval = 0
    private var isPlaying = false
    
    // MARK: - Public Publishers
    public var statusPublisher: AnyPublisher<PlayerStatus, Never> {
        statusSubject.eraseToAnyPublisher()
    }
    
    public var progressPublisher: AnyPublisher<TimeInterval, Never> {
        progressSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Initialization
    public init() {
        setupProgressTimer()
    }
    
    deinit {
        progressTimer?.invalidate()
    }
    
    // MARK: - MusicSourceProtocol Implementation
    
    public func loadSong(_ song: Song) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate loading delay
                Thread.sleep(forTimeInterval: 0.5)
                
                DispatchQueue.main.async {
                    self?.currentSong = song
                    self?.currentTime = 0
                    self?.updateStatus(state: .stopped)
                    promise(.success(()))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func play() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self, let song = self.currentSong else {
                promise(.failure(MusicSourceError.songNotLoaded))
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Simulate play preparation
                Thread.sleep(forTimeInterval: 0.1)
                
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
            DispatchQueue.main.async {
                self?.isPlaying = false
                self?.updateStatus(state: .paused)
                self?.stopProgressTimer()
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func stop() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            DispatchQueue.main.async {
                self?.isPlaying = false
                self?.currentTime = 0
                self?.updateStatus(state: .stopped)
                self?.stopProgressTimer()
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func seek(to time: TimeInterval) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self, let song = self.currentSong else {
                promise(.failure(MusicSourceError.songNotLoaded))
                return
            }
            
            DispatchQueue.main.async {
                self.currentTime = max(0, min(time, song.duration))
                self.updateStatus()
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func setVolume(_ volume: Float) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            DispatchQueue.main.async {
                let clampedVolume = max(0.0, min(1.0, volume))
                self?.updateStatus(volume: clampedVolume)
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    
    private func setupProgressTimer() {
        // Progress timer will be started/stopped with play/pause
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
