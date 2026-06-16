import Flutter
import UIKit

class LiquidGlassPlugin: NSObject, FlutterPlugin {
    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.nursaat/liquid_glass",
            binaryMessenger: registrar.messenger()
        )
        let instance = LiquidGlassPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPlatformVersion":
            result("iOS \(UIDevice.current.systemVersion)")
        case "isLiquidGlassAvailable":
            result(true)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
