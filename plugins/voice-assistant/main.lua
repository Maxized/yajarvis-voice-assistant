-- Voice Assistant Plugin for YaJarvis
-- Integrates with Whisper (STT), Piper (TTS) and LMStudio (LLM)
-- Requires Docker containers running

local config = {
    -- STT settings
    stt_url = "http://localhost:8080/v1/audio/transcriptions",
    
    -- TTS settings  
    tts_url = "http://localhost:9001/tts",
    
    -- LLM settings (change to your LMStudio IP)
    llm_url = "http://192.168.1.144:1234/v1/chat/completions",
    llm_model = "llama3",
    
    -- Voices for TTS
    voices = {
        english = "en_US-lessac-medium",
        russian = "ru_Ruslan-Ruslan"
    },
    
    -- Default voice (english or russian)
    default_voice = "english"
}

-- Initialize conversation history
local conversation_history = {}

-- Round number
local function round(n) return math.floor(n + 0.5) end

-- Get current timestamp
local function get_timestamp() return os.date("%Y-%m-%d %H:%M:%S") end

-- Fetch JSON from URL
local function fetch_json(url, data)
    local response = jarvis.fetch({url = url, method = "POST", headers = {"Content-Type": "application/json"}, body = json.encode(data)})
    if not response.ok then
        error("Сервис ответил: "..response.status.." - "..response.body)
    end
    return json.decode(response.body)
end

-- STT: Convert speech to text using Whisper
local function stt(audio_base64)
    local result = fetch_json(config.stt_url, {model = "ggml-small.en.bin", audio = audio_base64})
    return result.text or ""
end

-- TTS: Convert text to speech using Piper
local function tts(text, voice_name)
    if not voice_name then voice_name = config.default_voice end
    
    local data = {text = text}
    if voice_name == "russian" then
        data.voice = config.voices.russian
    else
        data.voice = config.voices.english
    end
    
    local response = fetch_json(config.tts_url, data)
    
    -- Save as WAV file
    local wav_data = base64.decode(response)
    jarvis.files.save("response.wav", wav_data)
    
    return "response.wav"
end

-- LLM: Get response from AI using LMStudio
local function llm(messages)
    local result = fetch_json(config.llm_url, {
        model = config.llm_model,
        messages = messages,
        temperature = 0.7,
        max_tokens = 512
    })
    
    if result.choices and #result.choices > 0 then
        return result.choices[1].message.content
    end
    
    return "Извините, я не понял ваш запрос."
end

-- Add message to conversation history
local function add_to_history(role, content)
    table.insert(conversation_history, {role = role, content = content})
    
    -- Keep only last 10 messages
    if #conversation_history > 10 then
        table.remove(conversation_history, 1)
    end
end

-- Process voice command (STT → LLM → TTS pipeline)
local function process_voice_command(audio_file)
    print("🎤 Обработка голосовой команды...")
    
    -- Step 1: STT - Recognize speech
    local audio_data = jarvis.files.read(audio_file)
    local text = stt(base64.encode(audio_data))
    
    if text == "" then
        return "Не удалось распознать речь. Проверьте, запущен ли контейнер Whisper."
    end
    
    print("📝 Распознано: "..text)
    
    -- Step 2: LLM - Get response from AI
    add_to_history("user", text)
    
    local messages = {
        {"role": "system", content = "Ты полезный голосовой помощник. Отвечай кратко и по делу. Если вопрос неясен, уточни его."},
        unpack(conversation_history)
    }
    
    local response_text = llm(messages)
    
    if response_text == "" then
        return "Не удалось получить ответ от нейросети. Проверьте подключение к LMStudio."
    end
    
    print("💭 Ответ: "..response_text)
    
    -- Step 3: TTS - Convert to speech
    tts(response_text, config.default_voice)
    
    add_to_history("assistant", response_text)
    
    return "Готово! Файл ответа сохранён как response.wav"
end

