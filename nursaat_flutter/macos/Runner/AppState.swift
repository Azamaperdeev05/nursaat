import Foundation
import Cocoa
import SwiftUI
import WidgetKit
import CoreLocation

class AppState: ObservableObject {
    static let shared = AppState()
    
    let sharedDefaults = UserDefaults(suiteName: "65896B2437.group.com.nursaat.nursaatFlutter")
    
    @Published var cityName: String = "Астана"
    @Published var cityLat: String = "51.133333"
    @Published var cityLng: String = "71.433333"
    @Published var hasCompletedOnboarding: Bool = false
    
    // Dynamic city search from official muftyat API
    @Published var searchedCities: [MuftyatCity] = []
    @Published var isSearchingCities: Bool = false
    
    struct MuftyatCity: Codable, Identifiable, Hashable {
        let id: Int
        let title: String
        let lat: String
        let lng: String
        let region: String
        let district: String?
    }
    
    @Published var prayerTimes: [String: String] = [
        "fajr": "03:45",
        "sunrise": "05:12",
        "dhuhr": "12:45",
        "asr": "16:40",
        "maghrib": "20:15",
        "isha": "22:00"
    ]
    @Published var nextPrayerName: String = "--"
    @Published var nextPrayerTime: String = "--"
    @Published var countdownText: String = "00:00:00"
    @Published var hijriDate: String = ""
    @Published var yearlyPrayerTimes: [DailyPrayerTimes] = []
    
    // Tasbih
    @Published var tasbihCount: Int = 0
    @Published var selectedDhikrIndex: Int = 0
    @Published var customDhikrs: [DhikrItem] = []
    
    // Library
    @Published var savedDuaIds: Set<String> = []
    
    let categories: [String] = [
        "morning", "evening", "family", "emotion", "daily", 
        "protection", "travel", "health", "knowledge", "food", 
        "decision", "sleep", "weather", "forgiveness"
    ]
    
    // Assistant
    @Published var chatMessages: [ChatMessageItem] = []
    @Published var isAssistantTyping: Bool = false
    
    // Profile
    @Published var userName: String = "Пайдаланушы"
    @Published var streak: Int = 1
    @Published var totalDhikr: Int = 0
    @Published var themeMode: String = "light"
    
    // Widget settings
    @Published var arabicFont: String = "handjet"
    @Published var widgetTheme: String = "system"
    
    private var timer: Timer?
    
    let cities = [
        "Астана", "Алматы", "Шымкент", "Қарағанды", "Ақтөбе", 
        "Тараз", "Павлодар", "Өскемен", "Семей", "Атырау", 
        "Орал", "Қызылорда", "Қостанай", "Петропавл", "Ақтау", 
        "Көкшетау", "Талдықорған", "Түркістан", "Теміртау",
        "Екібастұз", "Рудный", "Жаңаөзен", "Жезқазған", "Балқаш",
        "Кентау", "Құлсары", "Риддер", "Степногорск", "Қаскелең",
        "Сәтбаев", "Талғар", "Ақсу", "Шу", "Жаркент", "Арыс",
        "Сарыағаш", "Аягөз", "Лисаковск", "Қаратау", "Жаңатас",
        "Арал", "Ленгер", "Хромтау", "Алтай", "Щучинск"
    ].sorted()
    
