# NurSaat — Толық жоба контексті

## 1. Жоба туралы

**NurSaat** — Исламдық рухани дұға қосымшасы. Қазақ тілінде жұмыс істейді.

### Мақсаты:
- Күнделікті дұғалар (уақытқа байланысты)
- AI-мен дұға ұсыну (DeepSeek API)
- Зікір санау (тасбих)
- Намаз уақыттары (muftyat.kz API)
- Дұғалар жинағы (23 дұға, 16 санат)

### Технологиялар:
- **Flutter 3.44.1** — негізгі фреймворк
- **Dart 3.12.1** — тіл
- **Provider** — state management
- **SharedPreferences** — деректер сақтау
- **DeepSeek API** — AI чаты
- **muftyat.kz API** — намаз уақыттары

### Қазіргі құрылым:
```
nursaat_flutter/
├── lib/
│   ├── main.dart, app.dart
│   ├── config/ (theme.dart, env.dart)
│   ├── providers/ (app, chat, tasbih)
│   ├── screens/ (main, onboarding)
│   ├── pages/ (home, library, tasbih, assistant, profile)
│   ├── widgets/ (liquid_glass, dua_card)
│   ├── services/ (gemini, prayer_times)
│   ├── models/ (11 модель)
│   ├── data/ (duas, dhikr, notifications)
│   └── database/ (database_helper)
├── ios/ (Runner + NurSaatWidget)
├── android/
├── web/
└── pubspec.yaml
```

---

## 2. Әр файлдың мазмұны

### 2.1 Модельдер (`lib/models/`)

| Файл | Мазмұны |
|------|---------|
| `dua.dart` | Dua (id, category, title, arabic, transliterationKz, translationKz, tags, audioUrl, explanation) |
| `user_profile.dart` | UserProfile (name, age, gender, avatar, goals) + Gender enum |
| `chat_message.dart` | ChatMessage (id, role, content, timestamp) + ChatRole enum |
| `chat_session.dart` | ChatSession (id, title, messages, createdAt) |
| `dhikr.dart` | Dhikr (id, text, target, isCustom) |
| `user_stats.dart` | UserStats (streak, lastActiveDate, duaViewCounts) |
| `dua_display_settings.dart` | DuaDisplaySettings (showArabic, showTransliteration, showTranslation) |
| `notification_settings.dart` | NotificationSettings (enabled, morningTime, eveningTime) |
| `tutorial_status.dart` | TutorialStatus (home, library, assistant, profile) |

### 2.2 Сервистер (`lib/services/`)

| Файл | Мазмұны |
|------|---------|
| `gemini_service.dart` | DeepSeek API — AI чаты + дұға ұсыну. API key: `sk-29ed1a3722484032a4eb44edd26f5d74`. URL: `https://api.deepseek.com/chat/completions`. 14 қауіпсіздік ережесі бар. |
| `prayer_times_service.dart` | muftyat.kz API — намаз уақыттары + қала іздеу. URL: `https://api.muftyat.kz/`. 5695 қала бар. |

### 2.3 Деректер (`lib/data/`)

| Файл | Мазмұны |
|------|---------|
| `duas.dart` | 23 дұға (арабша + транскрипция + қазақша). 16 санат. |
| `dhikr.dart` | 4 әдепкі зікір (Субханаллаһ-33, Әлхамдулиллаһ-33, Аллаһу әкбар-33, Лә иләһә илләллаһ-100) |
| `notifications.dart` | 91 еске салу хабарламасы |

### 2.4 Беттер (`lib/pages/`)

| Файл | Мазмұны |
|------|---------|
| `home_page.dart` | Басты бет — келесі намаз + таймер, уақытқа сай дұға, маңызды дұғалар, сақталған дұғалар, 6 намаз уақыты |
| `library_page.dart` | Дұғалар — іздеу, 16 санат бойынша сүзу, 23 дұға |
| `tasbih_page.dart` | Тасбих — зікір санауышы, neumorphism дизайн, custom зікірлер |
| `assistant_page.dart` | AI — DeepSeek чаты, жазу + жаңа чат + тарих |
| `profile_page.dart` | Профиль — аватар, баптаулар (қала, тіл, түс), виджеттер, сақталған дұғалар |

