# 🎮 GamePulse - Умное приложение для подбора игр и апгрейда ПК

GamePulse — это кроссплатформенное мобильное приложение, которое помогает пользователям:
- 🎯 Подбирать видеоигры, подходящие под характеристики их ПК
- 📊 Определять ожидаемую производительность (FPS) в играх
- 🔧 Получать рекомендации по апгрейду слабых компонентов
- 🤖 Получать персональные ИИ-рекомендации игр

## 📋 Технологии

### Frontend
- **Flutter 3.0+** - кроссплатформенный фреймворк
- **Provider** - управление состоянием
- **HTTP** - работа с API
- **Shared Preferences** - локальное хранилище
- **Cached Network Image** - кеширование изображений

### Backend
- **Node.js + Express** - REST API
- **MongoDB** - база данных
- **JWT** - аутентификация
- **BCrypt** - хеширование паролей

## 🚀 Быстрый старт

### Предварительные требования

Убедитесь, что у вас установлено:
- **Node.js** (v16 или выше)
- **MongoDB** (v5 или выше)
- **Flutter** (v3.0 или выше)
- **Dart SDK**

### 1. Клонирование репозитория

```bash
git clone <repository-url>
cd gamepulse
```

### 2. Установка и запуск Backend

```bash
# Переход в папку backend
cd backend

# Установка зависимостей
npm install

# Создание файла .env
cp .env.example .env

# Редактирование .env файла (при необходимости)
# nano .env

# Запуск MongoDB (если еще не запущена)
# mongod

# Заполнение базы данных тестовыми данными
node seedData.js

# Запуск сервера
npm start
```

Сервер будет запущен на `http://localhost:5000`

#### Структура .env файла

```env
PORT=5000
MONGODB_URI=mongodb://localhost:27017/gamepulse
JWT_SECRET=your_jwt_secret_key_change_this_in_production
NODE_ENV=development
```

### 3. Установка и запуск Flutter приложения

```bash
# Возврат в корневую директорию
cd ..

# Установка зависимостей Flutter
flutter pub get

# Проверка доступных устройств
flutter devices

# Запуск на эмуляторе/устройстве
flutter run

# Или для конкретной платформы:
# flutter run -d chrome      # Web
# flutter run -d android     # Android
# flutter run -d ios         # iOS (только на macOS)
```

### 4. Настройка API URL

По умолчанию приложение подключается к `http://localhost:5000/api`.

Для использования на реальных устройствах измените базовый URL в файле:
`lib/services/api_service.dart` (строка 9):

```dart
// Замените на реальный IP вашего компьютера
static const String baseUrl = 'http://192.168.1.100:5000/api';
```

Для Android эмулятора используйте:
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
```

## 📱 Основные функции

### Для пользователей

1. **Регистрация и вход**
   - Email + пароль
   - JWT аутентификация
   - Автоматический вход

2. **Мой ПК**
   - Заполнение характеристик (CPU, GPU, RAM, Storage)
   - Просмотр сохраненной конфигурации
   - Редактирование параметров

3. **Каталог игр**
   - Поиск по названию
   - Фильтрация по жанрам
   - Отображение рейтингов

4. **Детальная информация об игре**
   - Описание и скриншоты
   - Системные требования (мин/рек)
   - Автоматический расчет совместимости
   - Прогноз FPS
   - Добавление в избранное

5. **Рекомендации апгрейда**
   - Анализ текущей конфигурации
   - Определение слабых компонентов
   - Рекомендации замены с ценами
   - Оценка прироста производительности

6. **ИИ-рекомендации**
   - Персональные подборки игр
   - Учет избранных игр и жанров
   - Случайные рекомендации
   - Лайки/дизлайки для улучшения рекомендаций

7. **Профиль**
   - Просмотр личных данных
   - Статистика избранного
   - Переключение темы (светлая/темная)
   - Выход из аккаунта

## 🗂️ Структура проекта

```
gamepulse/
├── backend/              # Backend (Node.js + Express)
│   ├── config/          # Конфигурация БД
│   ├── controllers/     # Контроллеры API
│   ├── middlewares/     # Middleware (auth)
│   ├── models/          # Модели MongoDB
│   ├── routes/          # Маршруты API
│   ├── server.js        # Точка входа
│   ├── seedData.js      # Заполнение тестовыми данными
│   └── package.json
│
└── lib/                 # Frontend (Flutter)
    ├── models/          # Модели данных
    ├── providers/       # State management
    ├── screens/         # Экраны приложения
    ├── services/        # API и Auth сервисы
    ├── widgets/         # Переиспользуемые виджеты
    └── main.dart        # Точка входа
