# Какие данные обрабатывает Mac Unlock Alert

[English](#privacy) · [На главную](../README.md)

Приложение работает в текущем сеансе macOS. У проекта нет собственного сервера для уведомлений, встроенной аналитики или рекламных модулей. Для доставки нужен Telegram. Используйте программу на своём Mac и заранее предупредите всех, кто им пользуется.

## Что происходит на Mac

- Программа читает отфильтрованные сообщения процесса loginwindow из системного журнала. По ним она определяет факт разблокировки и считает ошибки. Символы пароля, отпечатки пальцев и образцы биометрии приложение не получает.
- Токен бота, его имя и номер чата хранятся в Связке ключей. Параметры приложения, включая выбранное название Mac, сохраняются в настройках пользователя.
- В памяти остаются последние 60 записей журнала и до 16 подготовленных уведомлений. Выход из программы очищает их. Пауза очищает очередь, но сохраняет журнал. Запрос, который уже ушёл в сеть, может завершиться после паузы.
- Для автозапуска macOS регистрирует приложение как объект входа. Включение автозапуска добровольное.

## Что покидает устройство

**Обновления.** По умолчанию приложение запрашивает последний релиз у api.github.com, даже если наблюдение приостановлено. GitHub видит сетевой IP. Токен Telegram, данные чата и события в запрос не входят. Язык, время последней успешной проверки и доступная новая версия сохраняются локально. Автопроверку можно отключить в разделе «Приложение».

| Условие | Получатель и данные |
| --- | --- |
| Привязка бота | Telegram проверяет токен. Приложение читает обновления бота и ищет личное сообщение с одноразовым кодом. Ссылка действует примерно три минуты. Используйте отдельного бота, поскольку чтение может подтвердить его предыдущие обновления. |
| Проверка связи | Выбранный чат Telegram получает тестовый текст. Камера и геопозиция для теста не используются. |
| Событие | В Telegram отправляются тип события, способ входа или число ошибок и местное время. Название Mac включено по умолчанию. Его можно скрыть в «Уведомлениях». |
| Заряд батареи | Процент заряда добавляется к сообщению, если он доступен. |
| Камера | После разрешения macOS камера делает снимок при выбранном событии. При тёмном кадре возможна вторая попытка. В Telegram отправляется один снимок. Приложение не сохраняет фото в файл. |
| Геопозиция | Службы геолокации macOS определяют координаты. В Telegram уходит местоположение. При включённом поиске адреса координаты обрабатывает сервис Apple. Если адрес не найден, отправляются координаты. |
| Внешний IP | Приложение обращается к api.ipify.org. Для города и страны используется ipwho.is, при сбое возможен запрос к api.ipify.org. Полученный IP и доступные названия мест добавляются в Telegram. |

Дополнительные поля по умолчанию отключены. Каждый сетевой сервис видит IP, с которого поступил запрос. Отключение строки IP в сообщениях отключает специальные запросы к IP-сервисам. Приложение не проверяет наличие VPN. Местоположение по IP может указывать на сервер VPN. Включайте камеру только с согласия людей, которые могут попасть в кадр.

Личный чат с ботом хранится в Telegram. Не отправляйте туда фото и адрес, если облачное хранение для вас неприемлемо. См. [политику Telegram](https://telegram.org/privacy), [службы геопозиции Apple](https://www.apple.com/legal/privacy/data/ru/location-services/), [ipify](https://www.ipify.org/) и [IPWhois](https://ipwhois.io/documentation).

## Как удалить данные

Отключите автозапуск, затем откройте Telegram в приложении и нажмите «Отключить». Это удалит запись бота из Связки ключей и сбросит параметры наблюдения. Настройки Dock и предложения установки сохраняются отдельно. Завершите программу и удалите её из «Программ». Историю чата удалите в Telegram. Если токен стал известен посторонним, отзовите его в [BotFather](https://t.me/BotFather).

# Privacy

**Updates.** By default, the app requests the latest release from api.github.com even when monitoring is paused. GitHub sees the connecting IP. Requests exclude the Telegram token, chat data and events. Language, last successful check time and available update version are stored locally. Disable automatic checks under App.

[English overview](../README.en.md)

Mac Unlock Alert runs in the current macOS session. It has no developer-operated notification server, analytics or ads. Use it on your own Mac and tell everyone who uses the device.

**Local data.** The app reads selected loginwindow log messages to detect unlocks and count failed attempts. It does not receive passwords, fingerprints or biometric samples. The bot token, username and chat ID go into Keychain. Preferences include the display name you choose. The last 60 activity entries and up to 16 prepared alerts stay in memory. Quitting clears both. Pausing clears the queue. Requests already in flight may finish. Optional login startup registers the app with macOS.

**Telegram.** During pairing the app checks the bot token and reads bot updates for a private message containing a one-time code. The link lasts about three minutes. Use a dedicated bot because polling can acknowledge earlier updates. A connection test sends text only. Alerts include the event, available unlock method or failure count and local time. The device label is shown by default and can be hidden in notification settings. Bot conversations are stored in Telegram. See [Telegram’s privacy policy](https://telegram.org/privacy).

**Optional data.** All extra fields are off by default. Battery level, a camera image, location and public IP can be added to alerts. macOS controls camera and location access. The app may retry a dark shot once and sends one image without writing a photo file. Only enable the camera with the consent of anyone who may be photographed. Location comes from macOS. Optional address lookup sends coordinates to Apple and falls back to coordinates when unavailable. IP lookup uses api.ipify.org. City and country lookup uses ipwho.is with api.ipify.org as a fallback. Network services see the connecting IP even when the IP field is disabled. The app does not enforce VPN use. IP geography may describe the VPN exit.

**Removal.** Turn off login startup and use Telegram → «Отключить» to remove the bot from Keychain and reset monitoring preferences. Dock and installation preferences are separate. Quit and remove the app. Delete chat history in Telegram separately and revoke exposed tokens through [BotFather](https://t.me/BotFather).
