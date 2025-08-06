import SwiftUI

@available(iOS 15.0, macOS 12.0, *)
public struct MusicPlayerApp: View {
    @State private var selectedTab = 0
    
    public init() {}
    
    public var body: some View {
        TabView(selection: $selectedTab) {
            PlayerView()
                .tabItem {
                    Image(systemName: "play.circle")
                    Text("Player")
                }
                .tag(0)
            
            Text("Playlist Coming Soon")
                .tabItem {
                    Image(systemName: "music.note.list")
                    Text("Playlist")
                }
                .tag(1)
            
            MusicSearchView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                }
                .tag(2)
        }
        .onAppear {
            Task { @MainActor in
                let playlistViewModel = PlaylistViewModel()
                playlistViewModel.loadSamplePlaylist()
            }
        }
    }
}


#if DEBUG
@available(iOS 15.0, macOS 12.0, *)
struct MusicPlayerApp_Previews: PreviewProvider {
    static var previews: some View {
        MusicPlayerApp()
    }
}

@available(iOS 15.0, macOS 12.0, *)
struct PlayerView_Previews: PreviewProvider {
    static var previews: some View {
        PlayerView()
    }
}
#endif
