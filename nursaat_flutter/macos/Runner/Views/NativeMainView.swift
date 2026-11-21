import SwiftUI

struct NativeMainView: View {
    @State private var selectedScreen: Screen = .home
    @ObservedObject var state = AppState.shared
    @Namespace private var animationNamespace
    
    enum Screen: Hashable {
        case home, prayerTimes, library, tasbih, assistant, profile
    }
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        
        Group {
            if !state.hasCompletedOnboarding {
                NativeOnboardingView()
            } else {
                ZStack(alignment: .bottom) {
                    // Minimalist Background
                    if isDark {
                        Color.black.ignoresSafeArea()
                    } else {
                        Color.white.ignoresSafeArea()
                    }
                    
                    // Main content
                    Group {
                        switch selectedScreen {
                        case .home:
                            NativeHomeView()
                        case .prayerTimes:
                            NativePrayerTimesView()
                        case .library:
                            NativeLibraryView()
                        case .tasbih:
                            NativeTasbihView()
                        case .assistant:
                            NativeAssistantView()
                        case .profile:
                            NativeProfileView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, 84) // Space for the floating bottom navigation bar
                    
                    // Glassmorphic Floating Navigation Bar
                    GlassEffectContainer {
                        HStack(spacing: 12) {
                            navButton(icon: "house", filledIcon: "house.fill", label: "Басты бет", screen: .home)
                            navButton(icon: "clock", filledIcon: "clock.fill", label: "Намаз", screen: .prayerTimes)
                            navButton(icon: "book.closed", filledIcon: "book.closed.fill", label: "Кітапхана", screen: .library)
                            navButton(icon: "circle.circle", filledIcon: "circle.circle.fill", label: "Тасбих", screen: .tasbih)
                            navButton(icon: "sparkles", filledIcon: "sparkles", label: "Көмекші", screen: .assistant)
                            navButton(icon: "gearshape", filledIcon: "gearshape.fill", label: "Баптаулар", screen: .profile)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
        .frame(minWidth: 850, minHeight: 650)
    }
    
    @ViewBuilder
    private func navButton(icon: String, filledIcon: String, label: String, screen: Screen) -> some View {
        let isActive = selectedScreen == screen
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        Button(action: {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.78, blendDuration: 0)) {
                selectedScreen = screen
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: isActive ? filledIcon : icon)
                    .font(.system(size: 16, weight: isActive ? .semibold : .regular))
                Text(label)
                    .font(.system(size: 9, weight: isActive ? .bold : .medium))
            }
            .foregroundColor(isActive ? .white : .secondary)
            .frame(width: 90, height: 50)
            .contentShape(Rectangle())
            .background(
                ZStack {
                    if isActive {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        accentColor.opacity(0.9),
                                        accentColor.opacity(0.7)
                                      ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.4),
                                                Color.white.opacity(0.1),
                                                Color.clear,
                                                Color.white.opacity(0.15)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                            .shadow(color: accentColor.opacity(0.35), radius: 8, x: 0, y: 4)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .matchedGeometryEffect(id: "activeTabBackground", in: animationNamespace)
                    }
                }
            )
        }
        .buttonStyle(.plain)
        .focusable(false)
    }
}
