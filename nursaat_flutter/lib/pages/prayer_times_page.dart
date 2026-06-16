import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../services/prayer_times_service.dart';

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  PrayerTime? _prayerTime;
  bool _isLoading = true;
  String _cityName = 'Нұр-Сұлтан';
  double _latitude = 51.133333;
  double _longitude = 71.433333;
  Timer? _timer;
  String _nextPrayerName = '';
  String _countdown = '';

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (_prayerTime == null) return;
    final now = DateTime.now();
    final prayers = [
      {'name': 'Таң', 'time': _prayerTime!.fajr},
      {'name': 'Күн', 'time': _prayerTime!.sunrise},
      {'name': 'Бесін', 'time': _prayerTime!.dhuhr},
      {'name': 'Екінті', 'time': _prayerTime!.asr},
      {'name': 'Ақшам', 'time': _prayerTime!.maghrib},
      {'name': 'Құптан', 'time': _prayerTime!.isha},
    ];

    for (final prayer in prayers) {
      final time = prayer['time'] as String;
      final parts = time.split(':');
      final prayerDateTime = DateTime(
        now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]),
      );

      if (prayerDateTime.isAfter(now)) {
        final diff = prayerDateTime.difference(now);
        final h = diff.inHours;
        final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
        final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
        setState(() {
          _nextPrayerName = prayer['name'] as String;
          _countdown = '${h.toString().padLeft(2, '0')}:$m:$s';
        });
        return;
      }
    }
    setState(() { _nextPrayerName = 'Таң'; _countdown = '00:00:00'; });
  }

  Future<void> _loadPrayerTimes() async {
    setState(() => _isLoading = true);
    try {
      final prayerTime = await PrayerTimesService.getTodayPrayerTimes(
        latitude: _latitude, longitude: _longitude,
      );
      setState(() { _prayerTime = prayerTime; _isLoading = false; });
      _updateCountdown();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const CitySearchSheet(),
    ).then((result) {
      if (result != null && result is City) {
        setState(() {
          _cityName = result.title;
          _latitude = double.parse(result.lat);
          _longitude = double.parse(result.lng);
        });
        _loadPrayerTimes();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          children: [
            _buildCitySelector(),
            const SizedBox(height: 24),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_prayerTime != null)
              Expanded(child: _buildPrayerTimesCard())
            else
              const Expanded(child: Center(child: Text('Деректер жүктелмеді'))),
          ],
        ),
      ),
    );
  }

  Widget _buildCitySelector() {
    return GestureDetector(
      onTap: _showCityPicker,
      child: NeumorphismCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.location_on_rounded, color: AppColors.accent, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _cityName,
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTimesCard() {
    final prayers = [
      {'name': 'Таң', 'time': _prayerTime!.fajr},
      {'name': 'Күн', 'time': _prayerTime!.sunrise},
      {'name': 'Бесін', 'time': _prayerTime!.dhuhr},
      {'name': 'Екінті', 'time': _prayerTime!.asr},
      {'name': 'Ақшам', 'time': _prayerTime!.maghrib},
      {'name': 'Құптан', 'time': _prayerTime!.isha},
    ];

    return Column(
      children: [
        Expanded(
          child: NeumorphismCard(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              itemCount: prayers.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.06),
                indent: 20,
                endIndent: 20,
              ),
              itemBuilder: (context, index) {
                final prayer = prayers[index];
                return _buildPrayerRow(
                  prayer['name'] as String,
                  prayer['time'] as String,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildNextPrayerFooter(),
      ],
    );
  }

  Widget _buildPrayerRow(String name, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              name,
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Icon(Icons.volume_up_rounded, color: Colors.grey.shade400, size: 18),
          const Spacer(),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(
            _nextPrayerName,
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _countdown,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// City Search Sheet
class CitySearchSheet extends StatefulWidget {
  const CitySearchSheet({super.key});

  @override
  State<CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<CitySearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<City> _cities = [];
  List<String> _regions = [];
  bool _isLoading = true;
  bool _isSearching = false;
  String? _selectedRegion;

  @override
  void initState() {
    super.initState();
    _loadRegions();
    _loadCities();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRegions() async {
    final regions = await PrayerTimesService.getRegions();
    setState(() => _regions = regions);
  }

  Future<void> _loadCities() async {
    setState(() => _isLoading = true);
    final cities = await PrayerTimesService.getCities(region: _selectedRegion);
    setState(() { _cities = cities; _isLoading = false; });
  }

  Future<void> _searchCities(String query) async {
    if (query.length < 2) { _loadCities(); return; }
    setState(() => _isSearching = true);
    final cities = await PrayerTimesService.getCities(search: query, region: _selectedRegion);
    setState(() { _cities = cities; _isSearching = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.black : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Қала немесе ауыл', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, size: 22),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  onChanged: _searchCities,
                  decoration: InputDecoration(
                    hintText: 'Іздеу...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_regions.isNotEmpty)
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _buildRegionChip('Барлығы', null),
                      ..._regions.map((r) => _buildRegionChip(r, r)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading || _isSearching
                    ? const Center(child: CircularProgressIndicator())
                    : _cities.isEmpty
                        ? const Center(child: Text('Қала табылмады'))
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: _cities.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.black.withValues(alpha: 0.06),
                              indent: 56,
                            ),
                            itemBuilder: (context, index) {
                              final city = _cities[index];
                              return ListTile(
                                leading: const Icon(Icons.location_city_rounded, color: AppColors.accent, size: 22),
                                title: Text(city.title, style: GoogleFonts.inter(fontSize: 15)),
                                subtitle: Text(city.region, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                                onTap: () => Navigator.pop(ctx, city),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRegionChip(String label, String? region) {
    final isSelected = _selectedRegion == region;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: GoogleFonts.inter(fontSize: 12)),
        selected: isSelected,
        onSelected: (_) {
          setState(() => _selectedRegion = region);
          _loadCities();
          _searchController.clear();
        },
        selectedColor: AppColors.accent,
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
