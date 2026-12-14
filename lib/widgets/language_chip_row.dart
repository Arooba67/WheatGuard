import 'package:flutter/material.dart';
import '../services/language_service.dart';

class LanguageChipRow extends StatelessWidget {
  final LanguageService languageService;

  const LanguageChipRow({
    super.key,
    required this.languageService,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _langChip(context, "EN", AppLanguage.english),
        const SizedBox(width: 8),
        _langChip(context, "اردو", AppLanguage.urdu),
        const SizedBox(width: 8),
        _langChip(context, languageService.translate('lang_punjabi'), AppLanguage.punjabi),
      ],
    );
  }

  Widget _langChip(BuildContext context, String label, AppLanguage lang) {
    final theme = Theme.of(context);
    final isSelected = languageService.currentLanguage == lang;

    return GestureDetector(
      onTap: () => languageService.setLanguage(lang),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? theme.colorScheme.onPrimary : theme.textTheme.bodySmall?.color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
