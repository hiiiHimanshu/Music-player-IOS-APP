import SwiftUI

@available(iOS 15.0, macOS 12.0, *)
public struct MusicSearchView: View {
    @StateObject private var playlistViewModel = PlaylistViewModel()
    @State private var searchText = ""
    @State private var showingSearchResults = false
    @State private var selectedSegment = 0
    
    public init() {}
    
    public var body: some View {
        NavigationView {
            VStack {
                searchControlsView
                
                Group {
                    if selectedSegment == 0 {
                        localSearchView
                    } else {
                        onlineSearchView
                    }
                }
                .animation(.easeInOut, value: selectedSegment)
                
                Spacer()
            }
            .navigationTitle("Music Search")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu("Options") {
                        Button("Load Trending Songs") {
                            playlistViewModel.loadTrendingSongs()
                            selectedSegment = 1
                        }
                        Button("Clear All Results") {
                            playlistViewModel.clearSearchResults()
                            searchText = ""
                        }
                    }
                }
            }
        }
    }
    
    private var searchControlsView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search for artists, songs, or albums", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    #if os(iOS)
                    .onSubmit {
                        performSearch()
                    }
                    #endif
                
                if !searchText.isEmpty {
                    Button("Clear") {
                        searchText = ""
                        playlistViewModel.clearSearchResults()
                    }
                }
            }
            .padding(.horizontal)
            
            Picker("Search Type", selection: $selectedSegment) {
                Text("Local").tag(0)
                Text("Online").tag(1)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            
            Button(action: performSearch) {
                HStack {
                    if playlistViewModel.isSearching {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "magnifyingglass")
                    }
                    Text(playlistViewModel.isSearching ? "Searching..." : "Search")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(searchText.isEmpty || playlistViewModel.isSearching)
            .padding(.horizontal)
        }
        .padding(.top)
    }
    
    private var localSearchView: some View {
        Group {
            if searchText.isEmpty {
                availableSongsView
            } else {
                localSearchResultsView
            }
        }
    }
    
    private var availableSongsView: some View {
        VStack(alignment: .leading) {
            Text("Available Songs")
                .font(.headline)
                .padding(.horizontal)
            
            List(playlistViewModel.availableSongs) { song in
                SongRowView(song: song) {
                    playlistViewModel.addSong(song)
                }
            }
        }
    }
    
    private var localSearchResultsView: some View {
        VStack(alignment: .leading) {
            Text("Local Search Results")
                .font(.headline)
                .padding(.horizontal)
            
            let filteredSongs = playlistViewModel.searchSongs(query: searchText)
            
            if filteredSongs.isEmpty {
                Text("No local songs found matching '\(searchText)'")
                    .foregroundColor(.gray)
                    .padding()
            } else {
                List(filteredSongs) { song in
                    SongRowView(song: song) {
                        playlistViewModel.addSong(song)
                    }
                }
            }
        }
    }
    
    private var onlineSearchView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TheAudioDB Search Results")
                    .font(.headline)
                
                Spacer()
                
                if !playlistViewModel.searchResults.isEmpty {
                    Button("Add All") {
                        playlistViewModel.addAllSearchResults()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(.horizontal)
            
            if playlistViewModel.isSearching {
                ProgressView("Searching TheAudioDB...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = playlistViewModel.errorMessage {
                VStack {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    Button("Try Again") {
                        performSearch()
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if playlistViewModel.searchResults.isEmpty {
                VStack {
                    Image(systemName: "music.note")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                    
                    Text("No results found")
                        .foregroundColor(.gray)
                    
                    Text("Try searching for an artist name")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(playlistViewModel.searchResults) { song in
                    OnlineSongRowView(song: song) {
                        playlistViewModel.addSearchResult(song)
                    }
                }
            }
        }
    }
    
    private func performSearch() {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        if selectedSegment == 1 {
            playlistViewModel.searchOnline(artistName: searchText)
        }
    }
}

@available(iOS 15.0, macOS 12.0, *)
struct SongRowView: View {
    let song: Song
    let onAdd: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.headline)
                
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(song.album)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(TimeFormatter.formatTime(song.duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
            }
        }
        .padding(.vertical, 4)
    }
}

@available(iOS 15.0, macOS 12.0, *)
struct OnlineSongRowView: View {
    let song: Song
    let onAdd: () -> Void
    
    var body: some View {
        HStack {
            AsyncImage(url: song.artworkURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "music.note")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 50, height: 50)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(song.album)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                Text(TimeFormatter.formatTime(song.duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
            }
        }
        .padding(.vertical, 8)
    }
}

@available(iOS 15.0, macOS 12.0, *)
struct MusicSearchView_Previews: PreviewProvider {
    static var previews: some View {
        MusicSearchView()
    }
}
