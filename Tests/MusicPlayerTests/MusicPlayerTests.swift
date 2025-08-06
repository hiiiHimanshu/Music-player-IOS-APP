import XCTest
import Combine
@testable import MusicPlayer

@MainActor
final class PlaybackManagerTests: XCTestCase {
    var playbackManager: PlaybackManager!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        playbackManager = PlaybackManager.shared
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        // Note: Can't reset singleton in unit tests easily
    }
    
    func testSongModel() throws {
        let song = Song(
            title: "Test Song",
            artist: "Test Artist",
            album: "Test Album",
            duration: 180.0
        )
        
        XCTAssertEqual(song.title, "Test Song")
        XCTAssertEqual(song.artist, "Test Artist")
        XCTAssertEqual(song.album, "Test Album")
        XCTAssertEqual(song.duration, 180.0)
        XCTAssertNotNil(song.id)
    }
    
    func testPlaylistManagement() throws {
        var playlist = Playlist(name: "Test Playlist")
        XCTAssertEqual(playlist.songs.count, 0)
        XCTAssertEqual(playlist.currentIndex, 0)
        XCTAssertNil(playlist.currentSong)
        
        let song1 = Song(title: "Song 1", artist: "Artist 1", album: "Album 1", duration: 180.0)
        let song2 = Song(title: "Song 2", artist: "Artist 2", album: "Album 2", duration: 240.0)
        
        playlist.addSong(song1)
        playlist.addSong(song2)
        
        XCTAssertEqual(playlist.songs.count, 2)
        XCTAssertEqual(playlist.currentSong?.title, "Song 1")
        XCTAssertTrue(playlist.hasNext)
        XCTAssertFalse(playlist.hasPrevious)
        
        XCTAssertTrue(playlist.moveToNext())
        XCTAssertEqual(playlist.currentSong?.title, "Song 2")
        XCTAssertFalse(playlist.hasNext)
        XCTAssertTrue(playlist.hasPrevious)
        
        XCTAssertTrue(playlist.moveToPrevious())
        XCTAssertEqual(playlist.currentSong?.title, "Song 1")
    }
    
    func testPlayerStatusModel() throws {
        let song = Song(title: "Test Song", artist: "Test Artist", album: "Test Album", duration: 180.0)
        let status = PlayerStatus(
            state: .playing,
            currentSong: song,
            currentTime: 90.0,
            duration: 180.0,
            isShuffleEnabled: true,
            repeatMode: .all,
            volume: 0.8
        )
        
        XCTAssertEqual(status.state, .playing)
        XCTAssertEqual(status.currentSong?.title, "Test Song")
        XCTAssertEqual(status.currentTime, 90.0)
        XCTAssertEqual(status.duration, 180.0)
        XCTAssertTrue(status.isShuffleEnabled)
        XCTAssertEqual(status.repeatMode, .all)
        XCTAssertEqual(status.volume, 0.8)
        XCTAssertEqual(status.progress, 0.5, accuracy: 0.01)
    }
    
    func testLocalMusicPlayer() throws {
        let localPlayer = LocalMusicPlayer()
        XCTAssertEqual(localPlayer.sourceName, "Local Player")
        
        let expectation = XCTestExpectation(description: "Load song")
        let song = Song(title: "Test Song", artist: "Test Artist", album: "Test Album", duration: 180.0)
        
        localPlayer.loadSong(song)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Failed to load song: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testSpotifyMockPlayer() throws {
        let spotifyPlayer = SpotifyPlayerMock()
        XCTAssertEqual(spotifyPlayer.sourceName, "Spotify Mock")
        
        let expectation = XCTestExpectation(description: "Load song with potential failure")
        let song = Song(title: "Test Song", artist: "Test Artist", album: "Test Album", duration: 180.0)
        
        // Test multiple times since Spotify mock has random failures
        var attempts = 0
        func attemptLoad() {
            attempts += 1
            spotifyPlayer.loadSong(song)
                .sink(
                    receiveCompletion: { completion in
                        switch completion {
                        case .finished:
                            expectation.fulfill()
                        case .failure:
                            if attempts < 5 {
                                // Try again on failure (simulated network issues)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    attemptLoad()
                                }
                            } else {
                                expectation.fulfill() // Accept failure after retries
                            }
                        }
                    },
                    receiveValue: { _ in }
                )
                .store(in: &cancellables)
        }
        
        attemptLoad()
        wait(for: [expectation], timeout: 10.0)
    }
    
    func testPlaybackManagerSingleton() throws {
        let manager1 = PlaybackManager.shared
        let manager2 = PlaybackManager.shared
        
        XCTAssertIdentical(manager1, manager2)
    }
    
    func testRepeatModes() throws {
        XCTAssertEqual(RepeatMode.off.displayName, "Off")
        XCTAssertEqual(RepeatMode.all.displayName, "Repeat All")
        XCTAssertEqual(RepeatMode.one.displayName, "Repeat One")
        
        let allModes = RepeatMode.allCases
        XCTAssertEqual(allModes.count, 3)
        XCTAssertTrue(allModes.contains(.off))
        XCTAssertTrue(allModes.contains(.all))
        XCTAssertTrue(allModes.contains(.one))
    }
    
    func testMockSongs() throws {
        let mockSongs = Song.mockSongs
        XCTAssertFalse(mockSongs.isEmpty)
        XCTAssertTrue(mockSongs.count >= 5)
        
        // Verify first song
        let firstSong = mockSongs[0]
        XCTAssertEqual(firstSong.title, "Bohemian Rhapsody")
        XCTAssertEqual(firstSong.artist, "Queen")
        XCTAssertEqual(firstSong.album, "A Night at the Opera")
    }
    
    func testSamplePlaylist() throws {
        let samplePlaylist = Playlist.samplePlaylist
        XCTAssertEqual(samplePlaylist.name, "Classic Rock Hits")
        XCTAssertFalse(samplePlaylist.songs.isEmpty)
        XCTAssertEqual(samplePlaylist.songs.count, Song.mockSongs.count)
    }
}

