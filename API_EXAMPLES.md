# 🔌 Примеры HTTP API

## 📋 Обзор

Этот документ содержит примеры использования HTTP API для всех трех сервисов: STT, TTS и LLM.

---

## 🎤 STT (Speech-to-Text) - Whisper Small

### Базовый эндпоинт:
```
POST http://localhost:8080/v1/audio/transcriptions
```

### Пример запроса (curl):

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: multipart/form-data" \
  -F "model=ggml-small.en.bin" \
  -F "audio=@audio.wav" \
  -F "language=en"
```

### Пример запроса (Python):

```python
import requests

url = "http://localhost:8080/v1/audio/transcriptions"

with open("audio.wav", "rb") as audio_file:
    files = {"audio": ("audio.wav", audio_file, "audio/wav")}
    data = {
        "model": "ggml-small.en.bin",
        "language": "en"  # или "ru" для русского языка
    }

response = requests.post(url, files=files, data=data)
result = response.json()

print(result["text"])
```

### Пример запроса (Lua):

```lua
local function callSTT(audioFile, url)
    print("🎤 [STT] Начинаю распознавание: " .. audioFile)
    
    local file = io.open(audioFile, "rb")
    if not file then
        ya Jarvis.logError("Не удалось открыть аудиофайл: " .. audioFile)
        return nil
    end
    
    -- Читаем файл в бинарном режиме
    local content = file:read("*all")
    file:close()
    
    -- Кодируем в base64 (нужна реализация encodeBase64)
    local encoded = encodeBase64(content)
    
    print("📦 [STT] Аудио закодировано, отправляем на сервер...")
    
    -- Вызываем API STT
    local response = http.post(url, {
        model = "ggml-small.en.bin",
        audio = encoded,
        language = "en"  -- или "ru" для русского языка
    })
    
    if response and response.status == 200 then
        print("✅ [STT] Успешно распознано!")
        return json.decode(response.body).text
    else
        ya Jarvis.logError("[STT] Ошибка: " .. tostring(response))
        return nil
    end
end

-- Использование
local text = callSTT("audio.wav", "http://localhost:8080/v1/audio/transcriptions")
print("Распознано: " .. text)
```

### Параметры STT API:

| Параметр | Тип | Обязательный | Описание |
|----------|-----|--------------|----------|
| `model` | string | Да | Имя модели (ggml-small.en.bin) |
| `audio` | file/base64 | Да | Аудиофайл или base64 кодировка |
| `language` | string | Нет | Язык аудио (en, ru, es и т.д.) |
| `prompt` | string | Нет | Подсказка для улучшения распознавания |

### Примеры запросов:

#### 1. Распознавание на английском:

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: multipart/form-data" \
  -F "model=ggml-small.en.bin" \
  -F "audio=@english.wav" \
  -F "language=en"

# Ответ:
{
  "text": "Hello, how are you today?",
  "language": "en",
  "duration": 3.5
}
```

#### 2. Распознавание на русском:

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: multipart/form-data" \
  -F "model=ggml-small.ru.bin" \
  -F "audio=@russian.wav" \
  -F "language=ru"

# Ответ:
{
  "text": "Привет, как дела сегодня?",
  "language": "ru",
  "duration": 3.2
}
```

#### 3. Распознавание с подсказкой:

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: multipart/form-data" \
  -F "model=ggml-small.en.bin" \
  -F "audio=@weather.wav" \
  -F "language=en" \
  -F "prompt=The weather is"

# Ответ:
{
  "text": "The weather is sunny today.",
  "language": "en",
  "duration": 2.8
}
```

---

## 🗣️ TTS (Text-to-Speech) - Piper TTS

### Базовый эндпоинт:
```
POST http://localhost:9001/tts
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

### Пример запроса (Python):

```python
import requests
import json

url = "http://localhost:9001/tts"

payload = {
    "text": "Hello, how are you?",
    "voice": "en_US-lessac-medium",  # или "ru_Ruslan-Ruslan" для русского
    "speed": 1.0,
    "pitch": 1.0
}

response = requests.post(url, json=payload)
audio_data = response.content

