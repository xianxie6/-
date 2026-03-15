//
//  AlbumDetailCardView.swift
//  EchoMemory
//
//  白卡 + 三图 + 红波形 + 手摇曲柄 + 右侧固定画轴（MetalBox 图二效果）
//

import SwiftUI
import UIKit

/// 音频相册详情页主卡片 - 白卡 + 三图 + 红波形 + 右侧画轴
struct AlbumDetailCardView: View {
    @ObservedObject var player: AudioPlayerService  // 直接观察播放器，确保播放时波形和照片同步更新
    let imagePaths: [String]
    let waveformSeed: UInt64
    
    private var progress: Double { player.playbackProgress }
    
    var body: some View {
        ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            // 白色相册卡片：往右扩大，留出画轴重叠区域
            WhitePhotoCard(
                progress: progress,
                imagePaths: imagePaths,
                waveformSeed: waveformSeed
            )
            .frame(maxWidth: .infinity)
            .frame(height: 320)
            
            // MetalBox - 与相册上下居中，移至屏幕最右侧（蓝框位置）
            Image("MetalBox")
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: 58 * 1.3 * 1.1, height: 320 * 1.3 * 1.1)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .offset(x: 12)
                .allowsHitTesting(false)
        }
        .padding(.leading, 12)
    }
}

// MARK: - 白色卡片（六张照片 + 红色波形）

private struct WhitePhotoCard: View {
    let progress: Double
    let imagePaths: [String]
    let waveformSeed: UInt64
    
    var body: some View {
        GeometryReader { geo in
            let cardWidth = geo.size.width
            let cardHeight = geo.size.height
            let photoHeight = cardHeight * 0.7
            let imageGap: CGFloat = 3.5
            let count = max(1, imagePaths.count)
            
            // 根据每张照片比例计算宽度：等高，宽度 = 高度 × 宽高比
            let photoWidths: [CGFloat] = (0..<count).map { index in
                guard index < imagePaths.count,
                      let data = FileStorageService.shared.loadImageData(for: imagePaths[index]),
                      let img = UIImage(data: data) else {
                    return photoHeight
                }
                let aspectRatio = img.size.width / img.size.height
                return photoHeight * aspectRatio
            }
            let stackWidth = photoWidths.reduce(0, +) + imageGap * CGFloat(max(0, count - 1))
            let maxScroll = max(0, stackWidth - cardWidth)
            let scrollOffset = progress * maxScroll
            
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 21)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 21)
                            .stroke(Color.white.opacity(0.9), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 22, x: 0, y: 11)
                
                VStack(spacing: 0) {
                    HStack(spacing: 3.5) {
                        ForEach(0..<count, id: \.self) { index in
                            PhotoThumbnail(imagePath: index < imagePaths.count ? imagePaths[index] : nil)
                                .frame(width: photoWidths[index], height: photoHeight)
                                .clipped()
                        }
                    }
                    .frame(width: stackWidth, height: photoHeight)
                    .offset(x: -scrollOffset)
                    .frame(width: cardWidth, height: photoHeight)
                    .clipped()
                    
                    WaveformView(
                        barCount: 58,
                        progress: progress,
                        seed: waveformSeed,
                        useGradient: true
                    )
                    .frame(height: 85)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 21)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.976, green: 0.98, blue: 0.984),
                                Color.white
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .frame(width: cardWidth, height: cardHeight)
                .overlay(
                    // 播放进度指示线 - 红色 #FF4D4D，贯穿照片和波形
                    HStack {
                        Spacer()
                        Rectangle()
                            .fill(Color(red: 255/255, green: 77/255, blue: 77/255))
                            .frame(width: 2)
                            .frame(maxHeight: .infinity)
                        Spacer()
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 21))
            }
        }
    }
}

// MARK: - 照片缩略图

private struct PhotoThumbnail: View {
    let imagePath: String?
    
    var body: some View {
        Group {
            if let path = imagePath,
               let data = FileStorageService.shared.loadImageData(for: path),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                Rectangle()
                    .fill(Color(white: 0.92))
                    .overlay(
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    )
            }
        }
    }
}

#Preview {
    AlbumDetailCardView(
        player: AudioPlayerService(),
        imagePaths: [],
        waveformSeed: 12345
    )
    .padding()
    .background(Color(white: 0.12))
}
