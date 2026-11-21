import Cocoa
import SwiftUI

// MARK: - NSPanel subclass (inspired by DynamicNotchKit)

class NotchNotificationPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(contentRect: contentRect,
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: true)
        
        self.hasShadow = false
        self.backgroundColor = .clear
        self.level = .screenSaver
        self.collectionBehavior = [.canJoinAllSpaces, .stationary]
        self.ignoresMouseEvents = false
        self.isOpaque = false
    }
    
    override var canBecomeKey: Bool { true }
}

// MARK: - NSScreen extensions (from DynamicNotchKit)

extension NSScreen {
    var hasNotch: Bool {
        auxiliaryTopLeftArea?.width != nil && auxiliaryTopRightArea?.width != nil
    }

    var notchSize: NSSize? {
        guard
            let topLeftNotchPadding = auxiliaryTopLeftArea?.width,
            let topRightNotchPadding = auxiliaryTopRightArea?.width
        else {
            return nil
        }
        let notchHeight = safeAreaInsets.top
        let notchWidth = frame.width - topLeftNotchPadding - topRightNotchPadding
        return .init(width: notchWidth, height: notchHeight)
    }

    var menubarHeight: CGFloat {
        frame.maxY - visibleFrame.maxY
    }

    var notchFrameWithMenubarAsBackup: NSRect {
        if let size = notchSize {
            return .init(
                x: frame.midX - (size.width / 2),
                y: frame.maxY - size.height,
                width: size.width,
                height: size.height
            )
        } else {
            let arbitraryNotchWidth: CGFloat = 300
            let arbitraryNotchHeight: CGFloat = menubarHeight > 0 ? menubarHeight : 24

            return NSRect(
                x: frame.midX - (arbitraryNotchWidth / 2),
                y: frame.maxY - arbitraryNotchHeight,
                width: arbitraryNotchWidth,
                height: arbitraryNotchHeight
            )
        }
    }
}

// MARK: - Notch Shape (from DynamicNotchKit)

struct NotchShape: Shape {
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { .init(topCornerRadius, bottomCornerRadius) }
        set {
            topCornerRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))

        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topCornerRadius, y: rect.minY + topCornerRadius),
            control: CGPoint(x: rect.minX + topCornerRadius, y: rect.minY)
        )

        path.addLine(to: CGPoint(x: rect.minX + topCornerRadius, y: rect.maxY - bottomCornerRadius))

        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topCornerRadius + bottomCornerRadius, y: rect.maxY),
            control: CGPoint(x: rect.minX + topCornerRadius, y: rect.maxY)
        )

        path.addLine(to: CGPoint(x: rect.maxX - topCornerRadius - bottomCornerRadius, y: rect.maxY))

        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - topCornerRadius, y: rect.maxY - bottomCornerRadius),
            control: CGPoint(x: rect.maxX - topCornerRadius, y: rect.maxY)
        )

        path.addLine(to: CGPoint(x: rect.maxX - topCornerRadius, y: rect.minY + topCornerRadius))

        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - topCornerRadius, y: rect.minY)
        )

        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))

        return path
    }
}

// MARK: - NSVisualEffectView wrapper (fallback for older macOS)

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.isEmphasized = true
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Blur transition modifier (from DynamicNotchKit)

struct BlurModifier: ViewModifier {
    let intensity: CGFloat
    func body(content: Content) -> some View {
        content.blur(radius: intensity)
    }
}

extension AnyTransition {
    static func blur(intensity: CGFloat) -> AnyTransition {
        .modifier(
            active: BlurModifier(intensity: intensity),
            identity: BlurModifier(intensity: 0)
        )
    }
}

// MARK: - Notification Manager

class NotchNotificationManager {
    static let shared = NotchNotificationManager()
    
    private var activePanel: NotchNotificationPanel?
    
    func show(prayerName: String, prayerTime: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.dismissActivePanel()
            
            guard let screen = NSScreen.main else { return }
            let screenFrame = screen.frame
            
            let notchFrame = screen.notchFrameWithMenubarAsBackup
            let notchHeight = notchFrame.height
            let notchWidth = notchFrame.width
            
            let windowWidth: CGFloat = 340
            let windowHeight: CGFloat = notchHeight + 80
            
            let x = screenFrame.origin.x + (screenFrame.width - windowWidth) / 2
            let y = screenFrame.origin.y + screenFrame.height - windowHeight
            
            let contentRect = NSRect(x: x, y: y, width: windowWidth, height: windowHeight)
            let panel = NotchNotificationPanel(contentRect: contentRect)
            
            let view = NotchNotificationView(
                prayerName: prayerName,
                prayerTime: prayerTime,
                notchHeight: notchHeight,
                notchWidth: notchWidth
            ) { [weak self] in
                self?.dismissActivePanel()
            }
            
            let hostingView = NSHostingView(rootView: view)
            hostingView.frame = NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight)
            panel.contentView = hostingView
            
            // Fade-in like DynamicNotchKit
            panel.alphaValue = 0
            panel.makeKeyAndOrderFront(nil)
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                panel.animator().alphaValue = 1
            }
            
            self.activePanel = panel
            
            // Play system alert sound
            NSSound.beep()
        }
    }
    
    func dismissActivePanel() {
        guard let panel = activePanel else { return }
        
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.15
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            panel.orderOut(nil)
            self?.activePanel = nil
        })
    }
}

// MARK: - Glass Effect Card Background

struct GlassCardBackground: View {
    let cornerRadius: CGFloat
    
    var body: some View {
        if #available(macOS 26.0, *) {
            // Native Liquid Glass on macOS 26+
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.clear)
                .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            // Fallback for older macOS
            ZStack {
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                Color.black.opacity(0.15)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.35),
                                .white.opacity(0.12),
                                .white.opacity(0.02)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            )
        }
    }
}

// MARK: - Notification View

struct NotchNotificationView: View {
    let prayerName: String
    let prayerTime: String
    let notchHeight: CGFloat
    let notchWidth: CGFloat
    let onClose: () -> Void
    
    @State private var isVisible = false
    
    let goldColor = Color(red: 0.92, green: 0.76, blue: 0.38)
    
    var body: some View {
        VStack(spacing: 0) {
            // Gap below the notch
            Spacer()
                .frame(height: notchHeight + 8)
            
            // Floating card, completely separate from notch
            if isVisible {
                floatingCard()
                    .transition(
                        .move(edge: .top)
                        .combined(with: .opacity)
                    )
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                    isVisible = true
                }
            }
            
            // Auto dismiss after 10 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                if isVisible {
                    withAnimation(.smooth(duration: 0.35)) {
                        isVisible = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        onClose()
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func floatingCard() -> some View {
        HStack(spacing: 10) {
            // Prayer Icon
            ZStack {
                Circle()
                    .fill(goldColor.opacity(0.15))
                    .frame(width: 30, height: 30)
                
                Image(systemName: "bell.fill")
                    .foregroundColor(goldColor)
                    .font(.system(size: 12, weight: .bold))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(prayerName) намазы")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Уақыты кірді · \(prayerTime)")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))
            }
            
            Spacer()
            
            // Close Button
            Button(action: {
                withAnimation(.smooth(duration: 0.35)) {
                    isVisible = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    onClose()
                }
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(7)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            GlassCardBackground(cornerRadius: 16)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 12, x: 0, y: 6)
    }
}
