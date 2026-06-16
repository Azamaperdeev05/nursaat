import WidgetKit
import SwiftUI

// MARK: - Entry Model
struct NurSaatEntry: TimelineEntry {
    let date: Date
    let duaTitle: String
    let duaArabic: String
    let duaTranslation: String
    let nextPrayerName: String
    let nextPrayerTime: String
    let countdown: String
    let tasbihCount: Int
    let tasbihTarget: Int
    let tasbihText: String
}

// MARK: - Provider
struct NurSaatProvider: TimelineProvider {
    func placeholder(in context: Context) -> NurSaatEntry {
        NurSaatEntry(
            date: Date(),
            duaTitle: "Таңғы дұға",
            duaArabic: "اللَّهُمَّ بِكَ أَصْبَحْنَا",
            duaTranslation: "Уа, Алла! Сенің қалауыңмен таң атырдық",
            nextPrayerName: "Ақшам",
            nextPrayerTime: "20:20",
            countdown: "02:30:15",
            tasbihCount: 33,
            tasbihTarget: 100,
            tasbihText: "Субханаллаһ"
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

        // Dua selection based on time
        let dua: (title: String, arabic: String, translation: String)
        if hour >= 5 && hour < 12 {
            dua = ("Таңғы дұға", "اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا", "Уа, Алла! Сенің қалауыңмен таң атырдық")
        } else if hour >= 12 && hour < 18 {
            dua = ("Күндізгі дұға", "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً", "Раббымыз! Бізге жақсылық бере гөр")
        } else if hour >= 18 && hour < 22 {
            dua = ("Кешкі дұға", "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ", "Кеш батырдық, барлық мүлік Аллаға тән")
        } else {
            dua = ("Ұйқы алдында", "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا", "Уа, Алла! Сенің есіміңмен өлемін де, тірілемін де")
        }

        // Next prayer
        let prayers = [
            ("Таң", "03:28"), ("Күн", "05:55"), ("Бесін", "12:12"),
            ("Екінті", "17:45"), ("Ақшам", "20:20"), ("Құптан", "22:11")
        ]
        var nextName = "Таң"
        var nextTime = "03:28"
        for (name, time) in prayers {
            let parts = time.split(separator: ":")
            guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { continue }
            var comp = calendar.dateComponents([.year, .month, .day], from: now)
            comp.hour = h; comp.minute = m; comp.second = 0
            if let target = calendar.date(from: comp), target.isAfter(now) {
                nextName = name; nextTime = time; break
            }
        }

        return NurSaatEntry(
            date: now,
            duaTitle: dua.title,
            duaArabic: dua.arabic,
            duaTranslation: dua.translation,
            nextPrayerName: nextName,
            nextPrayerTime: nextTime,
            countdown: calcCountdown(to: nextTime),
            tasbihCount: 33,
            tasbihTarget: 100,
            tasbihText: "Субханаллаһ"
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
        let hrs = Int(diff) / 3600
        let mins = (Int(diff) % 3600) / 60
        let secs = Int(diff) % 60
        return String(format: "%02d:%02d:%02d", hrs, mins, secs)
    }
}

// MARK: - Small Widget (Dua)
struct DuaWidget: Widget {
    let kind: String
    init(kind: String) { self.kind = kind }

    var body: some Widget {
        if #available(iOS 17.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                DuaSmallView(entry: entry)
            }
            .configurationDisplayName("Дұға")
            .description("Күнделікті дұға")
            .supportedFamilies([.systemSmall])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                DuaSmallView(entry: entry)
            }
            .supportedFamilies([.systemSmall])
        }
    }
}

struct DuaSmallView: View {
    let entry: NurSaatEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: "book.fill")
                    .font(.system(size: 11))
                    .foregroundColor(Color(red: 0, green: 0.66, blue: 0.42))
                Text(entry.duaTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
            }
            Spacer()
            Text(entry.duaArabic)
                .font(.system(size: 16, weight: .medium))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .environment(\.layoutDirection, .rightToLeft)
            Spacer()
            Text(entry.duaTranslation)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(14)
    }
}

// MARK: - Medium Widget (Prayer Times)
struct PrayerWidget: Widget {
    let kind: String
    init(kind: String) { self.kind = kind }

    var body: some Widget {
        if #available(iOS 17.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                PrayerMediumView(entry: entry)
            }
            .configurationDisplayName("Намаз уақыты")
            .description("Келесі намаз уақыты")
            .supportedFamilies([.systemMedium])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                PrayerMediumView(entry: entry)
            }
            .supportedFamilies([.systemMedium])
        }
    }
}

struct PrayerMediumView: View {
    let entry: NurSaatEntry
    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 0, green: 0.66, blue: 0.42))
                    Text("Келесі намаз")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
                Text(entry.nextPrayerName)
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Text(entry.countdown)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(entry.nextPrayerTime)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0, green: 0.66, blue: 0.42))
        }
        .padding(14)
    }
}

// MARK: - Large Widget (Tasbih)
struct TasbihWidget: Widget {
    let kind: String
    init(kind: String) { self.kind = kind }

    var body: some Widget {
        if #available(iOS 17.0, *) {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                TasbihLargeView(entry: entry)
            }
            .configurationDisplayName("Тасбих")
            .description("Зікір санау")
            .supportedFamilies([.systemLarge])
        } else {
            StaticConfiguration(kind: kind, provider: NurSaatProvider()) { entry in
                TasbihLargeView(entry: entry)
            }
            .supportedFamilies([.systemLarge])
        }
    }
}

struct TasbihLargeView: View {
    let entry: NurSaatEntry
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0, green: 0.66, blue: 0.42))
                Text(entry.tasbihText)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
            }

            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.15), lineWidth: 8)
                    .frame(width: 140, height: 140)
                Circle()
                    .trim(from: 0, to: CGFloat(entry.tasbihCount) / CGFloat(entry.tasbihTarget))
                    .stroke(Color(red: 0, green: 0.66, blue: 0.42), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text("\(entry.tasbihCount)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                    Text("/ \(entry.tasbihTarget)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            HStack(spacing: 16) {
                prayerTimeRow(name: "Таң", time: "03:28")
                prayerTimeRow(name: "Бесін", time: "12:12")
                prayerTimeRow(name: "Ақшам", time: "20:20")
            }
        }
        .padding(16)
    }

    func prayerTimeRow(name: String, time: String) -> some View {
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
        DuaWidget(kind: "DuaWidget")
        PrayerWidget(kind: "PrayerWidget")
        TasbihWidget(kind: "TasbihWidget")
    }
}
