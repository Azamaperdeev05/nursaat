# NurSaat — Кәсіби құрылымдау жоспары

## Мақсат
Барлық қосымшаларды бір жобаға біріктіру және әр платформа үшін бөлек бӛліктер жасау.

---

## 1. Жаңа құрылым

```
nursaat/
├── README.md
├── docs/
│   ├── ARCHITECTURE.md
│   ├── API_REFERENCE.md
│   └── DEPLOYMENT.md
├── shared/                              ← Ортақ код
│   ├── lib/
│   │   ├── models/                      ← Мәліметтер үлгілері
│   │   │   ├── dua.dart
│   │   │   ├── user_profile.dart
│   │   │   ├── chat_message.dart
│   │   │   ├── chat_session.dart
│   │   │   ├── dhikr.dart
│   │   │   ├── user_stats.dart
│   │   │   ├── dua_display_settings.dart
│   │   │   ├── notification_settings.dart
│   │   │   └── tutorial_status.dart
│   │   ├── services/                    ← API сервистері
│   │   │   ├── gemini_service.dart      (DeepSeek)
│   │   │   └── prayer_times_service.dart (muftyat.kz)
│   │   ├── data/                        ← Статикалық деректер
│   │   │   ├── duas.dart
│   │   │   ├── dhikr.dart
│   │   │   └── notifications.dart
│   │   └── database/
│   │       └── database_helper.dart
│   └── pubspec.yaml
├── mobile/                              ← Flutter мобайл қосымшасы
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── config/
│   │   │   ├── theme.dart
│   │   │   └── env.dart
│   │   ├── providers/
│   │   │   ├── app_provider.dart
│   │   │   ├── chat_provider.dart
│   │   │   └── tasbih_provider.dart
│   │   ├── screens/
│   │   │   ├── main_screen.dart
│   │   │   └── onboarding_screen.dart
│   │   ├── pages/
│   │   │   ├── home_page.dart
│   │   │   ├── library_page.dart
│   │   │   ├── tasbih_page.dart
│   │   │   ├── assistant_page.dart
│   │   │   └── profile_page.dart
│   │   ├── widgets/
│   │   │   ├── liquid_glass.dart
│   │   │   └── dua_card.dart
│   │   └── services/
│   │       └── local_notification_service.dart
│   ├── ios/
│   │   ├── Runner/
│   │   │   ├── AppDelegate.swift
│   │   │   ├── LiquidGlassNative.swift
│   │   │   └── NurSaatWidget/
│   │   │       ├── NurSaatWidget.swift
│   │   │       └── Info.plist
│   │   └── Runner.xcodeproj/
│   ├── android/
│   │   └── app/src/main/
│   │       └── AndroidManifest.xml
│   └── pubspec.yaml
├── web/                                 ← Веб нұсқасы
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── index.html
│   │   ├── manifest.json
│   │   ├── service-worker.js
│   │   ├── config/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── pages/
│   │   ├── widgets/
│   │   └── services/
│   └── pubspec.yaml
└── macos/                               ← macOS виджеттер
    └── NurSaatWidget/
        ├── NurSaatWidget.swift
        └── Info.plist
```

---

## 2. Платформалық ерекшеліктер

### 2.1 Ортақ бӛлім (`shared/`)
- Мәліметтер үлгілері
- API сервистері
- Статикалық деректер
- дерекқор көмекшісі

### 2.2 Мобайл (`mobile/`)
- **iOS**: Platform Channel, WidgetKit, натив Swift
- **Android**: AppWidget, натив Kotlin
- **Provider + SharedPreferences**

### 2.3 Веб (`web/`)
- **JavaScript API** (API кілттері қажет емес)
- **localStorage** деректер сақтау
- **Service Worker** (PWA)

### 2.4 macOS (`macos/`)
- **WidgetKit** виджеттер
- **SwiftUI** интерфейсі

---

## 3. Қадамдар

### Кезең 1: Ортақ бӛлімді бӛлу (~30 мин)
1. `shared/` папкасын жасау
2. Мәліметтер үлгілерін кӛшіру
3. API сервистерін кӛшіру
4. Статикалық деректерді кӛшіру
5. дерекқор көмекшісін кӛшіру

### Кезең 2: Мобайл құрылымын жаңарту (~20 мин)
1. `mobile/` папкасын жасау
2. Provider'ларды жаңарту
3. Беттерді жаңарту
4. iOS/Android конфигурацияларын жаңарту

### Кезең 3: Веб құрылымын жасау (~20 мин)
1. `web/` папкасын жасау
2. Веб-үшін арнайы конфигурация
3. PWA параметрлері

### Кезең 4: macOS виджеттер (~15 мин)
1. `macos/` папкасын жасау
2. WidgetKit файлдарын кӛшіру

### Кезең 5: Тестілеу (~15 мин)
1. Әр платформаны тестілеу
2. Қателіктерді түзету

---

## 4. Әр құрылымның ерекшеліктері

| Платформа | Пакеттер | Деректер сақтау | API |
|-----------|----------|-----------------|-----|
| **Mobile** | Provider, SharedPreferences, google_generative_ai | SharedPreferences | DeepSeek + muftyat.kz |
| **Web** | Provider, http | localStorage | DeepSeek + muftyat.kz |
| **macOS** | WidgetKit | UserDefaults | Мәліметтер кӛшіріледі |

---

## 5. Файлдар тізімі

| Файл | Орны | Сипаттама |
|------|------|-----------|
| `shared/models/*.dart` | shared/lib/models/ | Ортақ мәліметтер |
| `shared/services/*.dart` | shared/lib/services/ | API сервистері |
| `shared/data/*.dart` | shared/lib/data/ | Статикалық деректер |
| `mobile/lib/providers/*.dart` | mobile/lib/providers/ | State management |
| `mobile/lib/pages/*.dart` | mobile/lib/pages/ | Беттер |
| `mobile/lib/widgets/*.dart` | mobile/lib/widgets/ | Виджеттер |
| `web/lib/**/*.dart` | web/lib/ | Веб нұсқасы |
| `macos/NurSaatWidget/*.swift` | macos/NurSaatWidget/ | macOS виджеттер |
