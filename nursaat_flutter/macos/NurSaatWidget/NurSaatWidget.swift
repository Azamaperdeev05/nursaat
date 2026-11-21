import WidgetKit
import SwiftUI

// MARK: - Dynamic Theme (Light / Dark)

struct WidgetTheme {
    let colorScheme: ColorScheme
    let userTheme: String
    let userFont: String
    
    init(colorScheme: ColorScheme) {
        self.colorScheme = colorScheme
        let sharedDefaults = UserDefaults(suiteName: "65896B2437.group.com.nursaat.nursaatFlutter")
        self.userTheme = sharedDefaults?.string(forKey: "widgetTheme") ?? "system"
        self.userFont = sharedDefaults?.string(forKey: "arabicFont") ?? "handjet"
    }
    
    // Dynamic background style (system translucent material or classic gradients)
    var bgGradient: AnyShapeStyle {
        if userTheme == "classic" {
            if colorScheme == .dark {
                return AnyShapeStyle(
                    LinearGradient(
                        colors: [Color(red: 0.04, green: 0.07, blue: 0.06), Color(red: 0.01, green: 0.02, blue: 0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            } else {
                return AnyShapeStyle(
                    LinearGradient(
                        colors: [Color(red: 0.94, green: 0.96, blue: 0.95), Color(red: 0.88, green: 0.92, blue: 0.90)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
        } else {
            #if os(macOS)
            return AnyShapeStyle(.thinMaterial) // Premium translucent glass for macOS
            #else
            return AnyShapeStyle(.background)   // Standard system background for iOS
            #endif
        }
    }
    
    // Gold accent (Islamic character, contrast-adjusted for light/dark)
    var gold: Color {
        if userTheme == "classic" {
            return Color(red: 0.92, green: 0.76, blue: 0.38)
        } else {
            return colorScheme == .dark
                ? Color(red: 0.92, green: 0.76, blue: 0.38)
                : Color(red: 0.72, green: 0.52, blue: 0.08)
        }
    }
    
    // Dynamic accent color (Islamic green #0a4f3a)
    var accent: Color {
        return Color(red: 10.0/255.0, green: 79.0/255.0, blue: 58.0/255.0)
    }
    
    // Primary text (system adaptive or classic solid)
    var primaryText: Color {
        if userTheme == "classic" {
            return colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.12)
        } else {
            return .primary
        }
    }
    
    // Secondary text (system adaptive or classic solid)
    var secondaryText: Color {
        if userTheme == "classic" {
            return colorScheme == .dark ? .white.opacity(0.55) : Color(red: 0.4, green: 0.42, blue: 0.48)
        } else {
            return .secondary
        }
    }
    
    // Subtle text (system adaptive or classic solid)
    var subtleText: Color {
        if userTheme == "classic" {
            return colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.25, green: 0.27, blue: 0.3)
        } else {
            return .secondary.opacity(0.8)
        }
    }
    
    // Card background (uses adaptive opacity)
    var cardBg: Color {
        if userTheme == "classic" {
            return colorScheme == .dark ? Color.white.opacity(0.03) : Color.white.opacity(0.7)
        } else {
            return colorScheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.03)
        }
    }
    
    // Card border (uses adaptive opacity)
    var cardBorder: Color {
        if userTheme == "classic" {
            return colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.08)
        } else {
            return colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
        }
    }
    
    // Accent glow shadow
    var accentShadow: Color {
        accent.opacity(colorScheme == .dark ? 0.25 : 0.15)
    }
    
    // Accent ring background
    var accentRingBg: Color {
        accent.opacity(0.12)
    }
    
    // Active prayer column bg
    var activeBg: Color {
        accent.opacity(0.08)
    }
    
    // Active prayer border
    var activeBorder: Color {
        accent.opacity(0.2)
    }
    
    // Gold border for dua card
    var goldBorder: Color {
        gold.opacity(0.15)
    }
    
    var panelBg: Color {
        colorScheme == .dark ? Color.white.opacity(0.055) : Color.white.opacity(0.74)
    }
    
    var panelStrongBg: Color {
        colorScheme == .dark ? Color.black.opacity(0.18) : Color.white.opacity(0.86)
    }
    
    var divider: Color {
        colorScheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.08)
    }
    
    var mutedFill: Color {
        colorScheme == .dark ? Color.white.opacity(0.07) : Color.black.opacity(0.045)
    }
    
    var warmAccent: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.67, blue: 0.28) : Color(red: 0.76, green: 0.42, blue: 0.08)
    }
    
    // Helper to resolve custom font or system fallback
    func arabicFont(size: CGFloat) -> Font {
        switch userFont.lowercased() {
        case "handjet": return .custom("Handjet-Bold", size: size)
        case "amiri": return .custom("Amiri-Regular", size: size)
        case "scheherazade", "scheherazadenew": return .custom("ScheherazadeNew-Regular", size: size)
        case "cairo": return .custom("Cairo-Regular", size: size)
        case "tajawal": return .custom("Tajawal-Regular", size: size)
        case "reemkufi": return .custom("ReemKufi", size: size)
        case "lateef": return .custom("Lateef-Regular", size: size)
        case "elmessiri": return .custom("ElMessiri-Regular", size: size)
        case "almarai": return .custom("Almarai-Regular", size: size)
        case "kufam": return .custom("Kufam-Regular", size: size)
        default: return .system(size: size - 4, weight: .bold, design: .serif)
        }
    }
}

// Legacy global constant (for non-widget code)
let goldColor = Color(red: 0.92, green: 0.76, blue: 0.38)

// MARK: - Helper function for system icons
func getPrayerIconName(for name: String) -> String {
    switch name {
    case "Таң":
        return "fork.knife" // Suhoor deadline / Fasting start
    case "Күн":
        return "sun.and.horizon.fill"
    case "Бесін":
        return "sun.max.fill"
    case "Екінті":
        return "sun.min.fill"
    case "Ақшам":
        return "fork.knife" // Iftar time / Fasting end
    case "Құптан":
        return "moon.fill"
    default:
        return "clock.fill"
    }
}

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
    let currentPrayerDate: Date // Start of current interval
    let nextPrayerDate: Date    // End of current interval (live target)
    let duaTitle: String
    let duaText: String
    let cityName: String
    let hijriDate: String
}

