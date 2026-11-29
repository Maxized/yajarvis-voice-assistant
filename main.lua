-- Voice Assistant Plugin for YaJarvis
-- STT: Whisper Small (localhost:8080)
-- TTS: Piper TTS (localhost:9001)
-- LLM: LMStudio (http://192.168.1.144:1234/v1)

local CONFIG = {
    -- Whisper Small API endpoint
    stt_url = "http://localhost:8080/v1/audio/transcriptions",
    
    -- Piper TTS API endpoint  
    tts_url = "http://localhost:9001/tts",
    
    -- LMStudio endpoint
    llm_url = "http://192.168.1.144:1234/v1/chat/completions",
    
    -- Default LLM model
    default_model = "llama3",
}

-- STT (Speech-to-Text) using Whisper Small
local function stt(audio_data)
    local response = jarvis.fetch(CONFIG.stt_url, {
        method = "POST",
        headers = {
            ["Content-Type"] = "application/json",
        },
        body = jarvis.json.encode({
            model = "whisper-small",
            audio = audio_data,  -- Base64 encoded audio
        }),
    })

    if not response.ok then
        error("STT Error: HTTP " .. tostring(response.status))
    end

    local data = jarvis.json.decode(response.body)
    return data.text or ""
end

-- TTS (Text-to-Speech) using Piper TTS
local function tts(text)
    local response = jarvis.fetch(CONFIG.tts_url, {
        method = "POST",
        headers = {
            ["Content-Type"] = "application/json",
        },
        body = jarvis.json.encode({
            text = text,
            voice = "en_US-lessac-medium",  -- Можно менять в настройках
            speed = 1.0,
        }),
    })

    if not response.ok then
        error("TTS Error: HTTP " .. tostring(response.status))
    end

    return response.body  -- Returns audio data (binary/base64)
end

-- LLM using LMStudio
local function llm(messages)
    local payload = {
        model = CONFIG.default_model,
        messages = messages,
        temperature = 0.7,
        max_tokens = 512,
    }

    local response = jarvis.fetch(CONFIG.llm_url, {
        method = "POST",
        headers = {
            ["Content-Type"] = "application/json",
        },
        body = jarvis.json.encode(payload),
    })

    if not response.ok then
        error("LLM Error: HTTP " .. tostring(response.status))
    end

    local data = jarvis.json.decode(response.body)
    
    if data.error then
        error("LLM API Error: " .. (data.error.message or data.error))
    end

    return data.choices and data.choices[1] and data.choices[1].message.content or ""
end

-- Main plugin handler
return {
    -- Initialize plugin
    init = function()
        jarvis.status("Голосовой ассистент готов")
    end,

    -- Process voice input (STT -> LLM -> TTS)
    process_voice = function(audio_data)
        local text = stt(audio_data)
        
        if text == "" then
            return "Не удалось распознать речь"
        end
        
        jarvis.say("Слушаю: " .. text)
        
        -- Send to LLM for response
        local llm_response = llm({
            { role = "system", content = "Ты полезный голосовой помощник. Отвечай кратко и по делу." },
            { role = "user", content = text }
        })
        
        -- Convert text to speech and play back
        tts(llm_response)
        
        return llm_response
    end,

    -- Simple command handler for testing
    command = function(text)
        if text:lower():find("привет") then
            jarvis.say("Привет! Чем могу помочь?")
            return "Привет!"
        elseif text:lower():find("как дела") then
            jarvis.say("Я работаю отлично!")
            return "Отлично!"
        end
        return nil
    end,

    -- Tool for voice processing
    tools = {
        {
            name = "process_voice",
            description = "Обработать голосовой ввод: распознавание речи, LLM и синтез речи",
            parameters = {
                type = "object",
                properties = {
                    audio = { type = "string" },  -- Base64 encoded audio data
                }
            },
            handler = function(args)
                return self:process_voice(args.audio)
            end,
        }
    },

    -- Direct voice processing (for plugin integration)
    stt = stt,
    tts = tts,
    llm = llm,
}
