//
//  PhotoItem.swift
//  EchoMemory
//

import Foundation

struct PhotoItem: Identifiable {
    let id: UUID
    var imageName: String
    var createdAt: Date
    
    init(id: UUID = UUID(), imageName: String = "", createdAt: Date = Date()) {
        self.id = id
        self.imageName = imageName
        self.createdAt = createdAt
    }
}
