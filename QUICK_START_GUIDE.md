# 📖 QUICK START GUIDE - YaJarvis Voice Assistant

## ⚡ Быстрый старт (5 минут)

### 1. Клонируйте репозиторий
```bash
git clone https://github.com/Maxized/yajarvis-voice-assistant.git
cd yajarvis-voice-assistant
```

### 2. Загрузите модели
```bash
chmod +x download_models.sh
./download_models.sh
```

### 3. Запустите Docker контейнеры
```bash
docker-compose up -d
```

Проверьте статус:
```bash
docker-compose ps
```

Ожидаемый вывод:
```
NAME                STATUS
whisper-small       Up (healthy)
piper-tts           Up (healthy)
```

### 4. Настройте LMStudio

1. Скачайте [LMStudio](https://lmstudio.ai/)
2. Установите модель (рекомендуется: `llama3-8b-instruct` или `mistral-7b`)
3. Запустите сервер на порту `1234`
4. Проверьте доступность: `http://localhost:1234/v1`

### 5. Добавьте плагин в YaJarvis

```bash
# Скопируйте плагин в папку плагинов
cp -r yajarvis-voice-assistant /path/to/YaJarvis/plugins/voice-assistant
```

Перезапустите YaJarvis и наслаждайтесь! 🎉

---

## 🔧 Настройка LMStudio (важно!)

### Проверка подключения к LMStudio

Откройте терминал и выполните:
```bash
curl http://192.168.1.144:1234/v1/models
```

Если видите список моделей - всё работает! ✅

### Настройка IP адреса

В `main.lua` измените URL на ваш:
```lua
llm_url = "http://ВАШ_IP:1234/v1/chat/completions"
```

---

## 🎤 Как использовать

После запуска плагин автоматически интегрируется с YaJarvis. Просто говорите команды!

### Примеры диалогов:

**Вы:** "Привет, как дела?"  
**Система:** (распознаёт → LLM отвечает → синтезирует речь)

**Вы:** "Что такое искусственный интеллект?"  
**Система:** (полный цикл обработки)

---

## 🐛 Решение проблем

### ❌ Контейнеры не запускаются
```bash
# Очистите и перезапустите
docker-compose down -v
docker-compose up -d
```

### ❌ Не работает STT (распознавание речи)
Проверьте модель:
```bash
curl http://localhost:8080/v1/models
```

Если нет моделей - загрузите через веб-интерфейс Whisper.cpp.

### ❌ Не работает TTS (синтез речи)
Проверьте сервис:
```bash
curl http://localhost:9001/health
```

### ❌ LMStudio не доступен
Убедитесь, что:
1. LMStudio запущен
2. Порт 1234 открыт (проверьте через `netstat -an | findstr 1234`)
3. IP адрес корректный (`ipconfig` в Windows)

---

## 📊 Технические детали

### Используемые технологии:

| Компонент | Технология | Порт | Описание |
|-----------|------------|------|----------|
| STT | Whisper Small (ggml-small.en.bin) | 8080 | Распознавание речи |
| TTS | Piper TTS (en_US-lessac-medium) | 9001 | Синтез речи |
| LLM | LMStudio (llama3/mistral) | 1234 | Локальный LLM |

### Размеры моделей:
- Whisper Small: ~150 MB
- Piper English: ~200 MB  
- Русский голос: ~100 MB
- **Итого:** ~450 MB

---

## 🔄 Обновление плагина

```bash
cd /path/to/yajarvis-voice-assistant
git pull
docker-compose down
docker-compose up -d
```

---

## 📞 Поддержка

Если возникли проблемы:
1. Проверьте логи: `docker-compose logs`
2. Посмотрите README.md для подробностей
3. Откройте issue на GitHub
