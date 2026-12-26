# apply-fx-display.ps1
# Ребейзит форк-ветку FX-отображения (USD + ₽ + ¥) на релизную версию upstream Kilo Code.
#
# Ветка local/fx-usd-rub-cny — канонический стек форка (релизный тег + FX-коммиты);
# из неё собирается VSIX. Скрипт переставляет её на новый релизный тег v<BaseVersion>
# через `git rebase --onto`. Временных apply-веток не создаёт.
#
# База — тег релизной версии, НЕ upstream main: pre-release-сборки (7.8.28/7.8.30+
# помечены на маркетплейсе как PreRelease) в ветку не попадают.
#
# BaseVersion (если не задан) определяется автоматически: версия установленного
# kilocode.kilo-code из %USERPROFILE%\.vscode\extensions\extensions.json
# (она же последняя релизная, которую поставил VS Code).
#
# Запуск (RepoPath по умолчанию — соседний каталог kilocode рядом с fx-fork):
#   pwsh -File .\apply-fx-display.ps1                    # dry-run: показать план, ничего не меняя
#   pwsh -File .\apply-fx-display.ps1 -Execute           # реально применить (версия определится сама)
#   pwsh -File .\apply-fx-display.ps1 -Execute -BaseVersion 7.11.3   # явно указать версию
#   pwsh -File .\apply-fx-display.ps1 -RepoPath D:\kilocode -Execute  # чужой клон
#
# При ошибке: переустановите официальное расширение из маркетплейса (приложение работает сразу),
# а ветку форка восстановите из origin/local/fx-usd-rub-cny (git fetch + git reset --hard).
# Скрипт не ставит бэкап-теги.
# Каждый запуск (-Execute) также чистит осиротевшие папки расширений
# (%USERPROFILE%\.vscode\extensions\kilocode.kilo-code-* , не упомянутые ни в одном
# extensions.json); заблокированные запущенным kilo.exe — пропускаются до следующего раза.
# Конфликты: rebase остановится — разрешите их и `git rebase --continue`,
# либо `git rebase --abort` и правьте код/патч. Никакого push не делает.

[CmdletBinding()]
param(
  [switch]$Execute,
  [string]$RepoPath = "",
  [string]$BaseVersion
)

$Branch = "local/fx-usd-rub-cny"
$ErrorActionPreference = "Stop"

# RepoPath по умолчанию — соседний каталог kilocode (fx-fork/ и kilocode/ в одном родителе),
# либо каталог над fx-fork, если скрипт лежит внутри репозитория kilocode (старая схема).
if (-not $RepoPath) {
  $parent = Split-Path -Parent $PSScriptRoot
  $sibling = Join-Path $parent "kilocode"
  if (Test-Path (Join-Path $sibling ".git")) { $RepoPath = $sibling }
  elseif (Test-Path (Join-Path $parent ".git")) { $RepoPath = $parent }
  else { $RepoPath = $sibling }
}

if (-not (Test-Path (Join-Path $RepoPath ".git"))) {
  throw "Not a git repository: $RepoPath (pass -RepoPath <dir>)"
}

function Invoke-Git { param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
  git -C $RepoPath @Args 2>&1
}

# ── Orphaned extension folders ─────────────────────────────────────────────────
# Папки вида %USERPROFILE%\.vscode\extensions\kilocode.kilo-code-* , на которые
# не ссылается ни один extensions.json (ни глобальный, ни в профилях). Осиротевшие
# папки блокируются запущенными kilo.exe до перезагрузки окна — тогда скрипт просто
# предупредит и повторит попытку в следующий раз.
function Clear-OrphanedKiloExtensions {
  param([switch]$WhatIfOnly)
  $extRoot = Join-Path $env:USERPROFILE ".vscode\extensions"
  if (-not (Test-Path $extRoot)) { return }

  $referenced = New-Object 'System.Collections.Generic.HashSet[string]'
  $manifests = @()
  $globalJson = Join-Path $extRoot "extensions.json"
  if (Test-Path $globalJson) { $manifests += $globalJson }
  $profilesRoot = Join-Path $env:APPDATA "Code\User\profiles"
  if (Test-Path $profilesRoot) {
    $manifests += Get-ChildItem $profilesRoot -Directory -ErrorAction SilentlyContinue |
      ForEach-Object { Join-Path $_.FullName "extensions.json" } |
      Where-Object { Test-Path $_ }
  }
  foreach ($m in $manifests) {
    try {
      $data = Get-Content $m -Raw | ConvertFrom-Json
      foreach ($e in $data) { if ($e.relativeLocation) { [void]$referenced.Add([string]$e.relativeLocation) } }
    } catch { }
  }

  $dirs = Get-ChildItem $extRoot -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like 'kilocode.kilo-code*' }
  foreach ($d in $dirs) {
    if ($referenced.Contains($d.Name)) { continue }
    if ($WhatIfOnly) {
      Write-Output "  orphan (would remove): $($d.Name)"
      continue
    }
    try {
      Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction Stop
      Write-Output "  removed orphan: $($d.Name)"
    } catch {
      Write-Output "  LOCKED (skip, retry next run): $($d.Name)"
    }
  }
}

$status = Invoke-Git status --porcelain
if ($status) {
  Write-Output "ERROR: working tree is not clean. Commit/stash first:"
  $status | ForEach-Object { Write-Output "  $_" }
  exit 1
}

