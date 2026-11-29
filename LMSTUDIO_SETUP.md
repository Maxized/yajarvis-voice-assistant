# 🧠 Настройка LLM (Llama3 через LMStudio)

## 📋 Обзор

Этот документ содержит подробную инструкцию по настройке локального LLM для голосового помощника.

## 🎯 Выбор модели

### Рекомендуемые модели:

| Модель | Размер | RAM | GPU VRAM | Скорость | Качество |
|--------|--------|-----|----------|----------|----------|
| **Llama3-8B-Instruct** | 4.7 GB | 6 GB | 2 GB | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Mistral-7B-Instruct | 4.1 GB | 5 GB | 1.5 GB | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Phi-3-mini-instruct | 2.0 GB | 3 GB | 1 GB | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |

### Моя рекомендация: **Llama3-8B-Instruct**

**Почему:**
- ✅ Отличное качество ответов
- ✅ Поддержка русского языка
- ✅ Хорошая скорость работы
- ✅ Активное сообщество и поддержка

## 🚀 Установка LMStudio

### Шаг 1: Скачивание LMStudio

1. Перейдите на [официальный сайт](https://lmstudio.ai/)
2. Скачайте версию для вашей ОС:
   - **Windows**: `LM Studio Setup.exe`
   - **Linux**: `.deb` или `.rpm` пакет
   - **macOS**: `.dmg` файл

### Шаг 2: Установка

```bash
# Windows (через установщик)
# Запустите скачанный файл и следуйте инструкциям

# Linux (через терминал)
sudo apt install ./lmstudio_*.deb
# или
sudo rpm -ivh lmstudio-*.rpm
```

### Шаг 3: Первый запуск

1. Откройте LMStudio
2. Нажмите **Download Model** в левой панели
3. В поиске введите: `llama3`
4. Выберите модель от `meta` (рекомендуется)
5. Нажмите **Download**

## 📥 Скачивание модели Llama3-8B-Instruct

### Вариант 1: Через LMStudio UI (Рекомендуется)

1. Откройте LMStudio
2. Перейдите во вкладку **Models** (слева)
3. Нажмите **Download Model**
4. В поиске введите: `llama3-8b-instruct`
5. Выберите модель от `meta` или `bartowski`
6. Нажмите **Download**

### Вариант 2: Через HuggingFace

```bash
# Скачать через huggingface-cli
huggingface-cli download meta-llama/Meta-Llama-3-8B-Instruct --local-dir models/llama3-8b-instruct

# Или вручную с сайта https://huggingface.co/meta-llama/Meta-Llama-3-8B-Instruct
```

### Вариант 3: Скачать готовый GGUF файл

Рекомендуемые источники:

1. **bartowski** (рекомендуется):
   - URL: `https://huggingface.co/bartowski/Llama-3-8B-Instruct-GGUF`
   - Файл: `Llama-3-8B-Instruct-Q4_K_M.gguf` (~5 GB)

2. **MaziyarPanahi**:
   - URL: `https://huggingface.co/MaziyarPanahi/Llama-3-8B-Instruct-GGUF`
   - Файл: `llama-3-8b-instruct-q4_k_m.gguf` (~5 GB)

### Команда для скачивания (через wget):

```bash
# Скачать Q4_K_M (баланс качества и размера)
wget https://huggingface.co/bartowski/Llama-3-8B-Instruct-GGUF/resolve/main/Llama-3-8B-Instruct-Q4_K_M.gguf -O models/llama3-8b-instruct/Q4_K_M.gguf

# Скачать Q5_K_M (лучшее качество)
wget https://huggingface.co/bartowski/Llama-3-8B-Instruct-GGUF/resolve/main/Llama-3-8B-Instruct-Q5_K_M.gguf -O models/llama3-8b-instruct/Q5_K_M.gguf

# Скачать Q8_0 (максимальное качество)
wget https://huggingface.co/bartowski/Llama-3-8B-Instruct-GGUF/resolve/main/Llama-3-8B-Instruct-Q8_0.gguf -O models/llama3-8b-instruct/Q8_0.gguf
```

## ⚙️ Настройка LMStudio

### Шаг 1: Запуск сервера API

1. Откройте LMStudio
2. Перейдите во вкладку **Local Server** (справа)
3. Убедитесь, что выбранная модель активна
4. Нажмите **Start Server**

### Шаг 2: Проверка подключения

Откройте терминал и выполните:

```bash
# Проверить доступность сервера
curl http://localhost:1234/v1/models

# Ожидаемый ответ:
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

### Шаг 3: Настройка параметров сервера

В LMStudio можно настроить следующие параметры:

| Параметр | Значение | Описание |
|----------|----------|----------|
| **Port** | `1234` | Порт для API |
| **Model** | `llama3-8b-instruct.gguf` | Путь к модели |
| **Context Length** | `4096` | Длина контекста (токенов) |
| **GPU Offload** | `Auto` | Количество слоев на GPU |

## 🔧 Настройка параметров LLM

### Рекомендуемые параметры для голосового помощника:

```json
{
  "model": "llama3-8b-instruct",
  "temperature": 0.7,
  "max_tokens": 512,
  "top_p": 0.9,
  "repeat_penalty": 1.1,
  "presence_penalty": 0.1,
  "frequency_penalty": 0.1
}
```

### Описание параметров:

| Параметр | Значение | Описание |
|----------|----------|----------|
| `temperature` | `0.7` | Температура генерации (0.0-1.0) |
| `max_tokens` | `512` | Максимальная длина ответа в токенах |
| `top_p` | `0.9` | Вероятность выбора токенов (nucleus sampling) |
| `repeat_penalty` | `1.1` | Штраф за повторение слов |
| `presence_penalty` | `0.1` | Поощрение новых тем |
| `frequency_penalty` | `0.1` | Снижение частоты повторяющихся токенов |

### Пример запроса с параметрами:

```bash
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {
        "role": "system",
        "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу."
      },
      {
        "role": "user",
        "content": "Что такое Docker?"
      }
    ],
    "temperature": 0.7,
    "max_tokens": 512,
    "top_p": 0.9,
    "repeat_penalty": 1.1
  }'
