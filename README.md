# Termpad

Консольный текстовый редактор в духе `nano` для Windows: нумерация строк, подсветка синтаксиса, поиск и замена, отмена/повтор действий. Один исполняемый файл, без зависимостей.

## Возможности

- Подсветка синтаксиса: C#, Python, JavaScript/TypeScript, JSON, Go (автоопределение по расширению, ручной выбор — `F2`)
- Номера строк и текущая позиция курсора
- Поиск, поиск далее, замена
- Отмена/повтор, вырезание/вставка строк
- Переход к строке, постраничная прокрутка
- Русский интерфейс и справка (`Ctrl+G`)
- Работа с UTF-8, сохранение через временный файл (без потери данных при сбое)

## Установка

Скачайте `TermpadSetup.exe` или `TermpadSetup.msi` из раздела [Releases](../../releases) и запустите.

Установщик (для текущего пользователя, без прав администратора):

- распаковывает редактор в `%LOCALAPPDATA%\Programs\Termpad`
- добавляет `bin` в начало пользовательского `PATH`
- создаёт ярлык в меню «Пуск»
- регистрирует удаление в «Параметры → Приложения»

После установки откройте новый терминал:

```powershell
term
term file.txt
```

Короткий псевдоним — `nn`.

Параметры установщика:

| Параметр | Назначение |
| --- | --- |
| `--silent` | без вопросов и пауз |
| `--dir <путь>` | другая папка установки |
| `--no-path` | не менять `PATH` |
| `--no-shortcut` | не создавать ярлык |
| `--no-registry` | не регистрировать удаление |
| `--uninstall` | удалить редактор |

### MSI

`TermpadSetup.msi` ставит то же приложение для текущего пользователя, без прав администратора: `%LOCALAPPDATA%\Programs\Termpad`, `PATH`, ярлык в меню «Пуск» и запись в «Параметры → Приложения».

```powershell
msiexec /i TermpadSetup.msi
msiexec /i TermpadSetup.msi /qn
```

Тихое удаление:

```powershell
msiexec /x TermpadSetup.msi /qn
```

## Настройки

При первом запуске создаётся `%APPDATA%\Termpad\config.json`:

```json
{
  "tabSize": 4,
  "showLineNumbers": true,
  "syntaxHighlighting": true,
  "autoIndent": true,
  "undoLimit": 300,
  "undoMemoryLimitMb": 256,
  "maxFileSizeMb": 100,
  "defaultLanguage": "auto"
}
```

| Параметр | Значения | Назначение |
| --- | --- | --- |
| `tabSize` | 1..16 | ширина отступа по `Tab` |
| `showLineNumbers` | `true`/`false` | номера строк слева |
| `syntaxHighlighting` | `true`/`false` | подсветка синтаксиса |
| `autoIndent` | `true`/`false` | сохранять отступ при `Enter` |
| `undoLimit` | 10..10000 | шагов истории отмены |
| `undoMemoryLimitMb` | 16..4096 | лимит памяти для истории отмены |
| `maxFileSizeMb` | 1..4096 | максимальный размер открываемого файла |
| `defaultLanguage` | `auto`, `plain`, `csharp`, `python`, `javascript`, `json`, `go` | язык подсветки при старте |

В файле можно оставлять комментарии `//`. Другой путь задаётся флагом `--config <путь>` или переменной `TERMPAD_CONFIG`. Некорректные значения игнорируются, причина показывается в строке состояния.

## Горячие клавиши

| Клавиши | Действие |
| --- | --- |
| `Ctrl+G` | справка |
| `Ctrl+O` | записать файл |
| `Ctrl+R` | открыть файл |
| `Ctrl+X` | выход |
| `Ctrl+W` | поиск |
| `Alt+W` | искать далее |
| `Ctrl+\` или `Ctrl+F` | замена |
| `Ctrl+K` | вырезать строку |
| `Ctrl+U` | вставить |
| `Ctrl+A` / `Ctrl+E` | начало / конец строки |
| `Ctrl+Y` / `Ctrl+V` | страница вверх / вниз |
| `Ctrl+D` / `Ctrl+H` | удалить символ / стереть символ |
| `Ctrl+L` | перейти к строке |
| `Ctrl+C` | позиция курсора |
| `Ctrl+Z` / `Ctrl+Shift+Z` | отмена / повтор |
| `Alt+U` / `Alt+E` | отмена / повтор |
| `F2` | язык подсветки: авто/C#/Python/JS/JSON/Go/нет |

Также работают стрелки, `Home`, `End`, `PgUp`, `PgDn`, `Enter`, `Tab`, `Backspace`, `Delete`.

## Сборка

Требования: Windows и .NET 8 SDK.

```powershell
.\build.ps1
```

Скрипт публикует self-contained приложение, упаковывает его в `installer\payload.zip` и собирает установщик в `dist\TermpadSetup.exe`.

MSI-пакет:

```powershell
.\build-msi.ps1 -Version 1.4.2
```

Скрипт вызывает `build.ps1`, затем собирает `dist\TermpadSetup.msi` через WiX (SDK подтягивается из NuGet автоматически). Если payload уже собран, добавьте `-SkipAppBuild`.

Параметры:

```powershell
.\build.ps1 -Version 1.2.0 -Configuration Release -Runtime win-x64
```

Если `dotnet` не в `PATH`, скрипт ищет SDK в `%USERPROFILE%\.dotnet\dotnet.exe`.

## Релиз

```powershell
git tag v1.0.0
git push origin v1.0.0
```

GitHub Actions соберёт `TermpadSetup.exe` и `TermpadSetup.msi` и прикрепит их к релизу автоматически. Вручную:

```powershell
gh release create v1.0.0 .\dist\TermpadSetup.exe .\dist\TermpadSetup.msi --generate-notes
```

## Удаление

«Параметры → Приложения → Termpad» или:

```powershell
TermpadSetup.exe --uninstall
msiexec /x TermpadSetup.msi /qn
```

## Лицензия

MIT
