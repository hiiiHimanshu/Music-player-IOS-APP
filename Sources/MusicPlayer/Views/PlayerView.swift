import SwiftUI
import Combine

@available(iOS 15.0, macOS 12.0, *)
public struct PlayerView: View {
    @StateObject private var viewModel = PlayerViewModel()
    @State private var showingVolumeSlider = false
    @State private var tempProgress: Double = 0
    @State private var isUserScrubbing = false
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            currentSongView
            
            progressBarView
            
            playbackControlsView
            
            additionalControlsView
            
            if let errorMessage = viewModel.errorMessage {
                errorView(errorMessage)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
    }
    
    
    private var currentSongView: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 200, height: 200)
                .overlay(
                    Image(systemName: "music.note")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                )
            
            Text(viewModel.playerStatus.currentSong?.title ?? "No Song")
                .font(.title2)
                .fontWeight(.semibold)
                .lineLimit(1)
            
            Text(viewModel.playerStatus.currentSong?.artist ?? "Unknown Artist")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(1)
            
            Text(viewModel.playerStatus.currentSong?.album ?? "Unknown Album")
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }
    
    private var progressBarView: some View {
        VStack(spacing: 8) {
            Slider(
                value: isUserScrubbing ? $tempProgress : .constant(viewModel.progressPercentage),
                in: 0...1,
                onEditingChanged: { editing in
                    isUserScrubbing = editing
                    if !editing {
                        viewModel.seek(to: tempProgress)
                    } else {
                        tempProgress = viewModel.progressPercentage
                    }
                }
            )
            .accentColor(.blue)
            
            HStack {
                Text(viewModel.formattedCurrentTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(viewModel.formattedDuration)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var playbackControlsView: some View {
        HStack(spacing: 40) {
            Button(action: viewModel.playPrevious) {
                Image(systemName: "backward.fill")
                    .font(.title)
                    .foregroundColor(viewModel.canPlayPrevious ? .primary : .gray)
            }
            .disabled(!viewModel.canPlayPrevious || viewModel.isLoading)
            
            Button(action: viewModel.togglePlayPause) {
                ZStack {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 64, height: 64)
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
            }
            .disabled(viewModel.isLoading)
            
            Button(action: viewModel.playNext) {
                Image(systemName: "forward.fill")
                    .font(.title)
                    .foregroundColor(viewModel.canPlayNext ? .primary : .gray)
            }
            .disabled(!viewModel.canPlayNext || viewModel.isLoading)
        }
    }
    
    private var additionalControlsView: some View {
        VStack(spacing: 16) {
            HStack(spacing: 60) {
                Button(action: viewModel.toggleShuffle) {
                    Image(systemName: "shuffle")
                        .font(.title3)
                        .foregroundColor(viewModel.playerStatus.isShuffleEnabled ? .blue : .gray)
                }
                
                Button(action: viewModel.toggleRepeatMode) {
                    Group {
                        switch viewModel.playerStatus.repeatMode {
                        case .off:
                            Image(systemName: "repeat")
                                .foregroundColor(.gray)
                        case .all:
                            Image(systemName: "repeat")
                                .foregroundColor(.blue)
                        case .one:
                            Image(systemName: "repeat.1")
                                .foregroundColor(.blue)
                        }
                    }
                    .font(.title3)
                }
            }
            
            HStack {
                Image(systemName: "speaker.fill")
                    .foregroundColor(.gray)
                
                Slider(
                    value: Binding(
                        get: { viewModel.playerStatus.volume },
                        set: { viewModel.setVolume($0) }
                    ),
                    in: 0...1
                )
                .accentColor(.blue)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.gray)
            }
            
            musicSourceSelector
        }
    }
    
    private var musicSourceSelector: some View {
        VStack(spacing: 8) {
            Text("Music Source")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 20) {
                Button("Local") {
                    viewModel.switchMusicSource(to: .local)
                }
                .buttonStyle(.bordered)
                
                Button("Spotify") {
                    viewModel.switchMusicSource(to: .spotify)
                }
                .buttonStyle(.bordered)
            }
        }
    }
    
    private func errorView(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle")
                .foregroundColor(.red)
            
            Text(message)
                .font(.caption)
                .foregroundColor(.red)
            
            Spacer()
            
            Button("Dismiss") {
                viewModel.clearError()
            }
            .font(.caption)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(8)
    }
}
