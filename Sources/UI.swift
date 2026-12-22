import AVFoundation
import CoreLocation
import ServiceManagement
import SwiftUI

let mintInk = Color(red: 0.03, green: 0.46, blue: 0.39)
let pages = [
  ("Telegram", "paperplane.fill"), ("События", "bolt.fill"), ("Уведомления", "bell.badge.fill"),
  ("Журнал", "clock.arrow.circlepath"), ("Приложение", "gearshape.fill"),
]

struct Content: View {
  @ObservedObject var model: Model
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
          Button(model.preferences.enabled ? "Приостановить" : "Возобновить") {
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
        Text(pages[model.page].0).font(.system(size: 27, weight: .bold, design: .rounded))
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
    }.frame(width: 782, height: 562).tint(mintInk)
      .alert("Отключить Telegram?", isPresented: $model.remove) {
        Button("Отмена", role: .cancel) {}
        Button("Отключить", role: .destructive) { model.disconnect() }
      } message: {
        Text(
          "Мониторинг остановится. Токен, настройки событий, очередь и журнал будут удалены. Автозапуск настраивается отдельно."
        )
      }
      .alert("Отправлять фото с камеры?", isPresented: $model.askCamera) {
        Button("Отмена", role: .cancel) {}
        Button("Разрешить") {
          Task {
            if await AVCaptureDevice.requestAccess(for: .video) {
              model.preferences.camera = true
            } else {
              model.notice = "Разрешите доступ к камере в настройках конфиденциальности macOS."
            }
          }
        }
      } message: {
        Text(
          "При каждом выбранном событии Mac сделает снимок и отправит в личный чат. Включайте только с согласия людей в кадре."
        )
      }
      .alert("Передавать координаты?", isPresented: $model.askLocation) {
        Button("Отмена", role: .cancel) {}
        Button("Включить") {
          Task {
            model.position.manager.requestWhenInUseAuthorization()
            if await model.position.read() != nil {
              model.preferences.location = true
            } else {
              model.notice = "Координаты недоступны. Проверьте службы геолокации и повторите."
            }
          }
        }
      } message: {
        Text(
          "При настройке Mac проверит доступ к геопозиции. Затем координаты будут уходить в Telegram с каждым оповещением."
        )
      }
  }
  @ViewBuilder var telegram: some View {
    if let a = model.account {
      card {
        Label("@" + a.bot, systemImage: "checkmark.seal.fill").font(.title2.bold())
        Text("Личный чат · \(String(a.chat))").foregroundStyle(.secondary)
        HStack {
          Button("Отправить тест") { model.test() }.buttonStyle(.borderedProminent)
          Button("Отключить…") { model.remove = true }
        }.disabled(model.busy).controlSize(.large)
      }
      Text(
        "Для проверки заблокируйте экран сочетанием ⌃⌘Q и разблокируйте его паролем. Результат появится в журнале."
      )
      Button("Выбрать события →") { model.page = 1 }
    } else {
      Text(
        "Получайте сообщения о разблокировке Mac в личном чате. Для настройки понадобится отдельный Telegram-бот."
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      card {
        if let a = model.candidate {
          step(3, "Проверьте получателя")
          Text(model.recipient + " · " + String(a.chat)).textSelection(.enabled)
          Text("Бот @" + a.bot + " будет отправлять уведомления в этот чат.")
          Button("Подключить и начать наблюдение") { model.confirm() }.buttonStyle(
            .borderedProminent)
        } else if let url = model.link {
          step(2, "Откройте личный чат")
          Text(
            "Нажмите «Старт» в Telegram. Одноразовая ссылка действует 3 минуты. Не пересылайте её.")
          HStack {
            Link("Открыть Telegram ↗", destination: url)
            Button(model.copied ? "Скопировано" : "Скопировать ссылку") {
              NSPasteboard.general.clearContents()
              NSPasteboard.general.setString(url.absoluteString, forType: .string)
              model.copied = true
            }
          }
          HStack {
            ProgressView().controlSize(.small)
            Text("Ждём подтверждения…")
          }
        } else {
          step(1, "Создайте бота")
          Link("Открыть @BotFather ↗", destination: URL(string: "https://t.me/BotFather")!)
          Text("Отправьте **/newbot** и задайте имя. Вставьте полученный токен ниже.").fixedSize(
            horizontal: false, vertical: true)
          SecureField("Токен от BotFather", text: $model.token).controlSize(.large).disabled(
            model.busy)
          Button("Продолжить →") {
            model.copied = false
            model.connect(model.token)
            model.token = ""
          }
          .keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent).controlSize(.large)
          .disabled(model.token.isEmpty || model.busy)
        }
        if model.busy || model.candidate != nil { Button("Отмена") { model.cancel() } }
      }
      Label(
        "Токен сохраняется в Связке ключей этого Mac. Камера и геопозиция по умолчанию выключены.",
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
      Text("Когда отправлять сообщение").font(.headline)
      Picker("Разблокировка", selection: $model.preferences.all) {
        Text("Только по паролю").tag(false)
        Text("Любым способом").tag(true)
      }.pickerStyle(.segmented).labelsHidden()
      Text(
        "Режим «Только по паролю» пропускает Touch ID и Apple Watch. Распознавание зависит от системного журнала macOS."
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Stepper(
        "Интервал между разблокировками · \(model.preferences.interval) с",
        value: $model.preferences.interval, in: 0...300, step: 5)
      Divider()
      Toggle("Ошибки при вводе пароля", isOn: $model.preferences.failures)
      Stepper(
        "Порог ошибок подряд · \(model.preferences.threshold)", value: $model.preferences.threshold,
        in: 1...20
      ).disabled(!model.preferences.failures)
      Text(
        "После успешной разблокировки отсчёт начинается заново. Сам пароль приложение не получает."
      ).foregroundStyle(.secondary)
    }
  }
  var details: some View {
    card {
      Toggle(
        "Показывать название Mac",
        isOn: Binding(
          get: { model.preferences.displaysName }, set: { model.preferences.showName = $0 }))
      if model.preferences.displaysName {
        TextField("Название Mac", text: $model.preferences.name).textFieldStyle(.roundedBorder)
      }
      Divider()
      Toggle(
        "Показывать иконки в сообщениях",
        isOn: Binding(
          get: { model.preferences.icons == true }, set: { model.preferences.icons = $0 }))
      Toggle("Заряд батареи", isOn: $model.preferences.battery)
      Toggle("Внешний IP", isOn: $model.preferences.ip)
      if model.preferences.ip {
        Toggle(
          "Город и страна по IP через ipwho.is",
          isOn: Binding(
            get: { model.preferences.ipRegion == true }, set: { model.preferences.ipRegion = $0 }))
        Text(
          "При VPN город может относиться к серверу VPN. Для IP без города используется api.ipify.org."
        ).font(.caption).foregroundStyle(.secondary)
      }
      Toggle(
        "Геопозиция Mac",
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
          "Определять адрес через Apple вместо координат",
          isOn: Binding(
            get: { model.preferences.useAddress == true },
            set: { model.preferences.useAddress = $0 }))
      }
      Toggle(
        "Снимок с камеры",
        isOn: Binding(
          get: { model.preferences.camera },
          set: { if $0 { model.askCamera = true } else { model.preferences.camera = false } }))
      Divider()
      Text(
        "Дополнительные данные отправляются в Telegram. Фото остаётся в памяти до попытки отправки. Если данные недоступны, приложение отправит текст."
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }.toggleStyle(.switch)
  }
  var history: some View {
    VStack(alignment: .leading) {
      HStack {
        Text("В очереди: \(model.pending)  ·  Журнал до выхода")
        Spacer()
        Button("Очистить") { model.events = [] }
      }
      if model.events.isEmpty {
        ContentUnavailableView("Событий пока нет", systemImage: "clock")
      } else {
        List(Array(model.events.enumerated()), id: \.offset) { item in
          Text(item.element).monospacedDigit().padding(.vertical, 4)
        }.clipShape(RoundedRectangle(cornerRadius: 12))
      }
    }
  }
  var appOptions: some View {
    card(spacing: 8) {
      Toggle("Показывать значок в Dock", isOn: Binding(get: { model.showDock }, set: model.setDock))
        .toggleStyle(.switch)
      if !Installation.installed {
        Button("Скопировать в «Программы»…") {
          Installation.offer(automatic: false) {}
        }
      }
      Toggle(
        "Открывать при входе в macOS",
        isOn: Binding(get: { model.login == .enabled }, set: model.setLogin)
      ).toggleStyle(.switch)
      if model.login == .requiresApproval {
        Button("Разрешить в системных настройках") { SMAppService.openSystemSettingsLoginItems() }
      }
      Text(
        "Закрытие окна оставит значок щита в строке меню. Пауза или выход очищают очередь и останавливают наблюдение."
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Divider()
      VStack(alignment: .leading, spacing: 6) {
        Text(
          "Mac Unlock Alert · "
            + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
              ?? "0.1.7")
        ).font(.headline)
        Text("Бесплатное приложение")
        Text("Автор — [web073](https://github.com/web073)")
      }
      VStack(alignment: .leading, spacing: 7) {
        Text("Контакты").font(.headline)
        Link(destination: URL(string: "https://t.me/web073")!) {
          Label("Telegram · @web073", systemImage: "paperplane")
        }.help("Написать в Telegram")
      }
      VStack(alignment: .leading, spacing: 6) {
        Text("Поддержите автора").font(.headline)
        Text(
          "Если приложение вам пригодилось, поставьте звезду на [GitHub](https://github.com/web073/MacUnlockAlert) или расскажите о нём друзьям."
        )
        .fixedSize(horizontal: false, vertical: true)
      }
      Text("После обновления macOS проверьте распознавание событий в журнале.")
        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Button("Завершить приложение") { NSApp.terminate(nil) }
    }.onReceive(
      NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
    ) { _ in model.login = SMAppService.mainApp.status }
  }
}
