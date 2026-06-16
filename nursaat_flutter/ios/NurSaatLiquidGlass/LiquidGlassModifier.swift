import SwiftUI
import LiquidGlass

@available(iOS 14.0, *)
public struct LiquidGlassModifier: ViewModifier {
    let cornerRadius: CGFloat
    let blurScale: CGFloat
    let tintColor: UIColor
    
    public func body(content: Content) -> some View {
        content
            .liquidGlassBackground(
                cornerRadius: cornerRadius,
                blurScale: blurScale,
                tintColor: tintColor
            )
    }
}

@available(iOS 14.0, *)
public extension View {
    func liquidGlassEffect(
        cornerRadius: CGFloat = 20,
        blurScale: CGFloat = 0.3,
        tintColor: UIColor = UIColor.white.withAlphaComponent(0.1)
    ) -> some View {
        modifier(LiquidGlassModifier(
            cornerRadius: cornerRadius,
            blurScale: blurScale,
            tintColor: tintColor
        ))
    }
}
