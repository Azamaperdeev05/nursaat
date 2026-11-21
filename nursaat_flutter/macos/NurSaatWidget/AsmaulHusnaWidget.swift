import WidgetKit
import SwiftUI
import CoreText
import CoreGraphics

// MARK: - Font Registration Helper
func registerFont(named name: String) {
    guard let fontURL = Bundle.main.url(forResource: name, withExtension: "ttf") else {
        print("Warning: Font file \(name).ttf not found in bundle.")
        return
    }
    
    var error: Unmanaged<CFError>?
    if CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, &error) {
        print("Success: Registered font \(name)")
    } else {
        if let error = error?.takeRetainedValue() {
            let code = CFErrorGetCode(error)
            // Error codes like 105/305 represent already registered fonts
            if code == 105 || code == 305 {
                // Already registered
            } else {
                print("Error: Failed to register font \(name): \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Entry Model
struct AsmaulHusnaEntry: TimelineEntry {
    let date: Date
    let name: AllahName
}

// MARK: - Provider
struct AsmaulHusnaProvider: TimelineProvider {
    func placeholder(in context: Context) -> AsmaulHusnaEntry {
        AsmaulHusnaEntry(date: Date(), name: asmaulHusna[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (AsmaulHusnaEntry) -> Void) {
        completion(AsmaulHusnaEntry(date: Date(), name: asmaulHusna[0]))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AsmaulHusnaEntry>) -> Void) {
        var entries: [AsmaulHusnaEntry] = []
        let currentDate = Date()
        let calendar = Calendar.current
        
        // Generate entries for the next 24 hours, rotating every 15 minutes
        for index in 0..<96 {
            if let entryDate = calendar.date(byAdding: .minute, value: index * 15, to: currentDate) {
                let minutes = Int(entryDate.timeIntervalSince1970 / 60)
                let nameIndex = (minutes / 15) % asmaulHusna.count
                let name = asmaulHusna[nameIndex]
                
                entries.append(AsmaulHusnaEntry(date: entryDate, name: name))
            }
        }
        
        let refreshDate = calendar.date(byAdding: .minute, value: 96 * 15, to: currentDate) ?? currentDate.addingTimeInterval(86400)
        let timeline = Timeline(entries: entries, policy: .after(refreshDate))
        completion(timeline)
    }
}

// MARK: - View
struct AsmaulHusnaWidgetView: View {
    let entry: AsmaulHusnaEntry
    let theme: WidgetTheme
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Spacer(minLength: 4)
            
            // Arabic name in the center (Hero element)
            Text(entry.name.arabic)
                .font(theme.arabicFont(size: 32))
                .foregroundColor(theme.gold)
                .shadow(color: theme.gold.opacity(0.4), radius: 6, x: 0, y: 0)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
            
            Spacer(minLength: 4)
            
            // Kazakh Transliteration
            Text(entry.name.kazakh)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(theme.primaryText)
                .lineLimit(1)
                .padding(.bottom, 2)
            
            // Kazakh Meaning
            Text(entry.name.meaning)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .frame(height: 28, alignment: .top)
            
            Spacer(minLength: 4)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Widget Configurations
struct AsmaulHusnaWidget: Widget {
    let kind: String = "AsmaulHusnaWidget"
    
    init() {
        registerFont(named: "Handjet-Regular")
        registerFont(named: "Handjet-Bold")
        registerFont(named: "Amiri-Regular")
        registerFont(named: "ScheherazadeNew-Regular")
        registerFont(named: "Cairo-Regular")
        registerFont(named: "Tajawal-Regular")
        registerFont(named: "ReemKufi-Regular")
        registerFont(named: "Lateef-Regular")
        registerFont(named: "ElMessiri-Regular")
        registerFont(named: "Almarai-Regular")
        registerFont(named: "Kufam-Regular")
    }
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AsmaulHusnaProvider()) { entry in
            AsmaulHusnaWrapper(entry: entry)
        }
        .configurationDisplayName("Алланың 99 есімі")
        .description("Алла Тағаланың көркем есімдерін әр 15 минут сайын ауыстырып көрсетеді.")
        .supportedFamilies([.systemSmall])
    }
}

struct AsmaulHusnaWrapper: View {
    let entry: AsmaulHusnaEntry
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        let theme = WidgetTheme(colorScheme: colorScheme)
        AsmaulHusnaWidgetView(entry: entry, theme: theme)
            .containerBackground(theme.bgGradient, for: .widget)
    }
}
