import Foundation

/// Represents a song in the music player
public struct Song: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let artist: String
    public let album: String
    public let duration: TimeInterval
    public let artworkURL: URL?
    public let sourceURL: URL?
    
    public init(
        id: UUID = UUID(),
        title: String,
        artist: String,
        album: String,
        duration: TimeInterval,
        artworkURL: URL? = nil,
        sourceURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.artworkURL = artworkURL
        self.sourceURL = sourceURL
    }
}

// MARK: - Sample Data
extension Song {
    public static let mockSongs: [Song] = [
        Song(
            title: "Bohemian Rhapsody",
            artist: "Queen",
            album: "A Night at the Opera",
            duration: 355.0,
            artworkURL: URL(string: "https://example.com/queen-artwork.jpg")
        ),
        Song(
            title: "Hotel California",
            artist: "Eagles",
            album: "Hotel California",
            duration: 391.0,
            artworkURL: URL(string: "https://example.com/eagles-artwork.jpg")
        ),
        Song(
            title: "Stairway to Heaven",
            artist: "Led Zeppelin",
            album: "Led Zeppelin IV",
            duration: 482.0,
            artworkURL: URL(string: "https://example.com/zeppelin-artwork.jpg")
        ),
        Song(
            title: "Imagine",
            artist: "John Lennon",
            album: "Imagine",
            duration: 183.0,
            artworkURL: URL(string: "https://example.com/lennon-artwork.jpg")
        ),
        Song(
            title: "Sweet Child O' Mine",
            artist: "Guns N' Roses",
            album: "Appetite for Destruction",
            duration: 356.0,
            artworkURL: URL(string: "https://example.com/gnr-artwork.jpg")
        )
    ]
}
