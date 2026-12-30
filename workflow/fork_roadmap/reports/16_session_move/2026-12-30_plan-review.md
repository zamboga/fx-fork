# Отчёт проверки стадии `plan-review` — задача 16

**Проверяющий:** Дятел-Ревизор (Kilo, foreground task «Сцена»)
**Дата проверки:** 2026-12-30
**Объект:** задача `fork_roadmap`, папка `fx-fork/workflow/fork_roadmap`
**Проверяемый файл:** `02_plan/16_session_move_between_projects.md` — 204 строки, 32 503 Б, изменён 2026-12-30 18:28:22; SHA-256 `771C0E19A18769DDB22F8A74B552D1BA0AA7368C99CDD0ED0CBF8A898C822B2D`; стадия `plan-review`.
**Версия:** явного поля версии в файле нет; версией принята редакция по mtime/размеру/hash выше.

## 1. Что проверялось

- Прочитан целиком `02_plan/16_session_move_between_projects.md` (204 строки), устав задачи `AGENTS.md`, `02_plan/fork_roadmap.md` (536 строк, задачи 1–15, их формулировки и статусы), `reports/2026-12-30_plan-review.md` (образец формата).
- Применён скилл `text-dedup-on-transfer` (правила 1–8): полнота смысловых единиц, отсутствие дублей и потерь, самодостаточность формулировок, точные имена/пути, пометка неполных перечислений, отсутствие подмены смысла.
- Сверены с исходниками `C:\MegaD\Soft\_VSCode\git_ai_agents\Kilo-Org\kilocode` (ветка `local/fx-usd-rub-cny`, HEAD `ed0d9eac70`, рабочее дерево чистое):
  - `packages/core/src/control-plane/move-session.ts` — `moveSession` (`:77-141`), проверка проекта (`:83-86`), `moveChanges`/git-патч (`:88-107`), публикация `Moved` (`:109-114`), откат изменений источника (`:116-140`);
  - `packages/schema/src/session-event.ts:76-85` — `Moved`; `packages/schema/src/location.ts:9-12` — `Location.Ref` (нет `projectID`);
  - `packages/core/src/session/projector.ts` — `sessionRow` (`:49-81`, включает `project_id`), `SessionV1.Updated` (`:255-262`), `Moved` (`:263-277`, включая `time_updated` `:271` и `SessionContextEpoch.reset` `:276`);
  - `packages/core/src/project.ts` — `remote` (`:73-79`), `resolve` (`:110-122`), `commit` (`:124-126`), сервис `ProjectDirectories` подключается (`:11,59`);
  - `packages/opencode/src/kilocode/session/model-usage.ts:123-170` — `family`, фильтры `project_id` в `:135`, `:142`, `:156`, `:163`;
  - `packages/opencode/src/kilocode/session/visibility.ts` — `decide` (`:55-71`), `forSessions` (`:73-89`), ключ `["session-visibility", sha256(id)]` (`:17`); `packages/opencode/src/storage/storage.ts:65` — путь `<storage>/<...key>.json`;
  - `packages/opencode/src/cli/cmd/import.ts:171-193,271-276` — вставка частей с ID из файла, пропуск при существующем ID, `Visibility.forget`, перезапись `projectID/directory/path`; `export.ts:289-294` — экспорт без перегенерации ID;
  - `packages/tui/src/component/dialog-move-session.tsx:73-92` (и `:128-132`) — список каталогов текущего `projectID`;
  - `packages/opencode/src/cli/cmd/session.ts:47-95` — `session list`/`delete`, `--all`;
  - `packages/core/src/database/database.ts:50-68` — `KILO_DB`, `KILO_DISABLE_CHANNEL_DB` (`"1"`/`"true"`), `kilo-<channel>.db`; `packages/core/src/installation/version.ts:8` — `InstallationChannel`.
