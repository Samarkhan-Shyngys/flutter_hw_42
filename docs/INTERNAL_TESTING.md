# Play Console — Internal Testing (релиз для тестеров)

Шаги для публикации первой внутренней сборки в Google Play Console.

## 1. Подготовка аккаунта
- [ ] Создан/активен Google Play Developer аккаунт (единоразовый взнос $25).
- [ ] Принято Developer Distribution Agreement и политика контента.
- [ ] Заполнены платёжные данные (для платных приложений / IAP — даже если их пока нет).

## 2. Создание приложения в Play Console
- [ ] Play Console → **Create app** →
      - App name: `hw42 Notes`
      - Default language: `English (United States)` или `Русский`
      - App or game: `App`
      - Free or paid: `Free`
      - Поставлены галочки о соответствии политикам и экспортным правилам.

## 3. Store listing (минимум, чтобы пройти валидацию)
- [ ] Short description (≤80 символов).
- [ ] Full description (≤4000 символов).
- [ ] Приложение‑иконка 512×512 PNG (без alpha).
- [ ] Feature graphic 1024×500.
- [ ] Минимум 2 скриншота телефона.
- [ ] Категория, теги, email для связи.
- [ ] **Privacy Policy URL** (обязательно для приложений, запрашивающих permissions).

## 4. App content (anketa)
- [ ] **Privacy Policy** — URL добавлен.
- [ ] **Ads** — указано, есть ли реклама.
- [ ] **App access** — если приложение требует логина, дать тестовые креды рецензенту.
- [ ] **Content rating** — пройдён опросник, получен рейтинг.
- [ ] **Target audience** — выбран возрастной диапазон.
- [ ] **News app** — обычно *No*.
- [ ] **Data safety** — заполнено по фактическим permissions:
      - Camera → Photos/Videos (not collected, processed locally).
      - Photos → Photos (user‑initiated, optional).
      - Notifications → App activity (user‑initiated).
- [ ] **Government apps / COVID / financial** — *No*, если не применимо.

## 5. Internal testing track
- [ ] Play Console → **Testing** → **Internal testing** → **Create new release**.
- [ ] Загружен AAB (`build/app/outputs/bundle/release/app-release.aab`).
- [ ] Release name: например `1.0.0 (1)` — совпадает с `versionName+versionCode`.
- [ ] Release notes (What's new) — короткий changelog на языках store listing.
- [ ] **Save** → **Review release** → **Start rollout to Internal testing**.

## 6. Тестеры
- [ ] Создан **Email list** в Internal testing tab: добавлены Gmail‑адреса тестеров (максимум 100).
- [ ] Разослан **opt‑in link** тестерам — они должны принять приглашение Gmail‑аккаунтом, привязанным к Play.
- [ ] Тестеры ставят приложение из Play Store по ссылке. Проверяем:
      - [ ] Иконка и splash отображаются корректно на Android 12+ и ≤11.
      - [ ] Запрос permissions показывает in‑app rationale, затем OS dialog.
      - [ ] Отказ от permission не крешит приложение.
      - [ ] Уведомления приходят (если POST_NOTIFICATIONS разрешено).

## 7. Что делать при проблемах
- Если сборка отклонена автоматической проверкой Play — ошибка приходит на почту разработчика (обычно: AndroidManifest permission без объяснения, отсутствие Privacy Policy, использование sensitive permissions без апрува).
- Если версия уже на Internal — можно загрузить новую с `versionCode` +1 без задержки.
- **Нельзя** перезалить одну и ту же `versionCode` — Play отвергнет.

## 8. Продвижение на следующие tracks
После успешного внутреннего тестирования:
`Internal testing` → `Closed testing (alpha)` → `Open testing (beta)` → `Production`.
Каждый шаг — отдельная проверка Google (обычно 1–7 дней).
