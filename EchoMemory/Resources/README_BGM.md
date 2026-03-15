# 背景音乐资源

## ⚠️ 重要说明

**音乐文件需要您手动下载并添加到项目中**，代码里只提供了链接和说明，不会自动安装。

## 在 App 里哪里设置音乐？

1. 打开 App，进入任意一个**记忆详情页**（点击首页相册卡片进入）
2. 向下滚动，找到 **「氛围音乐」** 开关
3. 打开开关后，会看到三个选项：**轻柔**、**温暖**、**天空之城**
4. 点击 **「天空之城」** 即可播放（前提是已按下方步骤添加好 MP3 文件）

若未添加 MP3 文件，点击后不会有声音。

---

## 《天空之城》八音盒版 - 快速添加

### 第一步：下载免费音乐

打开 Pixabay，搜索八音盒风格音乐（免版权、可商用）：

- **直达链接**：https://pixabay.com/music/search/music%20box/
- 推荐曲目：**Music Box Sleep Lullaby**  
  https://pixabay.com/music/lullabies-music-box-sleep-lullaby-349471/
- 点击 **Download** 下载 MP3（免费、无需登录）

### 第二步：重命名

将下载的 MP3 文件重命名为：

```
bgm_castle_in_the_sky.mp3
```

### 第三步：添加到 Xcode 项目

1. 打开 `EchoMemory.xcodeproj`
2. 在左侧项目导航栏，右键点击 **EchoMemory** 文件夹（黄色图标）
3. 选择 **Add Files to "EchoMemory"...**
4. 选中 `bgm_castle_in_the_sky.mp3`
5. 勾选 **Copy items if needed**
6. 勾选 **EchoMemory** target
7. 点击 **Add**

### 第四步：确认

在项目导航栏中应能看到 `bgm_castle_in_the_sky.mp3`。重新运行 App，进入记忆详情页，打开氛围音乐，选择「天空之城」即可播放。

---

## 完整三首背景音乐

| 文件名 | 用途 | 下载搜索 |
|--------|------|----------|
| bgm_soft.mp3 | 轻柔 | Pixabay 搜 "soft ambient" |
| bgm_cozy.mp3 | 温暖 | Pixabay 搜 "cozy acoustic" |
| bgm_castle_in_the_sky.mp3 | 天空之城 | Pixabay 搜 "music box" |

三首都按上述方式添加后，氛围音乐的三个选项才能正常播放。
