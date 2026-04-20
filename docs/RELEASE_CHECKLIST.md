# Android Release Build — чеклист

## 0. Версионирование
- [ ] `pubspec.yaml` → поле `version: <name>+<code>` обновлено (`1.0.0+1`).
      `<name>` — строка для пользователя; `<code>` — целое, **строго монотонно возрастает** для каждой загрузки в Play.
- [ ] `versionName` / `versionCode` в `android/app/build.gradle` читаются из Flutter (`flutter.versionCode` / `flutter.versionName`) — **не** захардкожены.

## 1. Application ID
- [ ] `applicationId` в `android/app/build.gradle` равен продовому (`kz.samarkhan.hw42`).
- [ ] При необходимости задан `applicationIdSuffix` для debug/staging (не обязательно для hw42, но полезно).

## 2. Keystore (подпись)
- [ ] Keystore сгенерирован один раз и **сохранён в безопасном месте** (iCloud Keychain / 1Password / LastPass, **не** в репозитории):
      ```
      keytool -genkey -v -keystore ~/hw42-upload-key.jks \
          -keyalg RSA -keysize 2048 -validity 10000 -alias upload
      ```
- [ ] Файл `android/key.properties` создан локально по шаблону `android/key.properties.example`.
- [ ] `android/key.properties` и `*.jks` прописаны в `.gitignore` (проверено `git status`).
- [ ] `android/app/build.gradle` содержит `signingConfigs.release { ... }`, читающий `key.properties`, и `buildTypes.release.signingConfig = signingConfigs.release`.
- [ ] Пароли хранятся не в открытом тексте в CI — используется GitHub Actions Secrets / Play Console service account.

## 3. Сборка
- [ ] Запущено `flutter clean && flutter pub get`.
- [ ] Команда сборки AAB:
      ```
      flutter build appbundle --release
      ```
- [ ] Артефакт: `build/app/outputs/bundle/release/app-release.aab`.
- [ ] Проверено, что AAB подписан upload‑ключом:
      ```
      jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
      ```
- [ ] Размер AAB разумный (см. baseline в предыдущем релизе; при росте >20% — разобраться).

## 4. Play App Signing
- [ ] В Play Console включён **Play App Signing**. Upload‑ключ хранится у разработчика, **app signing key** — у Google.
- [ ] При первой заливке загружен сертификат upload‑ключа (`keytool -export -alias upload ...`), либо доверено автогенерации Google.

## 5. R8 / ProGuard
- [ ] `minifyEnabled true` и `shrinkResources true` включены для `release`.
- [ ] `proguard-rules.pro` содержит keep‑правила для Flutter embedding и любых reflect/plugins (см. `android/app/proguard-rules.pro`).
- [ ] APK/AAB протестирован на реальном устройстве в release‑режиме.

## 6. Иконки и splash
- [ ] `assets/icon/app_icon.png` (1024×1024, без alpha для iOS) обновлён.
- [ ] `assets/icon/app_icon_foreground.png` для adaptive icon.
- [ ] `dart run flutter_launcher_icons` — сгенерированы все `mipmap-*` и iOS AppIcon.
- [ ] `dart run flutter_native_splash:create` — обновлён splash; проверено на Android 12+ и старше.

## 7. Permissions & privacy
- [ ] `AndroidManifest.xml` содержит только те `uses-permission`, которые реально нужны (camera / photos / notifications).
- [ ] Для каждого permission показан in‑app rationale **до** системного диалога.
- [ ] `strings.xml` содержит тексты rationale; локализован минимум для `ru`.
- [ ] `ios/Runner/Info.plist` содержит `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSUserNotificationsUsageDescription` с честными короткими описаниями.
- [ ] В Play Console заполнена форма **Data Safety** — совпадает с фактическими permissions.
- [ ] Ссылка на **Privacy Policy** указана в Play Listing.

## 8. Финальные проверки перед загрузкой
- [ ] `flutter test` — зелёный.
- [ ] `flutter analyze` — чисто.
- [ ] Smoke‑тест release‑сборки на физическом устройстве (Android) — icon, splash, вход в приложение, ключевой сценарий, запрос permission.
- [ ] Crashlytics / analytics инициализируется только в release (если используется).
- [ ] `log`/`print` не шлют PII; debug‑экраны скрыты в release.
