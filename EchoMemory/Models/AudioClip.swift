//
//  AudioClip.swift
//  EchoMemory
//

import Foundation

struct AudioClip: Identifiable {
    let id: UUID
    var url: URL?
    var duration: TimeInterval
    var createdAt: Date
    
    init(id: UUID = UUID(), url: URL? = nil, duration: TimeInterval = 0, createdAt: Date = Date()) {
        self.id = id
        self.url = url
        self.duration = duration
        self.createdAt = createdAt
    }
}
