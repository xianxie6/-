//
//  RotaryKnobView.swift
//  EchoMemory
//

import SwiftUI

/// 旋钮播放器 - 旋转控制播放进度
struct RotaryKnobView: View {
    @Binding var progress: Double  // 0...1
    
    @State private var dragStartAngle: Double = 0
    @State private var dragStartProgress: Double = 0
    
    private let minAngle: Double = -150
    private let maxAngle: Double = 150
    private let totalAngle: Double = 300
    
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            
            ZStack {
                // 背景轨道
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 4)
                    .frame(width: size, height: size)
                
                // 进度轨道
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: [Color.accentColor.opacity(0.6), Color.accentColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(-90))
                
                // 旋钮指示点
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 12, height: 12)
                    .offset(y: -size / 2 + 6)
                    .rotationEffect(.degrees(progressToAngle(progress)))
                
                // 中心圆
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: size * 0.6, height: size * 0.6)
            }
            .frame(width: size, height: size)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                        let angle = atan2(value.location.y - center.y, value.location.x - center.x)
                        var degrees = angle * 180 / .pi + 90
                        if degrees < 0 { degrees += 360 }
                        
                        let newProgress = (degrees / 360).truncatingRemainder(dividingBy: 1)
                        let clampedProgress = min(1, max(0, newProgress))
                        progress = clampedProgress
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    private func progressToAngle(_ p: Double) -> Double {
        return p * 360 - 90
    }
}

#Preview {
    RotaryKnobView(progress: .constant(0.3))
        .frame(width: 120, height: 120)
        .padding()
}
