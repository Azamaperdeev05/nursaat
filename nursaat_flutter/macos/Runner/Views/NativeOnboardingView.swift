import SwiftUI
import CoreLocation

struct NativeOnboardingView: View {
    @ObservedObject var state = AppState.shared
    @StateObject private var locationManager = LocationManager()
    @State private var searchText = ""
    @State private var hasPermissionDeniedAlert = false
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        ZStack {
            // Elegant background gradient
            LinearGradient(
                colors: [
                    accentColor.opacity(0.12),
                    Color(NSColor.windowBackgroundColor)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Subtle blur background circles
            Circle()
                .fill(accentColor.opacity(0.15))
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: -200, y: -200)
            
            Circle()
                .fill(accentColor.opacity(0.08))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: 250, y: 200)
            
            VStack(spacing: 28) {
                // Logo & Header
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 64))
                        .foregroundColor(accentColor)
                        .shadow(color: accentColor.opacity(0.3), radius: 10)
                    
                    Text("НұрСаат")
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundColor(accentColor)
                    
                    Text("Намаз уақыттары және ислами көмекші")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                // Main Interactive Card
                VStack(spacing: 24) {
                    Text("Орналасқан жерді анықтау")
                        .font(.system(size: 18, weight: .bold))
                    
                    Text("Намаз уақыттарының дәлдігі үшін геолокацияны анықтау ұсынылады. Рұқсат бергіңіз келмесе, қалаңызды қолмен іздеп таңдаңыз.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 16)
                    
                    if locationManager.isDetecting {
                        VStack(spacing: 10) {
                            ProgressView()
                                .controlSize(.small)
                            Text("Орналасқан жеріңіз анықталуда...")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        .frame(height: 50)
                    } else {
                        Button(action: {
                            locationManager.requestPermissionAndLocation()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "location.circle.fill")
                                Text("Геолокацияны автоматты анықтау")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(accentColor)
                            .cornerRadius(12)
                            .shadow(color: accentColor.opacity(0.3), radius: 6, y: 3)
                        }
                        .buttonStyle(.plain)
                        .frame(height: 50)
                    }
                    
                    // Divider
                    HStack {
                        VStack { Divider() }
                        Text("немесе қолмен іздеу")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        VStack { Divider() }
                    }
                    .padding(.horizontal, 12)
                    
                    // Search box
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                            
                            TextField("Елді мекен атауын жазыңыз...", text: $searchText)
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
                        
                        // Search suggestions list
                        if !state.searchedCities.isEmpty {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(state.searchedCities, id: \.id) { city in
                                        Button(action: {
                                            state.updateCity(name: city.title, lat: city.lat, lng: city.lng)
                                            state.hasCompletedOnboarding = true
                                            state.saveSettings()
                                        }) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(city.title)
                                                    .font(.system(size: 13, weight: .semibold))
                                                    .foregroundColor(.primary)
                                                
                                                let details = [city.district, city.region].compactMap { $0 }.joined(separator: ", ")
                                                if !details.isEmpty {
                                                    Text(details)
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.secondary)
                                                }
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        
                                        Divider()
                                    }
                                }
                            }
                            .frame(maxHeight: 150)
                            .background(Color(NSColor.controlBackgroundColor).opacity(0.8))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(28)
                .frame(width: 480)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.primary.opacity(isDark ? 0.03 : 0.01))
                        .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow).clipShape(RoundedRectangle(cornerRadius: 24)))
                        .shadow(color: Color.black.opacity(isDark ? 0.4 : 0.1), radius: 20, x: 0, y: 10)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(isDark ? 0.15 : 0.3), lineWidth: 1)
                )
            }
            .padding()
        }
        .onAppear {
            locationManager.onLocationDetected = { city, lat, lng in
                state.updateCity(name: city, lat: lat, lng: lng)
                state.hasCompletedOnboarding = true
                state.saveSettings()
            }
            locationManager.onPermissionDenied = {
                hasPermissionDeniedAlert = true
            }
        }
        .alert(isPresented: $hasPermissionDeniedAlert) {
            Alert(
                title: Text("Геолокацияға рұқсат берілмеді"),
                message: Text("Геолокация анықталмады. Қалаңызды іздеу жолағы арқылы қолмен таңдаңыз."),
                dismissButton: .default(Text("Жақсы"))
            )
        }
    }
}