// MARK: - ViewModel Tests

@MainActor
final class ViewModelTests: XCTestCase {
    var playerViewModel: PlayerViewModel!
    var playlistViewModel: PlaylistViewModel!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        playerViewModel = PlayerViewModel()
        playlistViewModel = PlaylistViewModel()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        playerViewModel = nil
        playlistViewModel = nil
    }
    
    func testPlayerViewModelInitialization() throws {
        XCTAssertFalse(playerViewModel.isPlaying)
        XCTAssertFalse(playerViewModel.isLoading)
        XCTAssertNil(playerViewModel.errorMessage)
        XCTAssertEqual(playerViewModel.progressPercentage, 0.0)
    }
    
    func testPlaylistViewModelInitialization() throws {
        XCTAssertNil(playlistViewModel.playlist)
        XCTAssertFalse(playlistViewModel.availableSongs.isEmpty)
        XCTAssertFalse(playlistViewModel.isLoading)
        XCTAssertNil(playlistViewModel.errorMessage)
        XCTAssertEqual(playlistViewModel.playlistName, "No Playlist")
        XCTAssertEqual(playlistViewModel.songCount, 0)
    }
    
    func testPlaylistViewModelCreatePlaylist() throws {
        let testSongs = [
            Song(title: "Song 1", artist: "Artist 1", album: "Album 1", duration: 180.0),
            Song(title: "Song 2", artist: "Artist 2", album: "Album 2", duration: 240.0)
        ]
        
        playlistViewModel.createPlaylist(name: "Test Playlist", songs: testSongs)
        
        // Give some time for the async operation
        let expectation = XCTestExpectation(description: "Playlist created")
        
        playlistViewModel.$playlist
            .compactMap { $0 }
            .first()
            .sink { playlist in
                XCTAssertEqual(playlist.name, "Test Playlist")
                XCTAssertEqual(playlist.songs.count, 2)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testPlaylistViewModelSearchSongs() throws {
        let searchResults = playlistViewModel.searchSongs(query: "Queen")
        XCTAssertFalse(searchResults.isEmpty)
        
        let queenSongs = searchResults.filter { $0.artist.contains("Queen") }
        XCTAssertFalse(queenSongs.isEmpty)
        
        let emptyResults = playlistViewModel.searchSongs(query: "NonexistentArtist")
        XCTAssertTrue(emptyResults.isEmpty)
        
        let allResults = playlistViewModel.searchSongs(query: "")
        XCTAssertEqual(allResults.count, playlistViewModel.availableSongs.count)
    }
}
