//
//  MemoryStorageService.swift
//  EchoMemory
//

import Foundation

/// 本地记忆数据存储服务
final class MemoryStorageService: ObservableObject {
    static let shared = MemoryStorageService()
    
    @Published private(set) var memories: [MemoryItem] = []
    
    private let userDefaultsKey = "echo_memory_items"
    
    private init() {
        loadMemories()
    }
    
    func addMemory(_ item: MemoryItem) {
        memories.insert(item, at: 0)
        saveMemories()
    }
    
    func removeMemory(_ item: MemoryItem) {
        memories.removeAll { $0.id == item.id }
        saveMemories()
    }
    
    func getMemory(by id: UUID) -> MemoryItem? {
        memories.first { $0.id == id }
    }
    
    private func loadMemories() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode([MemoryItem].self, from: data) else {
            memories = []
            return
        }
        memories = decoded
    }
    
    private func saveMemories() {
        guard let data = try? JSONEncoder().encode(memories) else { return }
        UserDefaults.standard.set(data, forKey: userDefaultsKey)
    }
}
