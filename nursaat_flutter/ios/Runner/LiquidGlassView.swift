import MetalKit
import UIKit

class LiquidGlassView: UIView {
    private var metalDevice: MTLDevice?
    private var commandQueue: MTLCommandQueue?
    private var pipelineState: MTLRenderPipelineState?
    private var displayLink: CADisplayLink?
    private var cornerRadius: CGFloat = 20
    private var blurScale: CGFloat = 0.3
    private var tintColor: UIColor = UIColor.white.withAlphaComponent(0.1)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupMetal()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupMetal()
    }
    
    convenience init(cornerRadius: CGFloat = 20, blurScale: CGFloat = 0.3) {
        self.init(frame: .zero)
        self.cornerRadius = cornerRadius
        self.blurScale = blurScale
    }
    
    private func setupMetal() {
        metalDevice = MTLCreateSystemDefaultDevice()
        guard let device = metalDevice else { return }
        
        commandQueue = device.makeCommandQueue()
        
        let library = device.makeDefaultLibrary()
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = library?.makeFunction(name: "liquidGlassVertex")
        pipelineDescriptor.fragmentFunction = library?.makeFunction(name: "liquidGlassFragment")
        pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        
        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            print("Failed to create pipeline state: \(error)")
        }
        
        backgroundColor = .clear
        isOpaque = false
    }
    
    func updateBackground() {
        setNeedsDisplay()
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // Create glass effect
        let path = UIBezierPath(roundedRect: bounds, cornerRadius: cornerRadius)
        context.addPath(path.cgPath)
        context.clip()
        
        // Draw blurred background simulation
        let colors = [
            tintColor.cgColor,
            UIColor.clear.cgColor
        ] as CFArray
        
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
        
        context.drawLinearGradient(
            gradient,
            start: .zero,
            end: CGPoint(x: bounds.width, y: bounds.height),
            options: []
        )
        
        // Add glass border
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(1)
        context.addPath(path.cgPath)
        context.strokePath()
    }
}
