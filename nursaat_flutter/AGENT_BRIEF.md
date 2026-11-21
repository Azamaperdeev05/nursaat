# NurSaat — Басқа агентке арналған толық нұсқаулық

## Жоба туралы қысқаша

**NurSaat** — Қазақ тіліндегі исламдық дұға қосымшасы. Flutter арқылы iOS/Android/Web/platformаларда жұмыс істейді.

**Жоба орны:** `/Users/azamat/nursaat/nursaat_flutter/`

---

## ҚАЗІРГІ ҚҰРЫЛЫМ (барлығы бір папкада)

```
nursaat_flutter/
├── lib/                        ← Барлық Flutter коды
│   ├── main.dart               ← Кіру нүктесі
│   ├── app.dart                ← MaterialApp + Provider
│   ├── config/
│   │   ├── theme.dart          ← Neo-minimal тема
│   │   └── env.dart            ← API кілттері
│   ├── providers/
│   │   ├── app_provider.dart   ← Басты state
│   │   ├── chat_provider.dart  ← AI чат
│   │   └── tasbih_provider.dart← Тасбих
│   ├── screens/
│   │   ├── main_screen.dart    ← 5 беттік навигация
│   │   └── onboarding_screen.dart ← 7 қадамдық тіркеу
│   ├── pages/
│   │   ├── home_page.dart      ← Басты бет
│   │   ├── library_page.dart   ← Дұғалар
│   │   ├── tasbih_page.dart    ← Тасбих
│   │   ├── assistant_page.dart ← AI чаты
│   │   └── profile_page.dart   ← Профиль
│   ├── widgets/
│   │   ├── liquid_glass.dart   ← Neumorphism компоненттері
│   │   └── dua_card.dart       ← Дұға картасы
│   ├── services/
│   │   ├── gemini_service.dart ← DeepSeek API
│   │   └── prayer_times_service.dart ← muftyat.kz API
│   ├── models/                 ← 11 мәлімет үлгісі
│   ├── data/                   ← Статикалық деректер
│   └── database/               ← SharedPreferences кӛмекшісі
├── ios/                        ← iOS жобасы
├── android/                    ← Android жобасы
├── web/                        ← Веб нұсқасы
├── MACOS_WIDGET_GUIDE.md       ← macOS виджет нұсқаулығы
├── RESTRUCTURE_PLAN.md         ← Құрылымдау жоспары
├── PROJECT_CONTEXT.md          ← Толық контекст
└── pubspec.yaml                ← Пакеттер
```

---

## ҚАЖЕТТІ ӨЗГЕРІСТЕР

### 1. Ортақ бӛлімді бӛлу (`shared/`)
- `shared/lib/models/` — барлық мәліметтер үлгілері
- `shared/lib/services/` — API сервистері
- `shared/lib/data/` — статикалық деректер

### 2. Мобайл құрылымын жаңарту (`mobile/`)
- `mobile/lib/providers/` — Provider провайдерлері
- `mobile/lib/pages/` — Беттер
- `mobile/lib/widgets/` — Виджеттер
- `mobile/lib/config/` — Тема + env

### 3. Веб құрылымын жасау (`web/`)
- `web/lib/` — Flutter Web коды
- `web/index.html` — HTML файлы
- `web/manifest.json` — PWA конфигурациясы

### 4. macOS виджеттер (`macos/`)
- `macos/NurSaatWidget/` — WidgetKit файлдары

---

## ӘР ФАЙЛДЫҢ МАЗМҰНЫ (қысқаша)

| Файл | Не істейді |
|------|-----------|
| `gemini_service.dart` | DeepSeek API → AI чат + дұға ұсыну |
| `prayer_times_service.dart` | muftyat.kz → намаз уақыттары + қала іздеу |
| `app_provider.dart` | Барлық state-ті сақтайды |
| `home_page.dart` | Намаз уақыттары + дұғалар |
| `library_page.dart` | 23 дұға, іздеу, сүзу |
| `tasbih_page.dart` | Зікір санауышы |
| `assistant_page.dart` | DeepSeek AI чаты |
| `profile_page.dart` | Баптаулар + виджеттер |
| `liquid_glass.dart` | Neumorphism компоненттері |
| `theme.dart` | Neo-minimal тема |

---

## API КІЛТТЕРІ

| API | Key/URL |
|-----|---------|
| DeepSeek | `sk-29ed1a3722484032a4eb44edd26f5d74` |
| muftyat.kz | `https://api.muftyat.kz/` (кілтсіз) |

---

## НАВИГАЦИЯ (5 бет)

1. 🏠 Басты — намаз уақыттары + дұғалар
2. 📖 Дұғалар — іздеу, сүзу
3. 📿 Тасбих — зікір санау
4. ✨ AI — DeepSeek чаты
5. 👤 Профиль — баптаулар + виджеттер

---

## ДИЗАЙН

- **Neo-minimal**: ақ/қара фон, neumorphism кӛлеңкелері
- **Шрифт**: Inter (Google Fonts)
- **Акцент**: #00A86B (тек батырмаларда)
- **Навигация**: таза, minimalist

---

## iOS ВИДЖЕТТЕР (3 түрі)

| Виджет | Өлшем | Мазмұны |
|--------|-------|---------|
| DuaWidget | Small | Дұға |
| PrayerWidget | Medium | Намаз уақыты |
| TasbihWidget | Large | Тасбих |

---

## МАҢЫЗДЫ ЕСКЕРТПЕЛЕР

1. **Тіл**: Барлық UI мәтіні қазақша болуы керек
2. **API**: DeepSeek + muftyat.kz (тегін)
3. **Тема**: Neo-minimal + neumorphism
4. **Навигация**: 5 бет (Басты, Дұғалар, Тасбих, AI, Профиль)
5. **Onboarding**: 7 қадам (қала таңдауымен)
6. **Профиль**: қала өзгерту + виджеттер + аватар
