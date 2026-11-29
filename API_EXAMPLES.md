# 🔌 API Примеры для YaJarvis Voice Assistant

## 📋 Обзор

Этот документ содержит подробные примеры вызовов всех сервисов через HTTP API.

---

## 🎤 STT (Speech-to-Text) - Whisper Small

### Базовый URL:
```
http://localhost:8080/v1/audio/transcriptions
```

### Метод:
`POST`

### Заголовки:
```json
{
  "Content-Type": "application/json"
}
```

### Пример запроса (curl):

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ggml-small.en.bin",
    "audio": "<base64_encoded_audio>",
    "language": "en",
    "response_format": "json"
  }'
```

### Параметры запроса:

| Параметр | Тип | Обязательный | Описание |
|----------|-----|--------------|----------|
| `model` | string | Да | Имя модели (например, `ggml-small.en.bin`) |
| `audio` | string | Да | Аудиофайл в формате base64 |
| `language` | string | Нет | Язык аудио (`en`, `ru`, `de`, `fr` и т.д.) |
| `response_format` | string | Нет | Формат ответа: `json`, `text`, `srt`, `verbose_json` |

### Пример запроса на русском языке:

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ggml-small.bin",
    "audio": "<base64_encoded_audio>",
    "language": "ru",
    "response_format": "json"
  }'
```

### Пример ответа (JSON):

```json
{
  "text": "Привет, как дела?",
  "language": "en",
  "duration": 2.5,
  "words": [
    {"word": "Hello", "start": 0.1, "end": 0.4},
    {"word": "how", "start": 0.5, "end": 0.7},
    {"word": "are", "start": 0.8, "end": 1.0},
    {"word": "you", "start": 1.1, "end": 1.3}
  ]
}
```

### Пример ответа (только текст):

```json
{
  "text": "Привет, как дела?"
}
```

---

## 🗣️ TTS (Text-to-Speech) - Piper TTS

### Базовый URL:
```
http://localhost:9001/tts
```

### Метод:
`POST`

### Заголовки:
```json
{
  "Content-Type": "application/json"
}
```

### Пример запроса (curl):

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Hello, how are you?",
    "voice": "en_US-lessac-medium",
    "speed": 1.0,
    "pitch": 1.0
  }'
```

### Параметры запроса:

| Параметр | Тип | Обязательный | Описание | Значения по умолчанию |
|----------|-----|--------------|----------|----------------------|
| `text` | string | Да | Текст для синтеза речи | - |
| `voice` | string | Нет | Имя голоса (см. ниже) | `en_US-lessac-medium` |
| `speed` | number | Нет | Скорость речи | `1.0` |
| `pitch` | number | Нет | Высота тона | `1.0` |

### Доступные голоса:

#### Английский:
- `en_US-lessac-medium` - Средний голос (рекомендуется)
- `en_US-lessac-small` - Маленький голос (быстрее)
- `en_US-lessac-large-v3` - Большой голос (качественнее, медленнее)

#### Русский:
- `ru_Ruslan-Ruslan` - Голус Руслан

### Пример запроса на английском:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Hello, how are you today?",
    "voice": "en_US-lessac-medium",
    "speed": 1.2,
    "pitch": 1.1
  }'
```

### Пример запроса на русском:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Привет, как дела сегодня?",
    "voice": "ru_Ruslan-Ruslan",
    "speed": 1.0,
    "pitch": 1.0
  }'
```

### Пример ответа (audio в base64):

```json
{
  "audio": "<base64_encoded_wav_file>"
}
```

---

## 🧠 LLM - LMStudio API

### Базовый URL:
```
http://YOUR_IP:1234/v1/chat/completions
```

**Важно:** Замените `YOUR_IP` на IP адрес вашего компьютера с LMStudio.

Если LMStudio запущен на том же компьютере, используйте `localhost`:
```
http://localhost:1234/v1/chat/completions
```

### Метод:
`POST`

### Заголовки:
```json
{
  "Content-Type": "application/json"
}
```

### Пример запроса (curl):

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."
      },
      {
        "role": "user",
        "content": "Что такое Docker?"
      }
    ],
    "temperature": 0.7,
    "max_tokens": 512,
    "top_p": 0.9,
    "repeat_penalty": 1.1
  }'
```

### Параметры запроса:

| Параметр | Тип | Обязательный | Описание | Значения по умолчанию |
|----------|-----|--------------|----------|----------------------|
| `model` | string | Да | Имя модели (например, `llama3-8b-instruct`) | - |
| `messages` | array | Да | Массив сообщений диалога | - |
| `temperature` | number | Нет | Температура генерации (0.0-1.0) | `0.7` |
| `max_tokens` | integer | Нет | Максимальное количество токенов в ответе | `512` |
| `top_p` | number | Нет | Вероятность выбора токена (0.0-1.0) | `0.9` |
| `repeat_penalty` | number | Нет | Штраф за повторение (1.0-2.0) | `1.1` |

### Структура messages:

```json
{
  "messages": [
    {
      "role": "system",
      "content": "Ты полезный голосовой помощник."
    },
    {
      "role": "user",
      "content": "Привет!"
    }
  ]
}
```

### Роли сообщений:

| Роль | Описание | Пример использования |
|------|----------|---------------------|
| `system` | Системные инструкции для модели | Определение поведения помощника |
| `user` | Сообщение от пользователя | Вопросы, команды |
| `assistant` | Ответ помощника | Предыдущие ответы модели |

