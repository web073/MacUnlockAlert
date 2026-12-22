# Build from source · Самостоятельная сборка

[Project overview](../README.md) · [Русский](../README.ru.md)

Use macOS with Apple developer tools, a Swift compiler and a macOS SDK. Run these commands from the source directory. The app itself has no third-party package dependencies.

Для сборки нужны macOS, инструменты разработчика Apple с компилятором Swift и SDK macOS. Откройте Терминал в корне исходников. Сборка приложения не скачивает сторонние библиотеки.

```sh
bash test.sh
bash build.sh
```

- **Tests / Тесты** — тестовые события, синтетические JPEG и имитация Telegram и IP-сервисов. No bot, camera or network connection is needed for these checks.
- **App / Приложение** — `build/Mac Unlock Alert.app` (arm64 + x86_64).
- **Archive / Архив** — `build/MacUnlockAlert.zip`.

The build uses an ad hoc signature without a Developer ID certificate. Quit any other copy first. macOS may request permissions again after a rebuild.

Скрипт ставит локальную подпись ad hoc. Сертификат Developer ID не используется. При смене сборки macOS может повторно запросить разрешения. Перед запуском завершите другую копию приложения.

## Disk image · Образ диска

Python is only needed to package the DMG. The script mounts a temporary image and verifies the final checksum. Tested with Python 3.11 and dmgbuild 2.0.0.

Python нужен только для упаковки DMG. Скрипт временно подключает образ и проверяет его контрольную сумму. Сборка проверялась с Python 3.11 и dmgbuild 2.0.0.

```sh
python3 -m venv build/dmg-env
source build/dmg-env/bin/activate
python3 -m pip install dmgbuild==2.0.0
bash package.sh
```

The output directory is `build/<version>/`. To verify a downloaded image, put the matching SHA256SUMS file next to the DMG and run the following command there.

Файлы релиза появятся в папке версии внутри build. Чтобы проверить скачанный DMG, положите рядом с ним SHA256SUMS из того же релиза и выполните команду ниже в этой папке.

```sh
shasum -a 256 -c SHA256SUMS
```

Expect OK. Do not open a file that fails verification. A matching checksum confirms file integrity but does not authenticate the publisher.

Результат должен быть OK. При несовпадении не открывайте файл. Контрольная сумма подтверждает совпадение с опубликованным файлом. Она не устанавливает личность автора.
