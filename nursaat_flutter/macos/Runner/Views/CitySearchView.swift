import SwiftUI
import CoreLocation

struct CitySearchView: View {
    @ObservedObject var state = AppState.shared
    @State private var showSheet = false
    @State private var searchText = ""
    @StateObject private var locationManager = LocationManager()
    @State private var hasPermissionDeniedAlert = false
    
    // 45 preloaded major cities of Kazakhstan
    let majorCities = [
        "Астана", "Алматы", "Шымкент", "Ақтау", "Ақтөбе", "Ақсу", "Алтай",
        "Арал", "Арыс", "Атырау", "Аягөз", "Балқаш", "Екібастұз", "Жаркент",
        "Жаңаөзен", "Жаңатас", "Жезқазған", "Көкшетау", "Қарағанды", "Қаратау",
        "Қаскелең", "Кентау", "Қостанай", "Құлсары", "Қызылорда", "Ленгер",
        "Лисаковск", "Орал", "Өскемен", "Павлодар", "Петропавл", "Риддер",
        "Рудный", "Сарыағаш", "Сәтбаев", "Семей", "Степногорск", "Талдықорған",
        "Талғар", "Тараз", "Теміртау", "Түркістан", "Хромтау", "Шу", "Щучинск"
    ].sorted()

    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        Button(action: { showSheet = true }) {
            HStack(spacing: 8) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(accentColor)
                    .font(.system(size: 13, weight: .semibold))
                Text(state.cityName)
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
        .sheet(isPresented: $showSheet) {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Қала таңдау")
                            .font(.system(size: 18, weight: .bold))
                        Text("Намаз уақыты сәйкес келу үшін қалаңызды немесе ауылыңызды таңдаңыз")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(action: { showSheet = false }) {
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
                
                // Location autodetection button
                VStack(spacing: 0) {
                    if locationManager.isDetecting {
                        HStack(spacing: 10) {
                            ProgressView()
                                .controlSize(.small)
                            Text("Орналасқан жеріңіз анықталуда...")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.primary.opacity(0.03))
                        .cornerRadius(10)
                        .padding(.horizontal, 24)
                    } else {
                        Button(action: {
                            locationManager.requestPermissionAndLocation()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill")
                                    .font(.system(size: 12))
                                Text("Геолокацияны автоматты анықтау")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(accentColor)
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 24)
                    }
                }
                
                // Search box
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Қала немесе ауыл атауын жазыңыз...", text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .onChange(of: searchText) { newValue in
                            state.searchCitiesOnline(query: newValue)
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            state.searchedCities = []
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.primary.opacity(0.04))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                
                // Preloaded list or Search results
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if searchText.isEmpty {
                            // Show preloaded 45 major cities
                            Text("Қазақстанның негізгі қалалары")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 8)
                            
                            ForEach(majorCities, id: \.self) { cityName in
                                Button(action: {
                                    state.updateCity(name: cityName)
                                    showSheet = false
                                }) {
                                    let isActive = state.cityName == cityName
                                    HStack {
                                        Text(cityName)
                                            .font(.system(size: 13, weight: isActive ? .bold : .medium))
                                            .foregroundColor(isActive ? accentColor : .primary)
                                        Spacer()
                                        if isActive {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(accentColor)
                                                .font(.system(size: 13))
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                
                                Divider()
                                    .padding(.horizontal, 24)
                            }
                        } else {
                            // Show online search results from Muftyat API
                            if state.isSearchingCities {
                                HStack {
                                    Spacer()
                                    ProgressView()
                                        .controlSize(.small)
                                    Spacer()
                                }
                                .padding(.vertical, 40)
                            } else if state.searchedCities.isEmpty {
                                HStack {
                                    Spacer()
                                    Text("Елді мекен табылмады")
                                        .font(.system(size: 13))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding(.vertical, 40)
                            } else {
                                ForEach(state.searchedCities, id: \.id) { city in
                                    Button(action: {
                                        state.updateCity(name: city.title, lat: city.lat, lng: city.lng)
                                        showSheet = false
                                    }) {
                                        let isActive = state.cityName == city.title
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(city.title)
                                                    .font(.system(size: 13, weight: isActive ? .bold : .semibold))
                                                    .foregroundColor(isActive ? accentColor : .primary)
                                                
                                                let details = [city.district, city.region].compactMap { $0 }.joined(separator: ", ")
                                                if !details.isEmpty {
                                                    Text(details)
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.secondary)
                                                }
                                            }
                                            Spacer()
                                            if isActive {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(accentColor)
                                                    .font(.system(size: 13))
                                            }
                                        }
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 10)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    
                                    Divider()
                                        .padding(.horizontal, 24)
                                }
                            }
                        }
                    }
                }
            }
            .frame(width: 480, height: 500)
            .preferredColorScheme(isDark ? .dark : .light)
            .onAppear {
                locationManager.onLocationDetected = { detectedCity, lat, lng in
                    state.updateCity(name: detectedCity, lat: lat, lng: lng)
                    showSheet = false
                }
                locationManager.onPermissionDenied = {
                    hasPermissionDeniedAlert = true
                }
            }
            .alert(isPresented: $hasPermissionDeniedAlert) {
                Alert(
                    title: Text("Геолокацияға рұқсат берілмеді"),
                    message: Text("Орналасқан жеріңіз анықталмады. Қалаңызды іздеу жолағы арқылы қолмен таңдаңыз."),
                    dismissButton: .default(Text("Жақсы"))
                )
            }
        }
    }
}
