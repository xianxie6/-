# 视觉组件与播放体验 - 接入说明

## 新增文件列表

### Components/
- **WaveformView.swift** - 声纹波形视图
- **RotaryKnobView.swift** - 旋钮播放器
- **MemoryCardView.swift** - 情绪卡片

### Services/
- **BackgroundMusicService.swift** - 背景音乐服务

### Resources/
- **README_BGM.md** - 背景音乐资源说明

---

## 组件说明

### 1. MemoryCardView

**结构：** 上方照片 | 中间声纹 | 下方标题日期  
**比例：** 4:5  
**风格：** 胶片感、深色背景、温暖情绪

```swift
MemoryCardView(
    imagePath: memory.imageName,      // 或 imageData: Data
    title: memory.title,
    date: memory.createdAt,
    duration: memory.duration,
    progress: player.playbackProgress,
    waveformSeed: UInt64(memory.id.hashValue)
)
```

### 2. WaveformView

**功能：** 竖线绘制声纹，播放时高亮进度

```swift
WaveformView(
    barCount: 40,
    progress: 0.5,        // 0...1 播放进度
    seed: 12345           // 同一音频相同 seed 生成稳定波形
)
```

### 3. RotaryKnobView

**功能：** 圆形旋钮，拖拽旋转控制播放进度

```swift
RotaryKnobView(progress: Binding(
    get: { player.playbackProgress },
    set: { player.seekToProgress($0) }
))
```

### 4. 背景音乐

**MemoryDetailView** 中已集成：
- 氛围音乐开关
- 两个内置音轨：轻柔、温暖

**启用方式：** 将 `bgm_soft.mp3` 和 `bgm_cozy.mp3` 添加到项目（见 Resources/README_BGM.md）

---

## 已接入页面

| 页面 | 接入组件 |
|------|----------|
| **MemoryDetailView** | MemoryCardView、WaveformView、RotaryKnobView、背景音乐 |
| **PreviewCardView** | MemoryCardView、WaveformView |

---

## AudioPlayerService 新增 API

```swift
// 跳转到指定进度 (0...1)
player.seekToProgress(0.5)

// 当前播放进度
player.playbackProgress  // Double, 0...1
```
