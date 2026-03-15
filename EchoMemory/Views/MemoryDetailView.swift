//
//  MemoryDetailView.swift
//  EchoMemory
//

import SwiftUI

struct MemoryDetailView: View {
    let memory: MemoryItem
    @StateObject private var player = AudioPlayerService()
    @ObservedObject private var bgm = BackgroundMusicService.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 白卡 + 六张照片横向重叠 + 粉色波形 + 摇杆控制
                AlbumDetailCardView(
                    player: player,
                    imagePaths: memory.allImagePaths,
                    waveformSeed: UInt64(bitPattern: Int64(truncatingIfNeeded: memory.id.hashValue))
                )
                
                // 手摇杆 + 背景音乐（整体向上移 80px）
                VStack(spacing: 16) {
                    if let url = FileStorageService.shared.audioURL(for: memory.audioURL) {
                        HandCrankPlayControl(
                            isPlaying: player.isPlaying,
                            progress: Binding(
                                get: { player.playbackProgress },
                                set: { player.seekToProgress($0) }
                            ),
                            onPlayPause: {
                                if player.isPlaying {
                                    player.pause()
                                } else {
                                    player.play(url: url)
                                }
                            },
                            onCrankStart: {
                                if !player.isPlaying {
                                    player.play(url: url)
                                }
                            }
                        )
                        .offset(x: 20, y: -70)
                        
                        Text(player.isPlaying ? "播放中" : "点击手摇杆播放，拖动调节进度")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    
                    // 背景音乐
                    VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "music.note")
                            .foregroundStyle(.secondary)
                        Text("氛围音乐")
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { bgm.isEnabled },
                            set: { enabled in
                                if enabled {
                                    let track = bgm.currentTrack ?? .soft
                                    bgm.play(track)
                                } else {
                                    bgm.stop()
                                }
                            }
                        ))
                        .labelsHidden()
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    if bgm.isEnabled {
                        HStack(spacing: 12) {
                            ForEach(BackgroundMusicTrack.allCases, id: \.self) { track in
                                Button {
                                    bgm.play(track)
                                } label: {
                                    Text(track.displayName)
                                        .font(.system(size: 13))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            bgm.currentTrack == track
                                                ? Color.accentColor.opacity(0.3)
                                                : Color.white.opacity(0.08)
                                        )
                                        .foregroundStyle(.white.opacity(0.9))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                }
                .offset(y: -80)
                
                Spacer(minLength: 20)
            }
            .padding(.top, 18)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 38/255, green: 38/255, blue: 38/255),   // #262626
                    Color(red: 64/255, green: 64/255, blue: 64/255),   // #404040 50%
                    Color(red: 23/255, green: 23/255, blue: 23/255)    // #171717
                ],
                startPoint: UnitPoint(x: 0.9, y: 0.1),
                endPoint: UnitPoint(x: 0.1, y: 0.9)
            )
        )
        .navigationTitle(memory.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(red: 38/255, green: 38/255, blue: 38/255), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        MemoryDetailView(memory: MemoryItem(
            title: "示例记忆",
            imageName: "",
            audioURL: "",
            duration: 60
        ))
    }
}