// MARK: - Provider
struct NurSaatProvider: TimelineProvider {
    func placeholder(in context: Context) -> NurSaatEntry {
        let now = Date()
        let fallbackStart = now.addingTimeInterval(-3600)
        let fallbackEnd = now.addingTimeInterval(7200)
        return NurSaatEntry(
            date: now,
            fajr: "03:28", sunrise: "05:55", dhuhr: "12:12",
            asr: "17:45", maghrib: "20:20", isha: "22:11",
            nextPrayerName: "Таң", nextPrayerTime: "03:28",
            currentPrayerDate: fallbackStart,
            nextPrayerDate: fallbackEnd,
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
        let timeline = Timeline(entries: [entry], policy: .after(entry.nextPrayerDate))
        completion(timeline)
    }

    private func makeEntry() -> NurSaatEntry {
        let now = Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)

        // Default fallbacks (Qaraganda)
        var fajr = "03:28"
        var sunrise = "05:55"
        var dhuhr = "12:12"
        var asr = "17:45"
        var maghrib = "20:20"
        var isha = "22:11"
        var cityName = "Қарағанды"
        
        // Try reading from shared UserDefaults
        if let sharedDefaults = UserDefaults(suiteName: "65896B2437.group.com.nursaat.nursaatFlutter") {
            fajr = sharedDefaults.string(forKey: "fajr") ?? fajr
            sunrise = sharedDefaults.string(forKey: "sunrise") ?? sunrise
            dhuhr = sharedDefaults.string(forKey: "dhuhr") ?? dhuhr
            asr = sharedDefaults.string(forKey: "asr") ?? asr
            maghrib = sharedDefaults.string(forKey: "maghrib") ?? maghrib
            isha = sharedDefaults.string(forKey: "isha") ?? isha
            cityName = sharedDefaults.string(forKey: "cityName") ?? cityName
        }

        // Намаз уақыттары
        let prayers: [(name: String, time: String)] = [
            ("Таң", fajr), ("Күн", sunrise), ("Бесін", dhuhr),
            ("Екінті", asr), ("Ақшам", maghrib), ("Құптан", isha)
        ]

        // Convert all prayer times to actual Dates for today
        var prayerDates: [(name: String, date: Date, time: String)] = []
        for prayer in prayers {
            let parts = prayer.time.split(separator: ":")
            guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { continue }
            var comp = calendar.dateComponents([.year, .month, .day], from: now)
            comp.hour = h; comp.minute = m; comp.second = 0
            if let date = calendar.date(from: comp) {
                prayerDates.append((prayer.name, date, prayer.time))
            }
        }
        
        prayerDates.sort { $0.date < $1.date }

        // Find next prayer and current prayer
        var currentDate = now.addingTimeInterval(-3600)
        var nextName = "Таң"
        var nextTime = fajr
        var nextDate = now.addingTimeInterval(3600)
        var found = false

        for i in 0..<prayerDates.count {
            if prayerDates[i].date > now {
                nextName = prayerDates[i].name
                nextTime = prayerDates[i].time
                nextDate = prayerDates[i].date
                
                if i > 0 {
                    currentDate = prayerDates[i-1].date
                } else {
                    // If next is Fajr, current is yesterday's Isha
                    if let yesterday = calendar.date(byAdding: .day, value: -1, to: now) {
                        var comp = calendar.dateComponents([.year, .month, .day], from: yesterday)
                        let ishaParts = isha.split(separator: ":")
                        if ishaParts.count == 2, let h = Int(ishaParts[0]), let m = Int(ishaParts[1]) {
                            comp.hour = h; comp.minute = m; comp.second = 0
                            currentDate = calendar.date(from: comp) ?? now.addingTimeInterval(-3600)
                        }
                    }
                }
                found = true
                break
            }
        }

        // If not found, it means all prayers today have passed.
        // Current is today's Isha, next is tomorrow's Fajr.
        if !found {
            let ishaParts = isha.split(separator: ":")
            if ishaParts.count == 2, let h = Int(ishaParts[0]), let m = Int(ishaParts[1]) {
                var comp = calendar.dateComponents([.year, .month, .day], from: now)
                comp.hour = h; comp.minute = m; comp.second = 0
                currentDate = calendar.date(from: comp) ?? now.addingTimeInterval(-3600)
            }
            
            nextName = "Таң"
            nextTime = fajr
            let fajrParts = fajr.split(separator: ":")
            if fajrParts.count == 2, let h = Int(fajrParts[0]), let m = Int(fajrParts[1]) {
                var comp = calendar.dateComponents([.year, .month, .day], from: now)
                if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) {
                    comp = calendar.dateComponents([.year, .month, .day], from: tomorrow)
                }
                comp.hour = h; comp.minute = m; comp.second = 0
                nextDate = calendar.date(from: comp) ?? now.addingTimeInterval(3600)
            }
        }

