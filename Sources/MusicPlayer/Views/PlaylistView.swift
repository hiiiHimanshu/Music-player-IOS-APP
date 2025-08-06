import SwiftUI

@available(iOS 15.0, macOS 12.0, *)
public struct PlaylistView: View {
    @StateObject private var viewModel = PlaylistViewModel()
    @State private var showingAddSongs = false
    @State private var searchText = ""
    
    public init() {}
    
    public var body: some View {
        NavigationView {
            VStack {
                playlistInfoView
                
                if viewModel.songs.isEmpty {
                    emptyPlaylistView
                } else {
                    songsListView
                }
            }
            .navigationTitle("Playlist")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Add Songs", action: { showingAddSongs = true })
                        Button("Load Sample Playlist", action: viewModel.loadSamplePlaylist)
                        Button("Shuffle", action: viewModel.shufflePlaylist)
                        Divider()
                        Button("Clear Playlist", role: .destructive, action: viewModel.clearPlaylist)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddSongs) {
                addSongsView
            }
        }
    }
    
    
    private var playlistInfoView: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(viewModel.playlistName)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("\(viewModel.songCount) songs • \(viewModel.formattedTotalDuration)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if viewModel.currentSongIndex >= 0 {
                    VStack {
                        Image(systemName: "waveform")
                            .foregroundColor(.blue)
                        Text("Now Playing")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding(.horizontal)
            
            Divider()
        }
    }
    
    private var emptyPlaylistView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Songs in Playlist")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("Add some songs to get started")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("Add Songs") {
                showingAddSongs = true
            }
            .buttonStyle(.bordered)
            
            Button("Load Sample Playlist") {
                viewModel.loadSamplePlaylist()
            }
            .buttonStyle(.bordered)
            
            Spacer()
        }
        .padding()
    }
    
    private var songsListView: some View {
        List {
            ForEach(Array(viewModel.songs.enumerated()), id: \.element.id) { index, song in
                PlaylistSongRowView(
                    song: song,
                    isCurrentSong: index == viewModel.currentSongIndex,
                    onTap: {
                        viewModel.jumpToSong(at: index)
                    }
                )
            }
            .onDelete { indexSet in
                for index in indexSet {
                    viewModel.removeSong(at: index)
                }
            }
            .onMove { source, destination in
                viewModel.moveSong(from: source, to: destination)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    private var addSongsView: some View {
        NavigationView {
            VStack {
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                List {
                    ForEach(viewModel.searchSongs(query: searchText), id: \.id) { song in
                        AddSongRowView(song: song) {
                            viewModel.addSong(song)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Add Songs")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingAddSongs = false
                    }
                }
            }
        }
    }
}


struct PlaylistSongRowView: View {
    let song: Song
    let isCurrentSong: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.caption)
                            .foregroundColor(.gray)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(.subheadline)
                        .fontWeight(isCurrentSong ? .semibold : .regular)
                        .foregroundColor(isCurrentSong ? .blue : .primary)
                        .lineLimit(1)
                    
                    Text(song.artist)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    if isCurrentSong {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    
                    Text(TimeFormatter.formatTime(song.duration))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AddSongRowView: View {
    let song: Song
    let onAdd: () -> Void
    
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "music.note")
                        .font(.caption)
                        .foregroundColor(.gray)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.subheadline)
                    .fontWeight(.regular)
                    .lineLimit(1)
                
                Text("\(song.artist) • \(song.album)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search songs...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}
