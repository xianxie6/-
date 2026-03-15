//
//  CreateMemoryView.swift
//  EchoMemory
//

import SwiftUI
import PhotosUI
import UIKit

struct CreateMemoryView: View {
    @StateObject private var viewModel = CreateMemoryViewModel()
    @State private var selectedItems: [PhotosPickerItem] = []
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // 照片选择区域 - 最多 6 张
            PhotosPicker(
                selection: $selectedItems,
                maxSelectionCount: 6,
                matching: .images
            ) {
                Group {
                    if !viewModel.selectedImageData.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(Array(viewModel.selectedImageData.enumerated()), id: \.offset) { _, data in
                                    if let uiImage = UIImage(data: data) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 100, height: 100)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                        .frame(height: 120)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 44))
                                .foregroundStyle(.secondary.opacity(0.8))
                            Text("点击选择照片（最多 6 张）")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .onChange(of: selectedItems) { _, newValue in
                Task {
                    var loadedData: [Data] = []
                    for item in newValue {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            loadedData.append(data)
                        }
                    }
                    await MainActor.run {
                        viewModel.setImageData(loadedData)
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Text("选择 1-6 张照片，然后录制语音")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            if viewModel.isImageSelected {
                NavigationLink(destination: RecordView(imageDataArray: viewModel.selectedImageData)) {
                    HStack(spacing: 8) {
                        Image(systemName: "mic.fill")
                        Text("开始录音")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 24)
            }
            
            Spacer()
                .frame(height: 40)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("创建记忆")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CreateMemoryView()
    }
}
