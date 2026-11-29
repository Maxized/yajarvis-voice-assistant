# 📦 Загрузка моделей для Docker контейнеров

## 🎯 Обзор

Этот репозиторий использует следующие модели:

| Сервис | Модель | Размер | Описание |
|--------|--------|--------|----------|
| **STT** (Whisper) | `ggml-small.en.bin` | ~140 MB | Распознавание речи в текст |
| **TTS** (Piper) | `en_US-lessac-medium.onnx` + `.model` | ~250 MB | Синтез речи (английский) |
| **TTS** (Piper) | `ru_Ruslan-Ruslan.onnx` + `.model` | ~300 MB | Синтез речи (русский) - опционально |

## 📥 Загрузка моделей

### Способ 1: Через Docker Volume (рекомендуется)

Модели должны лежать в директории `models/`:

```bash
# Создайте структуру директорий
mkdir -p models/stt models/tts

# Скачайте Whisper Small для STT
cd models/stt
wget https://huggingface.co/ggml-community/ggml-whisper-small/resolve/main/ggml-small.en.bin
cd ..

# Скачайте Piper TTS (английский)
cd tts
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.model

# Скачайте Piper TTS (русский) - опционально
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/ru/Ruslan/Ruslan/ru_Ruslan-Ruslan.model

cd ..
```

### Способ 2: Через Docker Compose (автоматическая загрузка)

Модели будут скачиваться автоматически при первом запуске контейнеров.

## 🐳 Запуск с моделями

### 1. Подготовка моделей

Убедитесь, что модели загружены в правильные директории:

```bash
# Проверьте структуру
tree models/

# Ожидаемая структура:
# models/
# ├── stt/
# │   └── ggml-small.en.bin          (~140 MB)
# └── tts/
#     ├── en_US-lessac-medium.onnx   (~250 MB)
#     ├── en_US-lessac-medium.model  (~30 KB)
#     ├── ru_Ruslan-Ruslan.onnx      (~300 MB) - опционально
#     └── ru_Ruslan-Ruslan.model     (~30 KB) - опционально
```

### 2. Запуск Docker контейнеров

```bash
# Первый запуск (скачает модели автоматически, если не найдены в volume)
docker-compose up -d

# Проверка статуса
docker-compose ps

# Просмотр логов
docker-compose logs -f whisper-small
docker-compose logs -f piper-tts
```

### 3. Проверка загрузки моделей

**Для Whisper:**
```bash
curl http://localhost:8080/v1/models
```

Ожидаемый ответ:
```json
{
  "model": "ggml-small.en.bin",
  "status": "ready"
}
```

**Для Piper TTS:**
```bash
curl http://localhost:9001/health
```

Ожидаемый ответ:
```json
{"status":"ok","voices":["en_US-lessac-medium","ru_Ruslan-Ruslan"]}
```

## 🔄 Обновление моделей

### Обновление Whisper Small

```bash
# Остановите контейнер
docker-compose stop whisper-small

# Скачайте новую версию модели
cd models/stt
wget https://huggingface.co/ggml-community/ggml-whisper-small/resolve/main/ggml-small.en.bin

# Запустите снова
docker-compose up -d whisper-small
```

### Обновление Piper TTS

```bash
# Остановите контейнер
docker-compose stop piper-tts

# Скачайте новые голоса
cd models/tts
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.onnx
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/us/lessac-medium/en_US-lessac-medium.model

# Запустите снова
docker-compose up -d piper-tts
```

## 🧹 Очистка и переустановка

### Полная очистка контейнеров:
```bash
# Остановить и удалить контейнеры
docker-compose down -v  # -v удалет volumes с моделями

# Перезапуск (скачает модели заново)
docker-compose up -d
```

## 📊 Размер хранилища

### Требования к диску:
- **Минимум**: 1 GB (только английский TTS)
- **Рекомендуется**: 2 GB (английский + русский TTS)

### Проверка использования диска:
```bash
docker system df -v
```

## 🔧 Настройка Docker Compose

### Изменение порта STT:
В `docker-compose.yml` измените порт:
```yaml
ports:
  - "8081:8080"  # Было: 8080:8080
```

### Изменение порта TTS:
```yaml
ports:
  - "9002:9001"  # Было: 9001:9001
```

## 🐛 Troubleshooting

### Модель не загружается:
```bash
# Проверьте, что файл существует
ls -lh models/stt/ggml-small.en.bin
ls -lh models/tts/*.onnx models/tts/*.model

# Проверьте права доступа
chmod 644 models/stt/ggml-small.en.bin
chmod 644 models/tts/*.onnx models/tts/*.model
```

### Ошибка "Model not found":
- Убедитесь, что модели лежат в правильных директориях
- Проверьте путь в `docker-compose.yml`
- Перезапустите контейнер: `docker-compose restart`

### Медленная загрузка моделей:
- Используйте локальное хранилище (не network volume)
- Увеличьте скорость интернета
- Скачайте модели вручную перед запуском Docker

## 📚 Дополнительные ресурсы

- [Whisper.cpp GitHub](https://github.com/ggerganov/whisper.cpp)
- [Piper TTS GitHub](https://github.com/rhasspy/piper)
- [HuggingFace GGML Models](https://huggingface.co/ggml-community)
- [Piper Voices](https://huggingface.co/rhasspy/piper-voices)
