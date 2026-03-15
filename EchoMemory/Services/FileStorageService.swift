//
//  FileStorageService.swift
//  EchoMemory
//

import Foundation
import UIKit

/// 本地文件存储服务
final class FileStorageService {
    static let shared = FileStorageService()
    static let audioFolderName = "memory_audio"
    
    private let fileManager = FileManager.default
    private let imagesFolder = "memory_images"
    private let audioFolder = "memory_audio"
    
    private init() {
        createFoldersIfNeeded()
    }
    
    private var documentsURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var imagesDirectory: URL {
        documentsURL.appendingPathComponent(imagesFolder)
    }
    
    private var audioDirectory: URL {
        documentsURL.appendingPathComponent(audioFolder)
    }
    
    private func createFoldersIfNeeded() {
        [imagesDirectory, audioDirectory].forEach { url in
            if !fileManager.fileExists(atPath: url.path) {
                try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
            }
        }
    }
    
    /// 保存单张图片，返回相对路径
    func saveImage(_ data: Data, id: UUID) -> String? {
        saveImages([data], id: id).first
    }
    
    /// 保存多张图片，返回相对路径数组
    func saveImages(_ dataArray: [Data], id: UUID) -> [String] {
        var paths: [String] = []
        for (index, data) in dataArray.enumerated() {
            let filename = "\(id.uuidString)_\(index).jpg"
            let fileURL = imagesDirectory.appendingPathComponent(filename)
            do {
                if let uiImage = UIImage(data: data) {
                    let normalizedImage = normalizeImageOrientation(uiImage)
                    if let jpegData = normalizedImage.jpegData(compressionQuality: 0.85) {
                        try jpegData.write(to: fileURL)
                    } else {
                        try data.write(to: fileURL)
                    }
                } else {
                    try data.write(to: fileURL)
                }
                paths.append("\(imagesFolder)/\(filename)")
            } catch {
                // 跳过失败的
            }
        }
        return paths
    }
    
    /// 修正图片方向，保持正确显示尺寸和比例
    private func normalizeImageOrientation(_ image: UIImage) -> UIImage {
        if image.imageOrientation == .up { return image }
        
        // 左/右旋转时，输出尺寸需交换宽高
        let outputSize: CGSize
        switch image.imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            outputSize = CGSize(width: image.size.height, height: image.size.width)
        default:
            outputSize = image.size
        }
        
        UIGraphicsBeginImageContextWithOptions(outputSize, false, image.scale)
        image.draw(in: CGRect(origin: .zero, size: outputSize))
        let normalized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return normalized ?? image
    }
    
    /// 根据相对路径获取图片 URL
    func imageURL(for path: String) -> URL? {
        let fullPath = documentsURL.appendingPathComponent(path)
        return fileManager.fileExists(atPath: fullPath.path) ? fullPath : nil
    }
    
    /// 根据相对路径加载图片 Data
    func loadImageData(for path: String) -> Data? {
        guard let url = imageURL(for: path) else { return nil }
        return try? Data(contentsOf: url)
    }
    
    /// 获取录音保存路径
    func newAudioURL() -> URL {
        let filename = "\(UUID().uuidString).m4a"
        return audioDirectory.appendingPathComponent(filename)
    }
    
    /// 根据路径获取音频 URL（支持多种路径格式）
    func audioURL(for path: String) -> URL? {
        guard !path.isEmpty else { return nil }
        
        // 完整路径
        if path.hasPrefix("/") {
            let url = URL(fileURLWithPath: path)
            return fileManager.fileExists(atPath: url.path) ? url : nil
        }
        
        // 相对路径：memory_audio/xxx.m4a
        if path.hasPrefix(audioFolder + "/") {
            let url = documentsURL.appendingPathComponent(path)
            return fileManager.fileExists(atPath: url.path) ? url : nil
        }
        
        // 仅文件名：xxx.m4a
        let urlWithFolder = documentsURL.appendingPathComponent(audioFolder).appendingPathComponent(path)
        if fileManager.fileExists(atPath: urlWithFolder.path) {
            return urlWithFolder
        }
        
        // 兜底：直接在 Documents 下
        let urlDirect = documentsURL.appendingPathComponent(path)
        return fileManager.fileExists(atPath: urlDirect.path) ? urlDirect : nil
    }
}
