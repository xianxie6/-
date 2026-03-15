//
//  BackgroundMusicService.swift
//  EchoMemory
//

import Foundation
import AVFoundation

/// 背景音乐服务 - 播放内置氛围音
enum BackgroundMusicTrack: String, CaseIterable {
    case soft = "bgm_soft"
    case cozy = "bgm_cozy"
    case castleInTheSky = "bgm_castle_in_the_sky"
    
    var displayName: String {
        switch self {
        case .soft: return "轻柔"
        case .cozy: return "温暖"
        case .castleInTheSky: return "天空之城"
        }
    }
}

final class BackgroundMusicService: ObservableObject {
    static let shared = BackgroundMusicService()
    
    @Published var isEnabled = false
    @Published var currentTrack: BackgroundMusicTrack?
    @Published var volume: Float = 0.3
    
    private var player: AVAudioPlayer?
    
    private init() {}
    
    func play(_ track: BackgroundMusicTrack) {
        stop()
        
        guard let url = Bundle.main.url(forResource: track.rawValue, withExtension: "mp3") else {
            return
        }
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.volume = volume
            player?.prepareToPlay()
            player?.play()
            
            currentTrack = track
            isEnabled = true
        } catch {
            isEnabled = false
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
        currentTrack = nil
        isEnabled = false
    }
    
    func setVolume(_ value: Float) {
        volume = min(1, max(0, value))
        player?.volume = volume
    }
}
