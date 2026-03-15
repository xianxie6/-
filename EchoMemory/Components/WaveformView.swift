//
//  WaveformView.swift
//  EchoMemory
//

import SwiftUI

/// 声纹波形视图 - 竖线绘制，支持播放进度高亮
struct WaveformView: View {
    let barCount: Int
    let progress: Double  // 0...1
    let seed: UInt64      // 用于生成稳定随机数据
    var barColor: Color = .accentColor  // 波形条颜色，默认跟随强调色
    var useGradient: Bool = false  // 是否使用 Figma 红粉渐变 #ff4848 → #ff9090
    
    private func barHeight(at index: Int) -> CGFloat {
        var g = SeededRandomNumberGenerator(seed: seed &+ UInt64(index))
        return CGFloat.random(in: 0.3...1.0, using: &g)
    }
    
    init(barCount: Int = 48, progress: Double = 0, seed: UInt64? = nil, barColor: Color = .accentColor, useGradient: Bool = false) {
        self.barCount = barCount
        self.progress = min(1, max(0, progress))
        self.seed = seed ?? UInt64(arc4random())
        self.barColor = barColor
        self.useGradient = useGradient
    }
    
    private static let figmaWaveformGradient = LinearGradient(
        colors: [
            Color(red: 1, green: 0.28, blue: 0.28),   // #ff4848
            Color(red: 1, green: 0.565, blue: 0.565)  // #ff9090
        ],
        startPoint: .bottom,
        endPoint: .top
    )
    
    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 1.76  // Figma 规范
            let totalSpacing = CGFloat(barCount - 1) * spacing
            let barWidth = max(1.5, (geo.size.width - totalSpacing) / CGFloat(barCount))
            
            HStack(spacing: spacing) {
                ForEach(Array(0..<barCount), id: \.self) { index in
                    barView(geo: geo, barWidth: barWidth, index: index)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    @ViewBuilder
    private func barView(geo: GeometryProxy, barWidth: CGFloat, index: Int) -> some View {
        let barProgress = Double(index) / Double(barCount)
        let isHighlighted = barProgress < progress
        
        if useGradient {
            let fillStyle: LinearGradient = isHighlighted
                ? Self.figmaWaveformGradient
                : LinearGradient(colors: [Color(red: 1, green: 0.565, blue: 0.565).opacity(0.45)], startPoint: .bottom, endPoint: .top)
            RoundedRectangle(cornerRadius: barWidth / 2)
                .fill(fillStyle)
                .frame(width: barWidth, height: geo.size.height * barHeight(at: index))
        } else {
            RoundedRectangle(cornerRadius: barWidth / 2)
                .fill(isHighlighted ? barColor.opacity(0.9) : barColor.opacity(0.35))
                .frame(width: barWidth, height: geo.size.height * barHeight(at: index))
        }
    }
}

/// 基于种子的随机数生成器，保证同一音频生成相同波形
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    
    init(seed: UInt64) {
        self.state = seed
    }
    
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

#Preview {
    WaveformView(barCount: 40, progress: 0.5, seed: 12345)
        .frame(height: 40)
        .padding()
        .background(Color.black.opacity(0.3))
}