### 2.5 Виджеттер (`lib/widgets/`)

| Файл | Мазмұны |
|------|---------|
| `liquid_glass.dart` | NeumorphismCard, NeumorphismButton, EditorialText, MinimalAppBar, GlassAppBar, GlassBottomBar |
| `dua_card.dart` | Дұға картасы — long-press → share/copy/save |

### 2.6 Провайдерлер (`lib/providers/`)

| Файл | Мазмұны |
|------|---------|
| `app_provider.dart` | Басты state — профиль, тема, сақталған дұғалар, баптаулар, статистика, қала |
| `chat_provider.dart` | Чат state — сессиялар, DeepSeek API, хабарламалар |
| `tasbih_provider.dart` | Тасбих state — зікір тізімі, санауыш, custom зікірлер |

### 2.7 Конфигурация (`lib/config/`)

| Файл | Мазмұны |
|------|---------|
| `theme.dart` | Neo-minimal тема — neumorphism кӛлеңкелері, 0.06 opacity шекаралар, Inter шрифті |
| `env.dart` | API кілттері (.env файлынан) |

### 2.8 Беттер (`lib/screens/`)

| Файл | Мазмұны |
|------|---------|
| `main_screen.dart` | NavigationBar (5 бет: Басты, Дұғалар, Тасбих, AI, Профиль) |
| `onboarding_screen.dart` | 7 қадам: қош келу, есім, жас, жыныс, мақсаттар, қала, аяқтау |

---

## 3. Навигация (5 бет)

| № | Бет | Иконка |
|---|-----|--------|
| 1 | Басты | home |
| 2 | Дұғалар | menu_book |
| 3 | Тасбих | adjust |
| 4 | AI | auto_awesome |
| 5 | Профиль | person |

---

## 4. API деректері

### DeepSeek API
```
URL: https://api.deepseek.com/chat/completions
Model: deepseek-chat (→ deepseek-v4-flash)
Key: sk-29ed1a3722484032a4eb44edd26f5d74
```

### muftyat.kz API
```
Қалалар: GET /cities/?search=...&region=...
Намаз уақыттары: GET /prayer-times/{year}/{lat}/{lng}
```

---

## 5. Дизайн стилі

**Neo-minimal / Editorial UI:**
- Фон: ақ/қара
- Шрифт: Inter (400, 500, 600, 700)
- Neumorphism кӛлеңкелері: blur: 20px, offset: 4px
- Шекара: 0.06 opacity
- Акцент түсі: #00A86B (тек батырмаларда)
- Навигация: таза, minimalist

---

## 6. iOS виджеттер (3 түрі)

| Виджет | Өлшем | Мазмұны |
|--------|-------|---------|
| DuaWidget | Small | Күнделікті дұға |
| PrayerWidget | Medium | Келесі намаз + таймер |
| TasbihWidget | Large | Зікір санау + прогресс |

---

## 7. Қателіктер мен шешімдер

| Қателік | Шешім |
|---------|-------|
| sqflite web-де жұмыс істемейді | SharedPreferences қолданылды |
| Xcode Beta + objective_c қатесі | Пакеттер алынды |
| CocoaPods қатесі | Тазалау циклі |
| Deployment target 11.0/13.0 | 15.0-ге ауыстырылды |

---

## 8. Файлдардың орналасуы

```
nursaat_flutter/
├── lib/
│   ├── main.dart, app.dart
│   ├── config/ (theme.dart, env.dart)
│   ├── providers/ (app, chat, tasbih)
│   ├── screens/ (main, onboarding)
│   ├── pages/ (home, library, tasbih, assistant, profile)
│   ├── widgets/ (liquid_glass, dua_card)
│   ├── services/ (gemini, prayer_times)
│   ├── models/ (11 модель)
│   ├── data/ (duas, dhikr, notifications)
│   └── database/ (database_helper)
├── ios/ (Runner + NurSaatWidget)
├── android/
├── web/
├── MACOS_WIDGET_GUIDE.md
├── RESTRUCTURE_PLAN.md
└── pubspec.yaml
```
