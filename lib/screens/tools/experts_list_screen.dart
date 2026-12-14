import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/expert_data.dart';
import '../../widgets/botanical_background.dart';
import '../../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../../services/language_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ExpertsListScreen extends StatelessWidget {
  const ExpertsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<LanguageService>(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate('ask_expert_title')),
      ),
      body: BotanicalBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ExpertData.experts.length,
          itemBuilder: (context, index) {
            final expert = ExpertData.experts[index];
            return _buildExpertCard(context, expert, theme, isDark, lang);
          },
        ),
      ),
    );
  }

  Widget _buildExpertCard(BuildContext context, ExpertInfo expert, ThemeData theme, bool isDark, LanguageService lang) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2), width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 35,
                      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                      backgroundImage: expert.imageUrl.isNotEmpty ? CachedNetworkImageProvider(expert.imageUrl) : null,
                      child: expert.imageUrl.isEmpty 
                        ? Icon(Icons.support_agent_rounded, size: 35, color: theme.colorScheme.primary.withValues(alpha: 0.7))
                        : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expert.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          expert.role.toUpperCase(),
                          style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            expert.specialization,
                            style: TextStyle(color: theme.colorScheme.primary, fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
              child: Row(
                children: [
                  _buildModernActionBtn(Icons.phone_outlined, lang.translate('call'), () => _launchPhone(expert.phone), theme),
                  const SizedBox(width: 8),
                  _buildModernActionBtn(Icons.email_outlined, lang.translate('email'), () => _launchEmail(expert.email), theme),
                  const SizedBox(width: 8),
                  _buildModernActionBtn(Icons.chat_bubble_outline_rounded, lang.translate('chat'), () => _launchWhatsApp(expert.phone), theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernActionBtn(IconData icon, String label, VoidCallback onTap, ThemeData theme) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _launchPhone(String phone) async {
    final Uri url = Uri.parse("tel:$phone");
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  void _launchEmail(String email) async {
    final Uri url = Uri.parse("mailto:$email?subject=WheatGuard Consultation");
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  void _launchWhatsApp(String phone) async {
    final Uri url = Uri.parse("https://wa.me/$phone");
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
