import WidgetKit
import SwiftUI

// MARK: - Color Palette
let goldColor = Color(red: 0.92, green: 0.76, blue: 0.38)     // #ECC266 (Premium gold)
let emeraldColor = Color(red: 0.00, green: 0.75, blue: 0.48)  // #00BF80 (Emerald accent)
let darkBgGradient = LinearGradient(
    colors: [Color(red: 0.04, green: 0.07, blue: 0.06), Color(red: 0.01, green: 0.02, blue: 0.02)],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)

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
        if let sharedDefaults = UserDefaults(suiteName: "group.com.nursaat.nursaatFlutter") {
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

struct IconItem<Content: View>: View {
    let bgColor: Color
    let isCircle: Bool
    let content: Content
    
    init(bgColor: Color, isCircle: Bool = false, @ViewBuilder content: () -> Content) {
        self.bgColor = bgColor
        self.isCircle = isCircle
        self.content = content()
    }
    
    var body: some View {
        ZStack {
            if isCircle {
                Circle()
                    .fill(bgColor)
                    .frame(width: 16, height: 16)
            } else {
                RoundedRectangle(cornerRadius: 3.5)
                    .fill(bgColor)
                    .frame(width: 16, height: 16)
            }
            content
                .foregroundColor(.white)
        }
    }
}

struct StairIconsGrid: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            // Row 1
            HStack(spacing: 2) {
                IconItem(bgColor: Color(red: 0.5, green: 0.1, blue: 0.6)) {
                    Image(systemName: "calendar")
                        .font(.system(size: 7))
                }
                IconItem(bgColor: Color(red: 0.05, green: 0.6, blue: 0.4), isCircle: true) {
                    Image(systemName: "moon.fill")
                        .font(.system(size: 7))
                }
            }
            
            // Row 2
            HStack(spacing: 2) {
                IconItem(bgColor: Color(red: 0.0, green: 0.45, blue: 0.85)) {
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 7))
                }
                IconItem(bgColor: Color(red: 0.0, green: 0.7, blue: 0.5)) {
                    Text("محمد")
                        .font(.system(size: 5.5, weight: .bold))
                }
                IconItem(bgColor: Color(red: 0.1, green: 0.2, blue: 0.8), isCircle: true) {
                    Image(systemName: "seal.fill")
                        .font(.system(size: 7))
                }
            }
            
            // Row 3
            HStack(spacing: 2) {
                // Custom Kaaba
                ZStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 0.9, green: 0.6, blue: 0.1))
                        .frame(width: 16, height: 16)
                    VStack(spacing: 0) {
                        Color.black
                            .frame(width: 12, height: 12)
                            .cornerRadius(1)
                            .overlay(
                                Rectangle()
                                    .fill(Color(red: 0.95, green: 0.8, blue: 0.2))
                                    .frame(height: 1.5)
                                    .offset(y: -1.5)
                            )
                    }
                }
                IconItem(bgColor: Color(red: 0.2, green: 0.1, blue: 0.9)) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 7))
                }
                IconItem(bgColor: Color(red: 0.0, green: 0.65, blue: 0.4), isCircle: false) {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 7))
                        .foregroundColor(Color(red: 0.95, green: 0.8, blue: 0.2))
                }
                IconItem(bgColor: Color(red: 0.5, green: 0.1, blue: 0.7), isCircle: true) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 7))
                }
            }
        }
    }
}

// MARK: - Widget Views

struct SmallWidget: Widget {
    let kind: String = "NurSaatSmall"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            SmallView(entry: entry)
                .containerBackground(darkBgGradient, for: .widget)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Келесі намаз уақытын көрсетеді")
        .supportedFamilies([.systemSmall])
    }
}

struct SmallView: View {
    let entry: NurSaatEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header Row: City Name and Hijri Date
            HStack(spacing: 3) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 8))
                    .foregroundColor(goldColor.opacity(0.8))
                
                Text(entry.cityName)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(.white.opacity(0.45))
                    .lineLimit(1)
                
                Spacer()
                
                Text(entry.hijriDate)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(.white.opacity(0.45))
            }
            
            Spacer(minLength: 4)
            
            // Hero section: Big glowing ticking countdown
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.nextPrayerDate, style: .timer)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                    .shadow(color: Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.35), radius: 8, x: 0, y: 0)
                    .frame(height: 34)
            }
            
            Spacer(minLength: 4)
            
            // Next Prayer info at the bottom with neon progress ring
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.15), lineWidth: 3)
                        .frame(width: 28, height: 28)
                    
                    ProgressView(timerInterval: entry.currentPrayerDate...entry.nextPrayerDate, countsDown: true)
                        .progressViewStyle(.circular)
                        .tint(Color(red: 0.0, green: 0.55, blue: 1.0))
                        .frame(width: 28, height: 28)
                    
                    Image(systemName: getPrayerIconName(for: entry.nextPrayerName))
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                }
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("КЕЛЕСІ НАМАЗ")
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundColor(goldColor.opacity(0.75))
                        .tracking(0.5)
                    
                    Text("\(entry.nextPrayerName) · \(entry.nextPrayerTime)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(12)
    }
}

struct MediumWidget: Widget {
    let kind: String = "NurSaatMedium"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            MediumView(entry: entry)
                .containerBackground(darkBgGradient, for: .widget)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Намаз уақыттарын толығырақ көрсетеді")
        .supportedFamilies([.systemMedium])
    }
}