    let cityCoords: [String: (lat: Double, lng: Double)] = [
        "Астана": (51.133333, 71.433333),
        "Алматы": (43.25, 76.9),
        "Шымкент": (42.3, 69.6),
        "Қарағанды": (49.8, 73.1),
        "Ақтөбе": (50.28, 57.17),
        "Тараз": (42.9, 71.37),
        "Павлодар": (52.3, 76.95),
        "Өскемен": (49.95, 82.6),
        "Семей": (50.41, 80.25),
        "Атырау": (47.1, 51.9),
        "Орал": (51.23, 51.37),
        "Қызылорда": (44.85, 65.5),
        "Қостанай": (53.22, 63.63),
        "Петропавл": (54.87, 69.16),
        "Ақтау": (43.65, 51.15),
        "Көкшетау": (53.28, 69.38),
        "Талдықорған": (45.02, 78.37),
        "Түркістан": (43.3, 68.27),
        "Теміртау": (50.0667, 72.9667),
        "Екібастұз": (51.722, 75.322),
        "Рудный": (52.972, 63.116),
        "Жаңаөзен": (43.344, 52.854),
        "Жезқазған": (47.783, 67.766),
        "Балқаш": (46.85, 74.9667),
        "Кентау": (43.5167, 68.5167),
        "Құлсары": (46.9667, 53.9833),
        "Риддер": (50.35, 83.5167),
        "Степногорск": (52.35, 69.0167),
        "Қаскелең": (43.2, 76.6167),
        "Сәтбаев": (47.9, 67.5333),
        "Талғар": (43.3, 77.2333),
        "Ақсу": (52.0333, 76.9167),
        "Шу": (43.6, 73.75),
        "Жаркент": (44.1667, 80.0),
        "Арыс": (42.4333, 68.8),
        "Сарыағаш": (41.4667, 69.1667),
        "Аягөз": (47.9667, 80.4333),
        "Лисаковск": (52.2333, 62.4833),
        "Қаратау": (43.1667, 70.4667),
        "Жаңатас": (43.5667, 69.75),
        "Арал": (46.8, 61.6667),
        "Ленгер": (42.1833, 69.8833),
        "Хромтау": (50.25, 58.4333),
        "Алтай": (49.7333, 84.2667),
        "Щучинск": (52.9333, 70.2)
    ]
    
