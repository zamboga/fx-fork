# Kilo Code — форк `local/fx-usd-rub-cny` (USD + ₽ + ¥)

Форк расширения Kilo Code для VS Code: стоимость показывается в долларах **и** в рублях/юанях,
плюс тост курса при старте, комиссия конвертации, peak-множитель DeepSeek, фикс компакции и
фикс запуска npx-MCP на Windows. Биллинг остаётся в USD.

- Ветка форка: **`local/fx-usd-rub-cny`** в репозитории [`zamboga/kilocode`](https://github.com/zamboga/kilocode).
- База: релизный тег **`v7.11.3`** + коммиты форка (версия расширения = версия релиза, `7.11.3`).
- Этот репозиторий (`fx-fork`, GitHub [`zamboga/fx-fork`](https://github.com/zamboga/fx-fork)) — отдельный сабмодуль
  рядом с `kilocode` (в `Kilo-Org/fx-fork`); всё для установки/обновления лежит здесь:
  - `PROMPT.md` — **один файл для агента**: развернуть форк с нуля или пересобрать после обновлений;
  - `README.md` — этот файл (подробная инструкция);
  - `config/kilo.json` — конфиг форка (FX: комиссия, peak-множитель);
  - `config/kilo.jsonc` — общий конфиг Kilo Code (шаблон с комментариями, без секретов);
  - `apply-fx-display.ps1` — скрипт переезда ветки на новый релизный тег (для мейнтейнера).

## Быстрый старт: один файл → агент

1. Дайте агенту файл [`PROMPT.md`](PROMPT.md) (или скопируйте его текст в чат):
   агент клонирует ветку `local/fx-usd-rub-cny` и этот репозиторий, положит конфиги, поставит зависимости,
   соберёт VSIX, установит расширение и снимет pin. От пользователя в конце — только
   `Developer: Reload Window`.
2. Дальше, когда вышли обновления исходников форка, в том же (или любом) чате в клоне форка
   достаточно написать агенту: **«пересобери расширение»**. Агент сделает
   `git fetch` + `git reset --hard origin/local/fx-usd-rub-cny`, `bun install`, пересоберёт
   и переустановит VSIX, снимет pin (режим Б в `PROMPT.md`, раздел «Обновление» ниже).
3. MCP-серверы — по инструкции в [`zamboga/git_docs/docs/mcp/README.md`](https://github.com/zamboga/git_docs/blob/main/docs/mcp/README.md)
   (реестр, промты, конфиги, секреты; см. «MCP-серверы» ниже).

## План развития и ресёрч

- [`workflow/fork_roadmap_2026_12_26/`](workflow/fork_roadmap_2026_12_26/) — папка задачи: контекст (`01_context/`), план (`02_plan/`), отчёты проверок (`reports/`), итог (`04_result/`).

## Что изменено в форке

- Тройная стоимость ₽ → $ → ¥ во всех точках: чат, заголовок задачи, usage, профиль, баланс, Kilo Pass, `kilo stats`, TUI.
- Комиссия конвертации `fx_fee_RUB` / `fx_fee_CNY` (проценты: 16 = +16%; курс = рыночный × (1 + fee/100)).
- Сводка под каждым ответом: модель, дата, токены In/Cache/Reason/Out, разбивка стоимости, Cache W, Hit Rate, in/out, steps, t/s, длительность.
- Тост курса при старте: дата источника, текущий курс и дельта от предыдущего изменения, причины сбоя (сеть/DNS/таймаут/TLS/HTTP).
- DeepSeek peak ×2 (`deepseek_cost_peak_multiplier`) — только для прямого провайдера `deepseek` (не для Kilo Gateway/OpenRouter).
- Компакция DeepSeek: reasoning-части исключены из входа компакции.
- Десятичный разделитель в отображении — запятая (в конфиге — точка, JSON).
- Tool-строки: путь относительно проекта, имя файла подсвечено.
- `cross-spawn` 7.1.0 → 7.1.2 (запуск npx-based MCP-серверов на Windows).
- Процент контекста в шапке задачи: зелёный (`--text-diff-add-base`), оранжевый при ≥80% (`--icon-diff-modified-base`), красный при ≥90% (`--text-diff-delete-base`).

## Где показывается тройной вид

- webview: заголовок задачи (TaskHeader), Usage (TaskUsage), карточки провайдера (Kilo Pass/баланс, balance chip), цены моделей, ProfileView, cost-alert.
- webview, **по каждому ответу** — сводка под ответом (всегда видна, копируется): дата / модель `[уровень]` / (только DeepSeek в пик) `Peak x2 • Fr, 9:00-13:00, UTC+3` / `1,29 ₽ ≈ $0,0136 ≈ 0,1052 ¥` / строка цен `In • Cache • Reason • Out` / строка токенов / `Cache R … • W 0 • Hit Rate …` / `in/out … • reason/out …` / `N steps • X t/s • длительность`. Разбивка стоимости — в рублях по эффективному курсу (с `fx_fee_*`), reasoning считается по output-цене; `W` = cache write (у OpenAI-совместимых провайдеров 0).
- CLI/TUI: `kilo stats`, sidebar usage/footer, subagent footer, контекст-футер.
- extension host: Kilo Pass cost nudge (`max-cost-nudge`).

## Замечания

- **В конфиге дробные — через точку** (JSON/JSONC: `fx_fee_RUB: 12.5`), запятая ломает парсинг. **В отображении — запятая** (`2,14 ₽`, `+0,2%`): тост, чат, сводки, CLI/TUI.
- **`kilo.json` — обычный JSON без комментариев** (расширение перезаписывает его при обновлении курса); `//`-комментарии — только в `kilo.jsonc` (FX-код читает оба файла).
- **Комиссия** `fx_fee_RUB` / `fx_fee_CNY` — накладные расходы в процентах (16 = +16%): курс в отображении = рыночный × (1 + fee/100). Автообновление рынка fee не затрагивает.
- **DeepSeek peak/off-peak**: каталог models.dev хранит off-peak цены, а DeepSeek в пик (01:00–04:00 и 06:00–10:00 **UTC**, пн–пт; для UTC+3 — 04:00–07:00 и 09:00–13:00) берёт ×2. `deepseek_cost_peak_multiplier: 2` поднимает отображение до реального счёта; окна/дни настраиваются (`deepseek_cost_peak_hours`, `deepseek_cost_peak_days`, дни 1=Пн…7=Вс). Применяется **только к прямому провайдеру `deepseek`** (стоимость считается по каталогу); для DeepSeek-моделей через Kilo Gateway/OpenRouter и др. множитель не применяется (они сообщают свою стоимость — у Kilo Gateway BYOK это `upstream_inference_cost`, уже с пиковой надбавкой).
- **Компакция (DeepSeek)**: reasoning-части исключены из входа компакции (иначе reasoning-модель «реплеит» их вместо summary → пустой summary и stuck-сессия).
- **Тост курса при старте** — псевдотаблица в 3 строки (свёрнутый вид показывает первую): `upd.`-слова нет, дата — когда появился курс (`fx_rate_sourceUpdated`); при совпадении котировок файл не перезаписывается, показывается пара «текущий vs предыдущий» без нулевых дельт; при сбое первой строкой — причина (HTTP-статус / нет сети / DNS / таймаут / TLS / некорректный ответ / код).
- Биллинг остаётся в USD; патч трогает только отображение. `kilo stats`/TUI — те же правила.
- Рыночные курсы (`fx_rate_RUB`/`fx_rate_CNY`) автообновляются при старте с `open.er-api.com` (fail-silent, старый кэш остаётся); отключить — `KILO_FX_RATES=off` (для тестов).
- Репозиторий `fx-fork` — единственный источник инструкции, скрипта и конфигов форка.

## Требования (Windows 10/11 x64)

- Git, [Bun](https://bun.sh) 1.4+, PowerShell 7 (`pwsh`), VS Code с командой `code` в `PATH`.
- ~2 ГБ свободного места на `node_modules` и сборку. Первая сборка ~5 минут.

## Установка (коллеге)

Все команды — из PowerShell 7. `~` = `%USERPROFILE%` (`C:\Users\<вы>`).

### 1. Клонировать ветку форка и fx-fork

```powershell
git clone --branch local/fx-usd-rub-cny https://github.com/zamboga/kilocode.git kilocode
git clone https://github.com/zamboga/fx-fork.git fx-fork
cd kilocode
```

### 2. Положить конфиги в `%USERPROFILE%\.config\kilo\`

```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.config\kilo" | Out-Null
Copy-Item ..\fx-fork\config\kilo.json  "$env:USERPROFILE\.config\kilo\kilo.json"  -Force
Copy-Item ..\fx-fork\config\kilo.jsonc "$env:USERPROFILE\.config\kilo\kilo.jsonc" -Force
```

Если конфиги уже были — не затирайте свои ключи: перенесите в них секции из шаблона
(в шаблоне плейсхолдеры `YOUR_*` — замените на свои; свои BYOK-ключи провайдеров у вас свои).
Секреты никуда не коммитьте.

Кратко про файлы (подробнее — в разделе «Конфиги» ниже):
- `kilo.json` — только FX-настройки форка (`fx_fee_RUB`, `fx_fee_CNY`, `deepseek_cost_peak_multiplier`);
  курсы и даты `fx_rate_*` расширение дописывает само при старте.
- `kilo.jsonc` — общий конфиг Kilo Code (комментарии допустимы).

### 3. Зависимости

```powershell
bun install
```

### 4. Собрать VSIX (в `packages\kilo-vscode`)

```powershell
cd .\packages\kilo-vscode
bun script\local-bin.ts --force
bun run bundle:production
New-Item -ItemType Directory -Force -Path out | Out-Null
.\node_modules\.bin\vsce.exe package --no-dependencies --skip-license --target win32-x64 -o out\kilo-vscode-7.11.3-fx-display-win32-x64.vsix
```

Версия `7.11.3` в имени файла — текущая база форка (та же, что `version` в `packages\kilo-vscode\package.json`).

### 5. Установить и снять pin

```powershell
code --uninstall-extension kilocode.kilo-code
code --install-extension .\out\kilo-vscode-7.11.3-fx-display-win32-x64.vsix --force
```

VS Code при установке VSIX ставит расширению pin (запрет авто-обновления). Снимите его:
в `%USERPROFILE%\.vscode\extensions\extensions.json` у записи `kilocode.kilo-code` поставьте
`"metadata": { ..., "pinned": false }` (или через UI настроек расширений), затем
`Developer: Reload Window`. Пока версия форка равна галерейной (7.11.3), авто-обновление её не тронет;
когда выйдет следующий официальный релиз — VS Code заменит форк официальной сборкой, и нужно
будет пересобрать форк на новый тег (см. «Обновление» / «Для мейнтейнера»).

### 6. Проверка

- В VS Code после reload появится тост курса (дата источника, курс ₽/¥).
- В чате/usage суммы отображаются в ₽ и ¥ рядом с $.
- `bin\kilo.exe mcp list` (из `packages\kilo-vscode`) показывает npx-MCP-серверы без
  `MODULE_NOT_FOUND ... node_modules\npm\bin\...` (это фикс cross-spawn 7.1.2).

## Обновление (пришло обновление ветки от автора форка)

```powershell
git fetch origin
git reset --hard origin/local/fx-usd-rub-cny
```

Именно `reset --hard`, а не `git pull`: ветка после ребейза на новый релиз переписывается
и пушится с `--force`.

Дальше — повторить шаги 3–6 (bun install → сборка по текущей версии из `packages\kilo-vscode\package.json`
→ установка → pin → reload). Если версия в шаге 4 поменялась — возьмите её из `package.json`.

Текст для агента (можно скопировать как есть):

> Прочитай `README.md` в репозитории `fx-fork` (https://github.com/zamboga/fx-fork). Выполни
> раздел «Обновление»: `git fetch origin` + `git reset --hard origin/local/fx-usd-rub-cny`,
> затем `bun install`, собери VSIX из `packages\kilo-vscode` (команды из «Установка», шаги 3–4,
> версия — из `packages\kilo-vscode\package.json`), установи его (`code --uninstall-extension`
> + `code --install-extension --force`), сними pin в `%USERPROFILE%\.vscode\extensions\extensions.json`
> (`metadata.pinned=false`) и напомни перезагрузить окно. Ничего не коммить и не пушь.

## Конфиги

### `config/kilo.json` (FX-конфиг форка)

Файл без комментариев: расширение перезаписывает его при каждом обновлении курса
(комментарии были бы потеряны). Ключи:

| Ключ | Что | Пример |
|---|---|---|
| `fx_fee_RUB` | комиссия конвертации в ₽, % | `16` = +16% к рыночному курсу |
| `fx_fee_CNY` | комиссия конвертации в ¥, % | `16` |
| `deepseek_cost_peak_multiplier` | множитель DeepSeek в пиковые окна (01–04 и 06–10 UTC, пн–пт; только прямой провайдер `deepseek`) | `2` |
| `fx_rate_RUB`, `fx_rate_CNY` | рыночные курсы (заполняются автоматически) | — |
| `fx_rate_sourceUpdated`, `fx_rate_sourceUpdated_prev` | даты источника для текущего/предыдущего курса (авто) | — |
| `fx_rate_RUB_prev`, `fx_rate_CNY_prev` | предыдущее реальное изменение (авто) | — |

Править руками нужно только `fx_fee_*` и при желании `deepseek_cost_peak_multiplier`.
Дробные — через точку (JSON), в интерфейсе — через запятую.

### `config/kilo.jsonc` (общий конфиг Kilo Code)

Шаблон с комментариями; `~` = `%USERPROFILE%`. Что внутри:
- `skills.paths` — каталоги навыков (`~/.agents/skills`; можно добавить каталоги проекта);
- `permission` — разрешения инструментов (`bash` allow-list, `external_directory` — свои рабочие каталоги добавляйте как `~/...` или пути проекта);
- `provider` — свои провайдеры/BYOK-ключи (замените `YOUR_TOKENROUTER_API_KEY` и т.п.; блок `local-free-deepseek-api` опциональный);
- `indexing` — семантический поиск (OpenRouter + Qdrant; опционально — можно удалить блок);
- `small_model`, `subagent_model`, `subagent_variant_overrides`, `agent.compaction` — модели служебных задач/субагентов;
- `reasoning_display` — `expanded | preview | headline`;
- `experimental`, `compaction`, `snapshot`, `retention`, `remote_control`, `share` — прочие настройки Kilo Code.

Секреты (API-ключи) в шаблоне заменены плейсхолдерами `YOUR_*` — в репозиторий их не коммитить.

## MCP-серверы

Готовая инструкция — в репозитории документации [`zamboga/git_docs`](https://github.com/zamboga/git_docs):
[`docs/mcp/README.md`](https://github.com/zamboga/git_docs/blob/main/docs/mcp/README.md)
(путь относительно корня git_docs — `docs/mcp/README.md`). Репозиторий приватный: если ссылка
не открывается — запросите доступ у `zamboga` или попросите прислать папку `docs/mcp/`.

Там: реестр серверов, готовые промты агенту `docs/mcp/servers/<name>/PROMPT.md`, шаблоны
конфигов под Kilo/Cline/VS Code, ввод секретов через `docs/mcp/tools/apply-mcp-secrets.ps1`
(ключи не пишутся в файлы и не выводятся в чат) и лечение Kilo Code на Windows —
`docs/mcp/kilo-code/PROMPT.md` (фикс `cross-spawn` 7.1.0 → 7.1.2 уже есть в этом форке,
пересобирать ничего не нужно, если вы на нашей ветке).

Проверка: `bin\kilo.exe mcp list` из `packages\kilo-vscode`.

## Для мейнтейнера (обновление на новый релиз)

1. Дождитесь официального релиза (на маркетплейсе — не `PreRelease`), обновите теги:
   `git fetch upstream --tags` (или `origin`, если upstream — это он).
2. Dry-run и ребейз ветки на тег:
   ```powershell
   pwsh -File .\apply-fx-display.ps1
   pwsh -File .\apply-fx-display.ps1 -Execute
   ```
   По умолчанию берётся соседний каталог `..\kilocode` (или передайте `-RepoPath <путь>`).
   Скрипт сам определит версию установленного расширения (или `-BaseVersion 7.11.3`), переставит
   `local/fx-usd-rub-cny` на тег и почистит осиротевшие папки расширений. При конфликтах —
   разрешить, `git add -A`, `git rebase --continue` (или `--abort`).
3. `bun install`; проверки: `(cd packages/core; bun test test/kilocode/cost)`, typecheck
   (`packages/core`, `packages/opencode`, `packages/kilo-vscode`).
4. Собрать VSIX (шаги 3–4 «Установки»), установить, снять pin.
5. Опубликовать для коллег: `git push <fork-remote> local/fx-usd-rub-cny --force`
   (после ребейза история переписана). Коллеги обновляются по разделу «Обновление».

## Если что-то пошло не так

- **VS Code заменил форк официальной сборкой** (вышел новый релиз): это нормально — обновите ветку
  форка скриптом (нужен тег нового релиза) и пересоберите VSIX.
- **`MODULE_NOT_FOUND ... node_modules\npm\bin\npm-prefix.js`** у MCP-серверов: вы не на ветке форка
  или не пересобрали `bin/kilo.exe` — проверьте `git branch --show-current` и выполните
  `bun script\local-bin.ts --force` (в `packages\kilo-vscode`).
- **Нет тоста/₽/¥**: проверьте, что `%USERPROFILE%\.config\kilo\kilo.json` на месте и в нём есть
  `fx_fee_RUB`/`fx_fee_CNY`; перезапустите окно (`Developer: Reload Window`).
