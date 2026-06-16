import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/dua_card.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _searchTerm = '';
  String _selectedCategory = 'all';

  final Map<String, String> _categoryTranslations = {
    'all': 'Барлығы',
    'morning': 'Таңғы',
    'evening': 'Кешкі',
    'midday': 'Түскі',
    'late-night': 'Түнгі',
    'family': 'Отбасы',
    'emotion': 'Сезім',
    'daily': 'Күнделікті',
    'protection': 'Қорғаныс',
    'travel': 'Сапар',
    'health': 'Денсаулық',
    'knowledge': 'Білім',
    'food': 'Тамақ',
    'decision': 'Шешім',
    'sleep': 'Ұйқы',
    'weather': 'Ауа-райы',
    'forgiveness': 'Кешірім',
  };

  @override
  Widget build(BuildContext context) {
    final allDuas = context.watch<AppProvider>().allDuas;

    final categories = ['all', ...allDuas.map((d) => d.category).toSet()];
    final filteredDuas = allDuas.where((dua) {
      final matchesCategory = _selectedCategory == 'all' || dua.category == _selectedCategory;
      final matchesSearch = _searchTerm.isEmpty ||
          (dua.title?.toLowerCase().contains(_searchTerm.toLowerCase()) ?? false) ||
          dua.translationKz.toLowerCase().contains(_searchTerm.toLowerCase()) ||
          dua.tags.any((t) => t.toLowerCase().contains(_searchTerm.toLowerCase()));
      return matchesCategory && matchesSearch;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchTerm = v),
              decoration: const InputDecoration(
                hintText: 'Іздеу...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = _selectedCategory == cat;
                return FilterChip(
                  label: Text(_categoryTranslations[cat] ?? cat, style: GoogleFonts.inter(fontSize: 13)),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: AppColors.accent,
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredDuas.isEmpty
                ? const Center(child: Text('Дұға табылмады'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: filteredDuas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return DuaCard(dua: filteredDuas[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
