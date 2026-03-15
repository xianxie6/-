//
//  AlbumViewModel.swift
//  EchoMemory
//

import Foundation

final class AlbumViewModel: ObservableObject {
    @Published var memories: [MemoryItem] = []
    
    private let storageService = MemoryStorageService.shared
    
    init() {
        memories = storageService.memories
    }
    
    func refresh() {
        memories = storageService.memories
    }
}
