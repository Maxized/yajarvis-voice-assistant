# 🎙️ YaJarvis Voice Assistant Plugin

Голосовой помощник для [YaJarvis](https://github.com/newfpv/YaJarvis) с интеграцией STT (распознавание речи), LLM (интеллектуальный ответ) и TTS (синтез речи).

## 📋 Обзор

Этот плагин позволяет YaJarvis понимать голосовые команды, обрабатывать их через локальную нейросеть и отвечать голосом.

### Архитектура:

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   STT       │────▶│    LLM       │◀────│    TTS      │
│  (Whisper)  │     │  (Llama3)    │     │  (Piper)    │
└─────────────┘     └──────────────┘     └─────────────┘
     ↓                    ↓                     ↓
Распознает   →   Обрабатывает   →   Синтезирует
речь в текст      запросы        речь из текста
```

## 🎯 Возможности

- ✅ **STT (Speech-to-Text)**: Распознавание речи с помощью Whisper Small
- ✅ **LLM**: Интеллектуальная обработка запросов через Llama3 8B
- ✅ **TTS (Text-to-Speech)**: Синтез речи с помощью Piper TTS
- ✅ **Локальное развертывание**: Все сервисы работают локально в Docker
- ✅ **Поддержка русского языка**: Полная поддержка RU для STT и TTS

## 📦 Что включено

| Компонент | Технология | Порт | Описание |
|-----------|------------|------|----------|
| **STT** | Whisper Small (GGUF) | 8080 | Распознавание речи |
| **LLM** | Llama3-8B-Instruct | 1234 | Интеллектуальная обработка |
| **TTS** | Piper TTS | 9001 | Синтез речи |

## 🚀 Быстрый старт

### Шаг 1: Клонирование репозитория

```bash
git clone https://github.com/Maxized/yajarvis-voice-assistant.git
cd yajarvis-voice-assistant
```

### Шаг 2: Подготовка моделей

Скачайте модели в соответствующие папки:

#### Для STT (Whisper Small):

```bash
mkdir -p models/stt
# Скачать модель Whisper Small GGUF
wget https://huggingface.co/ggerganov/whisper-small-gguf/resolve/main/ggml-whisper-small.bin -O models/stt/ggml-small.en.bin
```

#### Для TTS (Piper):

```bash
mkdir -p models/tts
# Скачать голоса Piper
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.onnx -O models/tts/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.onnx -O models/tts/ru_Ruslan-Ruslan.onnx
```

### Шаг 3: Запуск сервисов в Docker

```bash
# Запустить все сервисы
docker-compose up -d

# Проверить статус
docker-compose ps

# Посмотреть логи
docker-compose logs -f
```

### Шаг 4: Настройка YaJarvis

1. Откройте YaJarvis
2. Перейдите в настройки плагинов
3. Добавьте новый плагин: `voice-assistant`
4. Введите URL сервисов (см. ниже)

## 🔧 Конфигурация

### STT (Whisper Small):

```lua
local stt_url = "http://localhost:8080/v1/audio/transcriptions"
local stt_model = "ggml-small.en.bin"
local stt_language = "en"  -- или "ru" для русского языка
```

### TTS (Piper):

```lua
local tts_url = "http://localhost:9001/tts"
local tts_voice = "en_US-lessac-medium"  -- или "ru_Ruslan-Ruslan" для русского
```

### LLM (Llama3 через LMStudio):

```lua
-- Если LMStudio запущен на том же компьютере
local llm_url = "http://localhost:1234/v1/chat/completions"

-- Если на другом компьютере в сети
local llm_url = "http://192.168.1.100:1234/v1/chat/completions"  -- Замените IP

local llm_model = "llama3-8b-instruct"
```

## 📁 Структура проекта

```
yajarvis-voice-assistant/
├── README.md                    # Этот файл
├── INTEGRATION.md               # Интеграция с YaJarvis
├── LMSTUDIO_SETUP.md           # Настройка LLM (LMStudio)
├── API_EXAMPLES.md             # Примеры API
├── docker-compose.yml          # Конфигурация Docker
│
└── models/                     # Папка для моделей
    ├── stt/                    # Модели STT
    │   └── ggml-small.en.bin
    │
    └── tts/                    # Модели TTS
        ├── en_US-lessac-medium.onnx
        └── ru_Ruslan-Ruslan.onnx
```

## 🧪 Тестирование

### Проверка STT:

```bash
curl -X POST http://localhost:8080/v1/audio/transcriptions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "ggml-small.en.bin",
    "audio": "<base64_encoded_audio>",
    "language": "en"
  }'
```

### Проверка TTS:

```bash
curl -X POST http://localhost:9001/tts \
  -H "Content-Type: application/json" \
  -d '{
    "text": "Hello, how are you?",
    "voice": "en_US-lessac-medium"
  }'
```

### Проверка LLM (через LMStudio):

```bash
curl http://localhost:1234/v1/models
```

## 📊 Требования к системе

### Минимальные требования:

| Компонент | Требование |
|-----------|------------|
| **RAM** | 8 GB |
| **CPU** | Quad-core |
| **GPU** | Не обязательно (но рекомендуется) |
| **Docker** | 2.0+ |

### Рекомендуемые требования:

| Компонент | Требование |
|-----------|------------|
| **RAM** | 16 GB |
| **CPU** | Hexa-core или лучше |
| **GPU** | NVIDIA RTX 3060+ с 6GB VRAM |
| **Docker** | 2.0+ |

## 🎯 Использование

### Пример диалога:

```
Пользователь: "Привет, как дела?"
STT → "Привет, как дела?"
LLM → "Я просто программа, но у меня всё отлично! Чем я могу помочь?"
TTS → [Голосовой ответ]
```

### Поддерживаемые команды:

- Приветствие и прощание
- Вопросы о погоде (через LLM)
- Общие вопросы (энциклопедия, факты)
- Помощь с задачами (планирование, напоминания)

## 🐛 Troubleshooting

### STT не работает:

```bash
# Проверьте статус контейнера
docker-compose ps whisper-small

# Посмотрите логи
docker-compose logs whisper-small

# Перезапустите сервис
docker-compose restart whisper-small
```

### TTS не работает:

```bash
# Проверьте доступность порта
netstat -an | grep 9001

# Проверьте модели в контейнере
docker exec ya-jarvis-tts ls /models
```

### LLM не работает:

```bash
# Убедитесь, что LMStudio запущен
# Проверьте порт 1234
netstat -an | grep 1234

# Перезапустите LMStudio сервер
```

## 📚 Дополнительные ресурсы

- [Документация YaJarvis](https://github.com/newfpv/YaJarvis)
- [Whisper.cpp документация](https://github.com/ggerganov/whisper.cpp)
- [Piper TTS документация](https://github.com/rhasspy/piper)
- [LMStudio документация](https://lmstudio.ai/docs)

## 📄 Лицензия

Этот проект использует компоненты с открытым исходным кодом:

- **Whisper**: MIT License
- **Piper TTS**: Apache 2.0
- **Llama3**: Meta's Llama Community License

## 👥 Авторы и вкладчики

Спасибо всем, кто внес вклад в этот проект!

---

**Удачи в настройке голосового помощника!** 🎉
