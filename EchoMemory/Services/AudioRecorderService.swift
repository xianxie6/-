//
//  AudioRecorderService.swift
//  EchoMemory
//

import Foundation
import AVFoundation

/// 录音服务
final class AudioRecorderService: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var duration: TimeInterval = 0
    
    private var recorder: AVAudioRecorder?
    private var timer: Timer?
    private var recordURL: URL?
    
    override init() {
        super.init()
    }
    
    func requestPermission(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        }
    }
    
    func startRecording() -> URL? {
        let url = FileStorageService.shared.newAudioURL()
        recordURL = url
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.record()
            
            isRecording = true
            duration = 0
            startTimer()
            
            return url
        } catch {
            return nil
        }
    }
    
    func stopRecording() -> (url: URL, duration: TimeInterval)? {
        timer?.invalidate()
        timer = nil
        isRecording = false
        
        recorder?.stop()
        recorder = nil
        
        guard let url = recordURL else { return nil }
        recordURL = nil
        
        return (url, duration)
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.duration += 0.1
            }
        }
        RunLoop.current.add(timer!, forMode: .common)
    }
}
