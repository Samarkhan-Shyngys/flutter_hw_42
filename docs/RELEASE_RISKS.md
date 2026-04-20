# Релизные риски и план отката (1 страница)

**Версия:** 1.0.0 (versionCode 1) · **Дата:** 2026‑04‑20 · **Ответственный:** @Samarkhan‑Shyngys

## Релизные баги / риски

| # | Риск | Вероятность | Влияние | Митигация |
|---|---|---|---|---|
| 1 | AAB подписан **не** upload‑ключом → Play отклонит | низкая | блокер | Пред‑релизная проверка `jarsigner -verify`; пароль key.properties берётся из менеджера секретов |
| 2 | `versionCode` не увеличен → Play отвергнет загрузку | средняя | блокер | Pre‑push hook / CI step сверяет `pubspec.yaml` с последним опубликованным versionCode |
| 3 | R8/ProGuard удаляет нужные классы (reflection / plugins) | средняя | крэш на старте release‑сборки | `proguard-rules.pro` держит Flutter embedding; обязательный smoke‑тест release build перед загрузкой |
| 4 | Permission запрашивается без rationale → Play policy violation | средняя | отказ в публикации | In‑app dialog с `permission_*_rationale` строками **до** `p.request()`; чеклист в PR‑review |
| 5 | Неправильный `applicationId` (`com.example.hw42` вместо prod) | низкая | не загрузится в существующий листинг | Проверка `applicationId` в чеклисте; разные build flavors для dev/prod |
| 6 | Data Safety форма в Play не соответствует AndroidManifest | средняя | warning/отказ | При каждом изменении permissions обновляем форму одновременно с PR |
| 7 | Splash / icon выглядят битыми на Android 12+ (adaptive) | средняя | косметика, но заметно | Smoke на эмуляторе Android 12 и устройстве Android 14 перед promote в alpha |
| 8 | Крэш у узкого процента устройств (старые Android, специфичный OEM) | средняя | локальное падение KPI | Staged rollout 10% → 50% → 100%; мониторинг Crashlytics |
| 9 | Рост APK >20% от baseline → Play медленнее одобряет, пользователи жалуются на трафик | низкая | UX | Проверка размера в CI (`du -sh app-release.aab`) перед загрузкой |
| 10 | Токены / ключи попали в AAB через `assets/` | низкая | security блокер | `.gitignore` + ревью `assets/`, `dotenv` не коммитится |

## План отката (rollback)

Триггер отката — любой из:
- Crashlytics показывает crash‑free rate <99.0% на новой версии в течение 2 часов после начала rollout.
- Critical bug report от ≥3 независимых тестеров / пользователей.
- Play / юридические требования.

### Шаги

1. **Остановить rollout.** Play Console → Production → Releases overview → **Halt rollout**. Новые пользователи перестают получать новую версию сразу.
2. **Коммуникация.** В тестерский канал / Slack: короткое сообщение «Откатываем 1.0.1 из‑за X, ETA фикс Y». Отметить ответственного.
3. **Диагностика.** Снять stacktrace из Crashlytics, воспроизвести локально. Решение в течение 24 ч: **fix‑forward** или **full rollback**.
4. **Fix‑forward** (предпочтительно):
   - Ветка `hotfix/1.0.2`.
   - `versionCode +1`, `versionName` → `1.0.2`.
   - Прогнать `RELEASE_CHECKLIST.md`.
   - Загрузить в Internal testing, затем сразу в Production с **staged rollout 5%**.
5. **Full rollback** (только если fix‑forward невозможен):
   - Play **не умеет** откатить до предыдущей версии автоматически. Выложить **предыдущий AAB с новым versionCode** (`versionName` = прошлый, `versionCode` = prev+2).
   - Release notes: «1.0.3 — откат до поведения 1.0.0 на время расследования».
6. **Post‑mortem.** В течение 5 рабочих дней: таймлайн, корневая причина, что добавить в чеклист, что в автотесты.

## Кто что делает

| Роль | Человек | Что делает при инциденте |
|---|---|---|
| Release manager | @Samarkhan‑Shyngys | Принимает решение halt/rollback, коммуникация |
| On‑call dev | тот же | Диагностика, hotfix, релиз |
| QA | — | Smoke‑тест hotfix до загрузки |

## Контрольные точки до рассылки тестерам

- [ ] Smoke release build на **реальном** Android‑устройстве.
- [ ] Проверены permissions: прошёл rationale → OS dialog → записал отказ без крэша.
- [ ] Включён staged rollout (даже для internal можно деплоить волнами через версии).
- [ ] Crashlytics подключён и виден в Play Console.
