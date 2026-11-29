# 📦 Модели для YaJarvis Voice Assistant

Эта папка предназначена для хранения моделей, используемых в голосовом помощнике.

## 🗂️ Структура папок

```
models/
├── whisper/                    # Модели Whisper Small (STT)
│   └── ggml-small.en.bin       # Модель для английского языка (~500 MB)
│   └── ggml-small.ru.bin       # Модель для русского языка (~500 MB)
│
├── piper-voices/               # Голоса Piper TTS (TTS)
│   ├── en_US-lessac-medium.onnx  # Английский голос Lessac Medium
│   └── ru_Ruslan-Ruslan.onnx     # Русский голос Ruslan
│
├── piper-models/               # Модели синтеза речи Piper TTS (TTS)
│   ├── en_US-lessac-medium.onnx  # Модель для английского голоса
│   └── ru_Ruslan-Ruslan.onnx     # Модель для русского голоса
│
└── llama3-8b-instruct/         # Модели Llama3-8B-Instruct (LLM)
    ├── model-00001-of-00002.safetensors  # Часть 1 модели (~4.7 GB)
    ├── model-00002-of-00002.safetensors  # Часть 2 модели (~4.7 GB)
    └── tokenizer.json                  # Токенизатор модели
```

## 📥 Загрузка моделей

### 1. Whisper Small (STT)

#### Английский язык:
```bash
# Скачать модель через Hugging Face CLI
huggingface-cli download ggerganov/whisper-small-gguf ggml-small.en.bin --local-dir ./models/whisper
```

#### Русский язык:
```bash
# Скачать модель для русского языка
huggingface-cli download ggerganov/whisper-small-ru-gguf ggml-small.ru.bin --local-dir ./models/whisper
```

**Альтернативный способ (через wget):**
```bash
wget -O models/whisper/ggml-small.en.bin https://huggingface.co/ggerganov/whisper-small-gguf/resolve/main/ggml-small.en.bin
```

### 2. Piper TTS Voices и Models (TTS)

#### Английский голос Lessac Medium:
```bash
# Скачать голос
wget -O models/piper-voices/en_US-lessac-medium.onnx https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac/medium/en_US-lessac-medium.onnx

# Скачать модель синтеза
wget -O models/piper-models/en_US-lessac-medium.onnx https://huggingface.co/rhasspy/piper/resolve/main/en-US/lessac-medium/en_US-lessac-medium.onnx
```

#### Русский голос Ruslan:
```bash
# Скачать голос
wget -O models/piper-voices/ru_Ruslan-Ruslan.onnx https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/medium/ru_Ruslan-Ruslan.onnx

# Скачать модель синтеза
wget -O models/piper-models/ru_Ruslan-Ruslan.onnx https://huggingface.co/rhasspy/piper/resolve/main/ru-Ruslan/Ruslan-medium/ru_Ruslan-Ruslan.onnx
```

### 3. Llama3-8B-Instruct (LLM)

#### Через LMStudio:
1. Скачайте [LMStudio](https://lmstudio.ai/)
2. В поиске введите `Llama3-8B-Instruct`
3. Выберите модель от Meta AI или других провайдеров
4. Нажмите "Download" и выберите формат GGUF

#### Через Hugging Face:
```bash
# Скачать модель через CLI
huggingface-cli download TheBloke/Llama-2-7B-GGUF llama-2-7b.Q4_K_M.gguf --local-dir ./models/llama3-8b-instruct
```

**Альтернативный способ (через wget):**
```bash
wget -O models/llama3-8b-instruct/model-00001-of-00002.safetensors https://huggingface.co/TheBloke/Llama-2-7B-GGUF/resolve/main/llama-2-7b.Q4_K_M.gguf
```

## 📊 Размер моделей

| Модель | Язык | Размер | Описание |
|--------|------|--------|----------|
| **Whisper Small** | en | ~500 MB | Распознавание английского |
| **Whisper Small** | ru | ~500 MB | Распознавание русского |
| **Piper Lessac** | en | ~100 MB | Английский голос + модель |
| **Piper Ruslan** | ru | ~100 MB | Русский голос + модель |
| **Llama3-8B-Instruct** | multilingual | ~4.7 GB x 2 | Модель LLM (Q4_K_M квантование) |

## 🔄 Обновление моделей

### Whisper Small:
```bash
# Пересоздать контейнер с новой моделью
docker-compose up -d --build whisper-stt
```

### Piper TTS:
```bash
# Пересоздать контейнер с новыми голосами/моделями
docker-compose up -d --build piper-tts
```

### Llama3-8B-Instruct:
```bash
# Пересоздать контейнер с новой моделью
docker-compose up -d --build llama3-llm
```

## 💡 Рекомендации по выбору моделей

### Для минимальных ресурсов (CPU):
- **STT**: Whisper Small (~500 MB RAM)
- **TTS**: Piper TTS (~1 GB RAM)
- **LLM**: Llama3-8B-Instruct Q4_K_M (~6 GB RAM)

### Для оптимальной производительности (GPU):
- **STT**: Whisper Small с GPU ускорением
- **TTS**: Piper TTS с GPU ускорением
- **LLM**: Llama3-8B-Instruct на GPU (рекомендуется 4+ GB VRAM)

### Для максимального качества:
- **STT**: Whisper Medium или Large (~1.5-2 GB RAM)
- **TTS**: Piper TTS с несколькими голосами
- **LLM**: Llama3-70B-Instruct (требует 48+ GB RAM)

## 🛠️ Утилиты для работы с моделями

### Hugging Face CLI:
```bash
# Установка
pip install huggingface_hub

# Авторизация
huggingface-cli login

# Скачать модель
huggingface-cli download <model-name> <file-name> --local-dir ./models/
```

### wget/curl:
```bash
# Прямая загрузка с Hugging Face
wget -O models/path/to/file https://huggingface.co/model-name/resolve/main/file-name
```

## 📝 Примечания

1. **Квантование моделей**: Используйте квантованные модели (Q4_K_M, Q5_K_M) для экономии памяти при сохранении качества.

2. **Безопасность**: Не загружайте модели с неизвестных источников. Всегда проверяйте репутацию провайдера.

3. **Хранение**: Модели занимают много места (~10-15 GB). Убедитесь, что у вас достаточно свободного пространства.

4. **Резервное копирование**: Регулярно делайте бэкап моделей, особенно если они были загружены вручную.

---

**Удачи в настройке голосового помощника!** 🎉