        // Дұға (уақытқа байланысты)
        let dua: (title: String, text: String)
        if hour >= 5 && hour < 12 {
            dua = ("Таңғы дұға 🤲", "Уа, Алла! Сенің қалауыңмен таң атырдық, Сенің қалауымен кеш батырдық.")
        } else if hour >= 12 && hour < 18 {
            dua = ("Күндізгі дұға 🤲", "Раббымыз! Бізге бұл дүниеде де, ақыретте де жақсылық бере гөр.")
        } else if hour >= 18 && hour < 22 {
            dua = ("Кешкі дұға 🤲", "Кеш батырдық және барлық мүлік Аллаға тән. Аллаға мадақ!")
        } else {
            dua = ("Ұйқы алдында 🤲", "Уа, Алла! Сенің есіміңмен өлемін де, тірілемін де.")
        }

        // Dynamic Hijri Date
        let islamicCalendar = Calendar(identifier: .islamicUmmAlQura)
        let formatter = DateFormatter()
        formatter.calendar = islamicCalendar
        formatter.locale = Locale(identifier: "kk_KZ")
        formatter.dateFormat = "d MMMM"
        let hijriDateStr = formatter.string(from: now)

        return NurSaatEntry(
            date: now,
            fajr: fajr, sunrise: sunrise, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha,
            nextPrayerName: nextName, nextPrayerTime: nextTime,
            currentPrayerDate: currentDate,
            nextPrayerDate: nextDate,
            duaTitle: dua.title, duaText: dua.text,
            cityName: cityName, hijriDate: hijriDateStr
        )
    }
}

// MARK: - Reusable UI Helper Components

extension NurSaatEntry {
    var prayerItems: [(name: String, time: String)] {
        [
            ("Таң", fajr),
            ("Күн", sunrise),
            ("Бесін", dhuhr),
            ("Екінті", asr),
            ("Ақшам", maghrib),
            ("Құптан", isha)
        ]
    }
}

struct WidgetBackdrop: View {
    let theme: WidgetTheme
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topTrailing) {
                LinearGradient(
                    colors: [
                        theme.accent.opacity(theme.colorScheme == .dark ? 0.18 : 0.10),
                        theme.gold.opacity(theme.colorScheme == .dark ? 0.08 : 0.06),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                VStack(spacing: 8) {
                    ForEach(0..<5, id: \.self) { _ in
                        Capsule()
                            .fill(theme.divider)
                            .frame(width: proxy.size.width * 0.34, height: 1)
                    }
                }
                .rotationEffect(.degrees(-28))
                .offset(x: proxy.size.width * 0.16, y: proxy.size.height * 0.08)
                
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.22, weight: .semibold))
                    .foregroundColor(theme.gold.opacity(theme.colorScheme == .dark ? 0.08 : 0.06))
                    .offset(x: -10, y: 8)
            }
        }
        .allowsHitTesting(false)
    }
}

