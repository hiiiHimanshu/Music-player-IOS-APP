# 🎵 MusicPlayer - Modular iOS Music Player Service

A flexible, extensible iOS music player built with **MVVM architecture** and **Combine framework**. This project demonstrates professional iOS development practices including design patterns, reactive programming, and clean architecture.

## 🔥 Why This Project Stands Out

| Reason | Benefit |
|--------|---------|
| ✅ **Emphasizes OOP & Design Patterns** | Shows understanding of scalable, flexible software design—critical for iOS roles |
| ✅ **Uses MVVM + Combine** | Modern iOS architecture with reactive programming |
| ✅ **Multiple Music Sources** | Demonstrates extensibility and Open/Closed Principle |
| ✅ **Real-world Relevance** | Media apps are common, so recruiters immediately understand its value |
| ✅ **Easy to Test & Showcase** | Complete UI with impressive features using mock data |

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   SwiftUI Views │────│   ViewModels    │────│ PlaybackManager │
│                 │    │   (MVVM)        │    │   (Singleton)   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                                        │
                       ┌─────────────────────────────────┼─────────────────────────────────┐
                       │                                 │                                 │
              ┌─────────────────┐              ┌─────────────────┐              ┌─────────────────┐
              │ LocalMusicPlayer│              │SpotifyPlayerMock│              │  Future Sources │
              │                 │              │                 │              │ (YouTube, etc.) │
              └─────────────────┘              └─────────────────┘              └─────────────────┘
                       │                                 │                                 │
                       └─────────────────────────────────┼─────────────────────────────────┘
                                                        │
                                              ┌─────────────────┐
                                              │MusicSourceProtocol│
                                              │   (Strategy)      │
                                              └─────────────────┘
```

## 🧱 Core Features

### 1. **Music Source Abstraction** (Strategy Pattern)
- `MusicSourceProtocol` - Common interface for all music sources
- `LocalMusicPlayer` - Simulates local file playback
- `SpotifyPlayerMock` - Simulates Spotify API integration
- Easy to add new sources (YouTube Music, Apple Music, etc.)

### 2. **Playback Manager** (Singleton Pattern)
- Centralized playback control
- State management for play/pause/skip/queue
- Audio session handling
- Auto-advance and repeat modes

### 3. **MVVM + Combine Architecture**
- `PlayerViewModel` - Manages player UI state
- `PlaylistViewModel` - Handles playlist operations
- Reactive UI updates via Combine publishers
- Clean separation of concerns

### 4. **Rich UI Components**
- SwiftUI-based modern interface
- Player controls (Play/Pause/Next/Previous)
- Progress bar with seeking
- Volume control and playback modes
- Playlist management with drag & drop

### 5. **Advanced Features**
- Shuffle and Repeat modes (Off/All/One)
- Music source switching
- Queue management
- Search and filter functionality
- Mock data with realistic songs

## 📱 Screenshots & Demo

```
┌─────────────────────────┐  ┌─────────────────────────┐
│        Player View      │  │      Playlist View      │
│                         │  │                         │
│    [Album Artwork]      │  │  ♪ Classic Rock Hits    │
│                         │  │  5 songs • 29:47        │
│     Bohemian Rhapsody   │  │                         │
│        Queen            │  │  1. ▶ Bohemian Rhapsody │
│   A Night at the Opera  │  │  2.   Hotel California  │
│                         │  │  3.   Stairway to Heaven│
│  ●━━━━━━━━━━━━━━━━━━━○   │  │  4.   Imagine           │
│ 2:15              5:55   │  │  5.   Sweet Child O'Mine│
│                         │  │                         │
│   ⏮   ⏸   ⏭          │  │     [Add Songs] [Menu]   │
│                         │  │                         │
│   🔀  🔁  🔊 ████████   │  └─────────────────────────┘
│                         │
│ Local Player | Spotify  │
└─────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites
- Xcode 15+
- iOS 15.0+
- Swift 5.9+

### Installation

1. **Clone the repository:**
```bash
git clone [repository-url]
cd "mEDIA PLAYER"
```

