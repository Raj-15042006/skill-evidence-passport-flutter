import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/portfolio_settings_model.dart';

class PortfolioPrivacySettings extends StatelessWidget {
  const PortfolioPrivacySettings({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final settings = provider.portfolioSettings;
    final isDark = provider.isDarkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          maxWidth: 700,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Portfolio Privacy & Sharing Controls',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Control what recruiters and external viewers see on your public skill passport',
                  style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
              const Divider(height: 32),

              // Public link switch
              SwitchListTile(
                title: const Text('Public Portfolio URL Enabled', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('https://skillpassport.org/p/${settings.shareableSlug}'),
                value: settings.isPublic,
                activeColor: const Color(0xFF6366F1),
                onChanged: (val) => provider.togglePublicPortfolio(val),
              ),
              const SizedBox(height: 20),

              const Text('Field-Level Visibility Permissions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),

              _visibilitySwitch(
                title: 'Show Institutional Email',
                value: settings.visibleFields.showEmail,
                onChanged: (v) => provider.updatePortfolioPrivacy(settings.visibleFields.copyWith(showEmail: v)),
              ),
              _visibilitySwitch(
                title: 'Show Department & Academic Major',
                value: settings.visibleFields.showDepartment,
                onChanged: (v) => provider.updatePortfolioPrivacy(settings.visibleFields.copyWith(showDepartment: v)),
              ),
              _visibilitySwitch(
                title: 'Show Expected Graduation Year',
                value: settings.visibleFields.showGraduationYear,
                onChanged: (v) => provider.updatePortfolioPrivacy(settings.visibleFields.copyWith(showGraduationYear: v)),
              ),
              _visibilitySwitch(
                title: 'Show Skill Growth Timeline Milestones',
                value: settings.visibleFields.showTimeline,
                onChanged: (v) => provider.updatePortfolioPrivacy(settings.visibleFields.copyWith(showTimeline: v)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _visibilitySwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      activeColor: const Color(0xFF6366F1),
      onChanged: onChanged,
    );
  }
}
