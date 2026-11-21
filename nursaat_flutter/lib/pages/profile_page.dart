import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../providers/app_provider.dart';
import '../providers/tasbih_provider.dart';
import '../models/user_profile.dart';
import '../models/user_stats.dart';
import '../services/prayer_times_service.dart';
import '../services/widget_service.dart';
import '../widgets/dua_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  String? _expandedDuaId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: context.read<AppProvider>().userProfile?.name ?? '');
  }

  @override
  void dispose() { _nameController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final tasbih = context.watch<TasbihProvider>();
    final stats = app.userStats;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          _buildAvatar(app),
          const SizedBox(height: 20),
          _buildName(app.userProfile),
          const SizedBox(height: 32),
          _buildStats(tasbih, app.savedDuas.length, stats),
          const SizedBox(height: 32),
          _buildSettings(app),
          const SizedBox(height: 32),
          _buildWidgets(),
          const SizedBox(height: 32),
          _buildSavedDuas(app),
        ],
      ),
    );
  }

  // Avatar
  Widget _buildAvatar(AppProvider app) {
    return Center(
      child: GestureDetector(
        onTap: () => _pickAvatar(app),
        child: Stack(children: [
          NeumorphismCard(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: app.userProfile?.avatar != null ? NetworkImage(app.userProfile!.avatar!) : null,
              child: app.userProfile?.avatar == null ? const Icon(Icons.person_rounded, size: 48, color: AppColors.accent) : null,
            ),
          ),
          Positioned(
            right: 4, bottom: 4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
            ),
          ),
        ]),
      ),
    );
  }

  void _pickAvatar(AppProvider app) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Аватар өзгерту', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      content: Text('Сурет 5 МБ-тан аспауы керек.\nЕгер асса, сақталмайды.', style: GoogleFonts.inter()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Бас тарту', style: GoogleFonts.inter(color: AppColors.textSecondary))),
        FilledButton(onPressed: () { Navigator.pop(ctx); _showImageSource(app); }, style: FilledButton.styleFrom(backgroundColor: AppColors.accent), child: Text('Таңдау', style: GoogleFonts.inter(color: Colors.white))),
      ],
    ));
  }

  void _showImageSource(AppProvider app) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Сурет кӛзі', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.camera_alt_rounded), title: Text('Камера', style: GoogleFonts.inter()), onTap: () { Navigator.pop(ctx); _pickImage('camera', app); }),
        ListTile(leading: const Icon(Icons.photo_library_rounded), title: Text('Галерея', style: GoogleFonts.inter()), onTap: () { Navigator.pop(ctx); _pickImage('gallery', app); }),
      ]),
    ));
  }

  void _pickImage(String source, AppProvider app) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$source қолжетімсіз', style: GoogleFonts.inter()), backgroundColor: AppColors.accent));
  }

  // Name
  Widget _buildName(UserProfile? profile) {
    if (_isEditing) {
      return TextField(
        controller: _nameController, textAlign: TextAlign.center,
        style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(border: UnderlineInputBorder(), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.accent, width: 2))),
        autofocus: true,
        onSubmitted: (v) { if (v.trim().isNotEmpty && v.length <= 50) context.read<AppProvider>().updateUserProfile(UserProfile(name: v.trim(), age: profile?.age, gender: profile?.gender, avatar: profile?.avatar, goals: profile?.goals)); setState(() => _isEditing = false); },
        onTapOutside: (_) => setState(() => _isEditing = false),
      );
    }
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(profile?.name ?? 'Пайдаланушы', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
      IconButton(onPressed: () => setState(() => _isEditing = true), icon: Icon(Icons.edit_rounded, size: 20, color: Colors.grey.shade500)),
    ]);
  }

  // Stats
  Widget _buildStats(TasbihProvider tasbih, int savedCount, UserStats stats) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Статистика', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statCard(Icons.local_fire_department_rounded, 'Серия', '${stats.streak}', Colors.orange)),
        const SizedBox(width: 12),
        Expanded(child: _statCard(Icons.tag_rounded, 'Зікір', '${tasbih.totalDhikrCount}', Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _statCard(Icons.favorite_rounded, 'Сақталған', '$savedCount', Colors.red)),
      ]),
    ]);
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return NeumorphismCard(padding: const EdgeInsets.all(14), child: Column(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
      const SizedBox(height: 10),
      Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
      Text(label, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
    ]));
  }

  // Settings
  Widget _buildSettings(AppProvider app) {
    final themeStr = app.themeMode == ThemeMode.dark
        ? 'Күңгірт'
        : (app.themeMode == ThemeMode.light ? 'Ақ' : 'Жүйелік');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Баптаулар', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      NeumorphismCard(child: Column(children: [
        _settingRow(
          Icons.location_on_rounded,
          'Қала',
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(app.cityName, style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey.shade400)
          ]),
          () => WidgetService.openNativeSettings(),
        ),
        const Divider(height: 1),
        _settingRow(
          Icons.dark_mode_rounded,
          'Интерфейс түсі',
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(themeStr, style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey.shade400)
          ]),
          () => WidgetService.openNativeSettings(),
        ),
        const Divider(height: 1),
        _settingRow(
          Icons.tune_rounded,
          'Виджет және жүйелік баптаулар (macOS)',
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Ашу', style: GoogleFonts.inter(color: AppColors.accent, fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.accent),
            ],
          ),
          () => WidgetService.openNativeSettings(),
        ),
      ])),
    ]);
  }

  Widget _settingRow(IconData icon, String label, Widget trailing, [VoidCallback? onTap]) {
    return InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Row(children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: GoogleFonts.inter())),
        trailing,
      ])),
    );
  }

  void _showCityPicker(AppProvider app) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CityPickerSheet(
        onSelected: (name, lat, lng) {
          app.updatePrayerCity(name, lat, lng);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  // Widgets section
  Widget _buildWidgets() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Виджеттер', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      NeumorphismCard(child: Column(children: [
        _widgetOption(Icons.book_rounded, 'Дұға виджеті', 'Күнделікті дұға', 'Дұға'),
        const Divider(height: 1),
        _widgetOption(Icons.mosque_rounded, 'Намаз уақыты', 'Келесі намаз + таймер', 'Намаз'),
        const Divider(height: 1),
        _widgetOption(Icons.adjust_rounded, 'Тасбих', 'Зікір санауышы', 'Тасбих'),
      ])),
    ]);
  }

  Widget _widgetOption(IconData icon, String title, String desc, String type) {
    return InkWell(
      onTap: () => _showWidgetInfo(type),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: AppColors.accent, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
          Text(desc, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
        ])),
        Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey.shade400),
      ])),
    );
  }

  void _showWidgetInfo(String type) {
    final icons = {'Дұға': Icons.book_rounded, 'Намаз': Icons.mosque_rounded, 'Тасбих': Icons.adjust_rounded};
    final sizes = {'Дұға': 'Small', 'Намаз': 'Medium', 'Тасбих': 'Large'};
    final colors = {'Дұға': AppColors.accent, 'Намаз': Colors.blue, 'Тасбих': Colors.orange};

    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('$type виджеті', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: (colors[type] ?? AppColors.accent).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: (colors[type] ?? AppColors.accent).withValues(alpha: 0.3))),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: (colors[type] ?? AppColors.accent).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)), child: Icon(icons[type] ?? Icons.widgets_rounded, color: colors[type] ?? AppColors.accent, size: 28)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(type, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              Text(sizes[type] ?? '', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Қосу үшін:', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        _step(1, 'Үй бетінде ұзақ басыңыз'),
        _step(2, 'Жоғарыдағы "+" батырмасын басыңыз'),
        _step(3, '"NurSaatWidget" таңдаңыз'),
        _step(4, '"$type" өлшемін таңдаңыз'),
        const SizedBox(height: 12),
        Text('iOS 16+ нұсқаларында жұмыс істейді.', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Түсіндім', style: GoogleFonts.inter(color: AppColors.accent)))],
    ));
  }

  Widget _step(int n, String text) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 24, height: 24, decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)), child: Center(child: Text('$n', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)))),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 14))),
    ]));
  }

  // Saved Duas
  Widget _buildSavedDuas(AppProvider app) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Сақталған дұғалар', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      if (app.savedDuas.isEmpty)
        NeumorphismCard(child: Column(children: [
          Icon(Icons.favorite_border_rounded, size: 32, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text('Сақталған дұғалар жоқ', style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text('Жүрекше белгісін басып, дұғаңызды сақтаңыз.', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500), textAlign: TextAlign.center),
        ]))
      else
        ...app.savedDuas.map((dua) {
          final expanded = _expandedDuaId == dua.id;
          return NeumorphismCard(margin: const EdgeInsets.only(bottom: 12), child: Column(children: [
            GestureDetector(
              onTap: () { setState(() => _expandedDuaId = expanded ? null : dua.id); if (!expanded) app.logDuaView(dua.id); },
              child: Row(children: [
                Expanded(child: Text(dua.title ?? 'Дұға', style: GoogleFonts.inter(fontWeight: FontWeight.w500))),
                AnimatedRotation(turns: expanded ? 0.5 : 0, duration: const Duration(milliseconds: 300), child: const Icon(Icons.keyboard_arrow_down_rounded)),
              ]),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(padding: const EdgeInsets.only(top: 12), child: DuaCard(dua: dua)),
              crossFadeState: expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ]));
        }),
    ]);
  }
}

