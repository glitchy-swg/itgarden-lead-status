# IT Garden · Статус лидов

Плагин для Codex показывает, кто ждёт ответа, какие задачи просрочены и когда назначены встречи. Нужен доступ к разделу «Статус лидов» в [Sales](https://sales.itgarden.education/leads). Вход в GitHub, SSH-ключи и приглашение в репозиторий не требуются.

## Установка через Codex

Отправь в чат Codex одно сообщение.

> Установи «Статус лидов» из https://github.com/glitchy-swg/itgarden-lead-status по README. Проверь установщик для моей системы, настрой автообновление раз в час и проверь, что плагин включён.

После установки войди в Sales в браузере, доступном Codex. В новом чате напиши «Используй $lead-status-sales. Кто сейчас ждёт ответа? Дай ссылки на сделки и Telegram».

Плагин читает сводку по запросу. Он не открывает переписки, не отмечает сообщения прочитанными и ничего не отправляет. Персональные ссылки из ответов нельзя пересылать другим людям. Если Sales показывает «Нет доступа», обратись к администратору.

## Порядок установки

Нужны Git и Codex с поддержкой команды `codex plugin`. Используй обычную учётную запись без повышения прав администратора. Склонируй ветку main в новую временную папку, открой её и проверь содержимое установщика. Если плагин уже устанавливали, сначала проверь источник по инструкции ниже.

```sh
git clone --depth 1 --branch main https://github.com/glitchy-swg/itgarden-lead-status.git
cd itgarden-lead-status
```

Проверь `codex plugin marketplace list --json`. Если `itgarden-work` отсутствует, указывает на локальную папку или уже на этот репозиторий в main, запускай установщик сразу. Если этот каталог ранее установили из другого Git-репозитория IT Garden, проверь, что у него только один плагин `itgarden-lead-status-live`. Сохрани старый адрес и ветку для возврата, затем после успешного клонирования новой версии выполни `codex plugin marketplace remove itgarden-work` и установи новую версию. При ошибке верни прежний источник через `codex plugin marketplace add` с сохранёнными адресом и веткой. Не удаляй другие каталоги и не заменяй неизвестный источник.

- macOS — выполни `bash setup/install-mac.sh`.
- Windows — в PowerShell выполни `.\setup\install-windows.ps1`. Нужен Codex CLI в PATH. Соблюдай политику запуска скриптов организации.

Установщик регистрирует каталог, ставит плагин и создаёт одно задание пользователя для обновления при входе и каждый час. Установщик не обращается к Sales. Задание запускает только `codex plugin marketplace upgrade itgarden-work`. Для обновлений нужен интернет. Новую версию используй в новом чате.

Для проверки выполни `codex plugin list --marketplace itgarden-work`. У `itgarden-lead-status-live` должен быть статус `installed, enabled`. Проверить источник можно командой `codex plugin marketplace list --json` по записи `itgarden-work`. Если команда не поддерживается, обнови Codex. Не меняй другие каталоги или права в Sales.

### Установка без расписания

Если система не поддерживает установщик, можно установить плагин вручную.

```sh
codex plugin marketplace add https://github.com/glitchy-swg/itgarden-lead-status.git --ref main
codex plugin add itgarden-lead-status-live@itgarden-work
codex plugin list --marketplace itgarden-work
```

Для отключения расписания на Mac выполни `bash setup/install-mac.sh --stop`, на Windows — `.\setup\install-windows.ps1 -Stop`. Для удаления плагина после отключения расписания выполни `codex plugin remove itgarden-lead-status-live@itgarden-work`.
