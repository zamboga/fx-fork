# Промт агенту: развернуть / пересобрать форк Kilo Code (FX)

Этот один файл — самодостаточное задание для агента. Его можно передать целиком в чат
(или открыть в VS Code и попросить «выполни этот файл»). Подробности и обоснования — в
[`README.md`](README.md) рядом, но агенту достаточно этого файла.

Форк: <https://github.com/zamboga/kilocode>, ветка **`local/fx-usd-rub-cny`**.
Этот файл и остальные артефакты форка — отдельный репозиторий <https://github.com/zamboga/fx-fork>
(рядом с каталогом `kilocode`, как сабмодуль в `Kilo-Org`).
База — релизный тег `v7.11.3`; версия расширения равна версии в `packages\kilo-vscode\package.json`.

---

## Режим А. Первичное развёртывание (на новой машине)

> Прочитай `PROMPT.md` из репозитория `fx-fork` (`https://github.com/zamboga/fx-fork`) и выполни
> раздел «Развёртывание»: проверь зависимости, спроси у меня каталог для клона (по умолчанию
> `%USERPROFILE%\src\kilo-org`, с подпапками `kilocode` и `fx-fork`), склонируй ветку
> `local/fx-usd-rub-cny` и `fx-fork`, положи конфиги форка в `%USERPROFILE%\.config\kilo\`
> (существующие не затирай без спроса), выполни `bun install`, собери VSIX из `packages\kilo-vscode`
> (команды — в файле), установи его и сними pin (`metadata.pinned=false` в
> `%USERPROFILE%\.vscode\extensions\extensions.json`), напомни мне перезагрузить окно VS Code.
> Секреты не выводи, ничего не коммить и не пушь.

### Развёртывание

1. **Проверь зависимости** (Windows 10/11 x64): `git --version`, `bun --version` (нужен 1.4+),
   `pwsh --version`, `code --version`. Чего нет — скажи, что установить, и остановись.
2. **Клонируй** (каталог спроси у пользователя; по умолчанию `%USERPROFILE%\src\kilo-org`,
   с подпапками `kilocode` и `fx-fork`, а если текущая открытая папка — пустой проект, можно в неё):
   ```powershell
   git clone --branch local/fx-usd-rub-cny https://github.com/zamboga/kilocode.git kilocode
   git clone https://github.com/zamboga/fx-fork.git fx-fork
   cd kilocode
   ```
3. **Конфиги** `%USERPROFILE%\.config\kilo\`:
   - если `kilo.json` / `kilo.jsonc` ещё нет — скопируй из `fx-fork\config\`
     (`kilo.json` — FX-настройки, `kilo.jsonc` — общий шаблон с плейсхолдерами `YOUR_*`,
     секреты пользователь вписывает сам);
   - если уже есть — **не перезаписывай**: только добавь/поправь FX-ключи в `kilo.json`
     (`fx_fee_RUB`, `fx_fee_CNY`, `deepseek_cost_peak_multiplier`) и скажи пользователю,
     какие ключи из `kilo.jsonc` стоит перенести вручную.
4. **Зависимости:** `bun install` (из корня клона; первая сборка ~5 минут, ~2 ГБ места).
5. **Собери VSIX** из `packages\kilo-vscode` (версию возьми из `packages\kilo-vscode\package.json`,
   формула имени — `kilo-vscode-<version>-fx-display-win32-x64.vsix`):
   ```powershell
   cd .\packages\kilo-vscode
   bun script\local-bin.ts --force
   bun run bundle:production
   New-Item -ItemType Directory -Force -Path out | Out-Null
   .\node_modules\.bin\vsce.exe package --no-dependencies --skip-license --target win32-x64 -o out\kilo-vscode-<version>-fx-display-win32-x64.vsix
   ```
6. **Установи:**
   ```powershell
   code --uninstall-extension kilocode.kilo-code
   code --install-extension .\out\kilo-vscode-<version>-fx-display-win32-x64.vsix --force
   ```
   VS Code ставит VSIX на pin: в `%USERPROFILE%\.vscode\extensions\extensions.json` у записи
   `kilocode.kilo-code` поставь `"metadata": { ..., "pinned": false }` (если файл занят —
   повтори; при необходимости закрой VS Code). Затем попроси пользователя сделать
   `Developer: Reload Window`.
7. **Проверка (после reload):** тост курса ₽/¥ при старте; суммы в чате/usage в ₽ и ¥ рядом с $.

### MCP-серверы

Инструкция по MCP (реестр серверов, промты, конфиги, секреты, лечение Kilo на Windows) —
в репозитории документации [`zamboga/git_docs`](https://github.com/zamboga/git_docs),
файл [`docs/mcp/README.md`](https://github.com/zamboga/git_docs/blob/main/docs/mcp/README.md)
(репозиторий приватный — если нет доступа, попросите у пользователя папку `docs/mcp/`).
Кратко: передать агенту промт из `docs/mcp/README.md`; для каждого сервера — свой
`docs/mcp/servers/<name>/PROMPT.md`, для Kilo на Windows — `docs/mcp/kilo-code/PROMPT.md`
(фикс `cross-spawn` 7.1.2 уже включён в этот форк — это то же самое лечение).
Проверка: `packages\kilo-vscode\bin\kilo.exe mcp list`.

---

## Режим Б. «Пересобери расширение» (пришли обновления исходников)

Пользователь пишет в чат: **«пересобери расширение»** (или «обновились исходники, пересобери»).
Агент выполняет это без дополнительных вопросов, из корня существующего клона `kilocode`:

```powershell
git fetch origin
git reset --hard origin/local/fx-usd-rub-cny
bun install
```

Затем — шаги 5–6 раздела «Развёртывание» (сборка VSIX по текущей версии из
`packages\kilo-vscode\package.json`, установка, снятие pin) и напоминание сделать
`Developer: Reload Window`. Именно `git reset --hard`, а не `git pull`: ветка после ребейза
на новый релиз переписывается и пушится с `--force`.

Ничего не коммить и не пушь. Если `bun install` или сборка упали — покажи ошибку и не
ставь недособранный VSIX.