- Read-only проверки `kilo.db` (`sqlite3 -readonly`, без записи): таблицы (включая `session_input`, `session_message`, `session_context_epoch`, `todo`, `session_share`, `kilo_board`, `kilo_board_message`, `kilo_session_billing`, `project_directory`); колонки `session` (`project_id`, `workspace_id`, `parent_id`, `directory`, `path`, `time_created`, `cost`); строки и счётчики сессий `ses_d38dea27ffferu9uwd0V8sPWf8`, `ses_d8031f458ffeU8ohkkYGUu26eS` (126 сообщений / 514 частей) и четырёх детей (`ses_d3d847984ffeZpBQpB7Gljd2Mf` 29/196, `ses_d3d7bfe21ffek2cAg0w4ZTx6Uz` 8/43, `ses_d3d5689ebffeQZSsnk5MF2heR5` 23/121, `ses_d3d4ba853ffeIW36KYC31WoBB1` 15/117, все с `parent_id = ses_d8031f458ffeU8ohkkYGUu26eS`); тестовые клоны (`ses_d390f5676ffeb5pWkDBIV6RzVV` в `git_plans`, id проекта `82aaa1bc28df4468af724845f9c7816c5818aecd`); task-metadata (`state.metadata` содержит `parentSessionId`, `sessionId`, `jobId` — 5 task-частей); наличие `kilo.db` и `kilo-local-fx-usd-rub-cny.db`; каталоги `C:\Temp\kilo` (файлы экспорта/импорта) и `%USERPROFILE%\.local\share\kilo\storage\session-visibility` (606 файлов); переписанные ID в `ses_d390f5676ffeb5pWkDBIV6RzVV.import.git_plans.20261230.json`.
- GitHub (веб, 2026-12-30): issue #17190 — open, workaround `{"organization": null}` подтверждён; PR #17206 — **closed без слияния** (`state: closed`, `merged: false`, `closed_at: 2026-12-21T19:14:35Z`).
- Секреты: поиск по шаблонам `api_key`, `Bearer`, `ghp_`, `sk-…`, `password`, `secret`, `token =` — реальных значений нет, только ложные срабатывания на слова «токены»/«tokens»; `auth.json`/ключи не читались.
- Проверено отсутствие противоречий с `02_plan/fork_roadmap.md`: задача 16 — новый файл, задачи 1–15 не задеты, упоминание `fork_roadmap.md` в границах и 16.7 согласовано с его статусом.

## 2. Критерий проверки

- Полнота по контексту: проблема, цель, границы, подзадачи 16.1–16.7 с целями/действиями/критериями/сложностью, реестр и порядок, зависимости, риски, решения, открытые вопросы, источники.
- Корректность и квалификация ссылок: полные пути/имена, существующие файлы/строки, ссылки на другие файлы и задачи с указанием файла; отсутствие ссылок на несуществующие пункты.
- Фактическая точность утверждений о коде/БД/поведении — выборочная сверка с исходниками и read-only БД.
- Отсутствие внутренних противоречий и конфликтов с задачами 1–15.
- Отсутствие секретов и лишних изменений.
- Вердикт: `принято` / `принято с замечаниями` / `не принято`; гейт приёмки: Blockers = 0, Major = 0, Minor ≤ 3 допустимо, Nit не блокируют.

## 3. Вердикт

**Принято с замечаниями.** Blockers — 0, Major — 0, Minor — 3, Nit — 7.

План полон и самодостаточен: проблема, цель, границы, подзадачи 16.1–16.7, реестр, «Принятые решения», «Открытые вопросы» и «Источники» на месте; нумерация 16/16.1–16.7 не конфликтует с задачами 1–15 `fork_roadmap.md`; ключевые ссылки на код (`move-session.ts`, `session-event.ts`, `location.ts`, `projector.ts`, `project.ts`, `model-usage.ts`, `import.ts`, `dialog-move-session.tsx`, `session.ts`, `database.ts`) и данные БД (ID сессий, счётчики, `parent_id`, task-metadata, project id `git_plans`) подтверждены; секретов нет. Замечания — точечные фактические/формулировочные и одно устаревшее состояние PR; они не меняют архитектурного вывода плана, но три Minor стоит исправить до реализации.

## 4. Находки

