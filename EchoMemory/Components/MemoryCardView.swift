//
//  MemoryCardView.swift
//  EchoMemory
//

import SwiftUI
import UIKit

/// 情绪卡片 - 支持多张照片随音频进度切换
struct MemoryCardView: View {
    let imagePath: String
    let imagePaths: [String]
    let imageData: Data?
    let imageDataArray: [Data]?
    let title: String
    let date: Date
    let duration: TimeInterval
    let progress: Double
    let waveformSeed: UInt64
    
    init(
        imagePath: String = "",
        imagePaths: [String] = [],
        imageData: Data? = nil,
        imageDataArray: [Data]? = nil,
        title: String,
        date: Date = Date(),
        duration: TimeInterval = 0,
        progress: Double = 0,
        waveformSeed: UInt64? = nil
    ) {
        self.imagePath = imagePath
        self.imagePaths = imagePaths
        self.imageData = imageData
        self.imageDataArray = imageDataArray
        self.title = title
        self.date = date
        self.duration = duration
        self.progress = min(1, max(0, progress))
        self.waveformSeed = waveformSeed ?? 0
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Group {
                    if !imagePaths.isEmpty || (imageDataArray != nil && !(imageDataArray?.isEmpty ?? true)) {
                        SyncPhotoView(
                            imagePaths: imagePaths,
                            imageDataArray: imageDataArray,
                            progress: progress
                        )
                    } else if let data = imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                    } else {
                        MemoryImageView(imagePath: imagePath)
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                    }
                }
                
                HStack(spacing: 8) {
                    ForEach(0..<8, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color.black.opacity(0.6))
                            .frame(width: 6, height: 4)
                    }
                }
                .padding(.bottom, 4)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 0)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.black.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            
            WaveformView(barCount: 40, progress: progress, seed: waveformSeed)
                .frame(height: 36)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.25),
                            Color.black.opacity(0.35)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                
                HStack {
                    Text(DateFormatter.memoryDisplay.string(from: date))
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.7))
                    
                    Spacer()
                    
                    Text(duration.formattedDuration)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.4))
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 6)
        .aspectRatio(4/5, contentMode: .fit)
    }
}

#Preview {
    MemoryCardView(
        title: "那个夏天的午后",
        date: Date(),
        duration: 65,
        progress: 0.4,
        waveformSeed: 12345
    )
    .frame(width: 200)
    .padding()
}
