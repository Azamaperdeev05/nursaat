import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../providers/tasbih_provider.dart';

class TasbihPage extends StatelessWidget {
  const TasbihPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasbihProvider>();
    final currentCount = provider.currentCount;
    final targetCount = provider.targetCount;
    final progress = provider.progress;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          children: [
            _buildDhikrSelector(context, provider),
            const Spacer(),
            _buildCounter(context, provider, currentCount, targetCount, progress),
            const Spacer(),
            _buildActions(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildDhikrSelector(BuildContext context, TasbihProvider provider) {
    return NeumorphismCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: DropdownButton<String>(
        value: provider.currentDhikrId,
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        items: provider.dhikrList.map((dhikr) {
          return DropdownMenuItem(
            value: dhikr.id,
            child: Text(dhikr.text, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) provider.selectDhikr(value);
        },
      ),
    );
  }

  Widget _buildCounter(BuildContext context, TasbihProvider provider, int currentCount, int targetCount, double progress) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        provider.incrementCount();
      },
      child: Container(
        width: 260,
        height: 260,
        decoration: neumorphismInset(context, radius: 130),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 240,
              height: 240,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    '$currentCount',
                    key: ValueKey(currentCount),
                    style: GoogleFonts.inter(
                      fontSize: 72,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '/ $targetCount',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, TasbihProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        NeumorphismButton(
          onTap: provider.resetCount,
          padding: const EdgeInsets.all(16),
          child: const Icon(Icons.refresh_rounded, size: 24),
        ),
        const SizedBox(width: 24),
        NeumorphismButton(
          onTap: () => _showDhikrManager(context),
          padding: const EdgeInsets.all(16),
          child: const Icon(Icons.settings_rounded, size: 24),
        ),
      ],
    );
  }

  void _showDhikrManager(BuildContext context) {
    final provider = context.read<TasbihProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (ctx, scrollController) {
            return StatefulBuilder(
              builder: (ctx, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.black
                        : Colors.white,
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
                            Text('Зікірлерді басқару', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
                            IconButton(
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            ...provider.dhikrList.map((dhikr) => NeumorphismCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(dhikr.text, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                                        Text('Мақсат: ${dhikr.target}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  if (dhikr.isCustom)
                                    IconButton(
                                      onPressed: () {
                                        provider.deleteCustomDhikr(dhikr.id);
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                                    ),
                                ],
                              ),
                            )),
                            const SizedBox(height: 16),
                            _buildAddDhikrForm(context, provider, setState),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildAddDhikrForm(BuildContext context, TasbihProvider provider, StateSetter setState) {
    String text = '';
    int target = 100;

    return NeumorphismCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Жаңа зікір қосу', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => text = v,
            maxLength: 100,
            decoration: const InputDecoration(
              hintText: "Зікір мәтіні (макс. 100 таңба)",
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (v) => target = int.tryParse(v) ?? 100,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Саны'),
          ),
          const SizedBox(height: 12),
          NeumorphismButton(
            onTap: () {
              if (text.trim().isNotEmpty && target > 0) {
                provider.addCustomDhikr(text.trim(), target);
                Navigator.pop(context);
              }
            },
            color: AppColors.accent,
            child: Text(
              'Қосу',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
