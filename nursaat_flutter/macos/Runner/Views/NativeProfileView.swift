import SwiftUI

struct ArabicFontOption: Identifiable {
    let id: String
    let displayName: String
    let previewText: String = "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ"
}

struct NativeProfileView: View {
    @ObservedObject var state = AppState.shared
    @State private var showFontSheet = false
    
    let fontOptions = [
        ArabicFontOption(id: "system", displayName: "System (Жүйелік)"),
        ArabicFontOption(id: "handjet", displayName: "Handjet"),
        ArabicFontOption(id: "amiri", displayName: "Amiri (Классикалық)"),
        ArabicFontOption(id: "scheherazade", displayName: "Scheherazade New"),
        ArabicFontOption(id: "cairo", displayName: "Cairo (Заманауи)"),
        ArabicFontOption(id: "tajawal", displayName: "Tajawal"),
        ArabicFontOption(id: "reemkufi", displayName: "Reem Kufi (Куфи)"),
        ArabicFontOption(id: "lateef", displayName: "Lateef (Жұмсақ)"),
        ArabicFontOption(id: "elmessiri", displayName: "El Messiri"),
        ArabicFontOption(id: "almarai", displayName: "Almarai"),
        ArabicFontOption(id: "kufam", displayName: "Kufam")
    ]
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        ScrollView {
            VStack(spacing: 24) {
                // Header Title
                VStack(spacing: 6) {
                    Text("Баптаулар")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(accentColor)
                    
                    Text("Қосымша параметрлерін реттеу")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 24)
                
                // Stats Dashboard
                HStack(spacing: 16) {
                    StatBox(icon: "flame.fill", title: "Серия", value: "\(state.streak)", color: .orange)
                    StatBox(icon: "number", title: "Жалпы зікір", value: "\(state.totalDhikr)", color: .blue)
                    StatBox(icon: "heart.fill", title: "Сақталған дұға", value: "\(state.savedDuaIds.count)", color: .red)
                }
                .padding(.horizontal)
                
                Divider()
                    .padding(.horizontal)
                
                // Customize Panel
                VStack(alignment: .leading, spacing: 16) {
                    Form {
                        HStack {
                            Text("Қала:")
                                .frame(width: 150, alignment: .leading)
                            CitySearchView()
                        }
                        .padding(.vertical, 4)
                        
                        HStack {
                            Text("Интерфейс режимі:")
                                .frame(width: 150, alignment: .leading)
                            ThemeSegmentedPicker(selectedTheme: Binding(
                                get: { state.themeMode },
                                set: { state.updateTheme(theme: $0) }
                            ))
                            Spacer()
                        }
                        .padding(.vertical, 4)
                        
                        // Custom Font Selector Button
                        HStack {
                            Text("Арабша қаріп (шрифт) түрі:")
                                .frame(width: 150, alignment: .leading)
                            
                            Button(action: { showFontSheet = true }) {
                                HStack {
                                    Text(fontDisplayName(state.arabicFont))
                                        .font(.system(size: 13, weight: .semibold))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.primary.opacity(0.05))
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .frame(width: 220)
                        }
                        .padding(.vertical, 4)
                        
                        Picker("Виджет фон стилі:", selection: Binding(
                            get: { state.widgetTheme },
                            set: { state.widgetTheme = $0; state.saveSettings() }
                        )) {
                            Text("Әйнек (Жүйелік)").tag("system")
                            Text("Классикалық (Градиент)").tag("classic")
                        }
                        .pickerStyle(.menu)
                        .padding(.vertical, 4)
                        
                        // Future Language Selector
                        Picker("Тіл (Язык):", selection: .constant("kk")) {
                            Text("Қазақша").tag("kk")
                            Text("Русский (Болашақта)").tag("ru")
                            Text("English (Болашақта)").tag("en")
                        }
                        .pickerStyle(.menu)
                        .disabled(true)
                        .padding(.vertical, 4)
                    }
                    .padding(.horizontal, 28)
                }
            }
            .padding(.bottom, 40)
        }
        .sheet(isPresented: $showFontSheet) {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Арабша шрифт таңдау")
                            .font(.system(size: 18, weight: .bold))
                        Text("Қосымша мен виджеттердегі араб жазуының каллиграфиясын реттеңіз")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(action: { showFontSheet = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                Divider()
                    .padding(.horizontal)
                
                // Scrollable Grid of Font Cards
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(fontOptions) { option in
                            Button(action: {
                                state.arabicFont = option.id
                                state.saveSettings()
                            }) {
                                let isActive = state.arabicFont == option.id
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(option.displayName)
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(isActive ? accentColor : .primary)
                                        Spacer()
                                        if isActive {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(accentColor)
                                                .font(.system(size: 14))
                                        }
                                    }
                                    
                                    Text(option.previewText)
                                        .font(.arabicFont(name: option.id, size: 24))
                                        .multilineTextAlignment(.trailing)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                        .foregroundColor(isActive ? accentColor : .primary)
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 12)
                                        .background(Color.primary.opacity(isDark ? 0.03 : 0.015))
                                        .cornerRadius(8)
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.primary.opacity(isDark ? 0.04 : 0.01))
                                        .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow).clipShape(RoundedRectangle(cornerRadius: 16)))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(isActive ? accentColor : Color.white.opacity(isDark ? 0.12 : 0.25), lineWidth: isActive ? 2 : 1)
                                )
                                .shadow(color: Color.black.opacity(isActive ? (isDark ? 0.4 : 0.15) : 0.05), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
            .frame(width: 680, height: 520)
            .preferredColorScheme(isDark ? .dark : .light)
        }
    }
    
    private func fontDisplayName(_ id: String) -> String {
        switch id {
        case "system": return "System (Жүйелік)"
        case "handjet": return "Handjet"
        case "amiri": return "Amiri"
        case "scheherazade": return "Scheherazade New"
        case "cairo": return "Cairo"
        case "tajawal": return "Tajawal"
        case "reemkufi": return "Reem Kufi"
        case "lateef": return "Lateef"
        case "elmessiri": return "El Messiri"
        case "almarai": return "Almarai"
        case "kufam": return "Kufam"
        default: return "System (Жүйелік)"
        }
    }
}