| ID | Серьёзность | Где (раздел/строки) | Находка | Конкретное исправление |
|---|---|---|---|---|
| M-1 | Minor (факт) | «Источники» → GitHub/веб, стр. 184 | PR #17206 назван «Открытый фикс»; фактически он закрыт без слияния 2026-12-21 (`state: closed`, `merged: false`), исправление в апстрим не принято. Issue #17190 действительно открыт. | Заменить на «PR #17206 закрыт без слияния (2026-12-21); фикс в апстрим не принят, workaround `{"organization": null}` остаётся основным»; в 16.7/16.5 не полагаться на будущий апстрим-фикс. |
| M-2 | Minor (код) | «Паспорт, цель и границы», стр. 10 | Утверждение «проектор `Moved` обновляет только `directory/path/workspace_id`» неточно: `projector.ts:271` также пишет `time_updated`, а `:276` сбрасывает `SessionContextEpoch` (сброс упомянут в 16.2 и «Источниках», но «только» противоречит коду). | Заменить на «проектор `Moved` обновляет `directory/path/workspace_id/time_updated` и сбрасывает `SessionContextEpoch` (`projector.ts:263-277`)». |
| M-3 | Minor (противоречие) | 16.4, стр. 84 и 87; «Принятые решения», стр. 150; реестр стр. 138 | В 16.4 синтаксис CLI `[--with-subagents|--only-session]`, но тут же (стр. 87) и в решении (стр. 150) по умолчанию `includeSubagents = true`, поэтому `--with-subagents` избыточен и противоречит дефолту. Также стр. 87 отсылает спорный дефолт в «Открытые вопросы», но такого вопроса в таблице нет, а дефолт уже зафиксирован в стр. 150. | Оставить один непротиворечивый вариант: `[--only-session]` при дефолте «вся семья» (либо дефолт `false` + `--with-subagents`); синхронизировать стр. 84/87/150/реестр; строку про спорность убрать или добавить вопрос в «Открытые вопросы». |
| N-1 | Nit | «Источники», стр. 193 | `visibility.ts:73-89` подписан как `forSessions`/`decide`, но `decide` расположен в `:55-71`; диапазон `:73-89` покрывает только `forSessions`. | Указать `visibility.ts:55-89` — `decide` (`:55-71`) / `forSessions` (`:73-89`). |
| N-2 | Nit | «Источники», стр. 191 | `project.ts:110-128` подписан как `resolve`/`commit`: `resolve` — `:110-122`, `commit` — `:124-126`; строка 128 — `return Service.of(...)`. В стр. 10 диапазон `:110-122` верный. | Заменить на `project.ts:110-126` (`resolve` `:110-122`, `commit` `:124-126`). |
| N-3 | Nit | стр. 15; «Источники», стр. 192 | Фильтры `project_id` в `ModelUsage.family` перечислены как `:156,:163`, но в `ancestors`-CTE есть также `:135` и `:142`; неполное перечисление подано как полное (правило 7 скилла). | Писать «например, фильтры `project_id` в `:135,:142,:156,:163`» либо перечислить все четыре. |
| N-4 | Nit | «Паспорт», стр. 13 | «Клон через `kilo export` → новый `session.id`/`message.id`/`part.id` → `kilo import`» не упоминает шаг перезаписи ID в JSON до импорта: `export` выдаёт исходные ID (`export.ts:289-294`), `import` использует ID из файла и пропускает существующий (`import.ts:171-182,190-192`); в `ses_d390f5676ffeb5pWkDBIV6RzVV.import.git_plans.20261230.json` ID уже переписаны. | Добавить «ID переписаны в экспортном JSON (вручную/скриптом) до `kilo import`; сам `import` ID не перегенерирует». |
| N-5 | Nit | после «Границы» (стр. 21-26) | Нет отдельного блока «Риски/что не трогаем» (в `fork_roadmap.md` у задач он есть): риски разнесены по 16.1–16.7 (атомарность, channel DB, офлайн, активные сессии, оригиналы) и «Открытым вопросам»; не выделен риск перезаписи `project_id` событием `SessionV1.Updated`, которое пишет строку целиком (`projector.ts:49-52,255-262`). | Добавить короткий раздел рисков: `SessionV1.Updated` с полной строкой и `project_id`, занятая/WAL БД и параллельный Kilo, откат, апстрим-конфликты; без дублирования текста подзадач — ссылки на них. |
| N-6 | Nit | шапка, стр. 3-6 | Нет поля «Версия»/ревизии — затрудняет trail-сравнение (аналогичное замечание уже было в отчёте по `fork_roadmap.md`). | Добавить строку «**Версия:** 2026-12-30 rev. 1 (SHA-256 …)». |
| N-7 | Nit | 16.7, стр. 124 | `handoff.md` указан без пути (файл лежит в корне папки задачи `fx-fork/workflow/fork_roadmap/handoff.md`). | Указать полный путь `fx-fork/workflow/fork_roadmap/handoff.md`. |

