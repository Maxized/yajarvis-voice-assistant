# 🧩 Интеграция плагина в YaJarvis

## 📋 Обзор

Этот документ содержит примеры кода для интеграции голосового помощника с YaJarvis.

## 🔌 Подключение к YaJarvis

### Шаг 1: Создание нового плагина

В папке плагинов YaJarvis создайте новую директорию:
```bash
mkdir -p plugins/voice-assistant
cd plugins/voice-assistant
```

### Шаг 2: Основной файл плагина (main.lua)

Создайте файл `main.lua` с следующим кодом:

```lua
-- YaJarvis Voice Assistant Plugin
-- Подключение к STT, LLM и TTS сервисам

local stt_url = "http://localhost:8080/v1/audio/transcriptions"
local tts_url = "http://localhost:9001/tts"
local llm_url = "http://YOUR_IP:1234/v1/chat/completions"  -- Замените IP на ваш

-- Глобальные переменные для кэширования ответов
local last_response = nil
local is_processing = false

-- Инициализация плагина
function onPluginInit()
    print("🎙️ Voice Assistant Plugin initialized")
    
    -- Подписка на голосовые команды
    ya Jarvis.onVoiceCommand = function(audioFile)
        processVoiceCommand(audioFile)
    end
    
    print("✅ Voice command listener registered")
end

-- Обработка голосовой команды
function processVoiceCommand(audioFile)
    if is_processing then
        print("⏳ Already processing...")
        return
    end
    
    is_processing = true
    print("🎤 Слушаю команду...")
    
    -- 1. Распознаем речь в текст
    local text = callSTT(audioFile, stt_url)
    
    if not text then
        print("❌ Не удалось распознать речь")
        is_processing = false
        return
    end
    
    print("📝 Распознано: " .. text)
    
    -- 2. Получаем ответ от LLM
    local response = callLLM(text, llm_url)
    
    if not response then
        print("❌ Не удалось получить ответ от LLM")
        is_processing = false
        return
    end
    
    print("💬 Ответ: " .. response)
    
    -- 3. Синтезируем речь
    callTTS(response, tts_url)
    
    is_processing = false
end

-- Вызов STT сервиса
function callSTT(audioFile, url)
    local success, result = pcall(function()
        -- Читаем аудиофайл и кодируем в base64
        local file = io.open(audioFile, "rb")
        if not file then
            print("❌ Не удалось открыть файл: " .. audioFile)
            return nil
        end
        
        local content = file:read("*all")
        file:close()
        
        -- Кодируем в base64
        local encoded = encodeBase64(content)
        
        -- Вызываем STT API
        local response = http.post(url, {
            model = "ggml-small.en.bin",
            audio = encoded,
            language = "en"  -- или "ru" для русского языка
        })
        
        if response and response.status == 200 then
            return json.decode(response.body).text
        else
            print("❌ Ошибка STT: " .. tostring(response))
            return nil
        end
    end)
    
    return success and result or nil
end

-- Вызов LLM сервиса
function callLLM(userText, url)
    local success, result = pcall(function()
        -- Формируем запрос к LLM
        local response = http.post(url, {
            model = "llama3",
            messages = {
                {
                    role = "system",
                    content = "Ты полезный голосовой помощник. Отвечай кратко и по делу."
                },
                {
                    role = "user",
                    content = userText
                }
            },
            temperature = 0.7,
            max_tokens = 512
        })
        
        if response and response.status == 200 then
            return json.decode(response.body).choices[1].message.content
        else
            print("❌ Ошибка LLM: " .. tostring(response))
            return nil
        end
    end)
    
    return success and result or nil
end

-- Вызов TTS сервиса
function callTTS(text, url)
    local success, result = pcall(function()
        -- Вызываем TTS API
        local response = http.post(url, {
            text = text,
            voice = "en_US-lessac-medium"  -- или "ru_Ruslan-Ruslan" для русского
        })
        
        if response and response.status == 200 then
            -- Сохраняем аудиофайл
            local audioData = base64.decode(response.body)
            
            local outputFile = "response.wav"
            local file = io.open(outputFile, "wb")
            if file then
                file:write(audioData)
                file:close()
                print("✅ Аудио сохранено в: " .. outputFile)
                
                -- Воспроизводим аудио (если YaJarvis поддерживает)
                ya Jarvis.playAudio(outputFile)
            end
        else
            print("❌ Ошибка TTS: " .. tostring(response))
        end
    end)
    
    return success and result or nil
end

-- Вспомогательная функция для кодирования в base64
function encodeBase64(data)
    local chunkSize = 1024 * 1024  -- 1MB chunks
    local position = 1
    local result = ""
    
    while position <= #data do
        local chunk = data:sub(position, math.min(position + chunkSize - 1, #data))
        result = result .. encodeBase64Chunk(chunk)
        position = position + chunkSize
    end
    
    return result
end

function encodeBase64Chunk(str)
    local result = ""
    for i = 1, #str, 3 do
        local b1 = string.byte(str, i) or 0
        local b2 = string.byte(str, i + 1) or 0
        local b3 = string.byte(str, i + 2) or 0
        
        result = result .. format("%02x%02x%02x", b1, b2, b3)
    end
    
    return base64.encode(result)
end

-- Функция для декодирования base64
function base64.decode(str)
    -- Реализация декодирования base64
    -- Можно использовать библиотеку или встроенные функции Lua
    return str  -- Placeholder
end

-- Форматирование числа в hex
function format(fmt, ...)
    local result = fmt
    for i, v in ipairs({...}) do
        result = string.gsub(result, "%%x", tostring(v), 1)
    end
    return result
end
```