2. **Build the project:**
```bash
swift build
```

3. **Run tests:**
```bash
swift test
```

4. **Open in Xcode:**
```bash
open Package.swift
```

### Usage Example

```swift
import SwiftUI
import MusicPlayer

@main
struct MyMusicApp: App {
    var body: some Scene {
        WindowGroup {
            MusicPlayerApp()
        }
    }
}
```

## 🧪 Testing

The project includes comprehensive unit tests covering:

- **Model Tests**: Song, Playlist, PlayerStatus
- **Service Tests**: LocalMusicPlayer, SpotifyPlayerMock
- **Manager Tests**: PlaybackManager singleton behavior
- **ViewModel Tests**: PlayerViewModel, PlaylistViewModel

```bash
# Run all tests
swift test

# Run with verbose output
swift test --verbose
```

## 🎯 Design Patterns Implemented

### 1. **Singleton Pattern**
```swift
public final class PlaybackManager: ObservableObject {
    public static let shared = PlaybackManager()
    private init() { /* ... */ }
}
```

### 2. **Strategy Pattern**
```swift
public protocol MusicSourceProtocol {
    func play() -> AnyPublisher<Void, Error>
    func pause() -> AnyPublisher<Void, Error>
    // ... other methods
}
```

### 3. **Observer Pattern** (via Combine)
```swift
@Published public private(set) var playerStatus: PlayerStatus
@Published public private(set) var currentPlaylist: Playlist?
```

### 4. **MVVM Architecture**
```swift
public final class PlayerViewModel: ObservableObject {
    @Published private(set) var playerStatus: PlayerStatus
    private let playbackManager = PlaybackManager.shared
}
```

## 🔧 Extending the System

### Adding a New Music Source

1. **Create your music source:**
```swift
public final class YouTubeMusicPlayer: MusicSourceProtocol {
    public let sourceName = "YouTube Music"
    
    public func play() -> AnyPublisher<Void, Error> {
        // Your implementation
    }
    // ... implement other required methods
}
```

2. **Register with PlaybackManager:**
```swift
extension PlaybackManager {
    public func setMusicSource(_ sourceType: MusicSourceType) {
        // Add your new case to MusicSourceType enum
        // Add handling in switch statement
    }
}
```

3. **Update UI:**
```swift
// Add button to music source selector
Button("YouTube") {
    viewModel.switchMusicSource(to: .youtube)
}
```

### Adding New Features

The modular architecture makes it easy to extend:

- **New playback modes**: Extend `RepeatMode` enum
- **Audio effects**: Add to `MusicSourceProtocol`
- **Social features**: Create new ViewModels
- **Cloud sync**: Implement in `PlaybackManager`

## 🎵 Mock Data Sources

The project uses rich mock data for demonstration:

- **Classic Rock Collection**: Queen, Eagles, Led Zeppelin, etc.
- **Realistic metadata**: Duration, album info, artwork URLs
- **TheAudioDB.com compatibility**: Ready for real API integration

## 📚 Key Technologies

- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive programming and data binding
- **MVVM**: Clean architecture pattern
- **Swift Package Manager**: Dependency management
- **XCTest**: Unit testing framework

## 🏆 Professional Benefits

This project demonstrates:

✅ **Architecture Skills**: Clean MVVM implementation  
✅ **Design Patterns**: Singleton, Strategy, Observer  
✅ **Reactive Programming**: Combine publishers/subscribers  
✅ **iOS Development**: SwiftUI, modern iOS patterns  
✅ **Testing**: Comprehensive unit test coverage  
✅ **Code Quality**: Clean, documented, maintainable code  
✅ **Problem Solving**: Extensible, scalable design  

## 📖 Documentation

- All public APIs are documented with Swift DocC comments
- Architecture decisions explained in code comments
- README provides complete setup and usage guide
- Unit tests serve as usage examples

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 👨‍💻 Author

Built with ❤️ to demonstrate professional iOS development practices.

---

*This project showcases modern iOS development with MVVM architecture, Combine framework, and SwiftUI. Perfect for demonstrating clean code principles and design pattern implementation to potential employers.*
