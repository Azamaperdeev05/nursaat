import WidgetKit
import SwiftUI

@main
struct NurSaatWidgetBundle: WidgetBundle {
    var body: some Widget {
        if #available(iOS 17.0, *) {
            DuaWidget(kind: "DuaWidget")
            PrayerWidget(kind: "PrayerWidget")
            TasbihWidget(kind: "TasbihWidget")
        } else {
            DuaWidget(kind: "DuaWidget")
            PrayerWidget(kind: "PrayerWidget")
            TasbihWidget(kind: "TasbihWidget")
        }
    }
}
