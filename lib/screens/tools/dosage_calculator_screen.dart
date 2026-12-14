import 'package:flutter/material.dart';
import '../../utils/dosage_calculator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import 'package:provider/provider.dart';
import '../../services/language_service.dart';

class DosageCalculatorScreen extends StatefulWidget {
  final String? initialDisease;
  const DosageCalculatorScreen({super.key, this.initialDisease});

  @override
  State<DosageCalculatorScreen> createState() => _DosageCalculatorScreenState();
}

class _DosageCalculatorScreenState extends State<DosageCalculatorScreen> {
  final TextEditingController _areaController = TextEditingController();
  String _selectedUnit = 'Acre';
  String _selectedDisease = 'Yellow_Rust';
  DosageResult? _result;

  // Matching your TFLite model exactly
  final List<String> _diseases = [
    'Yellow_Rust',
    'Black_Rust',
    'Leaf_Blight',
    'Aphid',
    'Fusarium',
    'Smut'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialDisease != null && _diseases.contains(widget.initialDisease)) {
      _selectedDisease = widget.initialDisease!;
    }
  }

  void _calculate() {
    if (_areaController.text.isEmpty) return;
    double area = double.tryParse(_areaController.text) ?? 0;
    if (area <= 0) return;

    setState(() {
      _result = DosageCalculator.calculate(
        area: area,
        areaUnit: _selectedUnit,
        disease: _selectedDisease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(title: Text(lang.translate('dosage'))),
      body: BotanicalBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputCard(theme, lang),
              const SizedBox(height: 24),
              if (_result != null) _buildResultCard(theme, lang),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(ThemeData theme, LanguageService lang) {
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lang.translate('field_information'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _areaController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      labelText: lang.translate('amount'), // Reusing amount for area
                      hintText: "0.0", 
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedUnit,
                    isExpanded: true,
                    dropdownColor: theme.cardColor,
                    items: ['Acre', 'Bigha', 'Kanal'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (val) => setState(() => _selectedUnit = val!),
                    decoration: const InputDecoration(labelText: "Unit", isDense: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedDisease,
              isExpanded: true,
              dropdownColor: theme.cardColor,
              items: _diseases.map((d) => DropdownMenuItem(value: d, child: Text(lang.translate(d)))).toList(),
              onChanged: (val) => setState(() => _selectedDisease = val!),
              decoration: const InputDecoration(labelText: "Disease", isDense: true),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculate,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: Text(lang.translate('calculate')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(ThemeData theme, LanguageService lang) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child),
      ),
      child: Card(
        color: theme.colorScheme.primary.withOpacity(0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2))),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.eco_rounded, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(lang.translate('recommended_plan'), style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              ]),
              const Divider(height: 24),
              _buildIconRow(Icons.science_outlined, lang.translate('medicine'), _result!.chemicalName, theme),
              _buildIconRow(Icons.scale_outlined, lang.translate('amount'), "${_result!.amount.toStringAsFixed(0)} ${_result!.unit}", theme),
              _buildIconRow(Icons.water_drop_outlined, lang.translate('water'), "${_result!.water.toStringAsFixed(0)} L", theme),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Icon(Icons.tips_and_updates_outlined, size: 16, color: theme.colorScheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_result!.advice, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic))),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconRow(IconData icon, String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary.withOpacity(0.7)),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