// City Picker
class _CityPickerSheet extends StatefulWidget {
  final Function(String, double, double) onSelected;
  const _CityPickerSheet({required this.onSelected});

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final TextEditingController _search = TextEditingController();
  List<City> _cities = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async { final c = await PrayerTimesService.getCities(); setState(() { _cities = c; _loading = false; }); }

  Future<void> _searchCity(String q) async { if (q.length < 2) { _load(); return; } final c = await PrayerTimesService.getCities(search: q); setState(() => _cities = c); }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7, minChildSize: 0.4, maxChildSize: 0.9, expand: false,
      builder: (ctx, sc) => Container(
        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(children: [
          Container(margin: const EdgeInsets.only(top: 8), width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Қаланы таңдаңыз', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
            IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
          ])),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: TextField(controller: _search, onChanged: _searchCity, decoration: const InputDecoration(hintText: 'Іздеу...', prefixIcon: Icon(Icons.search_rounded, size: 20)))),
          const SizedBox(height: 8),
          Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(controller: sc, itemCount: _cities.length, itemBuilder: (_, i) {
            final c = _cities[i];
            return ListTile(leading: const Icon(Icons.location_city_rounded, color: AppColors.accent, size: 22), title: Text(c.title, style: GoogleFonts.inter(fontSize: 15)), subtitle: Text(c.region, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)), onTap: () => widget.onSelected(c.title, double.parse(c.lat), double.parse(c.lng)));
          })),
        ]),
      ),
    );
  }
}
