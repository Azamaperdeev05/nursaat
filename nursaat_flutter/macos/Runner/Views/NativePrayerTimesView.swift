import SwiftUI

struct NativePrayerTimesView: View {
    @ObservedObject var state = AppState.shared
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Намаз уақыттарының кестесі")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                CitySearchView()
            }
            .padding()
            
            Divider()
            
            if state.yearlyPrayerTimes.isEmpty {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Намаз уақыттары жүктелуде...")
                        .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)
            } else {
                List {
                    // Table Header
                    HStack(spacing: 0) {
                        Text("Күн").frame(width: 100, alignment: .leading)
                        Text("Таң").frame(maxWidth: .infinity, alignment: .center)
                        Text("Күн шығу").frame(maxWidth: .infinity, alignment: .center)
                        Text("Бесін").frame(maxWidth: .infinity, alignment: .center)
                        Text("Екінті").frame(maxWidth: .infinity, alignment: .center)
                        Text("Ақшам").frame(maxWidth: .infinity, alignment: .center)
                        Text("Құптан").frame(maxWidth: .infinity, alignment: .center)
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
                    
                    Divider()
                    
                    // Filter current month
                    let currentMonthStr = String(format: "-%02d-", calendarMonth())
                    let currentMonthTimes = state.yearlyPrayerTimes.filter { $0.DateVal.contains(currentMonthStr) }
                    
                    ForEach(currentMonthTimes) { day in
                        HStack(spacing: 0) {
                            Text(formatDateKz(day.DateVal))
                                .frame(width: 100, alignment: .leading)
                                .font(.system(size: 13, weight: .medium))
                            
                            Text(day.fajr).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                            Text(day.sunrise).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                            Text(day.dhuhr).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                            Text(day.asr).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                            Text(day.maghrib).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                            Text(day.isha).frame(maxWidth: .infinity, alignment: .center).font(.system(size: 13, design: .monospaced))
                        }
                        .padding(.vertical, 8)
                    }
                }
                .listStyle(.inset)
            }
        }
    }
    
    private func calendarMonth() -> Int {
        return Calendar.current.component(.month, from: Date())
    }
    
    private func formatDateKz(_ dateStr: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateStr) else { return dateStr }
        
        let outFormatter = DateFormatter()
        outFormatter.locale = Locale(identifier: "kk")
        outFormatter.dateFormat = "d MMMM"
        return outFormatter.string(from: date)
    }
}
