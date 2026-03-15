//
//  MemoryCardRow.swift
//  EchoMemory
//

import SwiftUI

/// 相册列表中的记忆卡片行
struct MemoryCardRow: View {
    let memory: MemoryItem
    
    var body: some View {
        HStack(spacing: 16) {
            MemoryImageView(imagePath: memory.allImagePaths.first ?? memory.imageName)
                .frame(width: 56, height: 56)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(memory.title)
                    .font(.headline)
                
                Text(DateFormatter.memoryDisplay.string(from: memory.createdAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text(memory.duration.formattedDuration)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    List {
        MemoryCardRow(memory: MemoryItem(
            title: "示例记忆",
            imageName: "",
            audioURL: "",
            duration: 65
        ))
    }
}
