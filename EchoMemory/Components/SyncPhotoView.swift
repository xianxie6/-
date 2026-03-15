//
//  SyncPhotoView.swift
//  EchoMemory
//

import SwiftUI
import UIKit

/// 根据播放进度自动切换的照片视图 - 照片按音频时长均分，随声音顺序展示
struct SyncPhotoView: View {
    let imagePaths: [String]
    let imageDataArray: [Data]?
    let progress: Double  // 0...1，播放进度
    
    private var imageCount: Int {
        let fromData = imageDataArray?.count ?? 0
        let fromPaths = imagePaths.count
        return max(1, max(fromData, fromPaths))
    }
    
    /// 根据进度计算当前应显示的照片索引（按音频时长均分）
    private var currentIndex: Int {
        let count = imageCount
        guard count > 0 else { return 0 }
        let clampedProgress = min(1, max(0, progress))
        let idx = Int(clampedProgress * Double(count))
        return min(idx, count - 1)
    }
    
    var body: some View {
        Group {
            if let dataArray = imageDataArray, !dataArray.isEmpty, currentIndex < dataArray.count,
               let uiImage = UIImage(data: dataArray[currentIndex]) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else if !imagePaths.isEmpty, currentIndex < imagePaths.count,
                      let data = FileStorageService.shared.loadImageData(for: imagePaths[currentIndex]),
                      let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .overlay {
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .id(currentIndex)
        .animation(.easeInOut(duration: 0.35), value: currentIndex)
        .frame(maxWidth: .infinity)
        .frame(height: 180)
    }
}