```

## 🎯 Оптимизация производительности

### Для CPU (без GPU):

```json
{
  "n_gpu_layers": 0,
  "main_gpu": -1,
  "gpu_split": [0],
  "threads": 4,
  "batch_size": 1,
  "flash_attn": false
}
```

### Для GPU (NVIDIA):

```json
{
  "n_gpu_layers": -1,
  "main_gpu": 0,
  "gpu_split": [1],
  "threads": 2,
  "batch_size": 1,
  "flash_attn": true
}
```

### Для Apple Silicon (M1/M2):

```json
{
  "n_gpu_layers": -1,
  "device_type": "metal",
  "threads": 4,
  "batch_size": 1
}
```

## 📊 Сравнение квантований

| Квантование | Размер | Качество | RAM | Рекомендация |
|-------------|--------|----------|-----|--------------|
| **Q8_0** | ~5.2 GB | ⭐⭐⭐⭐⭐ | 7 GB | Максимальное качество |
| **Q5_K_M** | ~4.1 GB | ⭐⭐⭐⭐ | 5 GB | Баланс (рекомендуется) |
| **Q4_K_M** | ~3.8 GB | ⭐⭐⭐⭐ | 4.5 GB | Хороший баланс |
| **Q3_K_M** | ~3.2 GB | ⭐⭐⭐ | 3.5 GB | Минимальные требования |

## 🧪 Тестирование модели

### Пример диалога:

```bash
# Приветствие
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник."},
      {"role": "user", "content": "Привет!"}
    ]
  }'

# Вопрос о погоде (LLM не знает реальную погоду, но может дать общий ответ)
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник."},
      {"role": "user", "content": "Какая сегодня погода в Москве?"}
    ]
  }'

# Запрос на решение задачи
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник. Помогай с задачами."},
      {"role": "user", "content": "Решите уравнение: 2x + 5 = 15"}
    ]
  }'

# Факты и информация
curl -X POST http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3-8b-instruct",
    "messages": [
      {"role": "system", "content": "Ты полезный голосовой помощник."},
      {"role": "user", "content": "Кто такой Илон Маск?"}
    ]
  }'
```

## 🐛 Troubleshooting

### Ошибка: `Model not found`

**Решение**:
1. Убедитесь, что модель загружена в LMStudio
2. Проверьте путь к модели в настройках сервера
3. Перезапустите сервер

### Ошибка: `Out of memory`

**Решение**:
```bash
# Уменьшите размер контекста
# В настройках LMStudio: Context Length → 2048

# Или используйте меньшее квантование
# Скачайте Q3_K_M вместо Q5_K_M
```

### Ошибка: `CUDA out of memory` (для GPU)

**Решение**:
```json
{
  "n_gpu_layers": 16,  // Уменьшите количество слоев на GPU
  "main_gpu": 0
}
```

### Медленная работа

**Решение**:
1. Убедитесь, что модель полностью загружена в память
2. Используйте GPU (если доступно)
3. Увеличьте количество потоков CPU: `threads = 4` или больше

## 📚 Дополнительные ресурсы

- [Официальная документация LMStudio](https://lmstudio.ai/docs)
- [HuggingFace Llama3](https://huggingface.co/meta-llama/Meta-Llama-3-8B-Instruct)
- [GGUF формат](https://github.com/ggerganov/ggml/blob/master/docs/gguf.md)

## 🎯 Примеры системных промптов

### Для голосового помощника:

```json
{
  "role": "system",
  "content": "Ты полезный голосовой помощник. Отвечай кратко и по делу. Твой ответ будет воспроизведен голосом, поэтому избегай длинных предложений."
}
```

### Для образовательного помощника:

```json
{
  "role": "system",
  "content": "Ты образовательный помощник. Объясняй сложные темы простым языком. Используй примеры и аналогии для лучшего понимания."
}
```

### Для технического помощника:

```json
{
  "role": "system",
  "content": "Ты технический помощник. Помогай с программированием, настройкой оборудования и решением технических задач. Будь точным и конкретным в ответах."
}
```

---

**Удачи в настройке LLM!** 🎉
