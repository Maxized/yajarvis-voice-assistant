# 🧠 Настройка LLM (LMStudio)

## 📋 Обзор

Этот документ содержит подробную инструкцию по настройке локальной нейросети через LMStudio.

## 🎯 Что такое LMStudio?

**LMStudio** - это графический интерфейс для работы с большими языковыми моделями (LLM). Он позволяет:
- Загружать и управлять моделями
- Настроить параметры генерации текста
- Запускать локальный сервер API
- Тестировать модели через удобный интерфейс

## 📥 Установка LMStudio

### 1. Скачивание

Перейдите на [официальный сайт](https://lmstudio.ai/) и скачайте версию для вашей ОС:

- **Windows**: [.exe](https://lmstudio.ai/download)
- **Linux**: [.AppImage](https://lmstudio.ai/download) или [.deb](https://lmstudio.ai/download)
- **macOS**: [.dmg](https://lmstudio.ai/download)

### 2. Установка

Запустите скачанный файл и следуйте инструкциям установщика.

## 📦 Загрузка модели Llama3

### Шаг 1: Открытие LMStudio

Запустите LMStudio после установки.

### Шаг 2: Поиск модели

1. В левой панели нажмите **"Model Manager"**
2. Нажмите кнопку **"Add Model"** или **"Download Model"**
3. В поиске введите: `Llama3`
4. Выберите одну из моделей:

| Модель | Размер | Производительность | Рекомендация |
|--------|--------|-------------------|--------------|
| **Llama3-8B-Instruct** | ~6 GB | Быстрая, хороший баланс | ✅ Рекомендуется |
| Llama3-70B-Instruct | ~42 GB | Очень точная, медленная | Для мощных GPU |

### Шаг 3: Выбор модели для запуска

1. После загрузки модели нажмите на неё
2. В правой панели выберите **"Chat"** или **"Generate"**
3. Убедитесь, что модель выбрана в разделе **"Model to use"**

## ⚙️ Настройка параметров

### Рекомендуемые настройки для Llama3-8B:

| Параметр | Значение | Описание |
|----------|----------|----------|
| **Context Length** | 2048 или 4096 | Длина контекста (количество токенов) |
| **Batch Size** | 512 или 1024 | Размер батча для генерации |
| **Temperature** | 0.7 | Температура (0.0-1.0), 0.7 - хороший баланс |
| **Max Tokens** | 512 | Максимальное количество токенов в ответе |
| **Top P** | 0.9 | Вероятность выбора следующего токена |
| **Repeat Penalty** | 1.1 | Штраф за повторение (1.0-2.0) |

### Настройка через интерфейс:

1. Откройте **"Chat"** или **"Generate"**
2. В разделе **"Parameters"** настройте параметры выше
3. Нажмите **"Apply"** для сохранения настроек

## 🌐 Запуск сервера API

### Шаг 1: Открытие Server Settings

1. В левой панели нажмите **"Server Settings"** (значок шестеренки)

### Шаг 2: Настройка порта

Убедитесь, что порт установлен на **1234** (или измените в `docker-compose.yml`)

### Шаг 3: Запуск сервера

1. Нажмите кнопку **"Start Server"**
2. Убедитесь, что статус изменился на **"Running"**

### Шаг 4: Проверка запуска

Откройте браузер и перейдите по адресу:
```
http://localhost:1234/v1/models
```

Ожидаемый ответ:
```json
{
  "object": "list",
  "data": [
    {
      "id": "llama3-8b-instruct",
      "object": "model"
    }
  ]
}
```

## 🔌 Подключение к YaJarvis

### Шаг 1: Определение IP адреса LMStudio

Если LMStudio запущен на том же компьютере, что и YaJarvis, используйте `localhost`:
```lua
local llm_url = "http://localhost:1234/v1/chat/completions"
```

Если они на разных компьютерах в одной сети, найдите IP адрес LMStudio:

**Windows:**
```cmd
ipconfig
```

Ищите строку `IPv4 Address` (например, `192.168.1.100`)

### Шаг 2: Обновление URL в плагине YaJarvis

В файле `main.lua` замените IP адрес:
```lua
local llm_url = "http://192.168.1.144:1234/v1/chat/completions"
-- Замените 192.168.1.144 на ваш IP адрес
```

### Шаг 3: Проверка подключения

Добавьте тестовую функцию в плагин:

```lua
function testLLM()
    print("🔍 Проверяю LLM...")
    
    local response = http.post(llm_url, {
        model = "llama3-8b-instruct",  -- или имя вашей модели
        messages = {
            {role = "system", content = "Ты полезный помощник."},
            {role = "user", content = "Привет!"}
        }
    })
    
    if response and response.status == 200 then
        print("✅ LLM работает!")
        print("Ответ: " .. json.decode(response.body).choices[1].message.content)
    else
        print("❌ Ошибка LLM: " .. tostring(response))
    end
end

-- Вызовите для проверки
testLLM()
```

## 🧪 Тестирование модели

### Пример запроса через curl

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."},
      {"role": "user", "content": "Что такое Docker?"}
    ],
    "temperature": 0.7,
    "max_tokens": 512
  }'
```

### Пример запроса через LMStudio интерфейс

1. Откройте **"Chat"** в LMStudio
2. Введите сообщение: `Что такое Docker?`
3. Нажмите **Send**
4. Проверьте ответ модели

## 📊 Производительность

### Требования к системе для Llama3-8B:

| Компонент | Минимум | Рекомендация |
|-----------|---------|--------------|
| **RAM** | 16 GB | 32 GB |
| **GPU (опционально)** | - | NVIDIA RTX 3060+ с 6GB VRAM |
| **CPU** | Quad-core | Hexa-core или лучше |

### Время ответа:

| Конфигурация | Время на 512 токенов |
|--------------|---------------------|
| CPU только (i7-12700) | 8-12 секунд |
| GPU (RTX 3060) | 2-4 секунды |

## 🔧 Оптимизация производительности

### Использование GPU (NVIDIA):

1. Установите **CUDA Toolkit** и **cuDNN**
2. В LMStudio перейдите в **"Server Settings"**
3. В разделе **"GPU Offload"** выберите количество слоев для переноса на GPU:
   - Для RTX 3060: `all` (все слои)
   - Для слабых GPU: `40` или меньше

### Кэширование ответов:

Добавьте в плагин YaJarvis кэш для часто задаваемых вопросов:

```lua
local question_cache = {}

function callLLM(userText, url)
    -- Проверка кэша
    local cached_response = question_cache[userText]
    if cached_response then
        print("📦 Кэш: " .. userText)
        return cached_response
    end
    
    -- Получение ответа от LLM
    local response = http.post(url, {
        model = "llama3-8b-instruct",
        messages = {
            {role = "system", content = "Ты полезный голосовой помощник."},
            {role = "user", content = userText}
        }
    })
    
    if response and response.status == 200 then
        local answer = json.decode(response.body).choices[1].message.content
        
        -- Сохранение в кэш (максимум 50 вопросов)
        question_cache[userText] = answer
        while #question_cache > 50 do
            for key, val in pairs(question_cache) do
                if key ~= userText then
                    question_cache[key] = nil
                    break
                end
            end
        end
        
        return answer
    end
    
    return nil
end
```

## 🐛 Troubleshooting

### Ошибка "Connection refused":
- Убедитесь, что сервер LMStudio запущен
- Проверьте порт (должен быть 1234)
- Проверьте фаервол

### Ошибка "Model not found":
- Убедитесь, что модель загружена в LMStudio
- Проверьте имя модели в запросе
- Перезапустите сервер LMStudio

### Медленный ответ:
- Используйте GPU offload (если есть NVIDIA карта)
- Уменьшите `max_tokens` до 256 для быстрых ответов
- Увеличьте `temperature` до 0.8 для более быстрых генераций

### Ошибка "Out of memory":
- Уменьшите контекст (`Context Length`)
- Используйте меньшую модель (например, Llama3-8B вместо 70B)
- Закройте другие программы, использующие память

## 📚 Дополнительные ресурсы

- [Официальная документация LMStudio](https://lmstudio.ai/docs)
- [HuggingFace - Llama3 модели](https://huggingface.co/meta-Llama)
- [GGUF формат моделей](https://github.com/ggerganov/ggml/blob/master/docs/gguf.md)

## 🎯 Рекомендуемые конфигурации

### Для начинающих:
- **Модель**: Llama3-8B-Instruct (GGUF, Q4_K_M)
- **Порт**: 1234
- **Context Length**: 2048
- **Temperature**: 0.7

### Для продвинутых пользователей:
- **Модель**: Llama3-70B-Instruct (GGUF, Q4_K_M)
- **Порт**: 1234
- **Context Length**: 4096
- **Temperature**: 0.8

### Для максимальной скорости:
- **Модель**: Llama3-8B-Instruct (GGUF, Q5_K_M)
- **GPU Offload**: all layers
- **Context Length**: 2048
- **Batch Size**: 1024
