import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/dua.dart';
import '../providers/app_provider.dart';
import '../widgets/dua_card.dart';
import '../widgets/liquid_glass.dart';
import '../services/prayer_times_service.dart';
import '../services/widget_service.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  PrayerTime? _prayerTime;
  Timer? _timer;
  String _countdown = '';

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadPrayerTimes() async {
    final app = context.read<AppProvider>();
    final pt = await PrayerTimesService.getTodayPrayerTimes(
      latitude: app.latitude, longitude: app.longitude,
    );
    setState(() => _prayerTime = pt);
    _updateCountdown();
    if (pt != null) {
      WidgetService.updateWidgetData(cityName: app.cityName, prayerTime: pt);
    }
  }

  void _updateCountdown() {
    if (_prayerTime == null) return;
    final now = DateTime.now();

    // Check if any prayer time matches the current time exactly (hour, minute, second == 0)
    final prayerItems = [
      ("Таң", _prayerTime!.fajr),
      ("Күн", _prayerTime!.sunrise),
      ("Бесін", _prayerTime!.dhuhr),
      ("Екінті", _prayerTime!.asr),
      ("Ақшам", _prayerTime!.maghrib),
      ("Құптан", _prayerTime!.isha),
    ];
    for (final item in prayerItems) {
      final p = item.$2.split(':');
      final h = int.parse(p[0]);
      final m = int.parse(p[1]);
      if (now.hour == h && now.minute == m && now.second == 0) {
        WidgetService.showNotchNotification(prayerName: item.$1, prayerTime: item.$2);
      }
    }

    final prayers = [
      _prayerTime!.fajr, _prayerTime!.sunrise, _prayerTime!.dhuhr,
      _prayerTime!.asr, _prayerTime!.maghrib, _prayerTime!.isha,
    ];
    for (final t in prayers) {
      final p = t.split(':');
      final dt = DateTime(now.year, now.month, now.day, int.parse(p[0]), int.parse(p[1]));
      if (dt.isAfter(now)) {
        final d = dt.difference(now);
        setState(() => _countdown = '${(d.inHours).toString().padLeft(2, '0')}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}');
        return;
      }
    }
    setState(() => _countdown = '00:00:00');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final allDuas = app.allDuas;
    final savedDuas = app.savedDuas;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          _buildGreeting(app.userProfile?.name),
          const SizedBox(height: 20),
          if (_prayerTime != null) _buildNextPrayerBanner(),
          const SizedBox(height: 24),
          if (allDuas.isNotEmpty) _buildTimeBasedDua(allDuas),
          const SizedBox(height: 24),
          if (allDuas.isNotEmpty) _buildImportantDuas(allDuas),
          const SizedBox(height: 24),
          _buildSavedDuas(savedDuas),
          const SizedBox(height: 24),
          if (_prayerTime != null) _buildAllPrayerTimes(),
        ],
      ),
    );
  }

  Widget _buildGreeting(String? name) {
    final h = DateTime.now().hour;
    final g = h < 12 ? 'Қайырлы таң' : h < 18 ? 'Қайырлы күн' : 'Қайырлы кеш';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$g, ${name ?? 'Қонақ'}!', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2)),
      const SizedBox(height: 4),
      Text('Алла Тағала тілектеріңізді қабыл етсін.', style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary)),
    ]);
  }

  Widget _buildNextPrayerBanner() {
    if (_prayerTime == null) return const SizedBox.shrink();
    final nextPrayer = PrayerTimesService.getNextPrayer(_prayerTime!);
    final parts = nextPrayer.split(' - ');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: neumorphism(context, radius: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Келесі намаз', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(parts.isNotEmpty ? parts[0] : '', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
            child: Text(_countdown, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ]),
      ]),
    );
  }

  Widget _buildTimeBasedDua(List<Dua> allDuas) {
    if (allDuas.isEmpty) return const SizedBox.shrink();
    final h = DateTime.now().hour;
    String t, d, c;
    if (h >= 2 && h < 5) { t = 'Тәһәжжуд'; d = 'Түннің ерекше уақыты'; c = 'late-night'; }
    else if (h >= 5 && h < 12) { t = 'Таңғы дұға'; d = 'Күніңізді Алланы еске алумен бастаңыз'; c = 'morning'; }
    else if (h >= 12 && h < 18) { t = 'Күндізгі дұға'; d = 'Істеріңізге сәттілік тілейміз'; c = 'midday'; }
    else if (h >= 18 && h < 22) { t = 'Кешкі дұға'; d = 'Күніңізді шүкіршілікпен аяқтаңыз'; c = 'evening'; }
    else { t = 'Ұйқы алдында'; d = 'Түніңіз тыныш болсын'; c = 'sleep'; }
    final dua = allDuas.firstWhere((d) => d.category == c, orElse: () => allDuas.first);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(d, style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      DuaCard(dua: dua),
    ]);
  }

  Widget _buildImportantDuas(List<Dua> allDuas) {
    final imp = [
      allDuas.firstWhere((d) => d.category == 'family', orElse: () => allDuas.first),
      allDuas.firstWhere((d) => d.id == 'forgiveness-1', orElse: () => allDuas.first),
      allDuas.firstWhere((d) => d.category == 'protection', orElse: () => allDuas.first),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Маңызды дұғалар', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      ...imp.map((dua) => Padding(padding: const EdgeInsets.only(bottom: 12), child: DuaCard(dua: dua))),
    ]);
  }

  Widget _buildSavedDuas(List savedDuas) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Таңдаулы дұғаларым', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      if (savedDuas.isEmpty)
        NeumorphismCard(child: Column(children: [
          Icon(Icons.favorite_border, size: 32, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text('Сақталған дұғалар жоқ', style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text('Жүрекше белгісін басып, дұғаңызды сақтаңыз.', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500), textAlign: TextAlign.center),
        ]))
      else
        ...savedDuas.take(3).map((dua) => Padding(padding: const EdgeInsets.only(bottom: 12), child: DuaCard(dua: dua))),
    ]);
  }

  Widget _buildAllPrayerTimes() {
    if (_prayerTime == null) return const SizedBox.shrink();
    final prayers = [
      {'name': 'Таң', 'time': _prayerTime!.fajr},
      {'name': 'Күн', 'time': _prayerTime!.sunrise},
      {'name': 'Бесін', 'time': _prayerTime!.dhuhr},
      {'name': 'Екінті', 'time': _prayerTime!.asr},
      {'name': 'Ақшам', 'time': _prayerTime!.maghrib},
      {'name': 'Құптан', 'time': _prayerTime!.isha},
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Бүгінгі намаз уақыттары', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      NeumorphismCard(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(
        children: prayers.map((p) => GestureDetector(
          onTap: () => WidgetService.showNotchNotification(
            prayerName: p['name'] as String,
            prayerTime: p['time'] as String,
          ),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(children: [
              SizedBox(width: 70, child: Text(p['name'] as String, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500))),
              Icon(Icons.volume_up_rounded, color: Colors.grey.shade400, size: 18),
              const Spacer(),
              Text(p['time'] as String, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700)),
            ]),
          ),
        )).toList(),
      )),
    ]);
  }
}
