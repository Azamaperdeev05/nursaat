import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../widgets/liquid_glass.dart';
import '../models/dua.dart';
import '../providers/app_provider.dart';

class DuaCard extends StatefulWidget {
  final Dua dua;

  const DuaCard({super.key, required this.dua});

  @override
  State<DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<DuaCard> {
  bool _isActive = false;
  bool _isCopied = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final settings = appProvider.duaDisplaySettings;
    final isSaved = appProvider.isDuaSaved(widget.dua.id);

    return GestureDetector(
      onLongPressStart: (_) {
        if (widget.dua.id.isNotEmpty) {
          setState(() => _isActive = true);
        }
      },
      onLongPressEnd: (_) {},
      onLongPressCancel: () {
        setState(() => _isActive = false);
      },
      onTap: () {
        if (_isActive) {
          setState(() => _isActive = false);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: neumorphism(context, radius: 16).copyWith(
          border: _isActive
              ? Border.all(color: AppColors.accent, width: 1.5)
              : neumorphism(context).border,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.dua.title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  widget.dua.title!,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (settings.showArabic && widget.dua.arabic.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  widget.dua.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.amiri(fontSize: 22, height: 1.8),
                ),
              ),
            if (settings.showTransliteration && widget.dua.transliterationKz.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  widget.dua.transliterationKz,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            if (settings.showTranslation && widget.dua.translationKz.isNotEmpty)
              Text(
                widget.dua.translationKz,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 15, height: 1.6),
              ),
            if (_isActive)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    _buildActionButton(icon: Icons.share_rounded, onTap: _share),
                    const SizedBox(width: 12),
                    _buildActionButton(
                      icon: _isCopied ? Icons.check_rounded : Icons.copy_rounded,
                      onTap: _copy,
                    ),
                    const SizedBox(width: 12),
                    _buildActionButton(
                      icon: isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isSaved ? Colors.red : null,
                      onTap: () {
                        if (isSaved) {
                          appProvider.unsaveDua(widget.dua.id);
                        } else {
                          appProvider.saveDua(widget.dua);
                        }
                        setState(() => _isActive = false);
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return NeumorphismButton(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Icon(icon, color: color ?? AppColors.textPrimary, size: 18),
    );
  }

  void _copy() {
    final text = [
      widget.dua.title,
      widget.dua.arabic,
      widget.dua.transliterationKz,
      widget.dua.translationKz,
    ].where((s) => s != null && s.isNotEmpty).join('\n\n');

    Clipboard.setData(ClipboardData(text: text));
    setState(() { _isCopied = true; _isActive = false; });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  void _share() {
    final text = [
      widget.dua.title,
      widget.dua.arabic,
      widget.dua.transliterationKz,
      widget.dua.translationKz,
      '',
      'NurSaat қолданбасынан бөлісілді.',
    ].where((s) => s != null && s.isNotEmpty).join('\n\n');

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Дұға көшірілді', style: GoogleFonts.inter()),
        backgroundColor: AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    setState(() => _isActive = false);
  }
}
