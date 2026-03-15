//
//  MemoryImageView.swift
//  EchoMemory
//

import SwiftUI
import UIKit

/// 从存储路径加载并显示记忆图片
struct MemoryImageView: View {
    let imagePath: String
    var placeholder: String = "photo"
    
    var body: some View {
        Group {
            if let data = FileStorageService.shared.loadImageData(for: imagePath),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .overlay {
                        Image(systemName: placeholder)
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
            }
        }
    }
}
