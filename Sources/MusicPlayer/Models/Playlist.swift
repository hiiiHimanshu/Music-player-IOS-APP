import Foundation

public struct Playlist: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var songs: [Song]
    public var currentIndex: Int
    public let createdAt: Date
    public var updatedAt: Date
    
    public init(
        id: UUID = UUID(),
        name: String,
        songs: [Song] = [],
        currentIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.songs = songs
        self.currentIndex = max(0, min(currentIndex, songs.count - 1))
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    public var currentSong: Song? {
        guard currentIndex >= 0 && currentIndex < songs.count else { return nil }
        return songs[currentIndex]
    }
    
    public var hasNext: Bool {
        return currentIndex < songs.count - 1
    }
    
    public var hasPrevious: Bool {
        return currentIndex > 0
    }
    
    public mutating func moveToNext() -> Bool {
        guard hasNext else { return false }
        currentIndex += 1
        updatedAt = Date()
        return true
    }
    
    public mutating func moveToPrevious() -> Bool {
        guard hasPrevious else { return false }
        currentIndex -= 1
        updatedAt = Date()
        return true
    }
    
    public mutating func addSong(_ song: Song) {
        songs.append(song)
        updatedAt = Date()
    }
    
    public mutating func removeSong(at index: Int) {
        guard index >= 0 && index < songs.count else { return }
        songs.remove(at: index)
        
        if index < currentIndex {
            currentIndex -= 1
        } else if index == currentIndex && currentIndex >= songs.count {
            currentIndex = max(0, songs.count - 1)
        }
        
        updatedAt = Date()
    }
    
    public mutating func shuffle() {
        let currentSong = self.currentSong
        songs.shuffle()
        
        if let song = currentSong,
           let newIndex = songs.firstIndex(where: { $0.id == song.id }) {
            currentIndex = newIndex
        } else {
            currentIndex = 0
        }
        
        updatedAt = Date()
    }
    
    public mutating func jumpToSong(at index: Int) -> Bool {
        guard index >= 0 && index < songs.count else { return false }
        currentIndex = index
        updatedAt = Date()
        return true
    }
}

extension Playlist {
    public static let samplePlaylist = Playlist(
        name: "Classic Rock Hits",
        songs: Song.mockSongs
    )
}
