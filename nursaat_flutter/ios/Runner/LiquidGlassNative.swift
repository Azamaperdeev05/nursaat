import SwiftUI
import UIKit

struct LiquidGlassView: UIViewRepresentable {
    var cornerRadius: CGFloat = 20
    var blurStyle: UIBlurEffect.Style = .systemMaterial
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        let blurEffect = UIBlurEffect(style: blurStyle)
        let visualEffectView = UIVisualEffectView(effect: blurEffect)
        visualEffectView.clipsToBounds = true
        visualEffectView.layer.cornerRadius = cornerRadius
        
        // Add subtle border
        let borderLayer = CALayer()
        borderLayer.cornerRadius = cornerRadius
        borderLayer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        borderLayer.borderWidth = 0.5
        visualEffectView.layer.addSublayer(borderLayer)
        
        return visualEffectView
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.layer.cornerRadius = cornerRadius
    }
}

struct LiquidGlassButtonView: UIViewRepresentable {
    var cornerRadius: CGFloat = 14
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        let visualEffectView = UIVisualEffectView(effect: blurEffect)
        visualEffectView.clipsToBounds = true
        visualEffectView.layer.cornerRadius = cornerRadius
        return visualEffectView
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.layer.cornerRadius = cornerRadius
    }
}

struct LiquidGlassBottomBarView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        let blurEffect = UIBlurEffect(style: .systemChromeMaterial)
        let visualEffectView = UIVisualEffectView(effect: blurEffect)
        return visualEffectView
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

struct LiquidGlassAppBarView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        let blurEffect = UIBlurEffect(style: .systemChromeMaterial)
        let visualEffectView = UIVisualEffectView(effect: blurEffect)
        return visualEffectView
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - SwiftUI Modifier
@available(iOS 15.0, *)
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    
    func body(content: Content) -> some View {
        content
            .background(
                LiquidGlassView(cornerRadius: cornerRadius)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

@available(iOS 15.0, *)
extension View {
    func liquidGlass(cornerRadius: CGFloat = 20) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius))
    }
}
