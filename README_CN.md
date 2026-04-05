# Trackpad Pressure Heatmap

<p align="center">
  macOS 触摸板压力热力图可视化应用
</p>

<p align="center">
  中文 | <a href="README.md">English</a>
</p>

---

## ✨ 功能特性

- 🔴 实时捕获触摸板压力和位置数据
- 🟡 以热力图形式直观展示按压强度
- 🟢 窗口尺寸与触摸板物理尺寸精确匹配
- 🔵 颜色映射：蓝色(轻) → 绿色(中) → 黄色(重) → 红色(最大)

## 📋 环境要求

- macOS 10.12+
- Flutter 3.0+
- Xcode 14+
- 支持 Force Touch 的 MacBook 或 Magic Trackpad 2

## 📂 项目结构

```
lib/
  main.dart              # Flutter 主应用和热力图 UI
macos/
  Runner/
    AppDelegate.swift    # 应用委托，注册插件
    MainMenu.xib         # 菜单配置
    Info.plist           # 应用信息
    *.entitlements       # 沙盒权限
  TrackpadPressurePlugin/
    TrackpadPressurePlugin.swift  # 原生压力数据获取
```

## 🚀 运行方法

```bash
# 设置 Flutter 环境
export PATH="/Users/Shared/env/flutter/bin:$PATH"

# 进入项目目录
cd trackpad_pressure_heatmap

# 获取依赖
flutter pub get

# 运行 macOS 应用
flutter run -d macos
```

## 🔌 原生接口说明

### MethodChannel: `trackpad_pressure`

| 方法 | 说明 |
|------|------|
| `getTrackpadInfo()` | 获取触摸板信息（尺寸、压力支持） |
| `startTracking()` | 开始监听压力事件 |
| `stopTracking()` | 停止监听 |

### EventChannel: `trackpad_pressure_stream`

实时压力数据流，包含以下字段：

| 字段 | 类型 | 说明 |
|------|------|------|
| `pressure` | double | 压力值 (0.0 - 1.0) |
| `stage` | int | 按压阶段 (0-2) |
| `x`, `y` | double | 触摸位置坐标 |
| `touches` | array | 多点触摸数组 |

## ⚠️ 注意事项

1. **辅助功能权限**：需要在系统设置中允许应用访问辅助功能以获取全局触摸事件
2. **设备兼容性**：仅在支持 Force Touch 的设备上能获取压力数据
3. **窗口尺寸**：应用窗口默认大小为 480x320 像素，对应约 120x80mm 物理尺寸

## 📄 开源协议

MIT License

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request 参与贡献！

---

<p align="center">
  Made with ❤️ for macOS Force Touch
</p>
