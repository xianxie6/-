//
//  MemoryItem.swift
//  EchoMemory
//

import Foundation

struct MemoryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var imageName: String  // 兼容旧数据
    var imageNames: [String]  // 照片路径（最多 6 张）
    var audioURL: String
    var createdAt: Date
    var duration: TimeInterval
    
    /// 获取所有图片路径（优先使用 imageNames，兼容旧 imageName）
    var allImagePaths: [String] {
        if !imageNames.isEmpty {
            return imageNames
        }
        if !imageName.isEmpty {
            return [imageName]
        }
        return []
    }
    
    init(
        id: UUID = UUID(),
        title: String = "",
        imageName: String = "",
        imageNames: [String] = [],
        audioURL: String = "",
        createdAt: Date = Date(),
        duration: TimeInterval = 0
    ) {
        self.id = id
        self.title = title
        self.imageName = imageName
        self.imageNames = imageNames
        self.audioURL = audioURL
        self.createdAt = createdAt
        self.duration = duration
    }
    
    enum CodingKeys: String, CodingKey {
        case id, title, imageName, imageNames, audioURL, createdAt, duration
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        audioURL = try c.decode(String.self, forKey: .audioURL)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        duration = try c.decode(TimeInterval.self, forKey: .duration)
        imageNames = try c.decodeIfPresent([String].self, forKey: .imageNames) ?? []
        imageName = try c.decodeIfPresent(String.self, forKey: .imageName) ?? ""
    }
}
