# Установка LMStudio (LLM)

LMStudio - это графический интерфейс для запуска локальных LLM моделей. Он предоставляет REST API, который используется нашим плагин.

## 📥 Скачивание и установка

### Windows:
1. Перейдите на [официальный сайт](https://lmstudio.ai/)
2. Нажмите кнопку "Download for Windows"
3. Запустите установщик и следуйте инструкциям

### macOS:
1. Перейдите на [официальный сайт](https://lmstudio.ai/)
2. Скачайте `.dmg` файл
3. Перетащите LMStudio в Applications

### Linux (AppImage):
```bash
wget https://github.com/Mozilla-Ocho/LM-Studio/releases/download/v0.2.56/lm-studio-v0.2.56.AppImage
chmod +x lm-studio-v0.2.56.AppImage
./lm-studio-v0.2.56.AppImage
```

## ⚙️ Настройка

### 1. Первый запуск:
- Откройте LMStudio
- Нажмите "Start Server" (порт по умолчанию: **1234**)

### 2. Загрузка модели Llama3:
1. Перейдите во вкладку **"Models"**
2. В поле "Model URL" вставьте ссылку на модель, например:
   ```
   https://huggingface.co/meta-llama/Meta-Llama-3-8B-Instruct-GGUF/resolve/main/Meta-Llama-3-8B-Instruct.Q4_K_M.gguf
   ```
3. Нажмите **"Download"**

### 3. Настройки модели:
1. После загрузки, выберите модель в списке
2. Перейдите во вкладку **"Chat"**
3. В настройках (шестеренка):
   - **Context length**: 4096
   - **GPU Offload**: все слои (для GPU) или "auto"
   - **Temperature**: 0.7
   - **Max tokens**: 512

### 4. Проверка API:
Откройте терминал и выполните:
```bash
curl http://localhost:1234/v1/models
```

Если видите JSON с моделью - всё работает!

## 🔧 Настройка для плагина

В файле `plugins/voice-assistant/main.lua` измените IP адрес:

```lua
-- Если LMStudio на том же компьютере:
llm_url = "http://localhost:1234/v1/chat/completions"

-- Если LMStudio на другом компьютере (укажите ваш IP):
llm_url = "http://192.168.1.XXX:1234/v1/chat/completions"
```

## 📊 Рекомендуемые модели

### Llama 3 (рекомендуется):
- **Meta-Llama-3-8B-Instruct** - ~4.7GB, хороший баланс качества и скорости
- **Meta-Llama-3-70B-Instruct** - ~40GB, высокое качество, медленнее

### Другие популярные модели:
- **Mistral 7B** - быстрый и эффективный
- **Gemma 7B** - от Google
- **Phi-2** - маленький (~2.5GB), быстрый

## 🚀 Производительность

| Модель | VRAM | Скорость (токены/сек) | Качество |
|--------|------|---------------------|----------|
| Llama3 8B | 4.7GB | 10-30 (GPU) | ⭐⭐⭐⭐ |
| Mistral 7B | 4GB | 15-40 (GPU) | ⭐⭐⭐⭐ |
| Phi-2 | 2.5GB | 20-60 (CPU/GPU) | ⭐⭐⭐ |

## ❓ Troubleshooting

### Модель не загружается:
- Проверьте, достаточно ли VRAM/RAM
- Попробуйте более маленькую модель
- Убедитесь, что GPU поддерживается

### API недоступен:
```bash
# Проверка порта
netstat -an | findstr :1234

# Перезапуск сервера в LMStudio
```

### Медленный ответ:
- Увеличьте "GPU Offload" до 100% (если есть GPU)
- Уменьшите "Context length"
- Используйте более легкую модель

## 📚 Дополнительные ресурсы

- [Официальная документация](https://lmstudio.ai/docs)
- [Список моделей на HuggingFace](https://huggingface.co/models?pipeline_tag=text-generation&sort=downloads)
- [GGUF модели](https://github.com/ggerganov/ggml/blob/master/examples/gguf.md)
