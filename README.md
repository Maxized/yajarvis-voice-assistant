# 🎙️ YaJarvis Voice Assistant Plugin

Плагин для [YaJarvis](https://github.com/newfpv/YaJarvis) с поддержкой голосового управления через STT (распознавание речи), LLM (нейросеть) и TTS (синтез речи).

## 🌟 Особенности

- ✅ **STT (Speech-to-Text)**: Распознавание речи в текст с помощью Whisper Small
- ✅ **LLM (Large Language Model)**: Интеллектуальные ответы через локальную нейросеть LMStudio
- ✅ **TTS (Text-to-Speech)**: Синтез речи с натуральными голосами на русском и английском языках
- 🐳 **Docker**: Полная поддержка Docker для простого развертывания
- 🔌 **Plug & Play**: Простое подключение к YaJarvis через Lua API

## 📁 Структура проекта

```
yajarvis-voice-assistant/
├── docker-compose.yml          # Конфигурация Docker сервисов
├── .gitignore                  # Игнорирование больших файлов
├── README.md                   # Этот файл
├── API_EXAMPLES.md             # Примеры API вызовов
├── LMSTUDIO_SETUP.md           # Инструкция по настройке LLM
└── models/                     # Директория для моделей
    ├── stt/                    # Whisper Small (распознавание речи)
    │   └── .gitkeep
    ├── tts/                    # Piper TTS (синтез речи)
    │   └── .gitkeep
    └── README.md               # Инструкция по загрузке моделей
```

## 🚀 Быстрый старт

### 1. Клонирование репозитория

```bash
git clone https://github.com/Maxized/yajarvis-voice-assistant.git
cd yajarvis-voice-assistant
```

### 2. Загрузка моделей

Скачайте модели в соответствующие директории:

**STT (Whisper Small):**
```bash
cd models/stt
wget https://huggingface.co/ggml-community/ggml-whisper-small/resolve/main/ggml-small.en.bin
```

**TTS (Piper TTS):**
```bash
cd ../tts
# Английский голос
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.model

# Русский голос (опционально)
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.model
```

### 3. Запуск Docker контейнеров

```bash
docker-compose up -d
```

Проверьте статус:
```bash
docker-compose ps
```

### 4. Настройка LMStudio (LLM)

1. Скачайте и установите [LMStudio](https://lmstudio.ai/)
2. Загрузите модель Llama3 в LMStudio
3. Запустите сервер на порту **1234**
4. Укажите IP адрес LMStudio в плагине YaJarvis

### 5. Подключение к YaJarvis

Добавьте следующий код в ваш плагин YaJarvis:

```lua
-- Подключение к STT (порт 8080)
local stt_url = "http://localhost:8080/v1/audio/transcriptions"

-- Подключение к TTS (порт 9001)
local tts_url = "http://localhost:9001/tts"

-- Подключение к LLM (замените IP на ваш)
local llm_url = "http://192.168.1.144:1234/v1/chat/completions"

function onVoiceCommand(audioFile)
    -- 1. Распознаем речь в текст
    local text = callSTT(audioFile, stt_url)
    
    if text then
        print("Распознано: " .. text)
        
        -- 2. Получаем ответ от LLM
        local response = callLLM(text, llm_url)
        
        if response then
            print("Ответ: " .. response)
            
            -- 3. Синтезируем речь
            callTTS(response, tts_url)
        end
    end
end
```

## 📚 Документация

- **[API_EXAMPLES.md](./API_EXAMPLES.md)** - Подробные примеры API вызовов для всех сервисов
- **[LMSTUDIO_SETUP.md](./LMSTUDIO_SETUP.md)** - Инструкция по настройке LLM (LMStudio)
- **[models/README.md](./models/README.md)** - Инструкция по загрузке моделей

## 🛠️ Технологии

| Компонент | Технология | Порт | Описание |
|-----------|------------|------|----------|
| **STT** | Whisper Small | 8080 | Распознавание речи в текст |
| **LLM** | LMStudio + Llama3 | 1234 | Локальная нейросеть |
| **TTS** | Piper TTS | 9001 | Синтез текста в речь |

## 📊 Производительность

| Операция | Время (CPU) | Время (GPU) |
|----------|-------------|-------------|
| STT (5 сек аудио) | 3-5 секунд | 1-2 секунды |
| TTS (100 слов) | 0.5-1 секунда | 0.3-0.5 секунды |
| LLM (512 токенов) | 5-10 секунд | 2-4 секунды |

## 🐳 Docker Compose

### Запуск всех сервисов:
```bash
docker-compose up -d
```

### Остановка сервисов:
```bash
docker-compose down
```

### Просмотр логов:
```bash
docker-compose logs -f whisper-small
docker-compose logs -f piper-tts
```

## 🧪 Проверка работы

### STT (Whisper):
```bash
curl http://localhost:8080/v1/models
```

### TTS (Piper):
```bash
curl http://localhost:9001/health
```

### LLM (LMStudio):
```bash
curl http://YOUR_IP:1234/v1/models
```

## ⚙️ Настройка

### Изменение языка STT
В запросе к Whisper укажите `language`:
```json
{
    "model": "ggml-small.en.bin",
    "audio": "<base64_encoded_audio>",
    "language": "ru"  // или "en", "de", "fr" и т.д.
}
```

### Изменение голоса TTS
В запросе к Piper укажите `voice`:
- Английский: `"en_US-lessac-medium"`
- Русский: `"ru_Ruslan-Ruslan"`

## 🤝 Вклад в проект

Пожалуйста, создайте issue или pull request для внесения улучшений!

## 📄 Лицензия

Этот проект открыт под лицензией MIT. См. файл [LICENSE](./LICENSE) для подробностей.

## 🙏 Благодарности

- [YaJarvis](https://github.com/newfpv/YaJarvis) - Основа голосового помощника
- [Whisper](https://github.com/openai/whisper) - Модель распознавания речи
- [Piper TTS](https://github.com/rhasspy/piper) - Быстрый синтез речи
- [LMStudio](https://lmstudio.ai/) - Графический интерфейс для LLM

## 📞 Контакты

При возникновении вопросов или проблем, создайте issue в репозитории.

---

**Happy Coding! 🚀**
