# EchoMemory

记录真实瞬间的语音记忆 App

## 项目结构

```
EchoMemory/
├── EchoMemory.xcodeproj/          # Xcode 项目文件
├── EchoMemory/
│   ├── EchoMemoryApp.swift        # App 入口
│   ├── Models/
│   │   ├── MemoryItem.swift
│   │   ├── PhotoItem.swift
│   │   └── AudioClip.swift
│   ├── Views/
│   │   ├── HomeView.swift
│   │   ├── CreateMemoryView.swift
│   │   ├── RecordView.swift
│   │   ├── PreviewCardView.swift
│   │   ├── AlbumView.swift
│   │   └── MemoryDetailView.swift
│   ├── Components/
│   │   ├── MemoryCardPlaceholder.swift
│   │   └── MemoryCardRow.swift
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift
│   │   ├── CreateMemoryViewModel.swift
│   │   ├── RecordViewModel.swift
│   │   └── AlbumViewModel.swift
│   ├── Services/
│   │   └── MemoryStorageService.swift
│   ├── Utils/
│   │   └── DateFormatter+Extensions.swift
│   └── Assets.xcassets/
└── README.md
```

## 时光地图素材

首页顶部的「时光」地图图片需手动添加：

- **文件夹**：`EchoMemory/Assets.xcassets/ShiGuangMap.imageset/`
- **文件名**：`ShiGuangMap.png`
- 将图片放入上述文件夹后，首页会自动显示；未添加时显示「时光」文字

## 运行方式

1. 用 Xcode 打开 `EchoMemory.xcodeproj`
2. 选择模拟器或真机（iOS 17+）
3. 点击 Run (⌘R) 运行

## 技术栈

- SwiftUI
- iOS 17+
- MVVM 架构
- 无第三方依赖
- 本地数据存储 (UserDefaults)

## 页面导航流程

1. **首页** → 创建记忆卡片 / 我的音频相册
2. **创建记忆** → 选择照片 → 开始录音
3. **录音** → 开始/停止 → 预览
4. **预览** → 输入标题 → 保存 → 相册
5. **相册** → 点击卡片 → 记忆详情
6. **记忆详情** → 播放（占位）
