//
//  HomeView.swift
//  EchoMemory
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var navPath = NavigationPath()
    
    private let cardCornerRadius: CGFloat = 20
    private let bottomCardSize: CGFloat = 140
    private let figmaCardRadius: CGFloat = 10
    private let photoRowHeight: CGFloat = 90
    private let waveformHeight: CGFloat = 38
    
    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack {
                // 背景图：铺满整个屏幕
                if UIImage(named: "ShiGuangMap") != nil {
                    Image("ShiGuangMap")
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                        .clipped()
                        .ignoresSafeArea()
                } else {
                    Color.black
                        .ignoresSafeArea()
                }
                
                VStack(spacing: 0) {
                    // 时光标题（背景图已铺满时此处可留空或显示文字）
                    if UIImage(named: "ShiGuangMap") == nil {
                        ShiGuangMapView()
                            .padding(.top, 16)
                            .padding(.bottom, 20)
                    } else {
                        Spacer()
                            .frame(height: 36)
                    }
                    
                    // 卡片上方拼接图（缩小一倍）
                    if UIImage(named: "HomeTopBanner") != nil {
                        Image("HomeTopBanner")
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(0.5)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 16)
                    }
                    
                    // 两个最近相册，照片铺开
                    GeometryReader { geo in
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 20) {
                                if viewModel.recentMemories.isEmpty {
                                    emptyAlbumPlaceholder
                                } else {
                                    ForEach(viewModel.recentMemories) { memory in
                                        albumRow(memory: memory, availableWidth: geo.size.width - 40)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        }
                    }
                    
                    // 底部两个按钮 - 白色磨玻璃
                    HStack(spacing: 16) {
                        bottomButton(
                            icon: "plus",
                            iconBgColor: Color(red: 0.9, green: 0.25, blue: 0.2),
                            text: "创建记忆"
                        ) {
                            navPath.append("create")
                        }
                        
                        bottomButton(
                            icon: "waveform",
                            iconBgColor: .white,
                            iconFgColor: .black,
                            text: "音频相册"
                        ) {
                            navPath.append("album")
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .preferredColorScheme(.dark)
            .navigationBarHidden(true)
            .navigationDestination(for: String.self) { value in
                if value == "album" {
                    AlbumView(navPath: $navPath)
                } else if value == "create" {
                    CreateMemoryView()
                }
            }
            .navigationDestination(for: MemoryItem.self) { memory in
                MemoryDetailView(memory: memory)
            }
        }
    }
    
    // MARK: - 相册行（照片铺开，等高宽按比例）
    
    private func albumRow(memory: MemoryItem, availableWidth: CGFloat) -> some View {
        let imagePaths = memory.allImagePaths
        let photoWidths = imageWidths(for: imagePaths)
        let contentWidth = photoWidths.reduce(0, +) + CGFloat(max(0, imagePaths.count - 1)) * 4
        
        return Button {
            navPath.append(memory)
        } label: {
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    // 照片行：等高，宽度按比例
                    HStack(spacing: 4) {
                        ForEach(Array(imagePaths.enumerated()), id: \.offset) { index, path in
                            MemoryImageView(imagePath: path)
                                .frame(width: photoWidths[index], height: photoRowHeight)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                    .frame(height: photoRowHeight)
                    
                    // 波形行：每张照片下方对应波形
                    HStack(spacing: 4) {
                        ForEach(Array(imagePaths.enumerated()), id: \.offset) { index, _ in
                            WaveformView(
                                barCount: 24,
                                progress: 0,
                                seed: UInt64(bitPattern: Int64(truncatingIfNeeded: memory.id.hashValue)) &+ UInt64(index),
                                useGradient: true
                            )
                            .frame(width: photoWidths[index], height: waveformHeight)
                        }
                    }
                    .frame(height: waveformHeight)
                    .padding(.top, 4)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.976, green: 0.98, blue: 0.984),
                                Color.white
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .frame(minWidth: max(availableWidth, contentWidth))
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: figmaCardRadius))
            .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }
    
    private func imageWidths(for paths: [String]) -> [CGFloat] {
        paths.map { path in
            guard let data = FileStorageService.shared.loadImageData(for: path),
                  let img = UIImage(data: data) else {
                return photoRowHeight
            }
            let aspectRatio = img.size.width / img.size.height
            return photoRowHeight * aspectRatio
        }
    }
    
    // MARK: - 空相册占位
    
    private var emptyAlbumPlaceholder: some View {
        Button {
            navPath.append("create")
        } label: {
            VStack(spacing: 16) {
                Image(systemName: "photo.stack")
                    .font(.system(size: 48))
                    .foregroundStyle(.white.opacity(0.5))
                Text("暂无记忆")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
                Text("点击创建第一张记忆")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 60)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 底部按钮（白色磨玻璃质感）
    
    private func bottomButton(
        icon: String,
        iconBgColor: Color,
        iconFgColor: Color = .white,
        text: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(iconBgColor)
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(iconFgColor)
                }
                Text(text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: bottomCardSize)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cardCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cardCornerRadius)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
}