-- Process text command (LLM → TTS only)
local function process_text_command(text)
    print("📝 Обработка текстовой команды: "..text)
    
    -- Add to history
    add_to_history("user", text)
    
    local messages = {
        {"role": "system", content = "Ты полезный голосовой помощник. Отвечай кратко и по делу."},
        unpack(conversation_history)
    }
    
    local response_text = llm(messages)
    
    if response_text == "" then
        return "Не удалось получить ответ от нейросети."
    end
    
    print("💭 Ответ: "..response_text)
    
    -- Convert to speech
    tts(response_text, config.default_voice)
    
    add_to_history("assistant", response_text)
    
    return "Готово! Файл ответа сохранён как response.wav"
}

-- Command handlers
local commands = {}

-- Wake word detection
for _, wake_word in ipairs({"привет джарвис", "джарвис", "привет ассистент", "ассистент"}) do
    commands[wake_word] = true
end

-- General questions
for _, prefix in ipairs({""}) do
    for _, word in ipairs({"что такое", "как работает", "расскажи про", "объясни что такое"}) do
        for _, suffix in ipairs({""}) do
            commands[prefix..word..suffix] = true
        end
    end
end

-- Time and date
for _, word in ipairs({"время", "часы", "сколько времени", "какое время сейчас"}) do
    commands[word] = true
end

-- System status check
commands["статус системы"] = true
commands["проверь сервисы"] = true

local function get_system_status()
    local status = {}
    
    -- Check STT (Whisper)
    local stt_check = jarvis.fetch("http://localhost:8080/v1/models")
    if stt_check.ok then
        table.insert(status, "✅ Whisper (STT): работает")
    else
        table.insert(status, "❌ Whisper (STT): недоступен")
    end
    
    -- Check TTS (Piper)
    local tts_check = jarvis.fetch("http://localhost:9001/health")
    if tts_check.ok then
        table.insert(status, "✅ Piper (TTS): работает")
    else
        table.insert(status, "❌ Piper (TTS): недоступен")
    end
    
    -- Check LLM (LMStudio)
    local llm_check = jarvis.fetch("http://192.168.1.144:1234/v1/models")
    if llm_check.ok then
        table.insert(status, "✅ LMStudio (LLM): работает")
    else
        table.insert(status, "❌ LMStudio (LLM): недоступен")
    end
    
    return table.concat(status, "\n")
end

local function status()
    jarvis.status("Голосовой помощник: "..(config.default_voice == "russian" and "русский голос" or "английский голос"))
end

local function configure(settings)
    if settings then
        config.default_voice = settings.voice or config.default_voice
        print("Голосовой помощник настроен на: "..config.default_voice)
    end
    status()
end

-- Main command handler
return {
    init = status,
    configure = configure,
    
    -- Tool for programmatic access
    tools = {
        {
            name = "voice_assistant",
            description = "Обработать голосовую команду или текстовый запрос через LLM. Требует запущенные контейнеры Whisper и Piper.",
            parameters = {
                type = "object",
                properties = {
                    audio_file = {type = "string", description = "Путь к аудиофайлу (для STT)"},
                    text = {type = "string", description = "Текстовый запрос (без STT)"}
                }
            },
            handler = function(params)
                if params.audio_file then
                    return process_voice_command(params.audio_file)
                elseif params.text then
                    return process_text_command(params.text)
                else
                    return "Укажите либо audio_file, либо text"
                end
            end
        }
    },
    
    -- Command handler for voice/text commands
    command = function(text)
        -- Check if it's a wake word
        if commands[text] then
            print("🔊 Активация голосового помощника!")
            
            -- For wake words, ask user to speak or send text
            return "Говорите вашу команду или отправьте текст!"
        end
        
        -- Check for system status command
        if text:find("статус", 1, true) or text:find("проверь", 1, true) then
            return get_system_status()
        end
        
        -- Otherwise process as voice/text command
        return process_text_command(text)
    end
}
