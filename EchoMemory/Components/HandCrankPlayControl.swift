//
//  HandCrankPlayControl.swift
//  EchoMemory
//
//  手摇杆播放控制 - 替换播放按钮，点击播放/暂停，拖动调节进度
//  摇杆跟随手指圆周运动，手势方向与转动方向一致
//

import SwiftUI

struct HandCrankPlayControl: View {
    let isPlaying: Bool
    @Binding var progress: Double
    let onPlayPause: () -> Void
    /// 摇动开始时调用，用于自动开始播放
    var onCrankStart: (() -> Void)? = nil
    
    @StateObject private var crankState = CrankState()
    
    private let crankWidth: CGFloat = 80
    private let crankHeight: CGFloat = 200
    /// 摇杆支点：anchor (0.5, 0.85)
    private var pivot: CGPoint { CGPoint(x: crankWidth / 2, y: crankHeight * 0.85) }
    
    var body: some View {
        Image("HandCrank")
            .resizable()
            .scaledToFit()
            .frame(width: crankWidth, height: crankHeight)
            .rotationEffect(.degrees(crankState.effectiveRotation), anchor: UnitPoint(x: 0.5, y: 0.85))
            .scaleEffect(crankState.isDragging ? 1.03 : 1.0)
            .animation(crankState.isDragging ? nil : .easeInOut(duration: 0.08), value: crankState.effectiveRotation)
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        if !crankState.hasCrankedThisSession {
                            crankState.hasCrankedThisSession = true
                            onCrankStart?()
                        }
                        crankState.handleDrag(value: value, pivot: pivot, progressBinding: $progress)
                    }
                    .onEnded { value in
                        if crankState.wasTap(value: value) {
                            onPlayPause()
                        } else {
                            crankState.handleDragEnd(value: value, pivot: pivot, progressBinding: $progress)
                        }
                    }
            )
            .onChange(of: progress) { _, newValue in
                if !crankState.isDragging && !crankState.isInertiaActive {
                    crankState.syncFromProgress(newValue)
                }
            }
            .onAppear {
                crankState.syncFromProgress(progress)
            }
    }
}

private final class CrankState: ObservableObject {
    @Published var crankRotation: Double = 0
    @Published var isDragging = false
    @Published var isInertiaActive = false
    /// 本次拖动手势是否已触发过 onCrankStart
    var hasCrankedThisSession = false
    
    /// 显示用的旋转角度：底部固定，顺时针为正（与 progress 同步）
    var effectiveRotation: Double {
        crankRotation
    }
    
    private var lastDragAngle: Double?
    private var lastAngularVelocity: Double = 0
    private var inertiaTimer: Timer?
    private var lastHapticTick: Double = 0
    
    private let hapticTickInterval: Double = 15
    private let dampingFactor: Double = 0.92
    private let minVelocity: Double = 2
    
    func syncFromProgress(_ progress: Double) {
        crankRotation = progress * 360
    }
    
    /// 根据手指相对支点的角度变化驱动摇杆，手势方向与转动方向一致
    func handleDrag(value: DragGesture.Value, pivot: CGPoint, progressBinding: Binding<Double>) {
        isDragging = true
        let dx = value.location.x - pivot.x
        let dy = value.location.y - pivot.y
        let currentAngle = atan2(dy, dx)
        
        if let last = lastDragAngle {
            var delta = currentAngle - last
            while delta > .pi { delta -= 2 * .pi }
            while delta < -.pi { delta += 2 * .pi }
            lastAngularVelocity = delta * (180 / .pi)
            crankRotation += lastAngularVelocity
            crankRotation = max(-360 * 2, min(360 * 2, crankRotation))
            updateProgress(from: crankRotation, binding: progressBinding)
            triggerHapticIfNeeded()
        }
        lastDragAngle = currentAngle
    }
    
    func wasTap(value: DragGesture.Value) -> Bool {
        let distance = sqrt(pow(value.translation.width, 2) + pow(value.translation.height, 2))
        return distance < 10
    }
    
    func handleDragEnd(value: DragGesture.Value, pivot: CGPoint, progressBinding: Binding<Double>) {
        isDragging = false
        hasCrankedThisSession = false
        lastDragAngle = nil
        startInertia(initialAngularVelocity: lastAngularVelocity, progressBinding: progressBinding)
    }
    
    private func updateProgress(from rotation: Double, binding: Binding<Double>) {
        let rawProgress = (rotation / 360).truncatingRemainder(dividingBy: 1)
        let clamped = min(1.0, max(0.0, rawProgress < 0 ? rawProgress + 1.0 : rawProgress))
        binding.wrappedValue = clamped
    }
    
    private func triggerHapticIfNeeded() {
        let ticks = Int(crankRotation / hapticTickInterval)
        if Double(ticks) != lastHapticTick {
            lastHapticTick = Double(ticks)
            UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.4)
        }
    }
    
    private func startInertia(initialAngularVelocity: Double, progressBinding: Binding<Double>) {
        inertiaTimer?.invalidate()
        isInertiaActive = true
        var velocity = initialAngularVelocity
        inertiaTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            velocity *= self.dampingFactor
            if abs(velocity) < self.minVelocity {
                timer.invalidate()
                self.inertiaTimer = nil
                self.isInertiaActive = false
                return
            }
            self.crankRotation += velocity
            self.crankRotation = max(-360 * 2, min(360 * 2, self.crankRotation))
            self.updateProgress(from: self.crankRotation, binding: progressBinding)
            self.triggerHapticIfNeeded()
        }
        RunLoop.main.add(inertiaTimer!, forMode: .common)
    }
}
