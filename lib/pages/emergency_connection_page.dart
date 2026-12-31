import 'package:flutter/material.dart';

import '../localization/app_strings.dart';

class EmergencyConnectionPage extends StatelessWidget {
  const EmergencyConnectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(AppStrings.languageNotifier.value);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.ui('emergencyConnection')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              elevation: 0,
              color: theme.colorScheme.secondaryContainer.withValues(alpha: .35),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.emergency_outlined, size: 34, color: theme.colorScheme.secondary),
                    const SizedBox(height: 12),
                    Text(
                      strings.ui('resilientProfiles'),
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(strings.ui('emergencySubtitle')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            _EmergencyOptionTile(
              icon: Icons.auto_awesome_outlined,
              title: strings.ui('emergencyAuto'),
              onTap: () => _openEmptyOption(context, strings.ui('emergencyAuto')),
            ),
            _EmergencyOptionTile(
              icon: Icons.public,
              title: strings.ui('emergencyCountries'),
              onTap: () => _openEmptyOption(context, strings.ui('emergencyCountries')),
            ),
            _EmergencyOptionTile(
              icon: Icons.alt_route,
              title: strings.ui('emergencyChannels'),
              onTap: () => _openEmptyOption(context, strings.ui('emergencyChannels')),
            ),
            const SizedBox(height: 14),
            Text(
              strings.ui('emergencyEmpty'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  void _openEmptyOption(BuildContext context, String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _EmergencyOptionPage(title: title),
      ),
    );
  }
}

class _EmergencyOptionTile extends StatelessWidget {
  const _EmergencyOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.secondary),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

class _EmergencyOptionPage extends StatelessWidget {
  const _EmergencyOptionPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(AppStrings.languageNotifier.value);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            strings.ui('emergencyEmpty'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
