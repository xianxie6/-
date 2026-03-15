//
//  MemoryCardPlaceholder.swift
//  EchoMemory
//

import SwiftUI

/// 记忆卡片组件 - 支持从路径加载图片
struct MemoryCardPlaceholder: View {
    let imagePath: String
    let title: String
    let duration: TimeInterval
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            MemoryImageView(imagePath: imagePath)
                .frame(height: 200)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            Text(title)
                .font(.headline)
            
            Text(duration.formattedDuration)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

#Preview {
    MemoryCardPlaceholder(
        imagePath: "",
        title: "示例记忆",
        duration: 65
    )
    .padding()
}