struct MediumView: View {
    let entry: NurSaatEntry
    var body: some View {
        HStack(spacing: 16) {
            // Left Column: Next Prayer Info with Circular Progress
            VStack(alignment: .leading, spacing: 0) {
                // Header (City & Hijri)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 3) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 9))
                            .foregroundColor(goldColor.opacity(0.8))
                        
                        Text(entry.cityName)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white.opacity(0.45))
                            .lineLimit(1)
                    }
                    
                    Text(entry.hijriDate)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.45))
                }
                
                Spacer()
                
                // Big Countdown
                Text(entry.nextPrayerDate, style: .timer)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                    .shadow(color: Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.35), radius: 6, x: 0, y: 0)
                    .frame(height: 32)
                
                Spacer()
                
                // Progress Ring & Next Prayer name/time
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .stroke(Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.15), lineWidth: 3)
                            .frame(width: 30, height: 30)
                        
                        ProgressView(timerInterval: entry.currentPrayerDate...entry.nextPrayerDate, countsDown: true)
                            .progressViewStyle(.circular)
                            .tint(Color(red: 0.0, green: 0.55, blue: 1.0))
                            .frame(width: 30, height: 30)
                        
                        Image(systemName: getPrayerIconName(for: entry.nextPrayerName))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                    }
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("КЕЛЕСІ НАМАЗ")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundColor(goldColor.opacity(0.75))
                            .tracking(0.5)
                        
                        Text("\(entry.nextPrayerName) · \(entry.nextPrayerTime)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Right Column: Glassmorphic Dua Box
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10))
                        .foregroundColor(goldColor)
                    Text(entry.duaTitle)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(goldColor)
                        .lineLimit(1)
                }
                
                Text(entry.duaText)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxHeight: .infinity, alignment: .topLeading)
                    .minimumScaleFactor(0.9)
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.06), lineWidth: 0.5)
            )
        }
        .padding(12)
    }
}

struct LargeWidget: Widget {
    let kind: String = "NurSaatLarge"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
            LargeView(entry: entry)
                .containerBackground(darkBgGradient, for: .widget)
        }
        .configurationDisplayName("Намаз уақыты")
        .description("Толық намаз уақыттары")
        .supportedFamilies([.systemLarge])
    }
}

struct LargeView: View {
    let entry: NurSaatEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: City/Date + Stair Icons
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 3) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 10))
                            .foregroundColor(goldColor.opacity(0.8))
                        Text(entry.cityName)
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    Text(entry.hijriDate)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.45))
                }
                Spacer()
                StairIconsGrid()
            }
            
            // Next Prayer Highlight Box with Progress Ring
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.15), lineWidth: 3.5)
                        .frame(width: 44, height: 44)
                    
                    ProgressView(timerInterval: entry.currentPrayerDate...entry.nextPrayerDate, countsDown: true)
                        .progressViewStyle(.circular)
                        .tint(Color(red: 0.0, green: 0.55, blue: 1.0))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: getPrayerIconName(for: entry.nextPrayerName))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    Text("КЕЛЕСІ НАМАЗ")
                        .font(.system(size: 8.5, weight: .heavy))
                        .foregroundColor(goldColor.opacity(0.75))
                        .tracking(0.5)
                    Text("\(entry.nextPrayerName) · \(entry.nextPrayerTime)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text(entry.nextPrayerDate, style: .timer)
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.0, green: 0.55, blue: 1.0))
                    .shadow(color: Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.35), radius: 6, x: 0, y: 0)
            }
            .padding(10)
            .background(Color.white.opacity(0.03))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.06), lineWidth: 0.5))
            
            // Grid of all 6 prayers
            HStack(spacing: 4) {
                prayerColumn(name: "Таң", time: entry.fajr, active: entry.nextPrayerName == "Таң")
                prayerColumn(name: "Күн", time: entry.sunrise, active: entry.nextPrayerName == "Күн")
                prayerColumn(name: "Бесін", time: entry.dhuhr, active: entry.nextPrayerName == "Бесін")
                prayerColumn(name: "Екінті", time: entry.asr, active: entry.nextPrayerName == "Екінті")
                prayerColumn(name: "Ақшам", time: entry.maghrib, active: entry.nextPrayerName == "Ақшам")
                prayerColumn(name: "Құптан", time: entry.isha, active: entry.nextPrayerName == "Құптан")
            }
            
            // Dua Card
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11))
                        .foregroundColor(goldColor)
                    Text(entry.duaTitle)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(goldColor)
                }
                Text(entry.duaText)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(3)
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.03))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(goldColor.opacity(0.12), lineWidth: 0.5))
        }
        .padding(12)
    }
    
    private func prayerColumn(name: String, time: String, active: Bool) -> some View {
        VStack(spacing: 4) {
            Text(name)
                .font(.system(size: 9.5, weight: active ? .black : .bold))
                .foregroundColor(active ? goldColor : .white.opacity(0.4))
            Text(time)
                .font(.system(size: 10.5, weight: active ? .heavy : .medium, design: .monospaced))
                .foregroundColor(active ? Color(red: 0.0, green: 0.55, blue: 1.0) : .white.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(active ? Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.1) : Color.clear)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(active ? Color(red: 0.0, green: 0.55, blue: 1.0).opacity(0.25) : Color.clear, lineWidth: 0.5)
        )
    }
}
