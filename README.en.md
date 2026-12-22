<div align="center">
  <img src="docs/images/icon.png" width="100" alt="">
  <h1>Mac Unlock Alert</h1>
  <p><a href="https://github.com/web073/MacUnlockAlert/releases/latest/download/MacUnlockAlert.dmg"><img src="docs/images/download-en.png" width="260" alt="Download for macOS"></a></p>
  <p>Get a private Telegram message when your Mac unlocks or someone repeatedly enters the wrong password.</p>
  <p><a href="README.md">Русский</a> · <b>English</b> · <a href="docs/PRIVACY.md#privacy">Privacy</a> · <a href="docs/BUILD.md">Build from source</a></p>
</div>

Mac Unlock Alert is a free, customizable security app for your Mac. You can keep everyday Touch ID unlocks quiet while receiving an alert when someone unlocks your Mac with a password or enters three incorrect passwords in a row.

**macOS 14+ · Apple Silicon and Intel · English and Russian**

![Unlock filters and failure threshold](docs/images/events-en.png)

## Install

1. Download [MacUnlockAlert.dmg](https://github.com/web073/MacUnlockAlert/releases/latest/download/MacUnlockAlert.dmg) and [SHA256SUMS](https://github.com/web073/MacUnlockAlert/releases/latest/download/SHA256SUMS) and [verify the checksum](docs/BUILD.md). Quit any earlier version from the shield menu.
2. Open the DMG, drag the app to **Applications**, open the installed copy and eject the disk image.
3. If you launch the app from the disk image, the first button copies it to Applications. The second keeps it in place. You can retry from **App** later.

<img src="docs/images/install-en.png" width="280" alt="Copy to Applications prompt">

**First launch.** This build is ad hoc signed. It has no Developer ID signature or Apple notarization. If macOS cannot verify the developer, first check the source. Only if you trust the file, try opening it once, then go to **System Settings → Privacy & Security**, find Mac Unlock Alert and choose **Open Anyway**. See [Apple’s instructions](https://support.apple.com/en-us/102445). Stop if macOS reports malware or a damaged file. Keep system protection enabled. You can also [build from source](docs/BUILD.md).

## Connect a bot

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
| App | Launch at login, Dock visibility and Quit. Closing the window keeps the shield menu available. |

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

**Author — [web073](https://github.com/web073)** · [MIT](LICENSE) · [Build and test](docs/BUILD.md)
