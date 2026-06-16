import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../models/user_profile.dart';
import '../providers/app_provider.dart';
import '../services/prayer_times_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  String _name = '';
  int? _age;
  Gender? _gender;
  String? _cityName;
  double? _latitude;
  double? _longitude;
  final List<String> _goals = [];

  final List<String> _goalOptions = [
    'Алламен байланысымды арттыру',
    'Қайғыда/қиындықта дұға табу',
    'Намазды тұрақты оқуға көмек',
    'Ұйқы алдында тыныштық табу',
    'Жан тыныштығы',
    'Жақындарым үшін дұға',
  ];

  void _nextStep() {
    if (_currentStep < 6) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finish() {
    final profile = UserProfile(
      name: _name,
      age: _age,
      gender: _gender,
      goals: _goals.isNotEmpty ? _goals : null,
    );
    final app = context.read<AppProvider>();
    app.completeOnboarding(profile);
    if (_cityName != null) {
      app.updatePrayerCity(_cityName!, _latitude ?? 51.133333, _longitude ?? 71.433333);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            if (_currentStep > 0)
              Padding(
                padding: const EdgeInsets.all(20),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / 6,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 4,
                ),
              ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeStep(),
                  _buildNameStep(),
                  _buildAgeStep(),
                  _buildGenderStep(),
                  _buildGoalsStep(),
                  _buildCityStep(),
                  _buildFinalStep(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('NurSaat', style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -2)),
            const SizedBox(height: 16),
            Text(
              'Сізге арнап жасалған дұға серігі.',
              style: GoogleFonts.inter(fontSize: 17, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            NeumorphismButton(
              onTap: _nextStep,
              color: AppColors.accent,
              child: Text('Бастайық', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Атыңыз кім?', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Сәлемдесуді жекелендіру үшін.', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            TextField(
              onChanged: (v) => setState(() => _name = v),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 20),
              decoration: const InputDecoration(hintText: 'Есіміңізді жазыңыз'),
              autofocus: true,
            ),
            const Spacer(),
            NeumorphismButton(
              onTap: _name.trim().isEmpty ? null : _nextStep,
              color: _name.trim().isEmpty ? Colors.grey : AppColors.accent,
              child: Text('Келесі', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Жасыңыз қаншада?', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Мазмұнды жасыңызға сәйкестендіруге.', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            TextField(
              onChanged: (v) => setState(() => _age = int.tryParse(v)),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 20),
              decoration: const InputDecoration(hintText: 'Мысалы: 25'),
              autofocus: true,
            ),
            const Spacer(),
            NeumorphismButton(
              onTap: (_age == null || _age! <= 0) ? null : _nextStep,
              color: (_age == null || _age! <= 0) ? Colors.grey : AppColors.accent,
              child: Text('Келесі', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Жынысыңызды таңдаңыз', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700)),
            const SizedBox(height: 32),
            _buildGenderButton('Ер', Gender.male),
            const SizedBox(height: 12),
            _buildGenderButton('Әйел', Gender.female),
            const SizedBox(height: 12),
            _buildGenderButton('Көрсетпеймін', Gender.other),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderButton(String label, Gender value) {
    final isSelected = _gender == value;
    return NeumorphismButton(
      onTap: () { setState(() => _gender = value); _nextStep(); },
      color: isSelected ? AppColors.accent : null,
      child: Text(label, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : null)),
    );
  }

  Widget _buildGoalsStep() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Мақсатыңыз қандай?', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Бірнешеуін таңдауға болады.', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _goalOptions.map((goal) {
                final sel = _goals.contains(goal);
                return FilterChip(
                  label: Text(goal, style: GoogleFonts.inter(color: sel ? Colors.white : null)),
                  selected: sel,
                  onSelected: (s) { setState(() { if (s) _goals.add(goal); else _goals.remove(goal); }); },
                  selectedColor: AppColors.accent,
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            NeumorphismButton(
              onTap: _goals.isEmpty ? null : _nextStep,
              color: _goals.isEmpty ? Colors.grey : AppColors.accent,
              child: Text('Келесі', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  bool _detectingLocation = false;

  Future<void> _detectLocation() async {
    setState(() => _detectingLocation = true);
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Геолокация қызметі өшірулі тұр. Параметрлерден қосыңыз.')),
          );
        }
        setState(() => _detectingLocation = false);
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Геолокацияға рұқсат берілмеді.')),
            );
          }
          setState(() => _detectingLocation = false);
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Параметрлерден геолокацияға рұқсатты қосыңыз.')),
          );
        }
        setState(() => _detectingLocation = false);
        return;
      } 

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );

      final nearestCity = await PrayerTimesService.findNearestCity(
        position.latitude,
        position.longitude,
      );

      if (nearestCity != null) {
        setState(() {
          _cityName = nearestCity.title;
          _latitude = double.tryParse(nearestCity.lat);
          _longitude = double.tryParse(nearestCity.lng);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Қала анықталды: ${nearestCity.title}')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Қаланы автоматты анықтау мүмкін болмады.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Қате орын алды: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _detectingLocation = false);
      }
    }
  }

  Widget _buildCityStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Қай қаладансыз?', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Намаз уақыттарын анықтау үшін.', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            if (_cityName != null)
              NeumorphismCard(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Text(_cityName!, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600)),
                ]),
              ),
            const SizedBox(height: 24),
            if (_detectingLocation)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.accent)),
              )
            else ...[
              NeumorphismButton(
                onTap: _detectLocation,
                color: AppColors.accent.withValues(alpha: 0.12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.my_location_rounded, color: AppColors.accent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Автоматты анықтау',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NeumorphismButton(
                onTap: () => _showCityPicker(),
                child: Text(
                  _cityName == null ? 'Тізімнен таңдау' : 'Тізімнен өзгерту',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
              ),
            ],
            const Spacer(),
            NeumorphismButton(
              onTap: _cityName == null ? null : _nextStep,
              color: _cityName == null ? Colors.grey : AppColors.accent,
              child: Text('Кеттік!', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OnboardingCityPicker(
        onSelected: (name, lat, lng) {
          setState(() { _cityName = name; _latitude = lat; _longitude = lng; });
          Navigator.pop(ctx);
        },
      ),
    );
  }

  Widget _buildFinalStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Бәрі дайын!', style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -2)),
            const SizedBox(height: 16),
            Text('Рухани сапарыңыз басталуға дайын.', style: GoogleFonts.inter(fontSize: 17, color: AppColors.textSecondary)),
            const Spacer(),
            NeumorphismButton(
              onTap: _finish,
              color: AppColors.accent,
              child: Text('Кеттік!', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingCityPicker extends StatefulWidget {
  final Function(String name, double lat, double lng) onSelected;
  const _OnboardingCityPicker({required this.onSelected});

  @override
  State<_OnboardingCityPicker> createState() => _OnboardingCityPickerState();
}

class _OnboardingCityPickerState extends State<_OnboardingCityPicker> {
  final TextEditingController _search = TextEditingController();
  List<City> _cities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cities = await PrayerTimesService.getCities();
    setState(() { _cities = cities; _loading = false; });
  }

  Future<void> _searchCity(String q) async {
    if (q.length < 2) { _load(); return; }
    final cities = await PrayerTimesService.getCities(search: q);
    setState(() => _cities = cities);
  }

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
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: TextField(
            controller: _search, onChanged: _searchCity,
            decoration: const InputDecoration(hintText: 'Іздеу...', prefixIcon: Icon(Icons.search_rounded, size: 20)),
          )),
          const SizedBox(height: 8),
          Expanded(child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  controller: sc, itemCount: _cities.length,
                  itemBuilder: (_, i) {
                    final c = _cities[i];
                    return ListTile(
                      leading: const Icon(Icons.location_city_rounded, color: AppColors.accent, size: 22),
                      title: Text(c.title, style: GoogleFonts.inter(fontSize: 15)),
                      subtitle: Text(c.region, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                      onTap: () => widget.onSelected(c.title, double.parse(c.lat), double.parse(c.lng)),
                    );
                  },
                )),
        ]),
      ),
    );
  }
}
