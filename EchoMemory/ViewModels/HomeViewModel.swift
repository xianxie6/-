//
//  HomeViewModel.swift
//  EchoMemory
//

import Foundation
import Combine

final class HomeViewModel: ObservableObject {
    @Published var memoryCount: Int = 0
    @Published var latestMemory: MemoryItem?
    /// 最近两个相册（用于首页展示）
    @Published var recentMemories: [MemoryItem] = []
    
    private let storageService = MemoryStorageService.shared
    private var cancellable: AnyCancellable?
    
    init() {
        memoryCount = storageService.memories.count
        latestMemory = storageService.memories.first
        recentMemories = Array(storageService.memories.prefix(2))
        cancellable = storageService.$memories
            .receive(on: DispatchQueue.main)
            .sink { [weak self] memories in
                self?.memoryCount = memories.count
                self?.latestMemory = memories.first
                self?.recentMemories = Array(memories.prefix(2))
            }
    }
}
