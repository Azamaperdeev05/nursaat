# NurSaat — macOS Widget жасау нұсқаулығы

## Мақсат
macOS үшін намаз уақыты + дұға виджетін жасау. Кӛрсетілген дизайн бойынша: қара фон, таймер, намаз уақыттары, дұға мәтіні.

---

## 1. Жоба орналасуы

```
nursaat_flutter/
├── macos/
│   ├── Runner/
│   │   ├── AppIcon.appiconset/
│   │   ├── Assets.xcassets/
│   │   ├── MainFlutterWindow.swift
│   │   ├── AppDelegate.swift
│   │   └── Info.plist
│   ├── NurSaatWidget/                    ← ЖАҢА
│   │   ├── NurSaatWidget.swift           ← Виджет логикасы
│   │   ├── NurSaatWidgetBundle.swift     ← Widget Bundle
│   │   ├── Info.plist
│   │   └── NurSaatWidget.entitlements
│   ├── Runner.xcodeproj/
│   │   └── project.pbxproj
│   └── Podfile
└── lib/
    └── ... (Flutter коды)
```

---

## 2. Қажетті файлдар

### 2.1 `NurSaatWidget.swift`

```swift
import WidgetKit
import SwiftUI

// MARK: - Entry Model
struct NurSaatEntry: TimelineEntry {
    let date: Date
    let fajr: String
    let sunrise: String
    let dhuhr: String
    let asr: String
    let maghrib: String
    let isha: String
    let nextPrayerName: String
    let nextPrayerTime: String
    let countdown: String
    let duaTitle: String
    let duaText: String
    let cityName: String
    let hijriDate: String
}

// MARK: - Provider
struct NurSaatProvider: TimelineProvider {
    func placeholder(in context: Context) -> NurSaatEntry {
        NurSaatEntry(
            date: Date(),
            fajr: "03:28", sunrise: "05:55", dhuhr: "12:12",
            asr: "17:45", maghrib: "20:20", isha: "22:11",
            nextPrayerName: "Таң", nextPrayerTime: "02:04",
            countdown: "01:08:15",
            duaTitle: "Сәресі Дұғасы 🤲",
            duaText: "Таңертеңнен кешке дейін Алланың ризалығы үшін Рамазан айының оразасын ұстауға ниет еттім.",
            cityName: "Қарағанды",
            hijriDate: "2 Мұхаррам"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NurSaatEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NurSaatEntry>) -> Void) {
        let entry = makeEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 1, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func makeEntry() -> NurSaatEntry {
        let now = Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)

        // Намаз уақыттары (Қарағанды үшін мысал)
        let prayers: [(name: String, time: String)] = [
            ("Таң", "03:28"), ("Күн", "05:55"), ("Бесін", "12:12"),
            ("Екінті", "17:45"), ("Ақшам", "20:20"), ("Құптан", "22:11")
        ]

        // Келесі намазды табу
        var nextName = "Таң"
        var nextTime = "03:28"
        for prayer in prayers {
            let parts = prayer.time.split(separator: ":")
            guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { continue }
            var comp = calendar.dateComponents([.year, .month, .day], from: now)
            comp.hour = h; comp.minute = m; comp.second = 0
            if let target = calendar.date(from: comp), target.isAfter(now) {
                nextName = prayer.name; nextTime = prayer.time; break
            }
        }

        // Дұға (уақытқа байланысты)
        let dua: (title: String, text: String)
        if hour >= 5 && hour < 12 {
            dua = ("Таңғы дұға", "Уа, Алла! Сенің қалауыңмен таң атырдық, Сенің қалауымен кеш батырдық.")
        } else if hour >= 12 && hour < 18 {
            dua = ("Күндізгі дұға", "Раббымыз! Бізге бұл дүниеде де, ақыретте де жақсылық бере гөр.")
        } else if hour >= 18 && hour < 22 {
            dua = ("Кешкі дұға", "Кеш батырдық және барлық мүлік Аллаға тән. Аллаға мадақ!")
        } else {
            dua = ("Ұйқы алдында", "Уа, Алла! Сенің есіміңмен өлемін де, тірілемін де.")
        }

        return NurSaatEntry(
            date: now,
            fajr: prayers[0].time, sunrise: prayers[1].time,
            dhuhr: prayers[2].time, asr: prayers[3].time,
            maghrib: prayers[4].time, isha: prayers[5].time,
            nextPrayerName: nextName, nextPrayerTime: nextTime,
            countdown: calcCountdown(to: nextTime),
            duaTitle: dua.title, duaText: dua.text,
            cityName: "Қарағанды", hijriDate: "2 Мұхаррам"
        )
    }

    private func calcCountdown(to time: String) -> String {
        let parts = time.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return "00:00:00" }
        var comp = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        comp.hour = h; comp.minute = m; comp.second = 0
        guard let target = Calendar.current.date(from: comp) else { return "00:00:00" }
        let diff = target.timeIntervalSinceNow
        if diff < 0 { return "00:00:00" }
        return String(format: "%02d:%02d:%02d", Int(diff)/3600, (Int(diff)%3600)/60, Int(diff)%60)
    }
}

// MARK: - Widget Views
struct SmallWidget: Widget {
    let kind: String
    var body: some Widget {
        if #available(macOS 14.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                SmallView(entry: entry)
            }
            .configurationDisplayName("Намаз уақыты")
            .description("Келесі намаз уақытын кӛрсетеді")
            .supportedFamilies([.systemSmall])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                SmallView(entry: entry)
            }
            .supportedFamilies([.systemSmall])
        }
    }
}

struct SmallView: View {
    let entry: NurSaatEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.green)
                Text(entry.nextPrayerName)
                    .font(.system(size: 14, weight: .semibold))
            }
            Spacer()
            Text(entry.nextPrayerTime)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.green)
            Spacer()
            Text(entry.duaTitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(12)
    }
}

struct MediumWidget: Widget {
    let kind: String
    var body: some Widget {
        if #available(macOS 14.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                MediumView(entry: entry)
            }
            .configurationDisplayName("Намаз уақыты")
            .description("Намаз уақыттарын толығырақ кӛрсетеді")
            .supportedFamilies([.systemMedium])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                MediumView(entry: entry)
            }
            .supportedFamilies([.systemMedium])
        }
    }
}

struct MediumView: View {
    let entry: NurSaatEntry
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.green)
                    Text(entry.hijriDate)
                        .font(.system(size: 13, weight: .medium))
                    Text("•")
                        .foregroundColor(.secondary)
                    Text(entry.cityName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                Spacer()
                HStack {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.green)
                    VStack(alignment: .leading) {
                        Text(entry.countdown)
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                        Text("\(entry.nextPrayerName) · \(entry.nextPrayerTime)")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                Text(entry.duaTitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                Text(entry.duaText)
                    .font(.system(size: 14))
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(16)
    }
}

struct LargeWidget: Widget {
    let kind: String
    var body: some Widget {
        if #available(macOS 14.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                LargeView(entry: entry)
            }
            .configurationDisplayName("Намаз уақыты")
            .description("Толық намаз уақыттары")
            .supportedFamilies([.systemLarge])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                LargeView(entry: entry)
            }
            .supportedFamilies([.systemLarge])
        }
    }
}

struct LargeView: View {
    let entry: NurSaatEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.green)
                Text(entry.hijriDate)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Text(entry.cityName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
            }
            Divider()
            HStack {
                VStack(alignment: .leading) {
                    Text(entry.nextPrayerName)
                        .font(.system(size: 22, weight: .semibold))
                    Text(entry.countdown)
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(entry.nextPrayerTime)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
            }
            Divider()
            HStack(spacing: 16) {
                prayerTimeColumn(name: "Таң", time: entry.fajr)
                prayerTimeColumn(name: "Бесін", time: entry.dhuhr)
                prayerTimeColumn(name: "Ақшам", time: entry.maghrib)
            }
            Divider()
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.duaTitle)
                    .font(.system(size: 13, weight: .semibold))
                Text(entry.duaText)
                    .font(.system(size: 14))
                    .lineLimit(2)
            }
        }
        .padding(16)
    }
    func prayerTimeColumn(name: String, time: String) -> some View {
        VStack(spacing: 2) {
            Text(name).font(.system(size: 11, weight: .medium)).foregroundColor(.secondary)
            Text(time).font(.system(size: 13, weight: .semibold, design: .monospaced))
        }
    }
}

// MARK: - Widget Bundle
@main
struct NurSaatWidgetBundle: WidgetBundle {
    var body: some Widget {
        if #available(macOS 14.0, *) {
            SmallWidget(kind: "NurSaatSmall")
            MediumWidget(kind: "NurSaatMedium")
            LargeWidget(kind: "NurSaatLarge")
        } else {
            SmallWidget(kind: "NurSaatSmall")
            MediumWidget(kind: "NurSaatMedium")
            LargeWidget(kind: "NurSaatLarge")
        }
    }
}
```

