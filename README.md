# ToolBox

macOS 菜单栏工具箱，提供实用的系统增强功能。

![ToolBox](Resources/ToolBox.png)

## 功能

### 平滑滚动
拦截鼠标滚轮事件，通过 CVDisplayLink 帧同步动画实现平滑滚动效果。
- 可调节平滑度（动画时长 50ms ~ 500ms）
- 可调节速度（0.5x ~ 5.0x）
- 触控板滚动不受影响

### 音频播放
通过 AVAudioEngine 持续播放音频，保持系统音频会话活跃。
- 音量为 0 时播放无声音频
- 音量大于 0 时播放 440Hz 测试音
- 可调节音量

## 系统要求

- macOS 14.0+
- 平滑滚动功能需要辅助功能权限

## 构建与运行

```bash
cd ToolBox
bash build.sh
open .build/ToolBox.app
```

## 项目结构

```
ToolBox/
├── App/           # 应用入口和状态管理
├── UI/            # 界面（菜单栏、设置窗口）
├── Tools/         # 功能实现
│   ├── SmoothScroll/   # 平滑滚动（事件拦截 + 动画）
│   └── SilentAudio/    # 音频播放
└── Resources/     # Info.plist、应用图标
```