    init() {
        loadSettings()
        updateHijriDate()
        fetchPrayerTimes()
        
        self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateCountdown()
        }
    }
    
    private func loadSettings() {
        if let sharedDefaults = sharedDefaults {
            self.cityName = sharedDefaults.string(forKey: "cityName") ?? "Астана"
            self.cityLat = sharedDefaults.string(forKey: "cityLat") ?? "51.133333"
            self.cityLng = sharedDefaults.string(forKey: "cityLng") ?? "71.433333"
            self.hasCompletedOnboarding = sharedDefaults.bool(forKey: "hasCompletedOnboarding")
            var loadedTheme = sharedDefaults.string(forKey: "themeMode")
            if loadedTheme == "system" { loadedTheme = nil }
            let isSystemDark = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
            self.themeMode = loadedTheme ?? (isSystemDark ? "dark" : "light")
            self.arabicFont = sharedDefaults.string(forKey: "arabicFont") ?? "handjet"
            self.widgetTheme = sharedDefaults.string(forKey: "widgetTheme") ?? "system"
            self.userName = sharedDefaults.string(forKey: "userName") ?? "Пайдаланушы"
            self.streak = sharedDefaults.integer(forKey: "streak")
            if self.streak == 0 { self.streak = 1 }
            self.totalDhikr = sharedDefaults.integer(forKey: "totalDhikr")
            
            // Selected Dhikr
            self.selectedDhikrIndex = sharedDefaults.integer(forKey: "selectedDhikrIndex")
            self.tasbihCount = sharedDefaults.integer(forKey: "tasbihCount_\(self.selectedDhikrIndex)")
            
            // Saved Duas
            if let saved = sharedDefaults.stringArray(forKey: "savedDuaIds") {
                self.savedDuaIds = Set(saved)
            }
            
            // Custom Dhikrs
            if let data = sharedDefaults.data(forKey: "customDhikrs") {
                do {
                    self.customDhikrs = try JSONDecoder().decode([DhikrItem].self, from: data)
                } catch {}
            }
            
            // Chat Messages
            if let data = sharedDefaults.data(forKey: "chatHistory") {
                do {
                    self.chatMessages = try JSONDecoder().decode([ChatMessageItem].self, from: data)
                } catch {}
            }
            
            // Yearly Prayer Times Cache
            if let data = sharedDefaults.data(forKey: "yearlyPrayerTimes") {
                do {
                    self.yearlyPrayerTimes = try JSONDecoder().decode([DailyPrayerTimes].self, from: data)
                } catch {}
            }
        }
    }
    
    func saveSettings() {
        if let sharedDefaults = sharedDefaults {
            sharedDefaults.set(cityName, forKey: "cityName")
            sharedDefaults.set(cityLat, forKey: "cityLat")
            sharedDefaults.set(cityLng, forKey: "cityLng")
            sharedDefaults.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
            sharedDefaults.set(themeMode, forKey: "themeMode")
            sharedDefaults.set(arabicFont, forKey: "arabicFont")
            sharedDefaults.set(widgetTheme, forKey: "widgetTheme")
            sharedDefaults.set(userName, forKey: "userName")
            sharedDefaults.set(streak, forKey: "streak")
            sharedDefaults.set(totalDhikr, forKey: "totalDhikr")
            sharedDefaults.set(selectedDhikrIndex, forKey: "selectedDhikrIndex")
            sharedDefaults.set(tasbihCount, forKey: "tasbihCount_\(selectedDhikrIndex)")
            sharedDefaults.set(Array(savedDuaIds), forKey: "savedDuaIds")
            
            do {
                let encodedCustom = try JSONEncoder().encode(customDhikrs)
                sharedDefaults.set(encodedCustom, forKey: "customDhikrs")
                
                let encodedChat = try JSONEncoder().encode(chatMessages)
                sharedDefaults.set(encodedChat, forKey: "chatHistory")
                
                let encodedYearly = try JSONEncoder().encode(yearlyPrayerTimes)
                sharedDefaults.set(encodedYearly, forKey: "yearlyPrayerTimes")
            } catch {}
            
            sharedDefaults.synchronize()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    func updateCity(name: String) {
        if let coords = cityCoords[name] {
            updateCity(name: name, lat: "\(coords.lat)", lng: "\(coords.lng)")
        } else {
            self.cityName = name
            fetchPrayerTimes()
            saveSettings()
        }
    }
    
    func updateCity(name: String, lat: String, lng: String) {
        self.cityName = name
        self.cityLat = lat
        self.cityLng = lng
        fetchPrayerTimes()
        saveSettings()
    }
    
    func updateTheme(theme: String) {
        self.themeMode = theme
        saveSettings()
        
        DispatchQueue.main.async {
            if let window = NSApplication.shared.windows.first {
                let isDark = theme == "dark"
                window.backgroundColor = isDark ? .black : .white
                if let contentView = window.contentView {
                    contentView.wantsLayer = true
                    contentView.layer?.backgroundColor = isDark ? NSColor.black.cgColor : NSColor.white.cgColor
                }
            }
        }
    }
    
    func toggleSaveDua(id: String) {
        if savedDuaIds.contains(id) {
            savedDuaIds.remove(id)
        } else {
            savedDuaIds.insert(id)
        }
        saveSettings()
    }
    
    func addCustomDhikr(text: String, target: Int) {
        let new = DhikrItem(id: "custom-\(Date().timeIntervalSince1970)", text: text, target: target, isCustom: true)
        customDhikrs.append(new)
        saveSettings()
    }
    
    func deleteCustomDhikr(id: String) {
        customDhikrs.removeAll(where: { $0.id == id })
        if selectedDhikrIndex >= defaultDhikrs.count + customDhikrs.count {
            selectedDhikrIndex = 0
            tasbihCount = sharedDefaults?.integer(forKey: "tasbihCount_0") ?? 0
        }
        saveSettings()
    }
    
    func playSound() {
        NSSound(named: "Tink")?.play()
    }
    
    func incrementTasbih() {
        self.tasbihCount += 1
        self.totalDhikr += 1
        
        let allDhikrs = defaultDhikrs + customDhikrs
        if selectedDhikrIndex < allDhikrs.count {
            let active = allDhikrs[selectedDhikrIndex]
            if tasbihCount >= active.target {
                playSound() // Play tick sound on complete
            }
        }
        
        saveSettings()
    }
    
    func resetTasbih() {
        self.tasbihCount = 0
        saveSettings()
    }
    
    func updateHijriDate() {
        let now = Date()
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .islamicCivil)
        formatter.locale = Locale(identifier: "kk")
        formatter.dateFormat = "d MMMM yyyy"
        self.hijriDate = formatter.string(from: now) + " ж. (Хижри)"
    }
    
    // MARK: - API callers
    
    func fetchPrayerTimes() {
        let year = Calendar.current.component(.year, from: Date())
        let urlString = "https://api.muftyat.kz/prayer-times/\(year)/\(cityLat)/\(cityLng)"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let results = json["result"] as? [[String: Any]] {
                    
                    var newTimes: [DailyPrayerTimes] = []
                    for item in results {
                        if let dateVal = item["Date"] as? String,
                           let fajr = item["fajr"] as? String,
                           let sunrise = item["sunrise"] as? String,
                           let dhuhr = item["dhuhr"] as? String,
                           let asr = item["asr"] as? String,
                           let maghrib = item["maghrib"] as? String,
                           let isha = item["isha"] as? String {
                            newTimes.append(DailyPrayerTimes(DateVal: dateVal, fajr: fajr, sunrise: sunrise, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha))
                        }
                    }
                    
                    DispatchQueue.main.async {
                        self?.yearlyPrayerTimes = newTimes
                        self?.updateTodayTimes()
                        self?.saveSettings()
                    }
                }
            } catch {}
        }.resume()
    }
    
    // Deprecated compatibility helper
    func fetchPrayerTimes(cityName: String) {
        if let coords = cityCoords[cityName] {
            self.cityLat = "\(coords.lat)"
            self.cityLng = "\(coords.lng)"
        }
        fetchPrayerTimes()
    }
    
    func searchCitiesOnline(query: String) {
        guard !query.isEmpty else {
            DispatchQueue.main.async {
                self.searchedCities = []
            }
            return
        }
        
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        let urlString = "https://api.muftyat.kz/cities/?search=\(encodedQuery)"
        guard let url = URL(string: urlString) else { return }
        
        isSearchingCities = true
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            defer {
                DispatchQueue.main.async {
                    self?.isSearchingCities = false
                }
            }
            
            guard let data = data, error == nil else { return }
            
            do {
                struct CitiesResponse: Codable {
                    let results: [MuftyatCity]
                }
                
                let decoder = JSONDecoder()
                let response = try decoder.decode(CitiesResponse.self, from: data)
                
                DispatchQueue.main.async {
                    self?.searchedCities = response.results
                }
            } catch {
                print("Failed to decode cities: \(error)")
            }
        }.resume()
    }
    
    private func updateTodayTimes() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayStr = formatter.string(from: Date())
        
        if let today = yearlyPrayerTimes.first(where: { $0.DateVal == todayStr }) {
            self.prayerTimes["fajr"] = today.fajr
            self.prayerTimes["sunrise"] = today.sunrise
            self.prayerTimes["dhuhr"] = today.dhuhr
            self.prayerTimes["asr"] = today.asr
            self.prayerTimes["maghrib"] = today.maghrib
            self.prayerTimes["isha"] = today.isha
            
            // Sync to Widgets sharedDefaults keys
            sharedDefaults?.set(cityName, forKey: "cityName")
            sharedDefaults?.set(today.fajr, forKey: "fajr")
            sharedDefaults?.set(today.sunrise, forKey: "sunrise")
            sharedDefaults?.set(today.dhuhr, forKey: "dhuhr")
            sharedDefaults?.set(today.asr, forKey: "asr")
            sharedDefaults?.set(today.maghrib, forKey: "maghrib")
            sharedDefaults?.set(today.isha, forKey: "isha")
            sharedDefaults?.synchronize()
            
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    func askDeepSeek(message: String) {
        let userMessage = ChatMessageItem(role: "user", content: message)
        self.chatMessages.append(userMessage)
        self.isAssistantTyping = true
        self.saveSettings()
        
        let apiKey = "sk-29ed1a3722484032a4eb44edd26f5d74"
        let baseUrl = "https://api.deepseek.com/chat/completions"
        
        guard let url = URL(string: baseUrl) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var requestMessages: [[String: String]] = []
        let systemInstruction = """
        Сен — NurSaat исламдық дұға көмекшісісің.
        Тек Ислам діні бойынша дұға, зікір және діни кеңес бер.
        Тек Құран Кәрім мен сахих хадистерге сүйен.
        Жауаптарың қазақша болсын.
        """
        requestMessages.append(["role": "system", "content": systemInstruction])
        
        for msg in chatMessages {
            requestMessages.append(["role": msg.role, "content": msg.content])
        }
        
        let body: [String: Any] = [
            "model": "deepseek-chat",
            "messages": requestMessages,
            "temperature": 0.7,
            "max_tokens": 1500
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch { return }
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                DispatchQueue.main.async {
                    self?.isAssistantTyping = false
                    self?.chatMessages.append(ChatMessageItem(role: "assistant", content: "Қате орын алды. Желіні тексеріңіз."))
                    self?.saveSettings()
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let choices = json["choices"] as? [[String: Any]],
                   let firstChoice = choices.first,
                   let msg = firstChoice["message"] as? [String: Any],
                   let content = msg["content"] as? String {
                    
                    DispatchQueue.main.async {
                        self?.isAssistantTyping = false
                        self?.chatMessages.append(ChatMessageItem(role: "assistant", content: content))
                        self?.saveSettings()
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self?.isAssistantTyping = false
                    self?.chatMessages.append(ChatMessageItem(role: "assistant", content: "Жауапты талдау мүмкін болмады."))
                    self?.saveSettings()
                }
            }
        }.resume()
    }
    
    private func updateCountdown() {
        let now = Date()
        let calendar = Calendar.current
        
        let prayers = ["Таң (Фадр)", "Күн шығу", "Бесін (Дұһр)", "Екінті (Аср)", "Ақшам (Мағриб)", "Құптан (Иша)"]
        let keys = ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"]
        
        var nextName = "--"
        var nextTime = "--"
        var minTimeDiff = Double.infinity
        
        for (index, key) in keys.enumerated() {
            guard let timeStr = prayerTimes[key] else { continue }
            let parts = timeStr.split(separator: ":")
            if parts.count == 2,
               let hour = Int(parts[0]),
               let minute = Int(parts[1]) {
                var components = calendar.dateComponents([.year, .month, .day], from: now)
                components.hour = hour
                components.minute = minute
                components.second = 0
                
                if let prayerDate = calendar.date(from: components) {
                    var diff = prayerDate.timeIntervalSince(now)
                    if diff < 0 {
                        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: prayerDate) {
                            diff = tomorrow.timeIntervalSince(now)
                        }
                    }
                    if diff < minTimeDiff {
                        minTimeDiff = diff
                        nextName = prayers[index]
                        nextTime = timeStr
                    }
                }
            }
        }
        
        self.nextPrayerName = nextName
        self.nextPrayerTime = nextTime
        
        if minTimeDiff != Double.infinity {
            let totalSeconds = Int(minTimeDiff)
            let hours = totalSeconds / 3600
            let minutes = (totalSeconds % 3600) / 60
            let seconds = totalSeconds % 60
            self.countdownText = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            self.countdownText = "00:00:00"
        }
    }
}
