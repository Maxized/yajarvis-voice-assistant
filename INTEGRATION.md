# 🔌 Интеграция плагина в YaJarvis

## 📋 Обзор

Этот документ содержит подробную инструкцию по интеграции голосового помощника в YaJarvis.

## 🎯 Архитектура интеграции

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   YaJarvis      │────▶│  Voice Assistant │◀────│  Docker Services│
│   (main.lua)    │     │   Plugin         │     │                 │
└─────────────────┘     └──────────────────┘     └─────────────────┘
                              ↓
                    ┌──────────────────┐
                    │ HTTP API Calls   │
                    └──────────────────┘
```

## 📦 Установка плагина

### Шаг 1: Подготовка папки плагинов

Перейдите в папку YaJarvis и создайте папку для плагинов (если не существует):

```bash
cd /path/to/YaJarvis
mkdir -p plugins/voice-assistant
```

### Шаг 2: Создание файла плагина

Создайте файл `main.lua` в папке плагина:

**Файл**: `plugins/voice-assistant/main.lua`

```lua
-- YaJarvis Voice Assistant Plugin
-- Версия: 1.0
-- Автор: Maxized

local plugin_name = "Voice Assistant"
local plugin_version = "1.0"
local stt_url = "http://localhost:8080/v1/audio/transcriptions"
local tts_url = "http://localhost:9001/tts"
local llm_url = "http://localhost:1234/v1/chat/completions"

-- Кэш для часто задаваемых вопросов (оптимизация)
local question_cache = {}
local cache_max_size = 50

-- ============================================
-- ФУНКЦИИ API
-- ============================================

-- Вызов STT (распознавание речи)
function callSTT(audioFile, url)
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

-- Вызов TTS (синтез речи)
function callTTS(text, url)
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

-- Вызов LLM (интеллектуальная обработка)
function callLLM(userText, url)
    print("🧠 [LLM] Обрабатываю запрос: " .. userText)
    
    -- Проверка кэша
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
        while #question_cache > cache_max_size do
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

-- Полный цикл обработки голосовой команды
function processVoiceCommand(audioFile)
    print("🎯 [VOICE ASSISTANT] Обработка голосовой команды...")
    
    -- Шаг 1: Распознаем речь в текст
    local text = callSTT(audioFile, stt_url)
    
    if not text then
        ya Jarvis.logError("[VOICE ASSISTANT] Ошибка STT")
        return
    end
    
    print("📝 [VOICE ASSISTANT] Распознано: " .. text)
    
    -- Шаг 2: Получаем ответ от LLM
    local response = callLLM(text, llm_url)
    
    if not response then
        ya Jarvis.logError("[VOICE ASSISTANT] Ошибка LLM")
        return
    end
    
    print("💬 [VOICE ASSISTANT] Ответ: " .. response)
    
    -- Шаг 3: Синтезируем речь
    callTTS(response, tts_url)
end

-- ============================================
-- ИНТЕГРАЦИЯ С YAJARVIS
-- ============================================

-- Обработка нажатия кнопки (если есть)
function onButtonPressed(buttonId)
    if buttonId == 1 then  -- Кнопка микрофона
        print("🎤 [VOICE ASSISTANT] Микрофон активирован!")
        
        -- Запись аудио (нужна реализация ya Jarvis.recordAudio)
        local audioFile = ya Jarvis.recordAudio(5000, "audio.wav")
        
        if audioFile then
            processVoiceCommand(audioFile)
        else
            ya Jarvis.logError("[VOICE ASSISTANT] Не удалось записать аудио")
        end
    end
end

-- Обработка голосовых команд (если YaJarvis поддерживает)
function onVoiceCommandReceived(text)
    print("🎯 [VOICE ASSISTANT] Получена команда: " .. text)
    
    -- Можно сразу обработать через LLM и TTS
    local response = callLLM(text, llm_url)
    
    if response then
        callTTS(response, tts_url)
    end
end

-- ============================================
-- ЗАПУСК ПРИ НАСТРОЙКЕ
-- ============================================

function onPluginSetup()
    print("🚀 [VOICE ASSISTANT] Плагин загружен!")
    
    -- Проверка доступности сервисов
    checkServicesAvailability()
end

function checkServicesAvailability()
    print("🔍 [VOICE ASSISTANT] Проверяю доступность сервисов...")
    
    local services = {
        stt = stt_url,
        tts = tts_url,
        llm = llm_url
    }
    
    for name, url in pairs(services) do
        print("🔍 [VOICE ASSISTANT] Проверяю " .. name .. ": " .. url)
        
        local response = http.get(url)
        
        if response and response.status == 200 then
            print("✅ [VOICE ASSISTANT] Сервис " .. name .. " доступен!")
        else
            ya Jarvis.logError("[VOICE ASSISTANT] Сервис " .. name .. " недоступен: " .. tostring(response))
        end
    end
    
    print("🔍 [VOICE ASSISTANT] Проверка завершена!")
end

-- Инициализация плагина
ya Jarvis.registerPlugin(plugin_name, plugin_version)
```

### Шаг 3: Активация плагина

1. Откройте YaJarvis
2. Перейдите в **Настройки** → **Плагины**
3. Найдите плагин `Voice Assistant`
4. Включите его (галочка)
5. Нажмите **Применить** и **OK**

## 🔧 Настройка параметров

### Конфигурация через YaJarvis UI:

1. Откройте YaJarvis
2. Перейдите в **Настройки** → **Плагины** → **Voice Assistant**
3. Настройте параметры:

| Параметр | Значение по умолчанию | Описание |
|----------|----------------------|----------|
| `stt_url` | `http://localhost:8080/v1/audio/transcriptions` | URL сервиса STT |
| `tts_url` | `http://localhost:9001/tts` | URL сервиса TTS |
| `llm_url` | `http://localhost:1234/v1/chat/completions` | URL сервиса LLM |
| `stt_model` | `ggml-small.en.bin` | Модель STT |
| `tts_voice` | `en_US-lessac-medium` | Голос TTS |
| `llm_model` | `llama3-8b-instruct` | Модель LLM |