# Сохраняем аудиофайл
with open("output.wav", "wb") as f:
    f.write(audio_data)

print("Аудио сохранено!")
```

### Пример запроса (Lua):

```lua
local function callTTS(text, url)
    print("🗣️ [TTS] Синтезирую речь: " .. text)
    
    -- Вызываем API TTS
    local response = http.post(url, {
        text = text,
        voice = "en_US-lessac-medium"  -- или "ru_Ruslan-Ruslan" для русского
    })
    
    if response and response.status == 200 then
        print("✅ [TTS] Речь синтезирована!")
        
        -- Декодируем base64 и сохраняем файл
        local audioData = base64.decode(response.body)
        
        local outputFile = "response.wav"
        local file = io.open(outputFile, "wb")
        if file then
            file:write(audioData)
            file:close()
            
            -- Воспроизводим аудио через YaJarvis
            ya Jarvis.playAudio(outputFile)
            
            print("🔊 [TTS] Аудио воспроизводится...")
        end
        
        return true
    else
        ya Jarvis.logError("[TTS] Ошибка: " .. tostring(response))
        return false
    end
end

-- Использование
callTTS("Hello, how are you?", "http://localhost:9001/tts")
```

### Параметры TTS API:

| Параметр | Тип | Обязательный | Описание | Значение по умолчанию |
|----------|-----|--------------|----------|----------------------|
| `text` | string | Да | Текст для синтеза | - |
| `voice` | string | Нет | Имя голоса | en_US-lessac-medium |
| `speed` | number | Нет | Скорость речи (0.5-2.0) | 1.0 |
| `pitch` | number | Нет | Высота тона (0.5-2.0) | 1.0 |

### Примеры запросов:

#### 1. Синтез на английском:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Hello, how are you? I hope you are doing well today.",
    "voice": "en_US-lessac-medium",
    "speed": 1.0,
    "pitch": 1.0
  }'

# Ответ: base64 encoded WAV audio
```

#### 2. Синтез на русском:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Привет, как дела? Я надеюсь, у тебя всё хорошо.",
    "voice": "ru_Ruslan-Ruslan",
    "speed": 1.0,
    "pitch": 1.0
  }'

# Ответ: base64 encoded WAV audio
```

#### 3. Изменение скорости и тона:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "This is a fast speech example.",
    "voice": "en_US-lessac-medium",
    "speed": 1.5,
    "pitch": 1.2
  }'

# Ответ: более быстрая речь с повышенной тональностью
```

#### 4. Медленная и низкая тональность:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "This is a slow and deep voice example.",
    "voice": "en_US-lessac-medium",
    "speed": 0.7,
    "pitch": 0.8
  }'

# Ответ: более медленная речь с пониженной тональностью
```

---

## 🧠 LLM (Large Language Model) - Llama3 через LMStudio

### Базовый эндпоинт:
```
POST http://localhost:1234/v1/chat/completions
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
    "max_tokens": 512
  }'
```

### Пример запроса (Python):

```python
import requests
import json

url = "http://localhost:1234/v1/chat/completions"

payload = {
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
}

response = requests.post(url, json=payload)
result = response.json()

print(result["choices"][0]["message"]["content"])
```

### Пример запроса (Lua):

```lua
local function callLLM(userText, url)
    print("🧠 [LLM] Обрабатываю запрос: " .. userText)
    
    -- Проверка кэша
    local question_cache = {}
    local cached_response = question_cache[userText]
    if cached_response then
        print("📦 [LLM] Кэш использован для: " .. userText)
        return cached_response
    end
    
    -- Вызываем API LLM
    local response = http.post(url, {
        model = "llama3-8b-instruct",
        messages = {
            {role = "system", content = "Ты полезный голосовой помощник. Отвечай кратко и по делу."},
            {role = "user", content = userText}
        },
        temperature = 0.7,
        max_tokens = 512
    })
    
    if response and response.status == 200 then
        local answer = json.decode(response.body).choices[1].message.content
        
        -- Сохраняем в кэш (максимум 50 вопросов)
        question_cache[userText] = answer
        while #question_cache > 50 do
            for key, val in pairs(question_cache) do
                if key ~= userText then
                    question_cache[key] = nil
                    break
                end
            end
        end
        
        print("✅ [LLM] Ответ получен!")
        return answer
    else
        ya Jarvis.logError("[LLM] Ошибка: " .. tostring(response))
        return nil
    end
