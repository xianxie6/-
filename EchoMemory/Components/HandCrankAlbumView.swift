//
//  HandCrankAlbumView.swift
//  EchoMemory
//
//  拟物化手摇谱曲机相册 - 金属摇杆 + 纸带 + 扫描线 + 物理惯性 + 触觉反馈
//

import SwiftUI
import UIKit

// MARK: - 主组件

struct HandCrankAlbumView: View {
    @Binding var progress: Double  // 0...1，映射到音频 currentTime
    let imagePaths: [String]
    let waveformSeed: UInt64
    let duration: TimeInterval
    
    @StateObject private var crankState = CrankState()
    
    var body: some View {
        VStack(spacing: 20) {
            // 金属摇杆
            CrankHandleView(rotation: crankState.crankRotation, isActive: crankState.isDragging)
                .frame(width: 80, height: 80)
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { value in
                            crankState.handleDrag(value: value, progressBinding: $progress)
                        }
                        .onEnded { value in
                            crankState.handleDragEnd(value: value, progressBinding: $progress)
                        }
                )
            
            // 纸带区域（含遮罩 + 扫描线）
            PaperTapeWithMask(
                progress: progress,
                imagePaths: imagePaths,
                waveformSeed: waveformSeed
            )
            .frame(height: 140)
        }
        .onChange(of: progress) { _, newValue in
            if !crankState.isDragging && !crankState.isInertiaActive {
                crankState.crankRotation = newValue * 360
            }
        }
        .onAppear {
            crankState.crankRotation = progress * 360
        }
    }
}

// MARK: - 摇杆状态（惯性 + 触觉）

private final class CrankState: ObservableObject {
    @Published var crankRotation: Double = 0
    @Published var isDragging = false
    @Published var isInertiaActive = false
    
    private var lastDragTranslation: Double = 0
    private var inertiaTimer: Timer?
    private var lastHapticTick: Double = 0
    
    private let hapticTickInterval: Double = 15
    private let dampingFactor: Double = 0.92
    private let minVelocity: Double = 2
    
    func handleDrag(value: DragGesture.Value, progressBinding: Binding<Double>) {
        isDragging = true
        let current = Double(value.translation.height)
        let delta = current - lastDragTranslation
        lastDragTranslation = current
        crankRotation += delta * 0.5
        crankRotation = max(-360 * 2, min(360 * 2, crankRotation))
        updateProgress(from: crankRotation, binding: progressBinding)
        triggerHapticIfNeeded()
    }
    
    func handleDragEnd(value: DragGesture.Value, progressBinding: Binding<Double>) {
        isDragging = false
        lastDragTranslation = 0
        let velocity = Double(value.translation.height) * 0.8
        startInertia(initialVelocity: velocity, progressBinding: progressBinding)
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
            HapticService.shared.tick()
        }
    }
    
    private func startInertia(initialVelocity: Double, progressBinding: Binding<Double>) {
        inertiaTimer?.invalidate()
        isInertiaActive = true
        var velocity = initialVelocity
        inertiaTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            velocity *= self.dampingFactor
            if abs(velocity) < self.minVelocity {
                timer.invalidate()
                self.inertiaTimer = nil
                self.isInertiaActive = false
                return
            }
            self.crankRotation += velocity * 0.5
            self.crankRotation = max(-360 * 2, min(360 * 2, self.crankRotation))
            self.updateProgress(from: self.crankRotation, binding: progressBinding)
            self.triggerHapticIfNeeded()
        }
        RunLoop.main.add(inertiaTimer!, forMode: .common)
    }
}

// MARK: - 金属质感摇杆

private struct CrankHandleView: View {
    let rotation: Double
    let isActive: Bool
    
    var body: some View {
        ZStack {
            // 金属底座
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(white: 0.5),
                            Color(white: 0.35),
                            Color(white: 0.2)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.4),
                                    Color.white.opacity(0.1),
                                    Color.black.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
            
            // 摇杆手柄
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.6),
                            Color(white: 0.4),
                            Color(white: 0.3)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 12, height: 36)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
                .offset(y: -28)
                .rotationEffect(.degrees(rotation))
        }
        .scaleEffect(isActive ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isActive)
    }
}

// MARK: - 纸带 + 遮罩 + 扫描线

private struct PaperTapeWithMask: View {
    let progress: Double
    let imagePaths: [String]
    let waveformSeed: UInt64
    
    private let tapeWidth: CGFloat = 400
    private let tapeHeight: CGFloat = 120
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // 纸带背景槽
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(white: 0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color(white: 0.25), lineWidth: 1)
                    )
                
                // 纸带内容（可滑动）
                PaperTapeContent(
                    progress: progress,
                    imagePaths: imagePaths,
                    waveformSeed: waveformSeed,
                    tapeWidth: tapeWidth,
                    tapeHeight: tapeHeight
                )
                .frame(width: tapeWidth, height: tapeHeight)
                .offset(x: -progress * max(CGFloat(0), tapeWidth - geo.size.width + CGFloat(16)))
                .mask(
                    // 缝隙遮罩 - 模拟从缝隙中"吐出"
                    RoundedRectangle(cornerRadius: 2)
                        .frame(width: geo.size.width - 16, height: tapeHeight - 8)
                )
                
                // 固定红色扫描线（Playhead）
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.red.opacity(0.9),
                                    Color.red.opacity(0.6)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: geo.size.width - 24, height: 3)
                        .shadow(color: .red.opacity(0.5), radius: 2)
                    Spacer()
                }
                .frame(height: tapeHeight)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - 纸带内容（波形 + 照片）

private struct PaperTapeContent: View {
    let progress: Double
    let imagePaths: [String]
    let waveformSeed: UInt64
    let tapeWidth: CGFloat
    let tapeHeight: CGFloat
    
    var body: some View {
        let count = max(1, imagePaths.count)
        let slotWidth = tapeWidth / CGFloat(count)
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                VStack(spacing: 0) {
                    // 照片区域
                    Group {
                        if index < imagePaths.count,
                           let data = FileStorageService.shared.loadImageData(for: imagePaths[index]),
                           let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                        } else {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(white: 0.2))
                                .overlay(
                                    Image(systemName: "photo")
                                        .foregroundStyle(.secondary)
                                )
                        }
                    }
                    .frame(width: slotWidth - 4, height: tapeHeight * 0.55)
                    .clipped()
                    
                    // 波形区域
                    WaveformView(barCount: 24, progress: progress, seed: waveformSeed.advanced(by: index))
                        .frame(height: tapeHeight * 0.35)
                        .padding(.horizontal, 2)
                }
                .frame(width: slotWidth)
            }
        }
        .frame(width: tapeWidth, height: tapeHeight)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.93, blue: 0.88),
                    Color(red: 0.92, green: 0.88, blue: 0.82)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color(white: 0.7), lineWidth: 1)
        )
    }
}

// MARK: - 触觉服务

private final class HapticService {
    static let shared = HapticService()
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    
    private init() {
        impactLight.prepare()
    }
    
    func tick() {
        impactLight.impactOccurred(intensity: 0.4)
    }
}

// MARK: - Preview

#Preview {
    HandCrankAlbumView(
        progress: .constant(0.3),
        imagePaths: [],
        waveformSeed: 12345,
        duration: 60
    )
    .padding()
    .background(Color(white: 0.1))
}
