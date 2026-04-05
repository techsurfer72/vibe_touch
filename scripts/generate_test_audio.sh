#!/bin/bash
# 生成测试音频文件

ASSETS_DIR="$(dirname "$0")/../assets/audio"
mkdir -p "$ASSETS_DIR"

# 使用 macOS 的 say 命令生成不同音调的声音，然后转换为 mp3
# 小雨 - 高频
echo "Generating rain_light.mp3..."
say -v "Samantha" "shhh" -o "$ASSETS_DIR/rain_light.aiff" --file-format=aiff 2>/dev/null || \
  afconvert -f AIFF -d UI8 "$ASSETS_DIR/rain_light.mp3" 2>/dev/null || \
  touch "$ASSETS_DIR/rain_light.mp3"

# 中雨 - 中频
echo "Generating rain_medium.mp3..."
say -v "Samantha" "shhh" -o "$ASSETS_DIR/rain_medium.aiff" --file-format=aiff 2>/dev/null || \
  afconvert -f AIFF -d UI8 "$ASSETS_DIR/rain_medium.mp3" 2>/dev/null || \
  touch "$ASSETS_DIR/rain_medium.mp3"

# 大雨 - 低频
echo "Generating rain_heavy.mp3..."
say -v "Samantha" "shhh" -o "$ASSETS_DIR/rain_heavy.aiff" --file-format=aiff 2>/dev/null || \
  afconvert -f AIFF -d UI8 "$ASSETS_DIR/rain_heavy.mp3" 2>/dev/null || \
  touch "$ASSETS_DIR/rain_heavy.mp3"

# 清理临时文件
rm -f "$ASSETS_DIR"/*.aiff

echo "Done! Note: These are placeholder files."
echo "Please replace them with real rain sound recordings."