end

-- Использование
local answer = callLLM("Что такое Docker?", "http://localhost:1234/v1/chat/completions")
print("Ответ: " .. answer)
```

### Параметры LLM API:

| Параметр | Тип | Обязательный | Описание | Значение по умолчанию |
|----------|-----|--------------|----------|----------------------|
| `model` | string | Да | Имя модели (llama3-8b-instruct) | - |
| `messages` | array | Да | Массив сообщений с ролями | - |
| `temperature` | number | Нет | Температура генерации (0.0-1.0) | 1.0 |
| `max_tokens` | integer | Нет | Максимальная длина ответа | 4096 |
| `top_p` | number | Нет | Вероятность выбора токенов | 1.0 |
| `repeat_penalty` | number | Нет | Штраф за повторение слов | 1.0 |

### Примеры запросов:

#### 1. Приветствие:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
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
  }'

# Ответ:
{
  "choices": [
    {
      "message": {
        "content": "Привет! Чем я могу помочь?",
        "role": "assistant"
      }
    }
  ]
}
```

#### 2. Вопрос о погоде (LLM не знает реальную погоду):

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник."
      },
      {
        "role": "user",
        "content": "Какая сегодня погода в Москве?"
      }
    ]
  }'

# Ответ:
{
  "choices": [
    {
      "message": {
        "content": "Я не могу предоставить актуальную информацию о погоде, так как у меня нет доступа к интернету. Для получения информации о погоде рекомендую использовать специальные погодные приложения или сайты.",
        "role": "assistant"
      }
    }
  ]
}
```

#### 3. Решение задачи:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник. Помогай с задачами."
      },
      {
        "role": "user",
        "content": "Решите уравнение: 2x + 5 = 15"
      }
    ]
  }'

# Ответ:
{
  "choices": [
    {
      "message": {
        "content": "Для решения уравнения 2x + 5 = 15:\n\n1. Вычтем 5 из обеих частей уравнения:\n   2x = 15 - 5\n   2x = 10\n\n2. Разделим обе части на 2:\n   x = 10 / 2\n   x = 5\n\nОтвет: x = 5",
        "role": "assistant"
      }
    }
  ]
}
```

#### 4. Факты и информация:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник."
      },
      {
        "role": "user",
        "content": "Кто такой Илон Маск?"
      }
    ]
  }'

# Ответ:
{
  "choices": [
    {
      "message": {
        "content": "Илон Рив Муск — американский предприниматель, инженер и изобретатель. Он является основателем таких компаний, как SpaceX (космическая компания), Tesla Motors (производитель электромобилей) и The Boring Company. Также он был CEO и главным инженером компании PayPal.",
        "role": "assistant"
      }
    }
  ]
}
```

#### 5. Диалог с контекстом:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник. Веди диалог с пользователем."
      },
      {
        "role": "user",
        "content": "Как дела?"
      },
      {
        "role": "assistant",
        "content": "Я просто программа, но у меня всё отлично! Чем я могу помочь?"
      },
      {
        "role": "user",
        "content": "Расскажи мне что-нибудь интересное."
      }
    ]
  }'

# Ответ:
{
  "choices": [
    {
      "message": {
        "content": "Конечно! Вот интересный факт: известно, что осьминог имеет три сердца. Два из них перекачивают кровь в жабры, а третье — по остальному телу. Кроме того, кровь у осьминогов не красная, как у людей, а синяя или бесцветная.",
        "role": "assistant"
      }
    }
  ]
}
```

---

## 🔄 Полный цикл: STT → LLM → TTS

### Пример полного диалога (Python):

