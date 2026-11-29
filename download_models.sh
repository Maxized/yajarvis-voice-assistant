#!/bin/bash

# Script to download models for Voice Assistant Plugin
# Usage: ./download_models.sh

echo "🚀 Downloading models for YaJarvis Voice Assistant..."

# Create directories
mkdir -p models/whisper
mkdir -p models/piper

# Download Whisper Small model
echo "⏳ Downloading Whisper Small model..."
cd models/whisper
wget -O ggml-small.en.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.en.bin
if [ $? -eq 0 ]; then
    echo "✅ Whisper Small downloaded successfully!"
else
    echo "❌ Failed to download Whisper Small"
fi

# Download Piper TTS models (English)
echo "⏳ Downloading Piper English TTS model..."
cd ../piper
wget -O en_US-lessac-medium.onnx https://huggingface.co/piper-community/piper-english-lessac-medium-onnx-gpu/resolve/main/en_US-lessac-medium.onnx
wget -O en_US-lessac-medium.model https://huggingface.co/piper-community/piper-english-lessac-medium-onnx-gpu/resolve/main/en_US-lessac-medium.model

if [ $? -eq 0 ]; then
    echo "✅ Piper English TTS downloaded successfully!"
else
    echo "❌ Failed to download Piper English TTS"
fi

# Download Russian voice (optional)
echo "⏳ Downloading Russian voice..."
wget -O ru_Ruslan-Ruslan.onnx https://huggingface.co/piper/russian-speech/resolve/main/ru_Ruslan-Ruslan.onnx
wget -O ru_Ruslan-Ruslan.model https://huggingface.co/piper/russian-speech/resolve/main/ru_Ruslan-Ruslan.model

if [ $? -eq 0 ]; then
    echo "✅ Russian voice downloaded successfully!"
else
    echo "⚠️  Failed to download Russian voice (optional)"
fi

echo ""
echo "🎉 All models downloaded! You can now run: docker-compose up -d"
echo ""
echo "Model sizes:"
du -sh models/whisper/*
du -sh models/piper/*
