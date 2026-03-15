//
//  PreviewCardView.swift
//  EchoMemory
//

import SwiftUI
import UIKit

struct PreviewCardView: View {
    let imageDataArray: [Data]
    let audioURL: URL
    let duration: TimeInterval
    
    @StateObject private var player = AudioPlayerService()
    @State private var title: String = ""
    @State private var saved = false
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 20) {
                    // 卡片预览 - 6 张照片随播放进度切换
                    MemoryCardView(
                        imagePaths: [],
                        imageDataArray: imageDataArray,
                        title: title.isEmpty ? "未命名" : title,
                        date: Date(),
                        duration: duration,
                        progress: player.playbackProgress,
                        waveformSeed: 0
                    )
                    .padding(.horizontal, 24)
                    
                    TextField("输入记忆标题", text: $title)
                        .font(.headline)
                        .padding(.horizontal, 24)
                    
                    HStack(spacing: 16) {
                        Button {
                            if player.isPlaying {
                                player.pause()
                            } else {
                                player.play(url: audioURL)
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.title2)
                                Text(player.isPlaying ? "暂停" : "播放")
                                    .font(.subheadline)
                            }
                            .foregroundStyle(Color.accentColor)
                        }
                        
                        Spacer()
                        
                        Text(duration.formattedDuration)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 20)
                }
                .padding(.top, 16)
            }
            
            Button {
                player.stop()
                saveMemory()
                saved = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("保存记忆")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.1, green: 0.08, blue: 0.12),
                        Color(red: 0.1, green: 0.08, blue: 0.12)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.14, green: 0.12, blue: 0.16),
                    Color(red: 0.1, green: 0.08, blue: 0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .navigationTitle("预览")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $saved) {
            // 使用独立 NavigationStack 隔离，避免与父级导航栈冲突导致崩溃
            NavigationStack {
                AlbumViewStandalone()
            }
        }
    }
    
    private func saveMemory() {
        let id = UUID()
        let imagePaths = FileStorageService.shared.saveImages(imageDataArray, id: id)
        guard !imagePaths.isEmpty else { return }
        
        let audioPath = "\(FileStorageService.audioFolderName)/\(audioURL.lastPathComponent)"
        
        let item = MemoryItem(
            id: id,
            title: title.isEmpty ? "未命名记忆" : title,
            imageNames: imagePaths,
            audioURL: audioPath,
            createdAt: Date(),
            duration: duration
        )
        MemoryStorageService.shared.addMemory(item)
    }
}

#Preview {
    NavigationStack {
        PreviewCardView(
            imageDataArray: Array(repeating: Data(), count: 6),
            audioURL: URL(fileURLWithPath: ""),
            duration: 10
        )
    }
}
