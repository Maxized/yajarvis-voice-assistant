# Примеры API вызовов для голосового помощника

## 📋 Обзор сервисов

| Сервис | Порт | URL | Описание |
|--------|------|-----|----------|
| **Whisper Small** (STT) | 8080 | `http://localhost:8080` | Распознавание речи в текст |
| **Piper TTS** (TTS) | 9001 | `http://localhost:9001` | Синтез текста в речь |
| **LMStudio** (LLM) | 1234 | `http://YOUR_IP:1234` | Локальная нейросеть |

---

## 🔊 STT - Whisper Small (Распознавание речи)

### API Endpoint
```
POST http://localhost:8080/v1/audio/transcriptions
```

### Пример запроса (Python)
```python
import requests
import base64

# Загрузите аудиофайл
with open('test_audio.wav', 'rb') as f:
    audio_data = base64.b64encode(f.read()).decode()

response = requests.post(
    'http://localhost:8080/v1/audio/transcriptions',
    json={
        "model": "ggml-small.en.bin",
        "audio": audio_data,
        "language": "en"  # или "ru" для русского
    }
)

print(response.json())
# {'text': 'Привет джарвис, что такое искусственный интеллект?'}
```

### Пример запроса (cURL)
```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ggml-small.en.bin",
    "audio": "<base64_encoded_audio>",
    "language": "en"
  }'
```

### Параметры
| Параметр | Тип | Описание |
|----------|-----|----------|
| `model` | string | Имя модели (например, `ggml-small.en.bin`) |
| `audio` | base64 | Базовая кодировка аудиофайла |
| `language` | string | Язык: `en`, `ru`, `de`, и т.д. |

---

## 🧠 LLM - LMStudio (Нейросеть)

### API Endpoint
```
POST http://YOUR_IP:1234/v1/chat/completions
```

### Пример запроса (Python)
```python
import requests

response = requests.post(
    'http://192.168.1.144:1234/v1/chat/completions',
    json={
        "model": "llama3",  # или имя загруженной модели
        "messages": [
            {
                "role": "system", 
                "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."
            },
            {
                "role": "user", 
                "content": "Что такое искусственный интеллект?"
            }
        ],
        "temperature": 0.7,
        "max_tokens": 512
    }
)

print(response.json())
# {'choices': [{'message': {'content': 'Искусственный интеллект (ИИ)...'}}]}
```

### Пример запроса (cURL)
```bash
curl -X POST http://192.168.1.144:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник."},
      {"role": "user", "content": "Что такое Docker?"}
    ],
    "temperature": 0.7,
    "max_tokens": 512
  }'
```

### Параметры
| Параметр | Тип | Описание |
|----------|-----|----------|
| `model` | string | Имя модели в LMStudio |
| `messages` | array | Массив сообщений с ролями: system, user, assistant |
| `temperature` | number | Температура (0.0-1.0), 0.7 - хороший баланс |
| `max_tokens` | integer | Максимальное количество токенов в ответе |

---

## 🗣️ TTS - Piper (Синтез речи)

### API Endpoint
```
POST http://localhost:9001/tts
```

### Пример запроса (Python)
```python
import requests
import base64

response = requests.post(
    'http://localhost:9001/tts',
    json={
        "text": "Привет джарвис, я твой голосовой помощник.",
        "voice": "en_US-lessac-medium"  # или "ru_Ruslan-Ruslan" для русского
    }
)

# Получаем аудио в base64
audio_data = base64.b64decode(response.content)

with open('response.wav', 'wb') as f:
    f.write(audio_data)

print("Готово! Файл response.wav")
```

### Пример запроса (cURL)
```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Привет джарвис, я твой голосовой помощник.",
    "voice": "en_US-lessac-medium"
  }' | base64 -d > response.wav
```

### Параметры
| Параметр | Тип | Описание |
|----------|-----|----------|
| `text` | string | Текст для синтеза речи |
| `voice` | string | Имя голоса: `en_US-lessac-medium`, `ru_Ruslan-Ruslan` |

---

## 🔄 Полный пайплайн (STT → LLM → TTS)

### Python скрипт
```python
import requests
import base64

# 1. STT - распознать речь
def recognize_speech(audio_file):
    with open(audio_file, 'rb') as f:
        audio_data = base64.b64encode(f.read()).decode()
    
    response = requests.post(
        'http://localhost:8080/v1/audio/transcriptions',
        json={
            "model": "ggml-small.en.bin",
            "audio": audio_data,
            "language": "en"
        }
    )
    return response.json()['text']

# 2. LLM - получить ответ
def get_llm_response(user_text):
    response = requests.post(
        'http://192.168.1.144:1234/v1/chat/completions',
        json={
            "model": "llama3",
            "messages": [
                {
                    "role": "system", 
                    "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."
                },
                {"role": "user", "content": user_text}
            ]
        }
    )
    return response.json()['choices'][0]['message']['content']

# 3. TTS - синтезировать речь
def synthesize_speech(text):
    response = requests.post(
        'http://localhost:9001/tts',
        json={
            "text": text,
            "voice": "en_US-lessac-medium"
        }
    )
    
    audio_data = base64.b64decode(response.content)
    with open('response.wav', 'wb') as f:
        f.write(audio_data)

# --- Использование ---
print("🎤 Слушаю...")
user_text = recognize_speech('test_audio.wav')
print(f"📝 Распознано: {user_text}")

print("🧠 Думай...")
answer = get_llm_response(user_text)
print(f"💬 Ответ: {answer}")

print("🗣️ Говорю...")
synthesize_speech(answer)
print("✅ Готово! Файл response.wav")
```

---

## 🧪 Проверка сервисов

### Проверка Whisper Small
```bash
curl http://localhost:8080/v1/models
# Ожидается JSON с информацией о модели
```

### Проверка Piper TTS
```bash
curl http://localhost:9001/health
# Ожидается {"status": "ok"} или similar
```

### Проверка LMStudio
```bash
curl http://YOUR_IP:1234/v1/models
# Ожидается список загруженных моделей
```

---

## 📊 Производительность

| Операция | Время (CPU) | Время (GPU) |
|----------|-------------|-------------|
| STT (5 сек аудио) | 3-5 секунд | 1-2 секунды |
| TTS (100 слов) | 0.5-1 секунда | 0.3-0.5 секунды |
| LLM (512 токенов) | 5-10 секунд | 2-4 секунды |

---

## 🔧 Настройка

### Изменение языка STT
В запросе к Whisper укажите `language`:
```json
{
    "model": "ggml-small.en.bin",
    "audio": "...",
    "language": "ru"  // или "en", "de", "fr" и т.д.
}
```

### Изменение голоса TTS
В запросе к Piper укажите `voice`:
- Английский: `"en_US-lessac-medium"`
- Русский: `"ru_Ruslan-Ruslan"`

### Изменение IP LMStudio
Замените `192.168.1.144` на ваш IP адрес в запросах к LLM.