### Пример конфигурации для русского языка:

```lua
local stt_url = "http://localhost:8080/v1/audio/transcriptions"
local tts_url = "http://localhost:9001/tts"
local llm_url = "http://localhost:1234/v1/chat/completions"

-- Русский язык
local stt_language = "ru"
local tts_voice = "ru_Ruslan-Ruslan"
```

## 📊 Мониторинг и логирование

### Просмотр логов в YaJarvis:

1. Откройте YaJarvis
2. Перейдите в **Настройки** → **Логи**
3. Найдите плагин `Voice Assistant`
4. Просматривайте логи в реальном времени

### Пример вывода логов:

```
🚀 [VOICE ASSISTANT] Плагин загружен!
🔍 [VOICE ASSISTANT] Проверяю доступность сервисов...
🔍 [VOICE ASSISTANT] Проверяю stt: http://localhost:8080/v1/audio/transcriptions
✅ [VOICE ASSISTANT] Сервис stt доступен!
🔍 [VOICE ASSISTANT] Проверяю tts: http://localhost:9001/tts
✅ [VOICE ASSISTANT] Сервис tts доступен!
🔍 [VOICE ASSISTANT] Проверяю llm: http://localhost:1234/v1/chat/completions
✅ [VOICE ASSISTANT] Сервис llm доступен!
🔍 [VOICE ASSISTANT] Проверка завершена!

🎤 [STT] Начинаю распознавание: audio.wav
📦 [STT] Аудио закодировано, отправляем на сервер...
✅ [STT] Успешно распознано!
📝 [VOICE ASSISTANT] Распознано: Привет, как дела?

🧠 [LLM] Обрабатываю запрос: Привет, как дела?
✅ [LLM] Ответ получен!
💬 [VOICE ASSISTANT] Ответ: Я просто программа, но у меня всё отлично! Чем я могу помочь?

🗣️ [TTS] Синтезирую речь: Я просто программа...
✅ [TTS] Речь синтезирована!
🔊 [TTS] Аудио воспроизводится...
```

## 🐛 Troubleshooting

### Плагин не загружается:

**Ошибка**: `Не удалось открыть аудиофайл`

**Решение**:
1. Проверьте, что функция `ya Jarvis.recordAudio()` существует в вашей версии YaJarvis
2. Если нет, используйте альтернативный метод записи

### STT не работает:

**Ошибка**: `Сервис stt недоступен`

**Решение**:
```bash
# Проверьте статус контейнера
docker-compose ps whisper-small

# Посмотрите логи
docker-compose logs whisper-small

# Перезапустите сервис
docker-compose restart whisper-small
```

### TTS не работает:

**Ошибка**: `Сервис tts недоступен`

**Решение**:
```bash
# Проверьте доступность порта
netstat -an | grep 9001

# Проверьте модели в контейнере
docker exec ya-jarvis-tts ls /models
```

### LLM не работает:

**Ошибка**: `Сервис llm недоступен`

**Решение**:
1. Убедитесь, что LMStudio запущен
2. Проверьте порт 1234
3. Перезапустите сервер LMStudio

## 📚 Дополнительные функции

### Добавление кастомных команд:

```lua
function onVoiceCommandReceived(text)
    -- Проверяем на конкретные команды
    if text:match("привет") or text:match("здравствуй") then
        local response = "Привет! Чем я могу помочь?"
        callTTS(response, tts_url)
        return
    end
    
    if text:match("пока") or text:match("до свидания") then
        local response = "До свидания! Хорошего дня!"
        callTTS(response, tts_url)
        return
    end
    
    -- Для остальных команд используем LLM
    local response = callLLM(text, llm_url)
    
    if response then
        callTTS(response, tts_url)
    end
end
```

### Добавление кэширования ответов:

```lua
-- Кэш для часто задаваемых вопросов
local question_cache = {}
local cache_max_size = 50

function callLLM(userText, url)
    -- Проверка кэша
    local cached_response = question_cache[userText]
    if cached_response then
        print("📦 [LLM] Кэш использован для: " .. userText)
        return cached_response
    end
    
    -- Получение ответа от LLM
    local response = http.post(url, {
        model = "llama3-8b-instruct",
        messages = {
            {role = "system", content = "Ты полезный голосовой помощник."},
            {role = "user", content = userText}
        }
    })
    
    if response and response.status == 200 then
        local answer = json.decode(response.body).choices[1].message.content
        
        -- Сохранение в кэш
        question_cache[userText] = answer
        while #question_cache > cache_max_size do
            for key, val in pairs(question_cache) do
                if key ~= userText then
                    question_cache[key] = nil
                    break
                end
            end
        end
        
        return answer
    end
    
    return nil
end
```

## 🎯 Поддерживаемые команды (примеры)

### Приветствие:
- "Привет"
- "Здравствуй"
- "Как дела?"

### Вопросы:
- "Что такое Docker?"
- "Кто такой Илон Маск?"
- "Какая сегодня погода в Москве?"

### Задачи:
- "Напомни мне позвонить маме"
- "Составь список покупок"
- "Помоги решить задачу по математике"

## 📄 Лицензия

Этот плагин использует компоненты с открытым исходным кодом. См. [README.md](../README.md) для деталей.

---

**Удачи в интеграции!** 🎉
