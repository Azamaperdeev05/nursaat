import Cocoa
import FlutterMacOS
import SwiftUI
import CoreText

func registerAppFont(named name: String) {
    let fontURL = Bundle.main.url(forResource: name, withExtension: "ttf") ?? Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
    guard let url = fontURL else {
        print("Warning: Font file \(name).ttf not found in bundle.")
        return
    }
    
    var error: Unmanaged<CFError>?
    if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
        print("Success: Registered font \(name)")
    } else {
        if let error = error?.takeRetainedValue() {
            let code = CFErrorGetCode(error)
            if code != 105 && code != 305 {
                print("Error: Failed to register font \(name): \(error.localizedDescription)")
            }
        }
    }
}

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    // Register all custom fonts
    registerAppFont(named: "Handjet-Regular")
    registerAppFont(named: "Handjet-Bold")
    registerAppFont(named: "Amiri-Regular")
    registerAppFont(named: "ScheherazadeNew-Regular")
    registerAppFont(named: "Cairo-Regular")
    registerAppFont(named: "Tajawal-Regular")
    registerAppFont(named: "ReemKufi-Regular")
    registerAppFont(named: "Lateef-Regular")
    registerAppFont(named: "ElMessiri-Regular")
    registerAppFont(named: "Almarai-Regular")
    registerAppFont(named: "Kufam-Regular")

    let nativeView = NativeMainView()
    let hostingController = NSHostingController(rootView: nativeView.environmentObject(AppState.shared))
    self.contentViewController = hostingController
    
    // Set solid window and content background color for strict minimalism
    let isDark = AppState.shared.themeMode == "dark"
    self.backgroundColor = isDark ? .black : .white
    self.isOpaque = true
    if let contentView = self.contentView {
        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = isDark ? NSColor.black.cgColor : NSColor.white.cgColor
    }
    
    // Silently register plugins to keep Xcode target building successfully,
    // though the Flutter engine won't be displayed on-screen.
    let flutterViewController = FlutterViewController()
    RegisterGeneratedPlugins(registry: flutterViewController)
    
    super.awakeFromNib()
  }
}
