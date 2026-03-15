//
//  CreateMemoryViewModel.swift
//  EchoMemory
//

import Foundation

final class CreateMemoryViewModel: ObservableObject {
    private let minCount = 1
    private let maxCount = 6
    
    @Published var selectedImageData: [Data] = []
    
    var isImageSelected: Bool {
        selectedImageData.count >= minCount
    }
    
    func setImageData(_ dataArray: [Data]) {
        selectedImageData = Array(dataArray.prefix(maxCount))
    }
    
    func clearSelection() {
        selectedImageData = []
    }
}
