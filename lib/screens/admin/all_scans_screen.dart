import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import '../../utils/disease_data.dart';
import '../../services/language_service.dart';
import 'package:provider/provider.dart';

class AllScansScreen extends StatelessWidget {
  const AllScansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final lang = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate('recent_insights')),
        backgroundColor: isDark ? Colors.transparent : theme.primaryColor,
      ),
      body: BotanicalBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collectionGroup('scan_history').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            
            if (snapshot.hasError) {
              return _buildErrorWidget(snapshot.error.toString());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text(lang.translate('no_history')));

            final docs = List.from(snapshot.data!.docs);
            docs.sort((a, b) {
              final aT = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
              final bT = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
              if (aT == null) return 1;
              if (bT == null) return -1;
              return bT.compareTo(aT);
            });

            final stats = _calculateStats(docs);

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return _buildStatisticsCard(context, stats, docs.length, lang);
                
                final doc = docs[index - 1];
                final data = doc.data() as Map<String, dynamic>;
                final String imageUrl = data['imageUrl'] as String? ?? "";
                final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                final String disease = data['disease'] ?? "Unknown";
                final String displayId = doc.id.length > 5 ? doc.id.substring(0, 5) : doc.id;

                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 400 + (index % 10 * 100)),
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOut,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child),
                  ),
                  child: Card(
                    color: theme.cardColor,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Hero(
                        tag: 'scan_${doc.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(width: 50, height: 50, child: _buildImage(imageUrl)),
                        ),
                      ),
                      title: Text(
                        lang.translate(disease), 
                        style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : theme.colorScheme.primary)
                      ),
                      subtitle: Text(
                        "${DateFormat.yMMMd(lang.dateLocale).format(date)} • ID: $displayId", 
                        style: TextStyle(color: isDark ? AppTheme.sageGreen : Colors.black54, fontSize: 11)
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => _viewDetail(context, doc.reference, data, lang),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Map<String, int> _calculateStats(List<dynamic> docs) {
    Map<String, int> counts = {};
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final disease = data['disease'] as String? ?? "Unknown";
      counts[disease] = (counts[disease] ?? 0) + 1;
    }
    return counts;
  }

  Widget _buildStatisticsCard(BuildContext context, Map<String, int> stats, int total, LanguageService lang) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, -20 * (1 - value)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 10))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.translate('field_intel'), 
                        style: TextStyle(
                          fontSize: 10, 
                          fontWeight: FontWeight.w900, 
                          letterSpacing: 2, 
                          color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary
                        )
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lang.translate('recent_insights'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "$total ${lang.translate('detect').toUpperCase()}", 
                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w900, fontSize: 10)
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildAnimatedBarChart(context, stats, total, lang),
            const SizedBox(height: 24),
            _buildLegend(context, stats, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBarChart(BuildContext context, Map<String, int> stats, int total, LanguageService lang) {
    final maxCount = stats.values.reduce(math.max).toDouble();
    
    return Container(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: stats.entries.map((entry) {
          final percentage = entry.value / total;
          final color = _getDiseaseColor(entry.key);
          
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 1500),
                tween: Tween(begin: 0, end: entry.value / maxCount),
                curve: Curves.elasticOut,
                builder: (context, value, _) => Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "${(percentage * 100).toInt()}%",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: math.max(value * 160, 4.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            color,
                            color.withOpacity(0.4),
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLegend(BuildContext context, Map<String, int> stats, LanguageService lang) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: stats.keys.map((disease) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _getDiseaseColor(disease),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            lang.translate(disease),
            style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ],
      )).toList(),
    );
  }

  Color _getDiseaseColor(String name) {
    if (name.contains("Healthy")) return Colors.greenAccent;
    if (name.contains("Rust")) return Colors.orangeAccent;
    if (name.contains("Blight")) return Colors.redAccent;
    if (name.contains("Aphid")) return Colors.purpleAccent;
    if (name.contains("Fusarium")) return Colors.pinkAccent;
    if (name.contains("Smut")) return Colors.blueAccent;
    return AppTheme.goldAccent;
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text("Database Error", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String url) {
    if (url.isEmpty) return const Icon(Icons.grass, color: AppTheme.goldAccent);

    if (url.startsWith('data:image')) {
      try {
        final base64String = url.split(',').last;
        return Image.memory(base64Decode(base64String), fit: BoxFit.cover);
      } catch (_) {
        return const Icon(Icons.broken_image);
      }
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: Colors.black12, child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))),
      errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.redAccent),
    );
  }

  void _viewDetail(BuildContext context, DocumentReference ref, Map<String, dynamic> data, LanguageService lang) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final imageUrl = data['imageUrl'] as String? ?? "";
    final String disease = data['disease'] ?? "";
    final info = DiseaseData.getInfo(disease);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor, 
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(top: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3))),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'scan_${ref.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(width: double.infinity, height: 250, child: _buildImage(imageUrl)),
                ),
              ),
              const SizedBox(height: 24),
              Text(lang.translate(disease), style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              const Divider(height: 40),
              _buildInfo(context, lang.translate('description'), info.description),
              _buildInfo(context, lang.translate('symptoms'), info.symptoms),
              _buildInfo(context, lang.translate('treatment'), info.treatment),
              _buildInfo(context, lang.translate('prevention'), info.prevention),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmDeleteScan(context, ref);
                      },
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent)),
                      child: Text(lang.translate('delete').toUpperCase()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(onPressed: () => Navigator.pop(context), child: Text(lang.translate('close').toUpperCase())),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context, String title, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), height: 1.4)),
        ],
      ),
    );
  }

  void _confirmDeleteScan(BuildContext context, DocumentReference ref) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Global Record?"),
        content: const Text("This action is permanent. It will remove this diagnostic entry from the cloud database."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("CANCEL", style: TextStyle(color: theme.colorScheme.secondary))),
          TextButton(
            onPressed: () async {
              await ref.delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
