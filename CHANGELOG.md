# Mac Unlock Alert 0.1.8

## English

- Switch the interface and Telegram alerts between English and Russian under App.
- Check GitHub for stable releases automatically or manually. An arrow beside the shield indicates an available update.
- Password alerts now use singular and plural forms, such as “3 incorrect password attempts”.

## Русский

- В разделе «Приложение» можно переключить интерфейс и сообщения Telegram между русским и английским.
- Добавлены автоматическая и ручная проверка стабильных релизов GitHub. Стрелка у щита сообщает о новой версии.
- Заголовок ошибки учитывает число попыток, например «3 неверных ввода пароля».

# Mac Unlock Alert 0.1.7

## What's new

- Larger menu bar shield.
- A blank line separates the Telegram alert title from the date.
- You can hide the Mac name in Notifications without losing the saved name or hiding the timestamp.
- The installer window now shows only the app and the Applications folder, without extra scrolling.

Requires macOS 14 or later on Apple Silicon or Intel. This build has no Developer ID signature or Apple notarization. See the [installation guide](https://github.com/web073/MacUnlockAlert/blob/v0.1.7/README.en.md).

---

## Что изменилось

- Щит в строке меню стал крупнее.
- В уведомлениях Telegram появилась пустая строка между заголовком и датой.
- В разделе «Уведомления» можно выключить «Показывать название Mac». Дата и время останутся в сообщении, а название сохранится в настройках.
- В окне DMG теперь видны только приложение и папка «Программы». Убрали лишнюю прокрутку и служебные файлы из окна установки.

## Установка

Для macOS 14 и новее, Apple Silicon и Intel. Скачайте `MacUnlockAlert.dmg` и `SHA256SUMS`. В папке с обоими файлами выполните `shasum -a 256 -c SHA256SUMS`. Если результат проверки — `MacUnlockAlert.dmg: OK`, откройте образ и перетащите приложение в «Программы».

У сборки нет подписи Developer ID и нотариализации Apple. Если macOS блокирует первый запуск, см. [инструкцию в README](https://github.com/web073/MacUnlockAlert/blob/v0.1.7/README.md).

# Mac Unlock Alert 0.1.6

## English

A free macOS menu bar app for private Telegram alerts about screen unlocks and repeated incorrect passwords. Version 0.1.6 adds the author’s GitHub profile and Telegram contact to the app settings and a DMG download button to the README.

- macOS 14 or later. Universal Apple Silicon and Intel build. Russian interface.
- Download `MacUnlockAlert.dmg` and `SHA256SUMS`. Run `shasum -a 256 -c SHA256SUMS` in the folder containing both files. Drag the app to Applications.
- No Developer ID signature or Apple notarization. macOS may block the first launch. See the [installation guide](https://github.com/web073/MacUnlockAlert/blob/v0.1.6/README.en.md) and [Apple’s instructions](https://support.apple.com/en-us/102445).
- A dedicated Telegram bot is required. Camera, location and public IP lookups are off by default. See docs/PRIVACY.md before enabling them.
- Detection depends on system log markers. Apple Watch support is experimental.

---

## Русский

Бесплатное приложение для строки меню macOS. Отправляет в личный чат Telegram уведомления о разблокировке экрана и повторных ошибках пароля. В разделе «Приложение» указаны профиль автора web073 и Telegram для обратной связи. В README добавлена кнопка скачивания DMG.

- macOS 14 или новее. Универсальная сборка для Apple Silicon и Intel. Интерфейс на русском языке.
- Скачайте `MacUnlockAlert.dmg` и `SHA256SUMS`. Проверьте сумму командой `shasum -a 256 -c SHA256SUMS` в папке с обоими файлами. Перетащите приложение в «Программы».
- Сборка без Developer ID и нотариализации Apple. macOS может заблокировать первый запуск. См. инструкцию в README и [рекомендации Apple](https://support.apple.com/ru-ru/102445).
- Для работы нужен отдельный бот Telegram. Камера, геопозиция и запросы внешнего IP по умолчанию выключены. Перед включением ознакомьтесь с PRIVACY.md в папке docs.
- Распознавание зависит от системного журнала. Поддержка Apple Watch экспериментальная.
