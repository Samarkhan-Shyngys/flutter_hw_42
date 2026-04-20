# hw42 — Release prep: подпись, иконки, splash, permissions, internal testing

Домашнее задание про подготовку к релизу Android. Приложение минимальное — основной артефакт здесь это **конфигурация сборки** и **документы** в `docs/`.

## Что сделано

- **Release build (Android).** `pubspec.yaml` → `version: 1.0.0+1` (versionName/versionCode). `android/app/build.gradle` подписан через keystore из `android/key.properties` (шаблон в `key.properties.example`). R8/ProGuard включены, есть `proguard-rules.pro`. `key.properties` и `*.jks` — в `.gitignore`.
- **Иконки.** `flutter_launcher_icons` (см. секцию в `pubspec.yaml`). Исходник — `assets/icon/app_icon.png` (1024×1024), для adaptive icon — `app_icon_foreground.png` + background `#0F766E`. Сгенерированы все `mipmap-*` и iOS AppIcon.
- **Splash.** `flutter_native_splash` с поддержкой Android 12+ spec; сгенерированы `values/styles.xml` и `values-v31/styles.xml`.
- **Permissions + privacy.** `AndroidManifest.xml` — camera, photos (READ_MEDIA_IMAGES + legacy READ_EXTERNAL_STORAGE с `maxSdkVersion=32`), POST_NOTIFICATIONS. Тексты rationale — `strings.xml` (`en` и `ru`). iOS — `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` / `NSUserNotificationsUsageDescription` в `Info.plist`.
- **Pre‑permission UI.** `lib/main.dart` показывает in‑app rationale **до** системного диалога (требование Play policy). `permission_handler` вызывается после подтверждения пользователя.
- **Документы (1 страница каждый):**
  - [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) — чеклист Android release build + подпись.
  - [`docs/INTERNAL_TESTING.md`](docs/INTERNAL_TESTING.md) — Play Console internal testing end‑to‑end.
  - [`docs/RELEASE_RISKS.md`](docs/RELEASE_RISKS.md) — релизные баги/риски и план отката.

## Структура

```
hw42/
├── lib/main.dart                      # минимальный UI: 3 кнопки, запрашивающие разрешения
├── assets/icon/
│   ├── app_icon.png                   # 1024×1024 исходник для launcher icons
│   └── app_icon_foreground.png        # для adaptive icon (foreground)
├── pubspec.yaml                       # version, flutter_launcher_icons, flutter_native_splash
├── android/
│   ├── key.properties.example         # шаблон для signing
│   └── app/
│       ├── build.gradle               # signingConfigs.release + R8 + ProGuard
│       ├── proguard-rules.pro         # keep‑правила Flutter
│       └── src/main/
│           ├── AndroidManifest.xml    # permissions (camera, photos, notifications)
│           └── res/values/strings.xml # app_name + privacy rationale (en/ru)
├── ios/Runner/Info.plist              # NSCameraUsageDescription и др.
└── docs/
    ├── RELEASE_CHECKLIST.md
    ├── INTERNAL_TESTING.md
    └── RELEASE_RISKS.md
```

## Запуск и сборка

```bash
flutter pub get

# регенерация иконок/сплэша после замены PNG
dart run flutter_launcher_icons
dart run flutter_native_splash:create

# локальный запуск
flutter run

# release AAB для Play
flutter build appbundle --release
# артефакт: build/app/outputs/bundle/release/app-release.aab
```

Перед первой сборкой:

```bash
keytool -genkey -v -keystore ~/hw42-upload-key.jks \
    -keyalg RSA -keysize 2048 -validity 10000 -alias upload

cp android/key.properties.example android/key.properties
# отредактируй пути и пароли в android/key.properties
```

## Проверка подписи

```bash
jarsigner -verify -verbose -certs \
    build/app/outputs/bundle/release/app-release.aab | grep -i -E 'signed|unsigned'
```

## Что НЕ в репозитории (намеренно)

- `android/key.properties` — пароли и путь к keystore.
- `*.jks`, `*.keystore` — сами ключи.
- `coverage/`, `build/`, `.dart_tool/` — артефакты.