### Шаг 3: Файл конфигурации (config.lua)

Создайте файл `config.lua` для хранения настроек:

```lua
-- YaJarvis Voice Assistant Configuration

return {
    -- STT настройки
    stt = {
        url = "http://localhost:8080/v1/audio/transcriptions",
        model = "ggml-small.en.bin",
        language = "en"  -- или "ru" для русского языка
    },
    
    -- TTS настройки
    tts = {
        url = "http://localhost:9001/tts",
        voice = "en_US-lessac-medium"  -- или "ru_Ruslan-Ruslan"
    },
    
    -- LLM настройки
    llm = {
        url = "http://YOUR_IP:1234/v1/chat/completions",  -- Замените IP на ваш
        model = "llama3",
        temperature = 0.7,
        max_tokens = 512
    },
    
    -- Общие настройки
    general = {
        output_audio_file = "response.wav",
        play_audio = true,
        log_level = "info"  -- debug, info, warning, error
    }
}
```

## 🧪 Тестирование плагина

### 1. Проверка подключения к сервисам

Добавьте тестовую функцию в `main.lua`:

```lua
-- Функция для проверки всех сервисов
function testServices()
    print("🔍 Проверяю STT...")
    local stt_check = http.get("http://localhost:8080/v1/models")
    if stt_check then
        print("✅ STT работает!")
    else
        print("❌ STT недоступен")
    end
    
    print("🔍 Проверяю TTS...")
    local tts_check = http.get("http://localhost:9001/health")
    if tts_check then
        print("✅ TTS работает!")
    else
        print("❌ TTS недоступен")
    end
    
    print("🔍 Проверяю LLM...")
    local llm_check = http.get(llm_url .. "/v1/models")
    if llm_check then
        print("✅ LLM работает!")
    else
        print("❌ LLM недоступен")
    end
end

-- Вызовите эту функцию для проверки
testServices()
```

### 2. Тестовая голосовая команда

Создайте тестовый аудиофайл и вызовите плагин:

```lua
-- Пример использования в YaJarvis
ya Jarvis.executePlugin("voice-assistant")
```

## 🎯 Расширение функционала

### Добавление команд-запретов

