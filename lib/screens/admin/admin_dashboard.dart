import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import '../../services/auth_service.dart';
import 'package:provider/provider.dart';
import 'manage_users_screen.dart';
import 'manage_posts_screen.dart';
import 'all_scans_screen.dart';
import 'system_alerts_screen.dart';
import 'manage_prices_screen.dart';
import '../../services/language_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final lang = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate('admin_center')),
        backgroundColor: isDark ? Colors.transparent : theme.primaryColor,
        actions: [
          IconButton(
            tooltip: "Logout",
            icon: Icon(Icons.power_settings_new, color: isDark ? Colors.redAccent : Colors.white),
            onPressed: () => context.read<AuthService>().signOut(),
          )
        ],
      ),
      body: BotanicalBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, isDark, lang),
              const SizedBox(height: 30),
              _buildStatsGrid(theme, isDark, lang),
              const SizedBox(height: 40),
              Text(
                lang.translate('system_management').toUpperCase(),
                style: TextStyle(
                  fontSize: 11, 
                  fontWeight: FontWeight.w900, 
                  color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary.withOpacity(0.6), 
                  letterSpacing: 2.0
                ),
              ),
              const SizedBox(height: 20),
              _buildModernMenuCard(
                context,
                title: lang.translate('user_registry'),
                subtitle: lang.translate('manage_accounts'),
                icon: Icons.people_outline,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen())),
              ),
              _buildModernMenuCard(
                context,
                title: lang.translate('community_moderation'),
                subtitle: lang.translate('monitor_discussions'),
                icon: Icons.forum_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagePostsScreen())),
              ),
              _buildModernMenuCard(
                context,
                title: lang.translate('global_analytics'),
                subtitle: lang.translate('diagnosis_reports'),
                icon: Icons.analytics_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllScansScreen())),
              ),
              _buildModernMenuCard(
                context,
                title: lang.translate('market_prices_admin'),
                subtitle: lang.translate('update_rates'),
                icon: Icons.currency_exchange,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagePricesScreen())),
              ),
              _buildModernMenuCard(
                context,
                title: lang.translate('system_alerts_admin'),
                subtitle: lang.translate('flagged_feedback'),
                icon: Icons.notifications_active_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SystemAlertsScreen())),
              ),
              const SizedBox(height: 40),
              _buildSystemInfo(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark, LanguageService lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang.translate('system_overview'),
          style: TextStyle(
            fontSize: 28, 
            fontWeight: FontWeight.bold, 
            color: isDark ? Colors.white : theme.colorScheme.primary
          )
        ),
        const SizedBox(height: 4),
        Container(
          width: 60, 
          height: 4, 
          decoration: BoxDecoration(
            color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, 
            borderRadius: BorderRadius.circular(2)
          )
        ),
      ],
    );
  }

  Widget _buildStatsGrid(ThemeData theme, bool isDark, LanguageService lang) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.0, 
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _StatBox(
          label: lang.translate('total_users').toUpperCase(),
          stream: FirebaseFirestore.instance.collection('users').snapshots(),
          icon: Icons.person_add_alt_1,
          index: 0,
        ),
        _StatBox(
          label: lang.translate('community').toUpperCase(),
          stream: FirebaseFirestore.instance.collection('community_posts').snapshots(),
          icon: Icons.chat_outlined,
          index: 1,
        ),
        _StatBox(
          label: lang.translate('detect').toUpperCase(),
          stream: FirebaseFirestore.instance.collectionGroup('scan_history').snapshots(),
          icon: Icons.biotech_outlined,
          index: 2,
        ),
        _StatBox(
          label: lang.translate('system_alerts').toUpperCase(),
          stream: FirebaseFirestore.instance.collection('user_feedback').where('status', isEqualTo: 'pending').snapshots(),
          icon: Icons.notifications_none,
          index: 3,
        ),
      ],
    );
  }

  Widget _buildModernMenuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Icon(
                icon, 
                color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, 
                size: 24
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, 
                      style: TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.bold, 
                        color: isDark ? Colors.white : Colors.black87
                      )
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle, 
                      style: TextStyle(
                        fontSize: 11, 
                        color: isDark ? AppTheme.sageGreen : Colors.black54
                      )
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: isDark ? Colors.white24 : Colors.black26, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSystemInfo(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05), 
        borderRadius: BorderRadius.circular(12)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_outlined, size: 14, color: isDark ? AppTheme.goldAccent : Colors.black45),
          const SizedBox(width: 8),
          Text(
            "Admin Protocol v1.0.4 - Secure Connection", 
            style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 10)
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final Stream<QuerySnapshot>? stream;
  final String? countOverride;
  final IconData icon;
  final int index;

  const _StatBox({required this.label, this.stream, this.countOverride, required this.icon, required this.index});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 150)),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: value,
        child: Opacity(opacity: value.clamp(0, 1), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.goldAccent : theme.colorScheme.primary).withOpacity(0.15), 
                shape: BoxShape.circle
              ),
              child: Icon(
                icon, 
                color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, 
                size: 18
              ),
            ),
            const SizedBox(height: 12),
            if (stream != null)
              StreamBuilder<QuerySnapshot>(
                stream: stream,
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                  return Text(
                    count.toString(), 
                    style: TextStyle(
                      fontSize: 28, 
                      fontWeight: FontWeight.bold, 
                      color: isDark ? Colors.white : theme.colorScheme.primary
                    )
                  );
                },
              )
            else
              Text(
                countOverride ?? "0", 
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold, 
                  color: isDark ? Colors.white : theme.colorScheme.primary
                )
              ),
            const SizedBox(height: 4),
            Text(
              label, 
              style: TextStyle(
                fontSize: 10, 
                fontWeight: FontWeight.w900, 
                color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary.withOpacity(0.6), 
                letterSpacing: 1.0
              )
            ),
          ],
        ),
      ),
    );
  }
}