### 2.2 `NurSaatWidgetBundle.swift`

```swift
import WidgetKit
import SwiftUI

@main
struct NurSaatWidgetBundle: WidgetBundle {
    var body: some Widget {
        SmallWidget(kind: "NurSaatSmall")
        MediumWidget(kind: "NurSaatMedium")
        LargeWidget(kind: "NurSaatLarge")
    }
}
```

### 2.3 `Info.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>NurSaat Widget</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    <key>CFBundlePackageType</key>
    <string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
    <key>CFBundleShortVersionString</key>
    <string>$(FLUTTER_BUILD_NAME)</string>
    <key>CFBundleVersion</key>
    <string>$(FLUTTER_BUILD_NUMBER)</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.widgetkit-extension</string>
    </dict>
</dict>
</plist>
```

---

## 3. Xcode жобасын құру

### 3.1 Xcode ашу
```bash
open /Users/azamat/nursaat/nursaat_flutter/macos/Runner.xcworkspace
```

### 3.2 Widget Extension қосу
1. **File → New → Target...**
2. **macOS → Widget Extension** таңдау
3. **Product Name**: `NurSaatWidget`
4. **Team**: Apple ID тобын таңдау
5. **Language**: Swift
6. **Finish** басу

### 3.3 Build Settings
- **Deployment Target**: macOS 12.0+
- **Swift Version**: 5.9+
- **CODE_SIGN_IDENTITY**: Apple Development

---

## 4. Виджеттің macOS-тағы кӛрінісі

| Өлшем | Сипаттама |
|-------|-----------|
| **Small (30x30)** | Келесі намаз + уақыт + дұға атауы |
| **Medium (60x30)** | Күн/қала + таймер + намаз + дұға |
| **Large (60x60)** | Барлық намаз уақыттары + дұға мәтіні |

### Дизайн элементтері:
- 🟢 **Түс**: Жасыл акцент (#00A86B)
- 🌙 **Ай + жұлдыз** иконкасы
- ⏱️ **Таймер**: monospaced шрифт, қалың
- 📖 **Дұға**: қысқа мәтін
- 📍 **Қала**: аттың астында

---

## 5. Тестілеу

### macOS Simulator
```bash
xcrun simctl boot "Mac"
open -a Simulator
```

### Навигация
1. macOS үстелінде бос орында тінтуірдің оң жақ батырмасын басу
2. "Edit Widgets" таңдау
3. "NurSaatWidget" іздеу
4. Өлшемді таңдау (Small/Medium/Large)
5. Үстелге сүйреу

---

## 6. Ескертулер

- macOS 12.0+ (Monterey) қажет WidgetKit үшін
- Виджеттер автоматты түрде жаңармайды (TimelineProvider арқылы)
- Хабарламалар (notifications) macOS-та шектеулі
- Flutter-дан деректерді жіберу үшін `shared_preferences` немесе `App Groups` қажет

---

## 7. Файлдар тізімі

| Файл | Орны |
|------|------|
| `NurSaatWidget.swift` | `macos/NurSaatWidget/` |
| `NurSaatWidgetBundle.swift` | `macos/NurSaatWidget/` |
| `Info.plist` | `macos/NurSaatWidget/` |
| `project.pbxproj` | `macos/Runner.xcodeproj/` (автоматты түрде өзгереді) |