```lua
local forbidden_commands = {
    "включи музыку",
    "открой браузер",
    -- добавьте другие команды, которые не должны обрабатываться
}

function processVoiceCommand(audioFile)
    local text = callSTT(audioFile, stt_url)
    
    if not text then
        return
    end
    
    -- Проверка на запрещенные команды
    for _, forbidden in ipairs(forbidden_commands) do
        if string.find(text, forbidden, 1, true) then
            print("⛔ Запрещенная команда: " .. text)
            is_processing = false
            return
        end
    end
    
    -- Продолжаем обработку...
end
```

### Добавление контекста диалога

```lua
-- Сохранение истории диалога
local conversation_history = {
    {role = "system", content = "Ты полезный голосовой помощник."}
}

function callLLM(userText, url)
    -- Добавляем последнее сообщение в историю
    table.insert(conversation_history, {role = "user", content = userText})
    
    local response = http.post(url, {
        model = "llama3",
        messages = conversation_history,
        temperature = 0.7,
        max_tokens = 512
    })
    
    -- Добавляем ответ в историю
    if response and response.status == 200 then
        local answer = json.decode(response.body).choices[1].message.content
        table.insert(conversation_history, {role = "assistant", content = answer})
        
        -- Ограничиваем длину истории
        while #conversation_history > 20 do
            table.remove(conversation_history, 1)
        end
        
        return answer
    end
    
    return nil
end
```

### Добавление голосовых команд

```lua
local voice_commands = {
    ["привет"] = "Привет! Чем я могу помочь?",
    ["как дела"] = "Я просто программа, но у меня всё отлично!",
    ["время"] = os.date("%H:%M:%S"),
    ["дата"] = os.date("%d.%m.%Y")
}

function processVoiceCommand(audioFile)
    local text = callSTT(audioFile, stt_url)
    
    if not text then
        return
    end
    
    -- Проверка на простые команды
    for command, response in pairs(voice_commands) do
        if string.find(text:lower(), command, 1, true) then
            print("📝 Команда: " .. text)
            
            local llm_response = callLLM(response, llm_url)
            callTTS(llm_response or response, tts_url)
            return
        end
    end
    
    -- Если не найдена простая команда, используем LLM
    local response = callLLM(text, llm_url)
    callTTS(response, tts_url)
end
```

## 📊 Мониторинг и логирование

### Добавление логов в файл

```lua
-- Создание файла логов
local log_file = io.open("voice_assistant.log", "a")

function log(message, level)
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local log_message = string.format("[%s] [%s] %s\n", timestamp, level or "INFO", message)
    
    print(log_message:sub(1, 200))  -- Ограничиваем вывод в консоль
    
    if log_file then
        log_file:write(log_message)
        log_file:flush()
    end
end

-- Использование в коде
log("Плагин инициализирован", "INFO")
log("Ошибка STT", "ERROR")
```

## 🔧 Настройка под YaJarvis

### 1. Определение пути к аудиофайлам

В YaJarvis аудиофайлы обычно сохраняются в папке `audio/`. Убедитесь, что путь правильный:

```lua
local audio_dir = "audio/"
local current_file = audio_dir .. os.date("%Y%m%d_%H%M%S") .. ".wav"
```

### 2. Воспроизведение аудио

Если YaJarvis поддерживает воспроизведение аудио через API:

```lua
function callTTS(text, url)
    local response = http.post(url, {
        text = text,
        voice = "en_US-lessac-medium"
    })
    
    if response and response.status == 200 then
        -- Сохраняем аудиофайл
        local audioData = base64.decode(response.body)
        
        local outputFile = "response.wav"
        local file = io.open(outputFile, "wb")
        if file then
            file:write(audioData)
            file:close()
            
            -- Воспроизводим через YaJarvis API (если доступно)
            ya Jarvis.playAudio(outputFile)
            
            print("✅ Аудио воспроизведено!")
        end
    end
end
```

## 📚 Дополнительные ресурсы

- [Документация YaJarvis](https://github.com/newfpv/YaJarvis)
- [API документация Whisper.cpp](http://localhost:8080/)
- [Piper TTS API](http://localhost:9001/)