struct WidgetHeader: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    var showDate: Bool = true
    
    var body: some View {
        HStack(spacing: 7) {
            Image("NursaatMark")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(theme.divider, lineWidth: 0.6)
                )
                .shadow(color: theme.accent.opacity(0.12), radius: 4, x: 0, y: 1)
            
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Image(systemName: "location.north.fill")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(theme.accent)
                    Text(entry.cityName)
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(theme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                
                if showDate {
                    Text(entry.hijriDate)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundColor(theme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            
            Spacer(minLength: 4)
        }
    }
}

struct PrayerProgressRing: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    let size: CGFloat
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(theme.accent.opacity(0.13), lineWidth: max(3, size * 0.085))
            
            ProgressView(timerInterval: entry.currentPrayerDate...entry.nextPrayerDate, countsDown: true)
                .progressViewStyle(.circular)
                .tint(theme.accent)
                .frame(width: size, height: size)
            
            Circle()
                .fill(theme.panelStrongBg)
                .frame(width: size * 0.56, height: size * 0.56)
            
            Image(systemName: getPrayerIconName(for: entry.nextPrayerName))
                .font(.system(size: size * 0.24, weight: .bold))
                .foregroundColor(theme.accent)
        }
        .frame(width: size, height: size)
    }
}

struct NextPrayerSummary: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    var timerSize: CGFloat
    var compact: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 6) {
            HStack(spacing: 5) {
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: compact ? 8 : 9, weight: .bold))
                    .foregroundColor(theme.warmAccent)
                Text("Келесі намаз")
                    .font(.system(size: compact ? 8.5 : 9.5, weight: .bold))
                    .foregroundColor(theme.secondaryText)
                    .lineLimit(1)
            }
            
            Text(entry.nextPrayerDate, style: .timer)
                .font(.system(size: timerSize, weight: .black, design: .rounded))
                .foregroundColor(theme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.66)
                .shadow(color: theme.accentShadow, radius: compact ? 4 : 7, x: 0, y: 0)
            
            HStack(spacing: 6) {
                Text(entry.nextPrayerName)
                    .font(.system(size: compact ? 11 : 12, weight: .heavy, design: .rounded))
                    .foregroundColor(theme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(entry.nextPrayerTime)
                    .font(.system(size: compact ? 10.5 : 11.5, weight: .bold, design: .monospaced))
                    .foregroundColor(theme.warmAccent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(theme.gold.opacity(0.12))
                    )
            }
        }
    }
}

struct PrayerChip: View {
    let name: String
    let time: String
    let active: Bool
    let theme: WidgetTheme
    var compact: Bool = false
    
    var body: some View {
        HStack(spacing: compact ? 4 : 6) {
            Image(systemName: getPrayerIconName(for: name))
                .font(.system(size: compact ? 8.5 : 9.5, weight: .bold))
                .foregroundColor(active ? theme.accent : theme.secondaryText)
                .frame(width: compact ? 12 : 14)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: compact ? 8.5 : 9.5, weight: active ? .heavy : .semibold))
                    .foregroundColor(active ? theme.primaryText : theme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                
                Text(time)
                    .font(.system(size: compact ? 9 : 10.5, weight: .bold, design: .monospaced))
                    .foregroundColor(active ? theme.accent : theme.subtleText)
            }
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 5 : 7)
        .background(
            RoundedRectangle(cornerRadius: 7)
                .fill(active ? theme.accent.opacity(0.12) : theme.mutedFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(active ? theme.accent.opacity(0.24) : theme.divider, lineWidth: 0.6)
        )
    }
}

struct PrayerStrip: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(entry.prayerItems.indices, id: \.self) { index in
                let item = entry.prayerItems[index]
                VStack(spacing: 3) {
                    Circle()
                        .fill(item.name == entry.nextPrayerName ? theme.accent : theme.divider)
                        .frame(width: 5, height: 5)
                    Text(item.time)
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(item.name == entry.nextPrayerName ? theme.accent : theme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

struct DuaPanel: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    var lineLimit: Int
    var compact: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 5 : 7) {
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: compact ? 9 : 10.5, weight: .bold))
                    .foregroundColor(theme.warmAccent)
                Text(entry.duaTitle)
                    .font(.system(size: compact ? 9.5 : 10.8, weight: .heavy))
                    .foregroundColor(theme.warmAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            
            Text(entry.duaText)
                .font(.system(size: compact ? 9.8 : 10.8, weight: .medium))
                .foregroundColor(theme.subtleText)
                .lineSpacing(2)
                .lineLimit(lineLimit)
                .minimumScaleFactor(0.82)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .padding(compact ? 8 : 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(theme.panelBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(theme.gold.opacity(0.16), lineWidth: 0.6)
        )
    }
}

// MARK: - Widget Views

struct SmallWidget: Widget {
    let kind: String = "NurSaatSmall"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            SmallWidgetWrapper(entry: entry)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Келесі намаз уақытын көрсетеді")
        .supportedFamilies([.systemSmall])
    }
}

