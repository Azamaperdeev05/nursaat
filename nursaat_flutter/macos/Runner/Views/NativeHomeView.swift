import SwiftUI

struct NativeHomeView: View {
    @ObservedObject var state = AppState.shared
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        HStack(alignment: .top, spacing: 24) {
            // Left Column: Daily Duas Feed
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(accentColor)
                        .font(.title2)
                    Text("Күнделікті қысқа дұғалар")
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(.horizontal)
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        let shortDuas = staticDuas.filter { $0.id == "daily-1" || $0.id == "food-1" || $0.id == "protection-1" || $0.id == "morning-1" || $0.id == "family-1" }
                        
                        ForEach(shortDuas) { dua in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(dua.title)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(accentColor)
                                
                                Text(dua.arabic)
                                    .font(.arabicFont(name: state.arabicFont, size: 22))
                                    .multilineTextAlignment(.trailing)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                    .padding(.vertical, 4)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Транскрипциясы:")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(.secondary)
                                    Text(dua.transliterationKz)
                                        .font(.system(size: 12))
                                        .italic()
                                        .foregroundColor(.primary)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Мағынасы:")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(.secondary)
                                    Text(dua.translationKz)
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(16)
                            .premiumCard(isDark: isDark)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            // Right Column: Countdown, Gregorian Date, City & Prayer Grid
            VStack(spacing: 20) {
                // City & Date Header
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 14))
                            .foregroundColor(accentColor)
                        Text(state.cityName)
                            .font(.system(size: 22, weight: .bold))
                    }
                    
                    Text(getTodayGregorianKz())
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(state.hijriDate)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Compact Countdown Widget
                VStack(spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Келесі намаз:")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.secondary)
                            Text("\(state.nextPrayerName) (\(state.nextPrayerTime))")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(accentColor)
                        }
                        Spacer()
                        
                        Text(state.countdownText)
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(accentColor)
                            .cornerRadius(8)
                    }
                }
                .padding(16)
                .premiumCard(isDark: isDark)
                .padding(.horizontal)
                
                // Prayer Grid
                VStack(spacing: 8) {
                    let prayers = [
                        ("Таң", "fajr", "sun.haze.fill"),
                        ("Күн шығу", "sunrise", "sunrise.fill"),
                        ("Бесін", "dhuhr", "sun.max.fill"),
                        ("Екінті", "asr", "sun.min.fill"),
                        ("Ақшам", "maghrib", "sunset.fill"),
                        ("Құптан", "isha", "moon.stars.fill")
                    ]
                    
                    ForEach(prayers, id: \.1) { name, key, icon in
                        let time = state.prayerTimes[key] ?? "--:--"
                        let isActive = state.nextPrayerName.contains(name)
                        
                        HStack {
                            Image(systemName: icon)
                                .font(.system(size: 14))
                                .foregroundColor(isActive ? .white : .secondary)
                                .frame(width: 24)
                            Text(name)
                                .font(.system(size: 13, weight: isActive ? .bold : .regular))
                                .foregroundColor(isActive ? .white : .primary)
                            Spacer()
                            Text(time)
                                .font(.system(size: 13, weight: isActive ? .bold : .regular, design: .monospaced))
                                .foregroundColor(isActive ? .white : .primary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(isActive ? accentColor : Color.clear)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isActive ? Color.clear : Color.primary.opacity(isDark ? 0.12 : 0.06), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal)
            }
            .frame(width: 320)
        }
        .padding(.vertical)
        .padding(.horizontal, 12)
    }
    
    private func getTodayGregorianKz() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "kk")
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: Date())
    }
}
