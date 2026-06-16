import Cocoa
import FlutterMacOS
import WidgetKit

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(name: "com.nursaat/widget", binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { (call, result) in
      if call.method == "updateData",
         let args = call.arguments as? [String: Any] {
        if let sharedDefaults = UserDefaults(suiteName: "group.com.nursaat.nursaatFlutter") {
          sharedDefaults.set(args["cityName"] as? String, forKey: "cityName")
          sharedDefaults.set(args["fajr"] as? String, forKey: "fajr")
          sharedDefaults.set(args["sunrise"] as? String, forKey: "sunrise")
          sharedDefaults.set(args["dhuhr"] as? String, forKey: "dhuhr")
          sharedDefaults.set(args["asr"] as? String, forKey: "asr")
          sharedDefaults.set(args["maghrib"] as? String, forKey: "maghrib")
          sharedDefaults.set(args["isha"] as? String, forKey: "isha")
          sharedDefaults.synchronize()
          
          if #available(macOS 10.16, *) {
            WidgetCenter.shared.reloadAllTimelines()
          }
        }
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}