struct SmallWidgetWrapper: View {
    let entry: NurSaatEntry
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        let theme = WidgetTheme(colorScheme: colorScheme)
        SmallView(entry: entry, theme: theme)
            .containerBackground(theme.bgGradient, for: .widget)
    }
}

struct SmallView: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    
    var body: some View {
        ZStack {
            WidgetBackdrop(theme: theme)
            
            VStack(alignment: .leading, spacing: 8) {
                WidgetHeader(entry: entry, theme: theme)
                
                Spacer(minLength: 0)
                
                HStack(alignment: .center, spacing: 9) {
                    PrayerProgressRing(entry: entry, theme: theme, size: 38)
                    NextPrayerSummary(entry: entry, theme: theme, timerSize: 24, compact: true)
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.panelStrongBg)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.divider, lineWidth: 0.6)
                )
                
                PrayerStrip(entry: entry, theme: theme)
            }
            .padding(12)
        }
    }
}

struct MediumWidget: Widget {
    let kind: String = "NurSaatMedium"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            MediumWidgetWrapper(entry: entry)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Намаз уақыттарын толығырақ көрсетеді")
        .supportedFamilies([.systemMedium])
    }
}

struct MediumWidgetWrapper: View {
    let entry: NurSaatEntry
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        let theme = WidgetTheme(colorScheme: colorScheme)
        MediumView(entry: entry, theme: theme)
            .containerBackground(theme.bgGradient, for: .widget)
    }
}

struct MediumView: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    var body: some View {
        ZStack {
            WidgetBackdrop(theme: theme)
            
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    WidgetHeader(entry: entry, theme: theme)
                    
                    HStack(spacing: 9) {
                        PrayerProgressRing(entry: entry, theme: theme, size: 44)
                        NextPrayerSummary(entry: entry, theme: theme, timerSize: 22, compact: true)
                    }
                    .padding(9)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.panelStrongBg)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(theme.divider, lineWidth: 0.6)
                    )
                    
                    PrayerStrip(entry: entry, theme: theme)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(theme.accent)
                        Text("Дұға")
                            .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                            .foregroundColor(theme.primaryText)
                        Spacer(minLength: 0)
                    }
                    
                    DuaPanel(entry: entry, theme: theme, lineLimit: 4, compact: true)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .padding(12)
        }
    }
}

struct LargeWidget: Widget {
    let kind: String = "NurSaatLarge"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            LargeWidgetWrapper(entry: entry)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Толық намаз уақыттары")
        .supportedFamilies([.systemLarge])
    }
}

struct LargeWidgetWrapper: View {
    let entry: NurSaatEntry
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        let theme = WidgetTheme(colorScheme: colorScheme)
        LargeView(entry: entry, theme: theme)
            .containerBackground(theme.bgGradient, for: .widget)
    }
}

struct LargeView: View {
    let entry: NurSaatEntry
    let theme: WidgetTheme
    var body: some View {
        ZStack {
            WidgetBackdrop(theme: theme)
            
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 8) {
                    WidgetHeader(entry: entry, theme: theme)
                    
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.system(size: 9, weight: .bold))
                        Text("Бүгін")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(theme.warmAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(theme.gold.opacity(0.11))
                    )
                }
                
                HStack(spacing: 12) {
                    PrayerProgressRing(entry: entry, theme: theme, size: 52)
                    
                    NextPrayerSummary(entry: entry, theme: theme, timerSize: 26)
                    
                    Spacer(minLength: 4)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.panelStrongBg)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.divider, lineWidth: 0.6)
                )
                
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    ForEach(entry.prayerItems.indices, id: \.self) { index in
                        let item = entry.prayerItems[index]
                        PrayerChip(
                            name: item.name,
                            time: item.time,
                            active: item.name == entry.nextPrayerName,
                            theme: theme
                        )
                    }
                }
                
                DuaPanel(entry: entry, theme: theme, lineLimit: 3)
            }
            .padding(12)
        }
    }
}
