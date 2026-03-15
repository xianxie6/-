//
//  RecordView.swift
//  EchoMemory
//

import SwiftUI

struct RecordView: View {
    let imageDataArray: [Data]
    @StateObject private var recorder = AudioRecorderService()
    @State private var navigateToPreview = false
    @State private var recordedURL: URL?
    @State private var recordedDuration: TimeInterval = 0
    @State private var showPermissionAlert = false
    @State private var permissionDenied = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(recorder.isRecording ? Color.red.opacity(0.2) : Color(.systemGray6))
                    .frame(width: 120, height: 120)
                
                Image(systemName: recorder.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(recorder.isRecording ? .red : .secondary)
            }
            
            Text(recorder.isRecording ? "录音中..." : "点击下方按钮开始录音")
                .font(.body)
                .foregroundStyle(.secondary)
            
            if recorder.duration > 0 {
                Text(recorder.duration.formattedDuration)
                    .font(.title2)
                    .monospacedDigit()
            }
            
            Spacer()
            
            Button {
                if recorder.isRecording {
                    if let result = recorder.stopRecording() {
                        recordedURL = result.url
                        recordedDuration = result.duration
                        navigateToPreview = true
                    }
                } else {
                    _ = recorder.startRecording()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: recorder.isRecording ? "stop.fill" : "mic.fill")
                    Text(recorder.isRecording ? "停止录音" : "开始录音")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(recorder.isRecording ? Color.red : Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("录音")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            recorder.requestPermission { granted in
                if !granted {
                    permissionDenied = true
                    showPermissionAlert = true
                }
            }
        }
        .alert("需要麦克风权限", isPresented: $showPermissionAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text("请在设置中允许访问麦克风以录制语音")
        }
        .navigationDestination(isPresented: $navigateToPreview) {
            // 避免可选值导致 "Optional tried to update multiple times per frame"
            if let url = recordedURL {
                PreviewCardView(
                    imageDataArray: imageDataArray,
                    audioURL: url,
                    duration: recordedDuration
                )
            } else {
                EmptyView()
            }
        }
    }
}

#Preview {
    NavigationStack {
        RecordView(imageDataArray: Array(repeating: Data(), count: 6))
    }
}
