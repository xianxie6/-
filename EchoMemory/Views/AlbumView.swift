//
//  AlbumView.swift
//  EchoMemory
//

import SwiftUI

struct AlbumView: View {
    @Binding var navPath: NavigationPath
    @StateObject private var viewModel = AlbumViewModel()
    
    var body: some View {
        Group {
            if viewModel.memories.isEmpty {
                ContentUnavailableView(
                    "暂无记忆",
                    systemImage: "photo.stack",
                    description: Text("去创建你的第一张语音记忆卡片吧")
                )
            } else {
                List {
                    ForEach(viewModel.memories) { memory in
                        NavigationLink(value: memory) {
                            MemoryCardRow(memory: memory)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                }
                .listStyle(.plain)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("音频相册")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(.systemGroupedBackground), for: .navigationBar)
        .onAppear {
            viewModel.refresh()
        }
    }
}

/// 独立使用的相册视图（如从 PreviewCardView 保存后跳转），使用独立 NavigationStack 隔离（如从 PreviewCardView 保存后跳转），不依赖外部 navPath
struct AlbumViewStandalone: View {
    @StateObject private var viewModel = AlbumViewModel()
    
    var body: some View {
        Group {
            if viewModel.memories.isEmpty {
                ContentUnavailableView(
                    "暂无记忆",
                    systemImage: "photo.stack",
                    description: Text("去创建你的第一张语音记忆卡片吧")
                )
            } else {
                List {
                    ForEach(viewModel.memories) { memory in
                        NavigationLink(value: memory) {
                            MemoryCardRow(memory: memory)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                }
                .listStyle(.plain)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("音频相册")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(.systemGroupedBackground), for: .navigationBar)
        .navigationDestination(for: MemoryItem.self) { memory in
            MemoryDetailView(memory: memory)
        }
        .onAppear {
            viewModel.refresh()
        }
    }
}

#Preview("从首页进入") {
    NavigationStack {
        AlbumView(navPath: .constant(NavigationPath()))
    }
}

#Preview("保存后进入") {
    NavigationStack {
        AlbumViewStandalone()
    }
}
