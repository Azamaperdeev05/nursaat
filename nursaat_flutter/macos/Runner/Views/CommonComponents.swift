import SwiftUI

extension Color {
    static let appAccent = Color(red: 10.0/255.0, green: 79.0/255.0, blue: 58.0/255.0)
    
    static func themeAccent(isDark: Bool) -> Color {
        return isDark ? Color(red: 16.0/255.0, green: 185.0/255.0, blue: 129.0/255.0) : appAccent
    }
}

extension Font {
    static func arabicFont(name: String, size: CGFloat) -> Font {
        switch name.lowercased() {
        case "handjet": return .custom("Handjet-Bold", size: size)
        case "amiri": return .custom("Amiri-Regular", size: size)
        case "scheherazade", "scheherazadenew": return .custom("ScheherazadeNew-Regular", size: size)
        case "cairo": return .custom("Cairo-Regular", size: size)
        case "tajawal": return .custom("Tajawal-Regular", size: size)
        case "reemkufi": return .custom("ReemKufi", size: size)
        case "lateef": return .custom("Lateef-Regular", size: size)
        case "elmessiri": return .custom("ElMessiri-Regular", size: size)
        case "almarai": return .custom("Almarai-Regular", size: size)
        case "kufam": return .custom("Kufam-Regular", size: size)
        default: return .system(size: size, weight: .medium, design: .serif)
        }
    }
}

struct PremiumCardModifier: ViewModifier {
    var isDark: Bool
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.015))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: isDark ? [
                                Color.white.opacity(0.12),
                                Color.white.opacity(0.04),
                                Color.clear,
                                Color.white.opacity(0.06)
                            ] : [
                                Color.black.opacity(0.08),
                                Color.black.opacity(0.03),
                                Color.clear,
                                Color.black.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(isDark ? 0.25 : 0.05), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func premiumCard(isDark: Bool) -> some View {
        self.modifier(PremiumCardModifier(isDark: isDark))
    }
}

struct GlassEffectModifier: ViewModifier {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func body(content: Content) -> some View {
        content
            .background(
                VisualEffectView(material: material, blendingMode: blendingMode)
            )
    }
}

extension View {
    func glassEffect(material: NSVisualEffectView.Material = .hudWindow, blendingMode: NSVisualEffectView.BlendingMode = .withinWindow) -> some View {
        self.modifier(GlassEffectModifier(material: material, blendingMode: blendingMode))
    }
}

struct GlassEffectContainer<Content: View>: View {
    @ObservedObject var state = AppState.shared
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(Color.primary.opacity(state.themeMode == "dark" ? 0.05 : 0.02))
                    .glassEffect(material: .hudWindow, blendingMode: .withinWindow)
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(state.themeMode == "dark" ? 0.35 : 0.12), radius: 12, x: 0, y: 6)
            )
            .overlay(
                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(state.themeMode == "dark" ? 0.25 : 0.4),
                                Color.white.opacity(state.themeMode == "dark" ? 0.08 : 0.15),
                                Color.clear,
                                Color.white.opacity(state.themeMode == "dark" ? 0.12 : 0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

struct ThemeSegmentedPicker: View {
    @Binding var selectedTheme: String
    @Namespace private var pickerAnimation
    
    let options = [
        ("light", "Ақ", "01"),
        ("dark", "Қара", "02")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.0) { key, label, num in
                let isActive = selectedTheme == key
                
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedTheme = key
                    }
                }) {
                    HStack(alignment: .top, spacing: 2) {
                        Text(label)
                            .font(.system(size: 13, weight: .semibold))
                        Text(num)
                            .font(.system(size: 8, weight: .regular))
                            .baselineOffset(4)
                    }
                    .foregroundColor(isActive ? .black : .white)
                    .frame(width: 90, height: 32)
                    .contentShape(Rectangle())
                    .background(
                        ZStack {
                            if isActive {
                                Capsule()
                                    .fill(Color.white)
                                    .matchedGeometryEffect(id: "activeThemeOption", in: pickerAnimation)
                                    .shadow(color: Color.black.opacity(0.15), radius: 3, x: 0, y: 1)
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().fill(Color(white: 0.12)))
    }
}

struct StatBox: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 20, weight: .bold))
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.primary.opacity(0.02))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary.opacity(0.04), lineWidth: 1)
        )
    }
}