```python
import requests
import json

# Функция для распознавания речи
def stt(audio_file, url="http://localhost:8080/v1/audio/transcriptions"):
    with open(audio_file, "rb") as f:
        files = {"audio": ("audio.wav", f, "audio/wav")}
        data = {"model": "ggml-small.en.bin", "language": "en"}
        response = requests.post(url, files=files, data=data)
    return response.json()["text"]

# Функция для получения ответа от LLM
def llm(user_text, url="http://localhost:1234/v1/chat/completions"):
    payload = {
        "model": "llama3-8b-instruct",
        "messages": [
            {"role": "system", "content": "Ты полезный голосовой помощник."},
            {"role": "user", "content": user_text}
        ]
    }
    response = requests.post(url, json=payload)
    return response.json()["choices"][0]["message"]["content"]

# Функция для синтеза речи
def tts(text, url="http://localhost:9001/tts"):
    payload = {
        "text": text,
        "voice": "en_US-lessac-medium"
    }
    response = requests.post(url, json=payload)
    return response.content

# Полный цикл обработки
def process_voice_command(audio_file):
    print("🎤 Распознаю речь...")
    user_text = stt(audio_file)
    print(f"Распознано: {user_text}")
    
    print("🧠 Обрабатываю запрос...")
    response = llm(user_text)
    print(f"Ответ: {response}")
    
    print("🗣️ Синтезирую речь...")
    audio_data = tts(response)
    
    with open("output.wav", "wb") as f:
        f.write(audio_data)
    
    print("✅ Готово! Аудио сохранено в output.wav")

# Использование
process_voice_command("audio_input.wav")
```

### Пример полного цикла (Lua):

```lua
-- Функция для распознавания речи
local function stt(audioFile, url)
    local file = io.open(audioFile, "rb")
    if not file then return nil end
    
    local content = file:read("*all")
    file:close()
    
    local encoded = encodeBase64(content)
    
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

-- Функция для получения ответа от LLM
local function llm(userText, url)
    local response = http.post(url, {
        model = "llama3-8b-instruct",
        messages = {
            {role = "system", content = "Ты полезный голосовой помощник."},
            {role = "user", content = userText}
        }
    })
    
    if response and response.status == 200 then
        return json.decode(response.body).choices[1].message.content
    end
    
    return nil
end

-- Функция для синтеза речи
local function tts(text, url)
    local response = http.post(url, {
        text = text,
        voice = "en_US-lessac-medium"
    })
    
    if response and response.status == 200 then
        local audioData = base64.decode(response.body)
        
        local outputFile = "response.wav"
        local file = io.open(outputFile, "wb")
        if file then
            file:write(audioData)
            file:close()
            
            ya Jarvis.playAudio(outputFile)
        end
        
        return true
    end
    
    return false
end

-- Полный цикл обработки голосовой команды
function processVoiceCommand(audioFile)
    print("🎯 Обработка голосовой команды...")
    
    -- Шаг 1: Распознаем речь в текст
    local text = stt(audioFile, "http://localhost:8080/v1/audio/transcriptions")
    
    if not text then
        ya Jarvis.logError("Ошибка STT")
        return
    end
    
    print("Распознано: " .. text)
    
    -- Шаг 2: Получаем ответ от LLM
    local response = llm(text, "http://localhost:1234/v1/chat/completions")
    
    if not response then
        ya Jarvis.logError("Ошибка LLM")
        return
    end
    
    print("Ответ: " .. response)
    
    -- Шаг 3: Синтезируем речь
    tts(response, "http://localhost:9001/tts")
end

-- Использование
processVoiceCommand("audio_input.wav")
```

---

## 📊 Сравнение производительности

### Примеры задержек (приблизительные):

| Операция | Задержка | Описание |
|----------|----------|----------|
| **STT** | 1-3 сек | Распознавание речи Whisper Small |
| **LLM** | 2-5 сек | Генерация ответа Llama3-8B |
| **TTS** | 0.5-1 сек | Синтез речи Piper TTS |
| **Всего** | 3.5-9 сек | Полный цикл обработки |

### Оптимизация производительности:

1. **Используйте GPU**: Ускорит работу всех трех сервисов
2. **Уменьшите контекст LLM**: `max_tokens = 256` вместо `512`
3. **Кэшируйте ответы**: Для часто задаваемых вопросов
4. **Параллельные запросы**: Если есть несколько пользователей

---

**Удачи в использовании API!** 🎉