### Пример диалога:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."
      },
      {
        "role": "user",
        "content": "Что такое Docker?"
      }
    ],
    "temperature": 0.7,
    "max_tokens": 512
  }'
```

### Пример ответа:

```json
{
  "id": "cmpl-abc123",
  "object": "text_completion",
  "created": 1698765432,
  "model": "llama3-8b-instruct",
  "choices": [
    {
      "index": 0,
      "text": "Docker — это платформа для разработки и развертывания приложений. Она позволяет упаковывать приложения вместе со всеми их зависимостями в контейнеры...",
      "logprobs": null,
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 15,
    "completion_tokens": 20,
    "total_tokens": 35
  }
}
```

---

## 🧪 Проверка работы сервисов

### 1. Проверка STT (Whisper):

```bash
# Получить список моделей
curl http://localhost:8080/v1/models

# Ожидаемый ответ:
{
  "model": "ggml-small.en.bin",
  "status": "ready"
}
```

### 2. Проверка TTS (Piper):

```bash
# Проверить статус сервера
curl http://localhost:9001/health

# Ожидаемый ответ:
{
  "status": "ok",
  "voices": ["en_US-lessac-medium", "ru_Ruslan-Ruslan"]
}
```

### 3. Проверка LLM (LMStudio):

```bash
# Получить список моделей
curl http://localhost:1234/v1/models

# Ожидаемый ответ:
{
  "object": "list",
  "data": [
    {
      "id": "llama3-8b-instruct",
      "object": "model"
    }
  ]
}
```

---

## 💡 Примеры использования в Lua (YaJarvis)

### Пример 1: Простой вызов STT

```lua
function callSTT(audioFile, url)
    local file = io.open(audioFile, "rb")
    if not file then
        return nil
    end
    
    local content = file:read("*all")
    file:close()
    
    -- Кодируем в base64 (нужна реализация)
    local encoded = encodeBase64(content)
    
    -- Вызываем API
    local response = http.post(url, {
        model = "ggml-small.en.bin",
        audio = encoded,
        language = "en"
    })
    
    if response and response.status == 200 then
        return json.decode(response.body).text
    end
    
    return nil
end

-- Использование:
local text = callSTT("audio.wav", "http://localhost:8080/v1/audio/transcriptions")
print("Распознано: " .. text)
```

### Пример 2: Простой вызов TTS

```lua
function callTTS(text, url)
    local response = http.post(url, {
        text = text,
        voice = "en_US-lessac-medium"
    })
    
    if response and response.status == 200 then
        -- Декодируем base64 и сохраняем файл
        local audioData = base64.decode(response.body)
        
        local outputFile = "response.wav"
        local file = io.open(outputFile, "wb")
        if file then
            file:write(audioData)
            file:close()
            
            -- Воспроизводим аудио
            ya Jarvis.playAudio(outputFile)
        end
    end
end

-- Использование:
callTTS("Hello, how are you?", "http://localhost:9001/tts")
```

### Пример 3: Полный цикл (STT -> LLM -> TTS)

```lua
function processVoiceCommand(audioFile)
    -- Шаг 1: Распознаем речь в текст
    local text = callSTT(audioFile, "http://localhost:8080/v1/audio/transcriptions")
    
    if not text then
        print("Ошибка STT")
        return
    end
    
    print("Распознано: " .. text)
    
    -- Шаг 2: Получаем ответ от LLM
    local response = callLLM(text, "http://localhost:1234/v1/chat/completions")
    
    if not response then
        print("Ошибка LLM")
        return
    end
    
    print("Ответ: " .. response)
    
    -- Шаг 3: Синтезируем речь
    callTTS(response, "http://localhost:9001/tts")
end

-- Функция вызова LLM
function callLLM(userText, url)
    local response = http.post(url, {
        model = "llama3-8b-instruct",
        messages = {
            {role = "system", content = "Ты полезный помощник."},
            {role = "user", content = userText}
        },
        temperature = 0.7,
        max_tokens = 512
    })
    
    if response and response.status == 200 then
        return json.decode(response.body).choices[1].message.content
    end
    
    return nil
end

-- Использование:
processVoiceCommand("audio.wav")
```

---

## 📊 Сравнение производительности

| Операция | Время (CPU) | Время (GPU) |
|----------|-------------|-------------|
| **STT** (5 сек аудио) | 3-5 секунд | 1-2 секунды |
| **TTS** (100 слов) | 0.5-1 секунда | 0.3-0.5 секунды |
| **LLM** (512 токенов) | 8-12 секунд | 2-4 секунды |

---

## 🐛 Troubleshooting

### STT не работает:
```bash
# Проверьте, что контейнер запущен
docker-compose ps

# Проверьте логи
docker-compose logs whisper-small

# Проверьте доступность порта
netstat -an | grep 8080
```

### TTS не работает:
```bash
# Проверьте статус сервера
curl http://localhost:9001/health

# Проверьте доступные голоса
curl http://localhost:9001/voices
```

### LLM не работает:
```bash
# Проверьте, что сервер запущен
netstat -an | grep 1234

# Проверьте список моделей
curl http://localhost:1234/v1/models
```

---

## 📚 Дополнительные ресурсы

- [Whisper.cpp API](https://github.com/ggerganov/whisper.cpp)
- [Piper TTS API](https://github.com/rhasspy/piper)
- [LMStudio API](https://lmstudio.ai/docs/api)
