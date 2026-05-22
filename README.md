# DevOpsRadio для macOS

Нативный меню-бар клиент для [devopsradio.ru](https://devopsradio.ru/) — AI-генерируемое ambient-радио для фокусной работы. Brutalist CLI-стиль в одной эстетике с сайтом.

[![Release](https://img.shields.io/github/v/release/tsergeytovarov/devopsradio-mac?include_prereleases&sort=semver)](https://github.com/tsergeytovarov/devopsradio-mac/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Кредиты

Радиостанцию [**devopsradio.ru**](https://devopsradio.ru/) сделал [**@boombick** (Андрей Синицын)](https://andrey.sinits.in) — это его музыка, бренд и стрим. Этот macOS-клиент — неофициальный, написан как фанатская обвязка поверх открытого Icecast-сервера и сохраняет визуальную эстетику оригинального сайта.

Клиент собирает и поддерживает [@tsergeytovarov](https://github.com/tsergeytovarov). MIT лицензия.

## Что это

Лёгкое macOS-приложение, живущее в меню-баре. Жмёшь глобальный хоткей, кликаешь виджет или тыкаешь в попап — стрим включается. ASMR-слои (клавиатура, кафе) подмешиваются поверх основного трека. Можно настроить расписание: автостарт в 9 утра по будням, автоостановка в 18. Интерфейс на русском или английском — следует системной локали.

Поставляется как ad-hoc-подписанный DMG. Apple Developer Program не нужен.

## Скриншоты

| Меню-бар попап | Расписание |
|---|---|
| ![popup](docs/screenshots/popup.png) | ![settings-schedule](docs/screenshots/settings-schedule.png) |

| Виджет Small | Виджет Medium |
|---|---|
| ![widget-small](docs/screenshots/widget-small.png) | ![widget-medium](docs/screenshots/widget-medium.png) |

## Возможности

- 🎵 **Play / stop** стрим из меню-бара.
- 🎚️ **Независимая громкость** основного трека и эмбиент-слоёв.
- ⌨️ **Клавиатурный ASMR** и ☕ **кафешка** — зацикленные слои поверх стрима.
- ⏰ **Авто-вкл/выкл по расписанию** (например, 9–18 по будням), с выбором дней недели.
- ⌨️ **Глобальные хоткеи**, перенастраиваемые (по умолчанию `⌃⌥Space` — play/stop).
- 🎛️ **Медиа-клавиши** (Play/Pause на клавиатуре, Now Playing в Control Center и на Lock Screen).
- 🖥️ **Десктопный виджет** (Small / Medium): статус LIVE, число слушателей, uptime эфира, одна кнопка play/stop.
- 🔗 **URL-схема** `devopsradiomac://play | stop | toggle` для интеграции с Shortcuts, Alfred, Stream Deck.
- 🚀 **Запуск при входе в систему** (Settings → Запуск).
- 🌐 **Русский и английский интерфейс**, выбирается по системному языку.
- 🎨 **Brutalist CLI-эстетика** — тёмный фон, моноширинный шрифт, ASCII-полосы громкости, `[x]/[ ]` чекбоксы.

## Установка

### Homebrew Cask (рекомендуется)

```bash
brew tap tsergeytovarov/devopsradio-mac https://github.com/tsergeytovarov/devopsradio-mac
brew install --cask devopsradio
```

Cask качает свежий DMG из GitHub Releases, распаковывает приложение, кладёт в `/Applications` и снимает quarantine-флаг автоматически. Обновление:

```bash
brew update && brew upgrade --cask devopsradio
```

### Вручную из Releases

1. Скачай свежий `DevOpsRadio-vX.Y.Z.dmg` со страницы [Releases](https://github.com/tsergeytovarov/devopsradio-mac/releases/latest).
2. Открой DMG, перетащи `DevOpsRadio.app` в `/Applications`.
3. **Первый запуск:** правый клик → **Open** → подтверди. Это нужно потому, что приложение не подписано Apple Developer ID. Один раз.
4. Иконка радио появится в меню-баре.

> Если выскочило *«DevOpsRadio is damaged and can't be opened»*:
> `xattr -dr com.apple.quarantine /Applications/DevOpsRadio.app`

### Из исходников

Требования: macOS 14+, Xcode 15+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen create-dmg
git clone https://github.com/tsergeytovarov/devopsradio-mac.git
cd devopsradio-mac
make run        # Debug-сборка + запуск
make test       # XCTest, 10 тестов
make release    # Release + ad-hoc подпись + упаковка DMG в dist/
```

## Использование

### Меню-бар

Клик по иконке радио → попап с:
- Индикатор статуса (`В ЭФИРЕ` / `ВЫКЛ` / `ПЕРЕПОДКЛЮЧЕНИЕ…`) и счётчик слушателей.
- Большая кнопка Play / Stop.
- Слайдер основной громкости (ASCII `▓▓▓▓░░░░`, тянется мышью).
- Два эмбиент-тогла (Клавиатура, Кафе) — активны только когда играет основной стрим.
- Слайдер ASMR-громкости, действует на оба слоя.
- Настройки… / Выход.

### Виджет

Правый клик на десктопе → **Edit Widgets** → найди **DevOpsRadio** → перетащи Small или Medium на десктоп.

- **Small:** статус-строка + большая Play/Stop кнопка + бренд внизу.
- **Medium:** статус-строка с uptime тикером + Play/Stop кнопка + бренд.

Тыкаешь кнопку — host получает URL `devopsradiomac://toggle` и переключает воспроизведение. Если host не запущен — macOS его запустит первым (~1–2 секунды).

> **Важно:** виджет показывает статус серверного стрима (идёт ли эфир), а не локальный плеер. Без App Group entitlement (преднамеренное ограничение) виджет не видит состояние `isPlaying` хоста.

### Глобальные хоткеи

По умолчанию: `⌃⌥Space` (Control-Option-Space) → play/stop. Тоглы Keyboard ASMR и Cafe ASMR не назначены — задай через Settings → Хоткеи.

### URL-схема

Триггер плеера из любого места — терминал, Shortcuts, Alfred, Stream Deck, Keyboard Maestro:

```bash
open "devopsradiomac://play"
open "devopsradiomac://stop"
open "devopsradiomac://toggle"
```

Если host запущен — действие мгновенно. Если нет — host запускается первым, затем действие (~1–2 с).

### Расписание

Settings → Расписание → включи **Включить расписание**, поставь время старта/стопа, выбери дни недели. Приложение:
- Автостартует стрим в start-время.
- Автоостанавливает в stop-время.
- Пересчитывает ближайшее событие после пробуждения системы.

### Запуск при входе

Settings → Запуск → включи **Запуск при входе в систему**. Приложение регистрируется через `SMAppService.mainApp`; запись появится в *System Settings → General → Login Items*. Выключение из любого места синхронизируется в оба.

## Разработка

Структура:

```
App/             — хост (меню-бар) Swift sources
  Settings/      — табы настроек (Хоткеи, Расписание, Запуск, About)
  Tests/         — XCTest unit-тесты
  Views/         — кастомные brutalist-контролы (ASCIIVolumeBar, ASCIICheckbox, BrutalTimeField)
  Resources/     — Info.plist, entitlements, иконка
Widget/          — widget extension
Shared/          — код и ресурсы, используемые обоими таргетами
  Resources/Localizable.xcstrings — String Catalog (en + ru)
docs/superpowers/ — design-спеки, планы имплементации, история решений
scripts/         — build / codesign / DMG / icon-generator
Casks/devopsradio.rb — Homebrew Cask формула
```

Релиз делается вручную:

```bash
make release
gh release create vX.Y.Z dist/DevOpsRadio-vX.Y.Z.dmg dist/SHA256SUMS.txt --title "DevOpsRadio vX.Y.Z" --notes "..."
```

После релиза не забудь обновить `Casks/devopsradio.rb` (version + sha256) и закоммитить в main.

Сборка:

```bash
make build      # Debug
make test       # Unit-тесты
make release    # Release DMG в dist/
make clean      # Снести build/dist/xcodeproj
```

Xcode-проект генерируется `xcodegen` из `project.yml` — никогда не редактируй `.xcodeproj` руками.

### Стек

- Swift 5.9, SwiftUI, `MenuBarExtra` (macOS 14+).
- `AVFoundation` (AVPlayer для основного стрима, AVAudioPlayer для зацикленных ASMR).
- `MediaPlayer` (`MPNowPlayingInfoCenter`, `MPRemoteCommandCenter`) для медиа-клавиш.
- `ServiceManagement` (`SMAppService.mainApp`) для автозапуска.
- `WidgetKit` + `Link(url:)` для виджета (URL-схема → host).
- [`KeyboardShortcuts`](https://github.com/sindresorhus/KeyboardShortcuts) для глобальных хоткеев.
- XcodeGen, `create-dmg`.

### Тесты

10 unit-тестов на парсинг Icecast JSON (single object / array source / missing source) и Schedule next-event math. `make test`.

## Известные ограничения

- **Виджет не видит состояние плеера.** Показывает только серверный статус стрима. Кнопка toggle — fire-and-forget. App Group IPC требует Apple Developer Team — намеренный scope cut.
- **Frictional первый запуск.** Без Developer ID подписи и нотаризации Gatekeeper требует правый-клик → Open в первый раз.
- **Некоторые строки библиотек не переведены.** Рекордер `KeyboardShortcuts` показывает английское «Record Shortcut» даже на русской локали.

## Лицензия

[MIT](LICENSE). Используй, форки, шипай.