# ── BaseVersion: auto-detect from the installed VS Code extension ──────────────
if (-not $BaseVersion) {
  $extJson = Join-Path $env:USERPROFILE ".vscode\extensions\extensions.json"
  if (-not (Test-Path $extJson)) {
    throw "Cannot auto-detect BaseVersion: $extJson not found. Pass -BaseVersion <version> explicitly."
  }
  $installed = Get-Content $extJson -Raw | ConvertFrom-Json
  $kilo = $installed | Where-Object { $_.identifier.id -eq 'kilocode.kilo-code' } | Select-Object -First 1
  if (-not $kilo) {
    throw "kilocode.kilo-code is not installed in VS Code — cannot auto-detect BaseVersion. Pass -BaseVersion <version> explicitly."
  }
  $BaseVersion = $kilo.version
  if ($BaseVersion -notmatch '^\d+\.\d+\.\d+$') {
    throw "Installed kilocode.kilo-code version '$BaseVersion' is not a plain release (x.y.z) — pass -BaseVersion explicitly."
  }
}

$tag = "v$BaseVersion"

# ── Current state ──────────────────────────────────────────────────────────────
$current = (Invoke-Git rev-parse --abbrev-ref HEAD).Trim()
if ($current -ne $Branch) {
  Write-Output "Current branch: $current (expected $Branch)"
}
$tip = (Invoke-Git rev-parse "HEAD").Trim()
Write-Output "Repo:      $RepoPath"
Write-Output "Branch:    $Branch"
Write-Output "Tip:       $tip"
Write-Output "Target:    $tag (release tag)"

$target = (Invoke-Git rev-parse "$tag^{commit}" 2>$null)
if (-not $target) {
  Write-Output ""
  Write-Output "Tag $tag not found locally — will 'git fetch origin --tags' on -Execute."
  if (-not $Execute) { Write-Output "Dry-run. Re-run with -Execute to apply."; exit 0 }
  Invoke-Git fetch origin --tags | Out-Null
  $target = (Invoke-Git rev-parse "$tag^{commit}").Trim()
  if (-not $target) { throw "Tag not found after fetch: $tag" }
}
Write-Output "Target commit: $target"

# Old base = merge-base(branch, target): релизные теги идут последовательно,
# поэтому текущая база ветки — предок нового тега.
$base = (Invoke-Git merge-base $Branch $target).Trim()
Write-Output "Current base: $base"

if ($base -eq $target) {
  if ($Execute) {
    Write-Output ""
    Write-Output "Cleaning orphaned extension folders..."
    Clear-OrphanedKiloExtensions
  } else {
    Write-Output ""
    Write-Output "Orphaned extension folders (would be removed on -Execute):"
    Clear-OrphanedKiloExtensions -WhatIfOnly
  }
  Write-Output ""
  Write-Output "Branch $Branch is already based on $tag — nothing to do."
  exit 0
}

$count = (Invoke-Git rev-list --count "$base..$Branch").Trim()
Write-Output "FX commits to replay: $count"

if (-not $Execute) {
  Write-Output ""
  Write-Output "Dry-run. Re-run with -Execute to rebase onto $tag."
  Write-Output "Orphaned extension folders (would be removed on -Execute):"
  Clear-OrphanedKiloExtensions -WhatIfOnly
  exit 0
}

# ── Execute ────────────────────────────────────────────────────────────────────
Write-Output ""
Write-Output "Cleaning orphaned extension folders..."
Clear-OrphanedKiloExtensions

if ($current -ne $Branch) {
  Invoke-Git checkout $Branch | Out-Null
}

Write-Output "Rebasing $Branch onto $tag..."
git -C $RepoPath rebase --onto $target $base $Branch
if ($LASTEXITCODE -ne 0) {
  Write-Output ""
  Write-Output "REBASE STOPPED (conflicts or empty commits). Resolve, then:"
  Write-Output "  cd $RepoPath"
  Write-Output "  git status"
  Write-Output "  # fix files -> git add -A -> git rebase --continue"
  Write-Output "  # or cancel: git rebase --abort"
  Write-Output "  # крайний случай: git rebase --abort; переустановите официальное расширение и повторите скрипт;"
  Write-Output "  # ветку форка можно восстановить из origin/local/fx-usd-rub-cny (git fetch; git reset --hard)."
  exit 3
}

$countAfter = (Invoke-Git rev-list --count "$tag..HEAD").Trim()
Write-Output ""
Write-Output "Done. $Branch is now based on $tag ($countAfter FX commits)."
Write-Output "Next steps:"
Write-Output "  1) bun install"
Write-Output "  2) (cd packages/core; bun test test/kilocode/cost)"
Write-Output "  3) cd packages/kilo-vscode; bun script\local-bin.ts --force; bun run bundle:production"
Write-Output "  4) New-Item -ItemType Directory -Force -Path out | Out-Null"
Write-Output "     .\node_modules\.bin\vsce.exe package --no-dependencies --skip-license --target win32-x64 -o out\kilo-vscode-$BaseVersion-fx-display-win32-x64.vsix"
Write-Output "  5) code --uninstall-extension kilocode.kilo-code; code --install-extension out\kilo-vscode-$BaseVersion-fx-display-win32-x64.vsix --force"
Write-Output "     (после установки VS Code ставит pin — снимите его: metadata.pinned=false в"
Write-Output "     %USERPROFILE%\.vscode\extensions\extensions.json, затем Developer: Reload Window)"
Write-Output "  6) если обновление нужно раздать коллегам — запушьте ветку в форк (после ребейза история переписана):"
Write-Output "     git push <fork-remote> local/fx-usd-rub-cny --force"