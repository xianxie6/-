//
//  AudioPlayerService.swift
//  EchoMemory
//

import Foundation
import AVFoundation

/// 音频播放服务
final class AudioPlayerService: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    
    private var player: AVAudioPlayer?
    private var timer: Timer?
    
    override init() {
        super.init()
    }
    
    func play(url: URL) {
        stop()
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            player?.play()
            
            duration = player?.duration ?? 0
            currentTime = 0
            isPlaying = true
            startTimer()
        } catch {
            isPlaying = false
        }
    }
    
    func pause() {
        player?.pause()
        timer?.invalidate()
        timer = nil
        isPlaying = false
    }
    
    func stop() {
        player?.stop()
        player = nil
        timer?.invalidate()
        timer = nil
        isPlaying = false
        currentTime = 0
        duration = 0
    }
    
    /// 跳转到指定进度 (0...1)
    func seekToProgress(_ progress: Double) {
        guard let p = player, duration > 0 else { return }
        let time = min(duration, max(0, progress * duration))
        p.currentTime = time
        currentTime = time
    }
    
    /// 当前播放进度 0...1
    var playbackProgress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.currentTime = self?.player?.currentTime ?? 0
            }
        }
        RunLoop.current.add(timer!, forMode: .common)
    }
}

extension AudioPlayerService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        stop()
    }
}
