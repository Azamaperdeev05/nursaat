import SwiftUI

struct NativeLibraryView: View {
    @ObservedObject var state = AppState.shared
    @State private var selectedCategory: String = "morning"
    @State private var selectedDua: DuaItem?
    @State private var searchQuery: String = ""
    
    let categoryMap = [
        "morning": "Таңғы",
        "evening": "Кешкі",
        "family": "Отбасы",
        "emotion": "Көңіл-күй",
        "daily": "Күнделікті",
        "protection": "Қорғаныш",
        "travel": "Сапар",
        "health": "Шипа",
        "knowledge": "Білім",
        "food": "Тамақ",
        "decision": "Таңдау",
        "sleep": "Ұйқы",
        "weather": "Табиғат",
        "forgiveness": "Кешірім"
    ]
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        HStack(spacing: 0) {
            // Left list of duas under selected category
            VStack(spacing: 12) {
                // Category picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(state.categories, id: \.self) { cat in
                            if let kzName = categoryMap[cat] {
                                Button(action: { selectedCategory = cat }) {
                                    Text(kzName)
                                        .font(.system(size: 12, weight: selectedCategory == cat ? .semibold : .regular))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(selectedCategory == cat ? accentColor : Color.primary.opacity(0.04))
                                        .foregroundColor(selectedCategory == cat ? .white : .primary)
                                        .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 12)
                
                // Search bar
                TextField("Дұғаларды іздеу...", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                
                // Duas list
                let filteredDuas = staticDuas.filter {
                    let matchCat = $0.category == selectedCategory
                    let matchQuery = searchQuery.isEmpty || $0.title.lowercased().contains(searchQuery.lowercased()) || ($0.translationKz.lowercased().contains(searchQuery.lowercased()))
                    return matchCat && matchQuery
                }
                
                List(filteredDuas, id: \.id, selection: $selectedDua) { dua in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(dua.title)
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            if state.savedDuaIds.contains(dua.id) {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                                    .font(.system(size: 11))
                            }
                        }
                        Text(dua.translationKz)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 4)
                    .tag(dua)
                }
                .listStyle(.inset)
            }
            .frame(width: 320)
            
            Divider()
            
            // Right detailed view
            if let dua = selectedDua {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text(dua.title)
                                .font(.system(size: 22, weight: .bold))
                            Spacer()
                            Button(action: { state.toggleSaveDua(id: dua.id) }) {
                                Image(systemName: state.savedDuaIds.contains(dua.id) ? "heart.fill" : "heart")
                                    .foregroundColor(state.savedDuaIds.contains(dua.id) ? .red : .secondary)
                                    .font(.system(size: 18))
                            }
                            .buttonStyle(.plain)
                        }
                        
                        VStack(alignment: .trailing, spacing: 10) {
                            Text(dua.arabic)
                                .font(.arabicFont(name: state.arabicFont, size: 28))
                                .multilineTextAlignment(.trailing)
                                .lineSpacing(8)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding()
                                .background(Color.primary.opacity(isDark ? 0.04 : 0.02))
                                .cornerRadius(12)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Транскрипциясы:")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.secondary)
                            Text(dua.transliterationKz)
                                .font(.system(size: 14))
                                .italic()
                                .lineSpacing(4)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Мағынасы:")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.secondary)
                            Text(dua.translationKz)
                                .font(.system(size: 14))
                                .lineSpacing(4)
                        }
                        
                        if let exp = dua.explanation {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Түсіндірме:")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.secondary)
                                Text(exp)
                                    .font(.system(size: 13))
                                    .foregroundColor(.secondary)
                                    .lineSpacing(4)
                            }
                        }
                    }
                    .padding(24)
                }
            } else {
                VStack {
                    Image(systemName: "book.closed")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("Мәліметін көру үшін тізімнен дұғаны таңдаңыз")
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            if selectedDua == nil {
                selectedDua = staticDuas.first
            }
        }
    }
}
