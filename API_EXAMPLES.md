# 🧪 API Examples & Testing

## Test Whisper Small (STT)

### 1. Generate test audio and send to Whisper

```bash
# Create a simple test using ffmpeg
echo "Hello world, this is a test" | \
  ffmpeg -f lavfi -i "sine=frequency=440:duration=2" -acodec pcm_s16le pipe:1 > test_audio.wav

# Send to Whisper (requires base64 encoding)
base64 test_audio.wav | curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ggml-small.en.bin",
    "audio": "<BASE64_AUDIO_HERE>"
  }'
```

### 2. Using Python script

```python
import requests
import base64

# Read audio file
with open('test_audio.wav', 'rb') as f:
    audio_data = base64.b64encode(f.read()).decode()

response = requests.post(
    'http://localhost:8080/v1/audio/transcriptions',
    json={
        "model": "ggml-small.en.bin",
        "audio": audio_data
    }
)

print(response.json())
```

---

## Test Piper TTS (TTS)

### 1. Basic request

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Hello world! This is a test.",
    "voice": "en_US-lessac-medium",
    "speed": 1.0,
    "pitch": 1.0
  }' | base64 -d > output.wav

# Play the audio
ffplay output.wav
```

### 2. Russian voice

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Привет мир! Это тест.",
    "voice": "ru_Ruslan-Ruslan",
    "speed": 1.0
  }' | base64 -d > russian_output.wav

ffplay russian_output.wav
```

### 3. Using Python script

```python
import requests
import base64

response = requests.post(
    'http://localhost:9001/tts',
    json={
        "text": "Hello world!",
        "voice": "en_US-lessac-medium"
    }
)

# Save as WAV
with open('output.wav', 'wb') as f:
    f.write(base64.b64decode(response.content))
```

---

## Test LMStudio (LLM)

### 1. Basic chat completion

```bash
curl -X POST http://192.168.1.144:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник."
      },
      {
        "role": "user",
        "content": "Привет, как дела?"
      }
    ],
    "temperature": 0.7,
    "max_tokens": 512
  }'
```

### 2. Complex conversation

```bash
curl -X POST http://192.168.1.144:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3",
    "messages": [
      {"role": "system", "content": "Ты опытный программист. Помогай с кодом."},
      {"role": "user", "content": "Как написать функцию на Python?"},
      {"role": "assistant", "content": "Вот пример функции..."},
      {"role": "user", "content": "А как добавить обработку ошибок?"}
    ]
  }'
```

### 3. Using Python script

```python
import requests

response = requests.post(
    'http://192.168.1.144:1234/v1/chat/completions',
    json={
        "model": "llama3",
        "messages": [
            {"role": "system", "content": "Ты полезный помощник."},
            {"role": "user", "content": "Что такое искусственный интеллект?"}
        ]
    }
)

print(response.json()['choices'][0]['message']['content'])
```

---

## Full Pipeline Test (STT → LLM → TTS)

### Python script for complete flow

```python
import requests
import base64

# Step 1: STT - Recognize speech
def stt(audio_file):
    with open(audio_file, 'rb') as f:
        audio_data = base64.b64encode(f.read()).decode()
    
    response = requests.post(
        'http://localhost:8080/v1/audio/transcriptions',
        json={"model": "ggml-small.en.bin", "audio": audio_data}
    )
    return response.json()['text']

# Step 2: LLM - Get response from AI
def llm(text):
    response = requests.post(
        'http://192.168.1.144:1234/v1/chat/completions',
        json={
            "model": "llama3",
            "messages": [
                {"role": "system", "content": "Ты полезный голосовой помощник."},
                {"role": "user", "content": text}
            ]
        }
    )
    return response.json()['choices'][0]['message']['content']

# Step 3: TTS - Convert text to speech
def tts(text):
    response = requests.post(
        'http://localhost:9001/tts',
        json={"text": text, "voice": "en_US-lessac-medium"}
    )
    
    with open('response.wav', 'wb') as f:
        f.write(base64.b64decode(response.content))
    
    return 'response.wav'

# Run the pipeline
print("🎤 Listening...")
text = stt('test_audio.wav')
print(f"📝 Recognized: {text}")

print("🧠 Thinking...")
llm_response = llm(text)
print(f"💭 Response: {llm_response}")

print("🔊 Speaking...")
tts(llm_response)
print("✅ Done! Check response.wav")
```

---

## Health Checks

### Check Whisper Small
```bash
curl http://localhost:8080/v1/models
# or check if service is running
docker-compose ps whisper-small
```

### Check Piper TTS
```bash
curl http://localhost:9001/health
docker-compose ps piper-tts
```

### Check LMStudio
```bash
curl http://192.168.1.144:1234/v1/models
# or check locally if running on same machine
curl http://localhost:1234/v1/models
```

---

## Troubleshooting API Calls

### If you get "Model not found" in Whisper:
```bash
# List available models
docker exec whisper-small ls -la /models/

# The model file must be named correctly (e.g., ggml-small.en.bin)
```

### If Piper returns empty response:
```bash
# Check if voice model exists
docker exec piper-tts ls -la /models/

# Try with different voices
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{"text": "Test", "voice": "en_US-lessac-medium"}'
```

### If LMStudio connection fails:
```bash
# Check if LMStudio is running
curl http://localhost:1234/v1/models

# Check network connectivity
ping 192.168.1.144
telnet 192.168.1.144 1234
```
