//
//  RecordViewModel.swift
//  EchoMemory
//

import Foundation

final class RecordViewModel: ObservableObject {
    @Published var isRecording: Bool = false
    @Published var recordedDuration: TimeInterval = 0
    @Published var audioURL: String = ""
    
    func startRecording() {
        isRecording = true
        recordedDuration = 0
    }
    
    func stopRecording() {
        isRecording = false
        // 占位：实际录音后会有真实 URL
        audioURL = "placeholder_\(UUID().uuidString)"
        recordedDuration = 10 // 占位时长
    }
    
    func reset() {
        isRecording = false
        recordedDuration = 0
        audioURL = ""
    }
}