```

## 🔌 API Endpoints

### Аутентификация
- `POST /api/auth/register` - Регистрация
- `POST /api/auth/login` - Вход
- `GET /api/auth/verify` - Проверка токена

### Пользователи
- `GET /api/users/me` - Получить профиль
- `PUT /api/users/profile` - Обновить профиль
- `PUT /api/users/pc` - Обновить характеристики ПК
- `POST /api/users/favorites` - Добавить в избранное
- `DELETE /api/users/favorites/:id` - Удалить из избранного
- `PUT /api/users/theme` - Обновить тему

### Игры
- `GET /api/games` - Получить все игры
- `GET /api/games/:id` - Получить игру по ID
- `GET /api/games/compatible` - Получить совместимые игры

### Апгрейды
- `GET /api/upgrades/analysis` - Анализ системы
- `GET /api/upgrades/:component` - Рекомендации по компоненту

### ИИ-рекомендации
- `POST /api/ai/recommendations` - Получить рекомендации
- `GET /api/ai/random` - Случайная рекомендация
- `POST /api/ai/like` - Лайкнуть игру
- `POST /api/ai/dislike` - Дизлайкнуть игру

## 🧪 Тестирование

### Backend
```bash
cd backend

# Тестовый запрос
curl http://localhost:5000
```

### Flutter
```bash
# Запуск тестов
flutter test

# Анализ кода
flutter analyze
```

## 📦 Сборка production версии

### Flutter (Android)
```bash
flutter build apk --release          # APK
flutter build appbundle --release    # AAB для Google Play
```

### Flutter (iOS)
```bash
flutter build ios --release
```

### Flutter (Web)
```bash
flutter build web --release
```

### Backend
```bash
cd backend

# Установка production зависимостей
npm install --production

# Запуск с PM2
npm install -g pm2
pm2 start server.js --name gamepulse-api
```

## 🛠️ Разработка

### Добавление новых игр

Отредактируйте `backend/seedData.js` и добавьте данные, затем:

```bash
cd backend
node seedData.js
```

### Изменение стилей

Темы настраиваются в `lib/providers/theme_provider.dart`

### Добавление новых экранов

1. Создайте файл в `lib/screens/`
2. Добавьте навигацию из существующих экранов
3. Обновите провайдеры при необходимости

## 🐛 Устранение неполадок

### Backend не запускается
- Проверьте, запущена ли MongoDB: `mongod --version`
- Убедитесь, что порт 5000 свободен
- Проверьте `.env` файл

### Flutter не подключается к API
- Убедитесь, что backend запущен
- Проверьте правильность API URL в `api_service.dart`
- Для Android эмулятора используйте `10.0.2.2` вместо `localhost`

### Ошибки при flutter pub get
```bash
flutter clean
flutter pub get
```

## 📄 Лицензия

MIT License

## 👥 Команда

Разработано с ❤️ для геймеров

## 🔗 Ссылки

- [Flutter Documentation](https://docs.flutter.dev/)
- [Express.js Documentation](https://expressjs.com/)
- [MongoDB Documentation](https://docs.mongodb.com/)

---

**Приятной игры! 🎮**