**Подтверждено корректным (выборочно).**
- `move-session.ts:77-115` (публикация `Moved` заканчивается на `:114`), `:83-86` — `DestinationProjectMismatchError`, `:88-107` — `moveChanges`/git-патч, `:109-114` — публикация (сама функция `moveSession` идёт до `:141`, после неё — discard изменений источника `:116-140`; это не влияет на ссылки стр. 188, но при желании можно уточнить).
- `session-event.ts:76-84` — `Moved`; `location.ts:9-12` — `Location.Ref` без `projectID`.
- `projector.ts:263-277`, `WHERE id = event.data.sessionID` (`:273`), `workspaceID` (`:270`).
- `project.ts:73-79` (id из git remote), `:110-122` (`resolve`), `ProjectDirectories` существует (`project/directories.ts`), `project.commit` существует (`:124-126`).
- `model-usage.ts:123-170` — `family` с фильтрами `project_id`; `visibility.ts` — `decide(null) = visible`, `decide(undefined) = unavailable`, `forSessions` → `unavailable`; путь `storage/session-visibility/<sha256>.json` (`visibility.ts:17`, `storage.ts:65`).
- `import.ts:190-193` (skip + `Visibility.forget`), `:271-276` (перезапись `projectID/directory/path`).
- `dialog-move-session.tsx:73-92` — каталоги по `props.projectID` (и `:128-132` — подкаталоги только сессий текущего проекта).
- `session.ts:47-95` — `session list`/`delete` и `list --all`; `database.ts:50-68` — `KILO_DB` и `KILO_DISABLE_CHANNEL_DB` (`1`/`true`) → `kilo.db`, иначе `kilo-local-fx-usd-rub-cny.db` (файл существует).
- БД: все 12 сессий из «Источников» существуют; счётчики 126/514 и 29/196, 8/43, 23/121, 15/117 совпадают; `parent_id` детей = `ses_d8031f458ffeU8ohkkYGUu26eS`; `state.metadata` task-частей содержит `parentSessionId`, `sessionId`, `jobId`; `git_plans` project id `82aaa1bc28df4468af724845f9c7816c5818aecd` подтверждён; вспомогательные таблицы существуют в `kilo.db` и в формат `export/import` (`{info, messages}`) не входят.
- `C:\Temp\kilo` с бэкапами экспорта/импорта и `%USERPROFILE%\.local\share\kilo\storage\session-visibility` (606 файлов) существуют; `fork_roadmap.md` (задачи 1–15) не противоречит задаче 16; HEAD `ed0d9eac70`, ветка `local/fx-usd-rub-cny`.
- Секретов в плане нет; `auth.json` и ключи не читались.

## 5. Что не проверялось

- Не запускались тесты/сборки; проверка «Sessions открывается в History → Local в B», отображение моделей/стоимости в шапке и «тестовое сообщение отрабатывает» (стр. 13) не перепроверялись в UI.
- Строка «в сборке `202612261421` отсутствует» не подтверждена: метка `202612261421` в исходниках/артефактах `fx-fork` не найдена (встречается только в проверяемом плане).
- Не проверялся каждый из 606 файлов `session-visibility`; проверено существование каталога и корректность правила ключа по коду.
- Не проверялись все строки целевого файла построчно против всех потребителей `project_id`/`directory` (это содержание будущей подзадачи 16.1); сверены ключевые утверждения и ссылки.
- Git/PR-статусы по номерам из плана, кроме #17190 и #17206, не перезапрашивались.
- Не проверялась актуальность `handoff.md` (вне объёма проверки; файл существует).

## 6. Очистка и неизменённое

- Целевой файл `02_plan/16_session_move_between_projects.md` не изменялся (SHA-256 до/после: `771C0E19A18769DDB22F8A74B552D1BA0AA7368C99CDD0ED0CBF8A898C822B2D`, 204 строки, 32 503 Б).
- `02_plan/fork_roadmap.md`, `01_context/*`, `reports/2026-12-30_plan-review.md`, `03_work/*`, код/конфиги/README/промты не изменялись; `git status` в `fx-fork` показывает только прежние неотслеживаемые артефакты задачи и этот отчёт; коммитов/пушей нет; `kilo.db` читалась только с `-readonly`.
- Временные файлы не создавались; `tmp/` не трогался, чистить нечего.
- Единственный созданный файл — этот отчёт: `reports/16_session_move/2026-12-30_plan-review.md` (создана подпапка `reports/16_session_move/`).
