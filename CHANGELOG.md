# Mac Unlock Alert 0.1.6

## Русский

Бесплатное приложение для строки меню macOS. Отправляет в личный чат Telegram уведомления о разблокировке экрана и повторных ошибках пароля. В разделе «Приложение» указаны профиль автора web073 и Telegram для обратной связи. В README добавлена кнопка скачивания DMG.

- macOS 14 или новее. Универсальная сборка для Apple Silicon и Intel. Интерфейс на русском языке.
- Скачайте `MacUnlockAlert.dmg` и `SHA256SUMS`. Проверьте сумму командой `shasum -a 256 -c SHA256SUMS` в папке с обоими файлами. Перетащите приложение в «Программы».
- Сборка без Developer ID и нотариализации Apple. macOS может заблокировать первый запуск. См. инструкцию в README и [рекомендации Apple](https://support.apple.com/ru-ru/102445).
- Для работы нужен отдельный бот Telegram. Камера, геопозиция и запросы внешнего IP по умолчанию выключены. Перед включением ознакомьтесь с PRIVACY.md в папке docs.
- Распознавание зависит от системного журнала. Поддержка Apple Watch экспериментальная.

## English

A free macOS menu bar app for private Telegram alerts about screen unlocks and repeated incorrect passwords. Version 0.1.6 adds the author’s GitHub profile and Telegram contact to the app settings and a DMG download button to the README.

- macOS 14 or later. Universal Apple Silicon and Intel build. Russian interface.
- Download `MacUnlockAlert.dmg` and `SHA256SUMS`. Run `shasum -a 256 -c SHA256SUMS` in the folder containing both files. Drag the app to Applications.
- No Developer ID signature or Apple notarization. macOS may block the first launch. See README.en.md and [Apple’s instructions](https://support.apple.com/en-us/102445).
- A dedicated Telegram bot is required. Camera, location and public IP lookups are off by default. See docs/PRIVACY.md before enabling them.
- Detection depends on system log markers. Apple Watch support is experimental.
