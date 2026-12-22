<div align="center">
  <img src="docs/images/icon.png" width="100" alt="">
  <h1>Mac Unlock Alert — Telegram Notifications for macOS</h1>
  <p><b>English</b> · <a href="README.ru.md">Русский</a></p>
  <p><a href="https://github.com/web073/MacUnlockAlert/releases/latest/download/MacUnlockAlert.dmg"><img src="docs/images/download-en.png" width="260" alt="Download for macOS"></a></p>
  <p>Get a private Telegram alert when someone unlocks your Mac or repeatedly enters the wrong password.</p>
</div>

Mac Unlock Alert is a free, open-source macOS menu bar app. By default, it alerts you when someone unlocks your Mac with a password or enters the wrong password three times in a row. Your everyday Touch ID unlocks stay quiet.

Choose **Any method** to include Touch ID and Apple Watch unlocks. You can also attach a webcam snapshot, your Mac’s location or its public IP address to an alert. These extras are off by default. [How your data is handled](docs/PRIVACY.md#privacy)

**macOS 14+ · Apple Silicon and Intel · English and Russian**

![Unlock filters and failure threshold](docs/images/events-en.png)

## Example Telegram alert

With battery level, location and IP details enabled, a message looks like this:

> Mac unlocked with a password<br><br>
> Work Mac · 06/15/2026, 2:32:07 PM<br>
> Battery: 97%<br><br>
> Location: 123 Example Street, London<br><br>
> IP: 192.0.2.42<br>
> London, United Kingdom

## Install on macOS

1. Download [MacUnlockAlert.dmg](https://github.com/web073/MacUnlockAlert/releases/latest/download/MacUnlockAlert.dmg) and [SHA256SUMS](https://github.com/web073/MacUnlockAlert/releases/latest/download/SHA256SUMS) and [verify the checksum](docs/BUILD.md). Quit any earlier version from the shield menu.
2. Open the DMG, drag the app to **Applications**, open the installed copy and eject the disk image.
3. If you launch the app from the disk image, the first button copies it to Applications. The second keeps it in place. You can retry from **App** later.

<img src="docs/images/install-en.png" width="280" alt="Copy to Applications prompt">

**First launch.** This build is ad hoc signed. It has no Developer ID signature or Apple notarization. If macOS cannot verify the developer, first check the source. Only if you trust the file, try opening it once, then go to **System Settings → Privacy & Security**, find Mac Unlock Alert and choose **Open Anyway**. See [Apple’s instructions](https://support.apple.com/en-us/102445). Stop if macOS reports malware or a damaged file. Keep system protection enabled. You can also [build from source](docs/BUILD.md).

## Connect your Telegram bot

1. Send `/newbot` to [@BotFather](https://t.me/BotFather) and create a dedicated Telegram bot. Pairing reads bot updates and can acknowledge earlier messages.
2. Paste the token into **Telegram** and choose **Continue**. Keep both the token and the pairing link private.
3. Open the link, press Start in Telegram and verify your name and private chat ID in the app. Confirm to start monitoring.
4. Use **Send test** to send a text-only test. Lock the screen with **Control + Command + Q**, unlock with your password and compare the **Activity** log with your chat.

![Telegram setup with a blank token field](docs/images/telegram-en.png)

## Settings

| Section | What it controls |
| --- | --- |
| Events | Password only by default, or any unlock. Repeated unlock alerts are filtered for 30 seconds. A separate alert fires every third consecutive password failure. |
| Notifications | Device label (on by default, turn off **Show Mac name** to hide it), message icons, battery, public IP, IP city and country, location, optional Apple address lookup and camera. Extra fields are off by default. |
| Activity | Recent events and the number of pending alerts. |
| App | Language, update checks, launch at login and Dock visibility. Closing the window keeps the shield menu available. |

![Optional message fields](docs/images/options-en.png)

Camera and location need macOS permission. The app can retry a dark shot once and sends one image. Only enable the camera with the consent of anyone in view. IP geography can reflect a VPN exit. [Read about local storage and data recipients](docs/PRIVACY.md#privacy).

![Application settings](docs/images/app-en.png)

## Language and updates

Choose **App → Язык / Language** to change the interface and future Telegram alerts together. For example, the default failure threshold produces **3 incorrect password attempts**.

The app checks GitHub for a stable release on launch and daily while running. An arrow next to the shield indicates an update. Open the shield menu to visit the release page. Downloads and installation are manual. Under **App**, you can turn off automatic checks or select **Check for updates**.

## Limits and removal

The app monitors your current session after login. It reads loginwindow markers that may change with macOS updates. It never receives your password. Any-unlock mode can identify a password, Touch ID or Apple Watch. Watch detection is experimental. Unknown methods get a generic alert. Check detection after updating macOS.

Up to 16 prepared alerts wait in memory. A failed photo upload falls back to text. Network failures can cause duplicates. Pausing or quitting clears the queue. When reporting problems, share versions and reproduction steps without tokens, pairing links, IPs, locations, photos or raw logs.

To uninstall, turn off launch at login and select Telegram → **Disconnect** to remove the bot from Keychain. Quit from the shield menu and trash the app. Delete Telegram history separately.

[Release history](CHANGELOG.md) · **Author — [web073](https://github.com/web073)** · [MIT](LICENSE) · [Build and test](docs/BUILD.md)
