import AVFoundation
import CoreLocation
import ServiceManagement
import SwiftUI

let mintInk = Color(red: 0.03, green: 0.46, blue: 0.39)
var pages: [(String, String)] {
  [
    ("Telegram", "paperplane.fill"), (L("События", "Events"), "bolt.fill"),
    (L("Уведомления", "Notifications"), "bell.badge.fill"),
    (L("Журнал", "Activity"), "clock.arrow.circlepath"), (L("Приложение", "App"), "gearshape.fill"),
  ]
}

struct Content: View {
  @ObservedObject var model: Model
  @ObservedObject var updates: Updates
  var body: some View {
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 11) {
          Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 46, height: 46)
          Text("Mac Unlock\nAlert").fixedSize().font(
            .system(size: 16, weight: .bold, design: .rounded))
        }.padding(.bottom, 26)
        ForEach(pages.indices, id: \.self) { i in
          Button {
            model.page = i
            if !model.busy { model.notice = "" }
          } label: {
            HStack(spacing: 10) {
              Image(systemName: pages[i].1).frame(width: 19)
              Text(pages[i].0).fontWeight(.medium)
              Spacer()
            }.padding(11).background(
              model.page == i ? Color.white.opacity(0.16) : .clear,
              in: RoundedRectangle(cornerRadius: 10))
          }.buttonStyle(.plain)
        }
        Spacer()
        Divider().overlay(.white.opacity(0.15))
        HStack {
          Circle().fill(model.running ? Color.mint : .orange).frame(width: 8, height: 8)
          Text(model.status).font(.system(size: 12, weight: .medium))
        }.padding(.vertical, 8)
        if model.account != nil {
          Button(
            model.preferences.enabled ? L("Приостановить", "Pause") : L("Возобновить", "Resume")
          ) {
            model.preferences.enabled.toggle()
          }
          .buttonStyle(.bordered).controlSize(.large)
        }
      }.foregroundStyle(.white).padding(18).frame(width: 211)
        .background(
          LinearGradient(
            colors: [
              Color(red: 0.06, green: 0.20, blue: 0.24), Color(red: 0.045, green: 0.11, blue: 0.16),
            ], startPoint: .topLeading, endPoint: .bottomTrailing))
      VStack(alignment: .leading, spacing: 18) {
        HStack {
          Text(pages[model.page].0).font(.system(size: 27, weight: .bold, design: .rounded))
          Spacer()
          if let version = updates.available {
            Link(
              L("Скачать ", "Download ") + version + L(" с GitHub ↗", " from GitHub ↗"),
              destination: Release.page)
          }
        }
        Group {
          switch model.page {
          case 1: events
          case 2: ScrollView { details.padding(1) }
          case 3: history
          case 4: ScrollView { appOptions.padding(1) }
          default: telegram
          }
        }
        if !model.notice.isEmpty {
          Text(model.notice).foregroundStyle(.secondary).fixedSize(
            horizontal: false, vertical: true)
        }
        Spacer(minLength: 0)
      }.padding(30).frame(maxWidth: .infinity, alignment: .leading)
    }.environment(\.locale, Locale(identifier: model.english ? "en" : "ru")).frame(
      width: 782, height: 562
    ).tint(mintInk)
      .alert(L("Отключить Telegram?", "Disconnect Telegram?"), isPresented: $model.remove) {
        Button(L("Отмена", "Cancel"), role: .cancel) {}
        Button(L("Отключить", "Disconnect"), role: .destructive) { model.disconnect() }
      } message: {
        Text(
          L(
            "Мониторинг остановится. Токен, настройки событий, очередь и журнал будут удалены. Автозапуск настраивается отдельно.",
            "Monitoring will stop. This removes your token, event settings, queue and activity history. Login settings are managed separately."
          )
        )
      }
      .alert(L("Отправлять фото с камеры?", "Send camera photos?"), isPresented: $model.askCamera) {
        Button(L("Отмена", "Cancel"), role: .cancel) {}
        Button(L("Разрешить", "Allow")) {
          Task {
            if await AVCaptureDevice.requestAccess(for: .video) {
              model.preferences.camera = true
            } else {
              model.notice = L(
                "Разрешите доступ к камере в настройках конфиденциальности macOS.",
                "Allow camera access in macOS Privacy & Security settings.")
            }
          }
        }
      } message: {
        Text(
          L(
            "При каждом выбранном событии Mac сделает снимок и отправит в личный чат. Включайте только с согласия людей в кадре.",
            "For each selected event, your Mac will take a photo and send it to your private chat. Only enable this with consent from everyone in view."
          )
        )
      }
      .alert(L("Передавать координаты?", "Share your location?"), isPresented: $model.askLocation) {
        Button(L("Отмена", "Cancel"), role: .cancel) {}
        Button(L("Включить", "Enable")) {
          Task {
            model.position.manager.requestWhenInUseAuthorization()
            if await model.position.read() != nil {
              model.preferences.location = true
            } else {
              model.notice = L(
                "Координаты недоступны. Проверьте службы геолокации и повторите.",
                "Location unavailable. Check Location Services and try again.")
            }
          }
        }
      } message: {
        Text(
          L(
            "При настройке Mac проверит доступ к геопозиции. Затем координаты будут уходить в Telegram с каждым оповещением.",
            "Your Mac will check location access now. Future alerts will include coordinates sent to Telegram."
          )
        )
      }
  }
  @ViewBuilder var telegram: some View {
    if let a = model.account {
      card {
        Label("@" + a.bot, systemImage: "checkmark.seal.fill").font(.title2.bold())
        Text(L("Личный чат · \(String(a.chat))", "Private chat · \(String(a.chat))"))
          .foregroundStyle(.secondary)
        HStack {
          Button(L("Отправить тест", "Send test")) { model.test() }.buttonStyle(.borderedProminent)
          Button(L("Отключить…", "Disconnect…")) { model.remove = true }
        }.disabled(model.busy).controlSize(.large)
      }
      Text(
        L(
          "Для проверки заблокируйте экран сочетанием ⌃⌘Q и разблокируйте его паролем. Результат появится в журнале.",
          "Press ⌃⌘Q to lock the screen, then unlock it with your password. Check Activity for the result."
        )
      )
      Button(L("Выбрать события →", "Choose events →")) { model.page = 1 }
    } else {
      Text(
        L(
          "Получайте сообщения о разблокировке Mac в личном чате. Для настройки понадобится отдельный Telegram-бот.",
          "Get Mac unlock alerts in a private chat. Create a dedicated Telegram bot to get started."
        )
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      card {
        if let a = model.candidate {
          step(3, L("Проверьте получателя", "Confirm the recipient"))
          Text(model.recipient + " · " + String(a.chat)).textSelection(.enabled)
          Text(
            L("Бот @", "Bot @") + a.bot
              + L(" будет отправлять уведомления в этот чат.", " will send alerts to this chat."))
          Button(L("Подключить и начать наблюдение", "Connect and start monitoring")) {
            model.confirm()
          }.buttonStyle(
            .borderedProminent)
        } else if let url = model.link {
          step(2, L("Откройте личный чат", "Open a private chat"))
          Text(
            L(
              "Нажмите «Старт» в Telegram. Одноразовая ссылка действует 3 минуты. Не пересылайте её.",
              "Tap Start in Telegram. The one-time link expires in 3 minutes. Do not forward it."))
          HStack {
            Link(L("Открыть Telegram ↗", "Open Telegram ↗"), destination: url)
            Button(model.copied ? L("Скопировано", "Copied") : L("Скопировать ссылку", "Copy link"))
            {
              NSPasteboard.general.clearContents()
              NSPasteboard.general.setString(url.absoluteString, forType: .string)
              model.copied = true
            }
          }
          HStack {
            ProgressView().controlSize(.small)
            Text(L("Ждём подтверждения…", "Waiting for confirmation…"))
          }
        } else {
          step(1, L("Создайте бота", "Create a bot"))
          Link(
            L("Открыть @BotFather ↗", "Open @BotFather ↗"),
            destination: URL(string: "https://t.me/BotFather")!)
          Text(
            LocalizedStringKey(
              L(
                "Отправьте **/newbot** и задайте имя. Вставьте полученный токен ниже.",
                "Send **/newbot** and choose a name. Paste the token below."))
          ).fixedSize(
            horizontal: false, vertical: true)
          SecureField(L("Токен от BotFather", "BotFather token"), text: $model.token).controlSize(
            .large
          ).disabled(
            model.busy)
          Button(L("Продолжить →", "Continue →")) {
            model.copied = false
            model.connect(model.token)
            model.token = ""
          }
          .keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent).controlSize(.large)
          .disabled(model.token.isEmpty || model.busy)
        }
        if model.busy || model.candidate != nil { Button(L("Отмена", "Cancel")) { model.cancel() } }
      }
      Label(
        L(
          "Токен сохраняется в Связке ключей этого Mac. Камера и геопозиция по умолчанию выключены.",
          "The token is stored in this Mac’s Keychain. Camera and location are off by default."),
        systemImage: "lock.shield"
      ).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
  func step(_ n: Int, _ title: String) -> some View {
    HStack {
      Text(String(n)).bold().foregroundStyle(.white).frame(width: 26, height: 26).background(
        mintInk, in: Circle())
      Text(title).font(.title3.bold())
    }
  }
  func card<C: View>(spacing: CGFloat = 15, @ViewBuilder _ content: () -> C) -> some View {
    VStack(alignment: .leading, spacing: spacing, content: content).padding(20).frame(
      maxWidth: .infinity, alignment: .leading
    )
    .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 16))
    .overlay(RoundedRectangle(cornerRadius: 16).stroke(.primary.opacity(0.08)))
  }
  var events: some View {
    card {
      Text(L("Когда отправлять сообщение", "When to send an alert")).font(.headline)
      Picker(L("Разблокировка", "Unlock method"), selection: $model.preferences.all) {
        Text(L("Только по паролю", "Password only")).tag(false)
        Text(L("Любым способом", "Any method")).tag(true)
      }.pickerStyle(.segmented).labelsHidden()
      Text(
        L(
          "Режим «Только по паролю» пропускает Touch ID и Apple Watch. Распознавание зависит от системного журнала macOS.",
          "Password only skips Touch ID and Apple Watch unlocks. Detection depends on the macOS system log."
        )
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Stepper(
        L(
          "Интервал между разблокировками · \(model.preferences.interval) с",
          "Minimum time between unlock alerts · \(model.preferences.interval) s"),
        value: $model.preferences.interval, in: 0...300, step: 5)
      Divider()
      Toggle(
        L("Ошибки при вводе пароля", "Incorrect password attempts"),
        isOn: $model.preferences.failures)
      Stepper(
        L(
          "Порог ошибок подряд · \(model.preferences.threshold)",
          "Consecutive attempts · \(model.preferences.threshold)"),
        value: $model.preferences.threshold,
        in: 1...20
      ).disabled(!model.preferences.failures)
      Text(
        L(
          "После успешной разблокировки отсчёт начинается заново. Сам пароль приложение не получает.",
          "The counter resets after a successful unlock. The app never receives your password.")
      ).foregroundStyle(.secondary)
    }
  }
  var details: some View {
    card {
      Toggle(
        L("Показывать название Mac", "Show Mac name"),
        isOn: Binding(
          get: { model.preferences.displaysName }, set: { model.preferences.showName = $0 }))
      if model.preferences.displaysName {
        TextField(L("Название Mac", "Mac name"), text: $model.preferences.name).textFieldStyle(
          .roundedBorder)
      }
      Divider()
      Toggle(
        L("Показывать иконки в сообщениях", "Show icons in messages"),
        isOn: Binding(
          get: { model.preferences.icons == true }, set: { model.preferences.icons = $0 }))
      Toggle(L("Заряд батареи", "Battery level"), isOn: $model.preferences.battery)
      Toggle(L("Внешний IP", "Public IP address"), isOn: $model.preferences.ip)
      if model.preferences.ip {
        Toggle(
          L("Город и страна по IP через ipwho.is", "City and country by IP via ipwho.is"),
          isOn: Binding(
            get: { model.preferences.ipRegion == true }, set: { model.preferences.ipRegion = $0 }))
        Text(
          L(
            "При VPN город может относиться к серверу VPN. Для IP без города используется api.ipify.org.",
            "With a VPN, the city may be that of the VPN server. IP-only lookup uses api.ipify.org."
          )
        ).font(.caption).foregroundStyle(.secondary)
      }
      Toggle(
        L("Геопозиция Mac", "Mac location"),
        isOn: Binding(
          get: { model.preferences.location },
          set: {
            if $0 {
              model.askLocation = true
            } else {
              model.preferences.useAddress = false
              model.preferences.location = false
            }
          }))
      if model.preferences.location {
        Toggle(
          L(
            "Определять адрес через Apple вместо координат",
            "Use Apple to look up an address instead of coordinates"),
          isOn: Binding(
            get: { model.preferences.useAddress == true },
            set: { model.preferences.useAddress = $0 }))
      }
      Toggle(
        L("Снимок с камеры", "Camera photo"),
        isOn: Binding(
          get: { model.preferences.camera },
          set: { if $0 { model.askCamera = true } else { model.preferences.camera = false } }))
      Divider()
      Text(
        L(
          "Дополнительные данные отправляются в Telegram. Фото остаётся в памяти до попытки отправки. Если данные недоступны, приложение отправит текст.",
          "Extra details are sent to Telegram. Photos stay in memory until delivery is attempted. If details are unavailable, the app sends text."
        )
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }.toggleStyle(.switch)
  }
  var history: some View {
    VStack(alignment: .leading) {
      HStack {
        Text(
          L(
            "В очереди: \(model.pending)  ·  Журнал до выхода",
            "Queued: \(model.pending)  ·  Activity clears on quit"))
        Spacer()
        Button(L("Очистить", "Clear")) { model.events = [] }
      }
      if model.events.isEmpty {
        ContentUnavailableView(L("Событий пока нет", "No events yet"), systemImage: "clock")
      } else {
        List(Array(model.events.enumerated()), id: \.offset) { item in
          Text(item.element).monospacedDigit().padding(.vertical, 4)
        }.clipShape(RoundedRectangle(cornerRadius: 12))
      }
    }
  }
  var appOptions: some View {
    card(spacing: 8) {
      Picker("Язык / Language", selection: $model.english) {
        Text("Русский").tag(false)
        Text("English").tag(true)
      }.pickerStyle(.segmented)
      Toggle(
        L("Показывать значок в Dock", "Show icon in Dock"),
        isOn: Binding(get: { model.showDock }, set: model.setDock)
      )
      .toggleStyle(.switch)
      if !Installation.installed {
        Button(L("Скопировать в «Программы»…", "Copy to Applications…")) {
          Installation.offer(automatic: false) {}
        }
      }
      Toggle(
        L("Открывать при входе в macOS", "Open at login"),
        isOn: Binding(get: { model.login == .enabled }, set: model.setLogin)
      ).toggleStyle(.switch)
      if model.login == .requiresApproval {
        Button(L("Разрешить в системных настройках", "Allow in System Settings")) {
          SMAppService.openSystemSettingsLoginItems()
        }
      }
      Text(
        L(
          "Закрытие окна оставит значок щита в строке меню. Пауза или выход очищают очередь и останавливают наблюдение.",
          "Closing this window keeps the shield in the menu bar. Pausing or quitting clears the queue and stops monitoring."
        )
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Divider()
      VStack(alignment: .leading, spacing: 6) {
        Text("Mac Unlock Alert · " + Release.installed).font(.headline)
        Toggle(
          L(
            "Автоматически проверять обновления на GitHub", "Automatically check GitHub for updates"
          ), isOn: $updates.automatic
        )
        .toggleStyle(.switch)
        HStack {
          Button(
            updates.checking
              ? L("Проверяем…", "Checking…") : L("Проверить обновления", "Check for updates")
          ) { updates.check() }
          .disabled(updates.checking)
          if let version = updates.available {
            Text(L("Доступна версия ", "Version available: ") + version)
          }
        }
        if !updates.message.isEmpty {
          Text(updates.message).foregroundStyle(.secondary)
        }
        Divider()
        Text(L("Бесплатное приложение", "Free app"))
        Text(
          LocalizedStringKey(
            L(
              "Автор — [web073](https://github.com/web073)",
              "Created by [web073](https://github.com/web073)")))
      }
      VStack(alignment: .leading, spacing: 7) {
        Text(L("Контакты", "Contact")).font(.headline)
        Link(destination: URL(string: "https://t.me/web073")!) {
          Label("Telegram · @web073", systemImage: "paperplane")
        }.help(L("Написать в Telegram", "Message on Telegram"))
      }
      VStack(alignment: .leading, spacing: 6) {
        Text(L("Поддержите автора", "Support the developer")).font(.headline)
        Text(
          LocalizedStringKey(
            L(
              "Если приложение вам пригодилось, поставьте звезду на [GitHub](https://github.com/web073/MacUnlockAlert) или расскажите о нём друзьям.",
              "If you find the app useful, star it on [GitHub](https://github.com/web073/MacUnlockAlert) or share it with friends."
            ))
        )
        .fixedSize(horizontal: false, vertical: true)
      }
      Text(
        L(
          "После обновления macOS проверьте распознавание событий в журнале.",
          "After a macOS update, check Activity to confirm events are detected.")
      )
      .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Button(L("Завершить приложение", "Quit Mac Unlock Alert")) { NSApp.terminate(nil) }
    }.onReceive(
      NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
    ) { _ in model.login = SMAppService.mainApp.status }
  }
}
