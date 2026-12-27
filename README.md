# Библиотека (Open Library) — Финальный проект Flutter

**Вариант:** 4. Библиотека (Open Library)

Мобильное приложение на Flutter для просмотра каталога книг по запросу `flutter`, поиска по названию, просмотра подробной информации и сохранения избранных книг на устройстве.

## Реализованные требования

- Загрузка данных из **Open Library API** с помощью **Dio**.
- Состояния **загрузки**, **ошибки** (с кнопкой «Повторить») и **пустого списка**.
- **Главный экран** со списком книг (обложка, название, автор, год издания) и **поиском по названию**.
- **Экран деталей** (`/works/{id}.json`): обложка, название, автор, год издания, описание и темы.
- **Избранное**: добавление/удаление с карточки и экрана деталей, хранение в **SharedPreferences**, отдельный экран с вкладкой в нижней навигации и счётчиком.
- Чистая многослойная архитектура: `data` / `domain` / `presentation`.
- Материальный интерфейс Material 3 с поддержкой светлой и тёмной тем.

## Используемые API

- Список книг: `https://openlibrary.org/search.json?q=flutter&limit=30`
- Детали книги: `https://openlibrary.org/works/{id}.json`
- Обложки: `https://covers.openlibrary.org/b/id/{cover_i}-M.jpg`

## Структура проекта

```text
lib/
  main.dart
  data/
    datasources/
      book_remote_datasource.dart     # Dio: запросы к Open Library
      favorites_local_datasource.dart # SharedPreferences: локальное хранение
    models/
      book_model.dart                 # Сериализация/десериализация книги
      book_detail_model.dart          # Парсинг деталей (/works/{id}.json)
    repositories/
      book_repository_impl.dart
      favorites_repository_impl.dart
  domain/
    entities/
      book.dart
      book_detail.dart
    repositories/
      book_repository.dart
      favorites_repository.dart
  presentation/
    state/
      books_controller.dart
      favorites_controller.dart
    screens/
      home_shell.dart
      books_screen.dart
      book_detail_screen.dart
      favorites_screen.dart
    widgets/
      book_card.dart
      book_cover.dart
      state_views.dart
```

## Запуск проекта

```bash
flutter pub get
flutter run
```

## Тестирование и анализ

```bash
flutter analyze
flutter test
```

## Сдача проекта

1. Создайте репозиторий на GitHub и запушьте проект.
2. Сделайте 3–4 скриншота экранов:
   - Главный экран со списком книг
   - Экран поиска по названию
   - Экран деталей книги
   - Экран «Избранное»
3. В LMS прикрепите ссылку на репозиторий, скриншоты и укажите **Вариант 4**.
