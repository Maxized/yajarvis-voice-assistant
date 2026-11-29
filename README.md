# 🎤 Голосовой помощник для YaJarvis

Плагин для интеграции с локальными AI сервисами: **STT** (распознавание речи), **LLM** (нейросеть) и **TTS** (синтез речи).

## 📋 Описание

Этот плагин превращает YaJarvis в полноценного голосового помощника, который может:
- ✅ Распознавать вашу речь через Whisper Small
- ✅ Отвечать на вопросы через LMStudio с Llama3
- ✅ Голосовать ответы через Piper TTS

### Поддерживаемые команды:
```
"Привет джарвис" - активация помощника
"Что такое искусственный интеллект?" - вопрос нейросети
"Расскажи про космос" - запрос информации
"Как работает Docker?" - технический вопрос
"Время сейчас" - проверка времени
"Статус системы" - проверка сервисов
```

## 🚀 Установка

### 1. Клонирование репозитория

```bash
git clone https://github.com/Maxized/yajarvis-voice-assistant.git
cd yajarvis-voice-assistant
```

### 2. Установка Docker контейнеров

Создайте файл `docker-compose.yml` в корне проекта:

```yaml
version: '3.8'

services:
  # STT - Whisper Small (распознавание речи)
  whisper-small:
    image: ghcr.io/ggml-org/whisper-cpp:latest
    container_name: whisper-small
    ports:
      - "8080:8080"
    volumes:
      - ./models/stt:/models
    environment:
      - MODEL_PATH=/models/ggml-small.en.bin
    restart: unless-stopped

  # TTS - Piper (синтез речи)
  piper-tts:
    image: ghcr.io/rhasspy/piper-services:latest
    container_name: piper-tts
    ports:
      - "9001:9001"
    volumes:
      - ./models/tts:/models
    environment:
      - VOICE=en_US-lessac-medium
    restart: unless-stopped

  # LLM - LMStudio (локальный сервер)
  # Установите LMStudio отдельно, запустив как приложение
```

### 3. Установка моделей

#### Для Whisper Small (STT):
```bash
cd models/stt
# Скачать модель English (около 140MB)
wget https://huggingface.co/ggml-community/ggml-whisper-small/resolve/main/ggml-small.en.bin
```

#### Для Piper TTS:
```bash
cd models/tts
# Скачать английский голос
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.model

# Или русский голос (если поддерживаете)
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.model
```

### 4. Установка плагина в YaJarvis

1. Скопируйте папку `plugins/voice-assistant` в репозиторий YaJarvis:
   ```bash
   cp -r plugins/voice-assistant /path/to/YaJarvis/plugins/
   ```

2. Перезапустите YaJarvis

3. В настройках плагина укажите IP LMStudio (по умолчанию `192.168.1.144:1234`)

## ⚙️ Настройка

### Изменение IP LMStudio

Откройте файл `plugins/voice-assistant/plugin.json` и измените:
```json
"network_allow": [
  "localhost:8080",
  "127.0.0.1:8080",
  "ВАШ_IP_LMSTUDIO:1234"
]
```

### Изменение голоса TTS

В настройках плагина выберите:
- `english` - английский голос (en_US-lessac-medium)
- `russian` - русский голос (ru_Ruslan-Ruslan)

## 🧪 Тестирование

### Проверка сервисов

```bash
# Whisper Small
curl http://localhost:8080/v1/models

# Piper TTS  
curl http://localhost:9001/health

# LMStudio
curl http://192.168.1.144:1234/v1/models
```

### Команды для проверки в YaJarvis

1. **Статус системы**: "статус системы" или "проверь сервисы"
2. **Вопрос нейросети**: "что такое искусственный интеллект?"
3. **Голосовая команда**: скажите "привет джарвис, что такое Docker?"

### Python тест (полный пайплайн)

```python
import requests
import base64

# STT - распознать речь
with open('test_audio.wav', 'rb') as f:
    audio_data = base64.b64encode(f.read()).decode()

response = requests.post(
    'http://localhost:8080/v1/audio/transcriptions',
    json={"model": "ggml-small.en.bin", "audio": audio_data}
)
text = response.json()['text']
print(f"Распознано: {text}")

# LLM - получить ответ
response = requests.post(
    'http://192.168.1.144:1234/v1/chat/completions',
    json={
        "model": "llama3",
        "messages": [
            {"role": "system", "content": "Ты полезный голосовой помощник."},
            {"role": "user", "content": text}
        ]
    }
)
answer = response.json()['choices'][0]['message']['content']
print(f"Ответ: {answer}")

# TTS - синтезировать речь
response = requests.post(
    'http://localhost:9001/tts',
    json={"text": answer, "voice": "en_US-lessac-medium"}
)

with open('response.wav', 'wb') as f:
    f.write(base64.b64decode(response.content))

print("Готово! Файл response.wav")
```

## 📁 Структура проекта

```
yajarvis-voice-assistant/
├── plugins/voice-assistant/
│   ├── plugin.json      # Конфигурация плагина
│   └── main.lua         # Логика плагина
├── docker-compose.yml   # Docker конфигурация
├── README.md           # Эта документация
└── API_EXAMPLES.md     # Примеры API вызовов
```

## 🔧 Тroubleshooting

### Whisper не работает:
- Проверьте, что модель загружена: `docker exec whisper-small ls -la /models/`
- Убедитесь, что порт 8080 открыт
- Проверьте логи: `docker logs whisper-small`

### Piper не отвечает:
- Перезапустите контейнер: `docker restart piper-tts`
- Проверьте голосовые модели: `docker exec piper-tts ls -la /models/`
- Попробуйте другой голос в настройках

### LMStudio недоступен:
- Убедитесь, что LMStudio запущен на указанном IP
- Проверьте порт 1234: `telnet 192.168.1.144 1234`
- Измените IP в настройках плагина

## 📝 Примечания

### Требования к железу:
- **Whisper Small**: ~2GB VRAM (NVIDIA) или CPU (медленно)
- **Piper TTS**: ~500MB RAM, быстрый на любом процессоре
- **LMStudio Llama3**: ~4.7GB VRAM для 8B модели

### Производительность:
- STT: ~2-5 секунд на аудиофайл (CPU), ~1 секунда (GPU)
- TTS: ~0.5-2 секунды в зависимости от длины текста
- LLM: ~3-10 секунд в зависимости от модели и железа

### Безопасность:
Плагин использует только локальные сервисы. Нет внешних API вызовов!

## 🤝 Contributing

Если хотите улучшить плагин:
1. Fork репозиторий
2. Создайте branch (`git checkout -b feature/amazing-feature`)
3. Commit изменения (`git commit -m 'Добавил amazing feature'`)
4. Push к branch (`git push origin feature/amazing-feature`)
5. Откройте Pull Request

## 📄 Лицензия

Этот проект открыт для использования. Убедитесь, что вы соблюдаете лицензии используемых моделей:
- Whisper: MIT License
- Piper: Apache 2.0
- Llama3: Meta AI License

## 🙏 Благодарности

- [Whisper](https://github.com/openai/whisper) - OpenAI
- [Piper TTS](https://github.com/rhasspy/piper) - Rhasspy team
- [LMStudio](https://lmstudio.ai/) - LM Studio team
- [YaJarvis](https://github.com/newfpv/YaJarvis) - newfpv

---

**Автор**: Maxized  
**Версия плагина**: 1.0.0  
**Дата**: 2026-11-29
