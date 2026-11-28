import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import 'contact_support_screen.dart';
import 'faq_screen.dart';
import 'user_guide_screen.dart';

/// Help & Support hub shared by the CWTS, ROTC and officer drawers.
/// Each page adapts its content to the signed-in user's role and program.
class CwtsHelpSupportScreen extends StatelessWidget {
  const CwtsHelpSupportScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: helpAppBar(context, 'Help & Support'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.goldLight,
                borderRadius: BorderRadius.circular(AppColors.radiusSm),
              ),
              child: const Row(
                children: [
                  Icon(Icons.headset_mic_outlined, color: AppColors.primaryMaroon, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need help?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "We're here to assist you.",
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _menuItem(
              icon: Icons.language_outlined,
              title: 'Frequently Asked Questions',
              subtitle: 'Browse common questions and answers',
              onTap: () => _open(context, const FaqScreen()),
            ),
            const SizedBox(height: 12),
            _menuItem(
              icon: Icons.description_outlined,
              title: 'User Guide',
              subtitle: 'Learn how to use the NSTP System',
              onTap: () => _open(context, const UserGuideScreen()),
            ),
            const SizedBox(height: 12),
            _menuItem(
              icon: Icons.phone_outlined,
              title: 'Contact Support',
              subtitle: 'Send us a message',
              onTap: () => _open(context, const ContactSupportScreen()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.textPrimary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 14),
        ],
      ),
    );
  }
}

/// Maroon app bar used by every Help & Support page.
PreferredSizeWidget helpAppBar(BuildContext context, String title) {
  return AppBar(
    backgroundColor: AppColors.primaryMaroon,
    elevation: 0,
    centerTitle: true,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios, color: AppColors.white, size: 20),
      onPressed: () => Navigator.pop(context),
    ),
    title: Text(
      title,
      style: const TextStyle(
        color: AppColors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A question/answer (FAQ) or topic/steps (guide) entry.
class HelpEntry {
  final String title;
  final List<String> lines;
  final bool numbered;

  const HelpEntry(this.title, this.lines, {this.numbered = false});
}

/// Expandable card used by the FAQ and User Guide pages.
class HelpEntryTile extends StatelessWidget {
  final HelpEntry entry;
  final IconData? icon;

  const HelpEntryTile({super.key, required this.entry, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          iconColor: AppColors.primaryMaroon,
          collapsedIconColor: AppColors.textSecondary,
          leading: icon == null ? null : Icon(icon, color: AppColors.primaryMaroon, size: 22),
          title: Text(
            entry.title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < entry.lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.numbered || entry.lines.length > 1)
                      SizedBox(
                        width: 22,
                        child: Text(
                          entry.numbered ? '${i + 1}.' : '•',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryMaroon,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        entry.lines[i],
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
