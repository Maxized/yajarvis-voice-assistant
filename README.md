# YaJarvis Voice Assistant Plugin

Плагин для [YaJarvis](https://github.com/newfpv/YaJarvis) с интеграцией:
- **STT (Speech-to-Text)**: Whisper Small через Docker
- **TTS (Text-to-Speech)**: Piper TTS через Docker  
- **LLM**: Локальный LLM через LMStudio

## 📋 Требования

1. [YaJarvis](https://github.com/newfpv/YaJarvis) v0.10.5 или новее
2. Docker и Docker Compose
3. LMStudio с локальной моделью (рекомендуется: llama3, mistral или другая легковесная модель)

## 🚀 Быстрый старт

### 1. Развернуть контейнеры SST/TTS

```bash
# Клонируйте репозиторий
git clone https://github.com/Maxized/yajarvis-voice-assistant.git
cd yajarvis-voice-assistant

# Создайте папки для моделей
mkdir -p models/whisper
mkdir -p models/piper

# Загрузите модели (см. ниже)

# Запустите контейнеры
docker-compose up -d
```

### 2. Настроить LMStudio

1. Скачайте и запустите [LMStudio](https://lmstudio.ai/)
2. Установите легковесную модель (например, llama3-8b или mistral-7b)
3. Убедитесь, что сервер работает на порту `http://192.168.1.144:1234`

### 3. Добавить плагин в YaJarvis

```bash
# Скопируйте плагин в папку плагинов YaJarvis
cp -r yajarvis-voice-assistant plugins/voice-assistant
```

## 📦 Модели

### Whisper Small (STT)

Скачайте модель:
```bash
cd models/whisper
wget https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.en.bin
```

Или используйте любую другую модель от ggerganov/whisper.cpp.

### Piper TTS (TTS)

Скачайте модели:
```bash
cd models/piper
# English voice
wget https://huggingface.co/piper-community/piper-english-lessac-medium-onnx-gpu/resolve/main/en_US-lessac-medium.onnx
wget https://huggingface.co/piper-community/piper-english-lessac-medium-onnx-gpu/resolve/main/en_US-lessac-medium.model

# Русский голос (опционально)
wget https://huggingface.co/piper/russian-speech/resolve/main/ru_Ruslan-Ruslan.onnx
wget https://huggingface.co/piper/russian-speech/resolve/main/ru_Ruslan-Ruslan.model
```

## 🔧 Настройка

### Изменить порты в docker-compose.yml

```yaml
services:
  whisper-small:
    ports:
      - "8080:8080"  # Можно менять на другой порт
  
  piper-tts:
    ports:
      - "9001:9001"  # Можно менять на другой порт
```

### Настроить LLM в main.lua

Измените `llm_url` и `default_model`:
```lua
local CONFIG = {
    llm_url = "http://192.168.1.144:1234/v1/chat/completions",  -- Ваш URL LMStudio
    default_model = "llama3",  -- Название модели в LMStudio
}
```

## 🎤 Использование

После запуска плагин автоматически интегрируется с YaJarvis. Вы можете:

- Говорить команды для распознавания речи → LLM → синтез речи
- Использовать голосовой ввод через микрофон

### Примеры команд

- "Привет, как дела?"
- "Что такое искусственный интеллект?"
- "Напиши стихотворение"

## 🛠️ API

Плагин предоставляет следующие функции:

| Функция | Описание |
|---------|----------|
| `stt(audio_data)` | Распознавание речи (возвращает текст) |
| `tts(text)` | Синтез речи (возвращает аудио данные) |
| `llm(messages)` | Взаимодействие с LLM |
| `process_voice(audio_data)` | Полный цикл: STT → LLM → TTS |

## 📝 Логирование

Для отладки используйте:
```bash
docker-compose logs -f whisper-small
docker-compose logs -f piper-tts
```

## 🔍 Проверка работы

### Whisper Small
```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{"model": "ggml-small.en.bin", "audio": "<base64_audio_data>"}'
```

### Piper TTS
```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{"text": "Hello world!", "voice": "en_US-lessac-medium"}'
```

## 🐛 Troubleshooting

### Проблемы с подключением к LMStudio

Убедитесь, что:
1. LMStudio запущен и доступен по сети
2. Порт 1234 открыт
3. IP-адрес `192.168.1.144` корректный (можно проверить через `ipconfig`)

### Проблемы с моделями

Если контейнеры не запускаются:
```bash
docker-compose down -v  # Очистить volumes и перезапустить
docker-compose up -d
```

## 📄 Лицензия

MIT License

## 👤 Автор

Maxized
