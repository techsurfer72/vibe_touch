# Trackpad Pressure Heatmap

<p align="center">
  A macOS app to visualize trackpad pressure data as heatmap
</p>

<p align="center">
  <a href="README_CN.md">中文</a> | English
</p>

---

## ✨ Features

- 🔴 Real-time capture of trackpad pressure and position data
- 🟡 Visualize press intensity as a heatmap
- 🟢 Window size matches the physical dimensions of the trackpad
- 🔵 Color mapping: Blue (Light) → Green (Medium) → Yellow (Heavy) → Red (Maximum)

## 📋 Requirements

- macOS 10.12+
- Flutter 3.0+
- Xcode 14+
- MacBook or Magic Trackpad 2 with Force Touch support

## 📂 Project Structure

```
lib/
  main.dart              # Flutter main app and heatmap UI
macos/
  Runner/
    AppDelegate.swift    # App delegate, plugin registration
    MainMenu.xib         # Menu configuration
    Info.plist           # App info
    *.entitlements       # Sandbox permissions
  TrackpadPressurePlugin/
    TrackpadPressurePlugin.swift  # Native pressure data acquisition
```

## 🚀 Getting Started

```bash
# Setup Flutter environment
export PATH="/Users/Shared/env/flutter/bin:$PATH"

# Navigate to project directory
cd trackpad_pressure_heatmap

# Get dependencies
flutter pub get

# Run macOS app
flutter run -d macos
```

## 🔌 Native Interface

### MethodChannel: `trackpad_pressure`

| Method | Description |
|--------|-------------|
| `getTrackpadInfo()` | Get trackpad info (size, pressure support) |
| `startTracking()` | Start listening for pressure events |
| `stopTracking()` | Stop listening |

### EventChannel: `trackpad_pressure_stream`

Real-time pressure data stream, containing the following fields:

| Field | Type | Description |
|-------|------|-------------|
| `pressure` | double | Pressure value (0.0 - 1.0) |
| `stage` | int | Press stage (0-2) |
| `x`, `y` | double | Touch position coordinates |
| `touches` | array | Multi-touch array |

## ⚠️ Notes

1. **Accessibility Permission**: You need to allow the app to access accessibility features in system settings to get global touch events
2. **Device Compatibility**: Pressure data is only available on devices with Force Touch support
3. **Window Size**: The default window size is 480x320 pixels, corresponding to approximately 120x80mm physical dimensions

## 📄 License

MIT License

## 🤝 Contributing

Contributions are welcome! Feel free to submit issues and pull requests.

---

<p align="center">
  Made with ❤️ for macOS Force Touch
</p>
