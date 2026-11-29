# 🎤 YaJarvis Voice Assistant - Плагин STT/TTS/LLM

## 📋 Обзор проекта

Этот проект представляет собой плагин для [YaJarvis](https://github.com/newfpv/YaJarvis) — голосового помощника на базе Lua. Проект добавляет поддержку трех ключевых сервисов:

1. **STT (Speech-to-Text)** - распознавание речи в текст
2. **LLM (Large Language Model)** - обработка естественного языка и генерация ответов
3. **TTS (Text-to-Speech)** - синтез текста в речь

## 🎯 Выбор моделей

### STT: Whisper Small (GGUF)

**Почему выбрано:**
- ✅ Отличное качество распознавания речи
- ✅ Поддержка русского и английского языков
- ✅ Низкие требования к ресурсам (~500 MB RAM)
- ✅ Быстрая работа даже на CPU
- ✅ Активное сообщество и поддержка

### TTS: Piper TTS (Ruslan + Lessac)

**Почему выбрано:**
- ✅ Высокое качество синтеза речи
- ✅ Поддержка русского языка (голос Ruslan)
- ✅ Поддержка английского языка (голос Lessac)
- ✅ Низкие требования к ресурсам (~1 GB RAM)
- ✅ Быстрая генерация аудио

### LLM: Llama3-8B-Instruct через LMStudio

**Почему выбрано:**
- ✅ Отличное качество ответов на русском языке
- ✅ Поддержка диалогового режима
- ✅ Хорошая скорость работы (особенно с GPU)
- ✅ Активное сообщество и поддержка
- ✅ Возможность локального развертывания

## 📁 Структура проекта

```
yajarvis-voice-assistant/
├── README.md                    # Этот файл
├── STT_SETUP.md                 # Инструкция по настройке STT (Whisper Small)
├── TTS_SETUP.md                 # Инструкция по настройке TTS (Piper TTS)
├── LMSTUDIO_SETUP.md            # Инструкция по настройке LLM (Llama3 через LMStudio)
├── API_EXAMPLES.md              # Примеры использования HTTP API
└── .gitignore                   # Игнорируемые файлы
```

## 🚀 Быстрый старт

### Шаг 1: Установка STT (Whisper Small)

См. [STT_SETUP.md](./STT_SETUP.md) для подробной инструкции.

**Кратко:**
```bash
# Запустить Whisper Small в Docker
docker run -d --name whisper \
  -p 8080:8080 \
  ghcr.io/ggml-whisper/whisper-cpp-server:small-en
```

### Шаг 2: Установка TTS (Piper TTS)

См. [TTS_SETUP.md](./TTS_SETUP.md) для подробной инструкции.

**Кратко:**
```bash
# Запустить Piper TTS в Docker
docker run -d --name piper-tts \
  -p 9001:9001 \
  ghcr.io/rhasspy/piper-server
```

### Шаг 3: Установка LLM (Llama3 через LMStudio)

См. [LMSTUDIO_SETUP.md](./LMSTUDIO_SETUP.md) для подробной инструкции.

**Кратко:**
- Скачайте и установите [LMStudio](https://lmstudio.ai/)
- Загрузите модель `llama3-8b-instruct`
- Запустите локальный сервер на порту 1234

## 📊 Требования к системе

### Минимальные требования:

| Компонент | RAM | GPU | Описание |
|-----------|-----|-----|----------|
| **STT** | 500 MB | Нет | Whisper Small |
| **TTS** | 1 GB | Нет | Piper TTS |
| **LLM** | 6 GB | 2 GB (рекомендуется) | Llama3-8B-Instruct |

### Рекомендуемые требования:

| Компонент | RAM | GPU | Описание |
|-----------|-----|-----|----------|
| **STT** | 1 GB | Нет | Whisper Small с запасом |
| **TTS** | 2 GB | Да | Piper TTS с ускорением |
| **LLM** | 8 GB | 4 GB+ | Llama3-8B-Instruct на GPU |

## 🔌 HTTP API

Все три сервиса работают через HTTP API. См. [API_EXAMPLES.md](./API_EXAMPLES.md) для подробных примеров.

### Базовые эндпоинты:

| Сервис | Метод | URL | Описание |
|--------|-------|-----|----------|
| **STT** | POST | `http://localhost:8080/v1/audio/transcriptions` | Распознавание речи в текст |
| **LLM** | POST | `http://localhost:1234/v1/chat/completions` | Получение ответа от LLM |
| **TTS** | POST | `http://localhost:9001/tts` | Синтез текста в речь |

## 🎯 Пример использования

### Полный цикл обработки (Python):

```python
import requests

# 1. Распознаем речь в текст
response = requests.post(
    "http://localhost:8080/v1/audio/transcriptions",
    files={"audio": open("input.wav", "rb")},
    data={"model": "ggml-small.en.bin", "language": "en"}
)
user_text = response.json()["text"]

# 2. Получаем ответ от LLM
response = requests.post(
    "http://localhost:1234/v1/chat/completions",
    json={
        "model": "llama3-8b-instruct",
        "messages": [
            {"role": "system", "content": "Ты полезный голосовой помощник."},
            {"role": "user", "content": user_text}
        ]
    }
)
assistant_text = response.json()["choices"][0]["message"]["content"]

# 3. Синтезируем речь
response = requests.post(
    "http://localhost:9001/tts",
    json={"text": assistant_text, "voice": "en_US-lessac-medium"}
)

with open("output.wav", "wb") as f:
    f.write(response.content)
```

## 📚 Документация

### Полные руководства:

- [STT_SETUP.md](./STT_SETUP.md) - Настройка Whisper Small
- [TTS_SETUP.md](./TTS_SETUP.md) - Настройка Piper TTS  
- [LMSTUDIO_SETUP.md](./LMSTUDIO_SETUP.md) - Настройка Llama3 через LMStudio
- [API_EXAMPLES.md](./API_EXAMPLES.md) - Примеры использования HTTP API

## 🛠️ Troubleshooting

### Общие проблемы:

#### 1. Ошибка подключения к STT/TTS/LLM

**Решение:**
```bash
# Проверить, запущены ли сервисы
docker ps | grep whisper
docker ps | grep piper-tts

# Перезапустить сервисы
docker restart whisper
docker restart piper-tts
```

#### 2. Медленная работа LLM

**Решение:**
- Убедитесь, что модель полностью загружена в память
- Используйте GPU (если доступно)
- Уменьшите `max_tokens` до 256 для быстрых ответов

#### 3. Ошибки распознавания речи на русском

**Решение:**
```bash
# Запустить Whisper Small с поддержкой русского языка
docker run -d --name whisper \
  -p 8080:8080 \
  ghcr.io/ggml-whisper/whisper-cpp-server:small-ru
```

## 🤝 Вклад в проект

Приветствуется вклад в проект! Для этого:

1. Создайте форк репозитория
2. Сделайте изменения
3. Отправьте pull request

## 📄 Лицензия

Этот проект использует компоненты с открытым исходным кодом:

- **Whisper Small** - MIT License
- **Piper TTS** - Apache 2.0
- **Llama3-8B-Instruct** - Meta AI License

## 🙏 Благодарности

Спасибо разработчикам следующих проектов:

- [YaJarvis](https://github.com/newfpv/YaJarvis) - Базовый голосовой помощник
- [Whisper](https://github.com/ggerganov/whisper.cpp) - Распознавание речи
- [Piper TTS](https://github.com/rhasspy/piper) - Синтез речи
- [LMStudio](https://lmstudio.ai/) - Локальный LLM сервер

## 📞 Контакты и поддержка

Если у вас возникли вопросы или проблемы:

1. Проверьте документацию в этом репозитории
2. Создайте issue на GitHub
3. Обратитесь к сообществу YaJarvis

---

**Удачи в настройке голосового помощника!** 🎉
