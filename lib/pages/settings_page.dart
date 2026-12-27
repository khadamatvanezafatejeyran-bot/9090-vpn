import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_theme_controller.dart';
import '../services/installed_apps_service.dart';
import 'speed_test_page.dart';
import '../localization/app_strings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    AppStrings.languageNotifier.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStrings.languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final strings = AppStrings.of(AppStrings.languageNotifier.value);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(AppStrings.languageNotifier.value).settings), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(title: strings.ui('account'), children: [
            _InfoTile(
              icon: Icons.workspace_premium_outlined,
              title: strings.ui('subscription'),
              subtitle: strings.ui('freeStatus'),
              onTap: () => _showInfo(context, strings.ui('subscription'), strings.ui('noPaidPlan')),
            ),
            const _LanguageTile(),
          ]),
          const SizedBox(height: 14),
          _Section(title: strings.ui('connectionPerformance'), children: [
            ListTile(
              leading: Icon(Icons.speed_rounded, color: color),
              title: Text(strings.ui('speedTest')),
              subtitle: Text(strings.ui('latencySpeed')),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SpeedTestPage(),
                ),
              ),
            ),
            _InfoTile(
              icon: Icons.apps_rounded,
              title: strings.ui('appTunneling'),
              subtitle: strings.ui('appTunnelingSubtitle'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AppSelectionPage(),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          _Section(title: strings.ui('customization'), children: [
            AnimatedBuilder(
              animation: AppThemeController.instance,
              builder: (context, _) => SwitchListTile(
                secondary: Icon(Icons.palette_outlined, color: color),
                title: Text(strings.ui('darkTheme')),
                subtitle: Text(
                  AppThemeController.instance.isDark
                      ? strings.ui('darkEnabled')
                      : strings.ui('lightEnabled'),
                ),
                value: AppThemeController.instance.isDark,
                onChanged: AppThemeController.instance.setDark,
              ),
            ),
          ]),
          const SizedBox(height: 14),
          _Section(title: strings.ui('helpInfo'), children: [
            _InfoTile(
              icon: Icons.mail_outline_rounded,
              title: strings.ui('contact'),
              subtitle: '9090vpnproxy@gmail.com',
              onTap: () => _showContact(context),
            ),
            _InfoTile(
              icon: Icons.privacy_tip_outlined,
              title: strings.ui('privacy'),
              subtitle: strings.ui('privacySubtitle'),
              onTap: () => _showInfo(
                context,
                strings.ui('privacy'),
                AppStrings.of(AppStrings.languageNotifier.value).ui('privacyContent'),
              ),
            ),
            _InfoTile(
              icon: Icons.info_outline_rounded,
              title: strings.ui('about'),
              subtitle: strings.ui('aboutSubtitle'),
              onTap: () => _showInfo(
                context,
                strings.ui('about'),
                AppStrings.of(AppStrings.languageNotifier.value).ui('aboutContent'),
              ),
            ),
            const _VersionTile(),
          ]),
        ],
      ),
    );
  }

  static Future<void> _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('close')),
          ),
        ],
      ),
    );
  }

  static Future<void> _showContact(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('contact')),
        content: const SelectableText('9090vpnproxy@gmail.com'),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: '9090vpnproxy@gmail.com'),
              );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('copyEmail')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('close')),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatefulWidget {
  const _LanguageTile();

  @override
  State<_LanguageTile> createState() => _LanguageTileState();
}

class _LanguageTileState extends State<_LanguageTile> {
  static const _languages = <(String, String)>[
    ('fa', 'فارسی'), ('en', 'English'), ('ar', 'العربية'), ('tr', 'Türkçe'),
    ('az', 'Azərbaycanca'), ('ur', 'اردو'), ('hi', 'हिन्दी'), ('bn', 'বাংলা'),
    ('zh', '中文'), ('ja', '日本語'), ('ko', '한국어'), ('id', 'Bahasa Indonesia'),
    ('ms', 'Bahasa Melayu'), ('th', 'ไทย'), ('vi', 'Tiếng Việt'), ('tl', 'Tagalog'),
    ('ru', 'Русский'), ('uk', 'Українська'), ('de', 'Deutsch'), ('fr', 'Français'),
    ('es', 'Español'), ('pt', 'Português'), ('it', 'Italiano'), ('nl', 'Nederlands'),
    ('pl', 'Polski'), ('sv', 'Svenska'), ('no', 'Norsk'), ('da', 'Dansk'),
    ('fi', 'Suomi'), ('el', 'Ελληνικά'), ('he', 'עברית'), ('fa-AF', 'دری'),
    ('sw', 'Kiswahili'), ('ro', 'Română'), ('cs', 'Čeština'), ('hu', 'Magyar'),
    ('sr', 'Српски'),
  ];

  String _selected = 'en';

  @override
  void initState() {
    super.initState();
    AppStrings.languageNotifier.addListener(_onLanguageChanged);
    _load();
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStrings.languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _selected = AppStrings.normalizeCode(prefs.getString('app_language')));
  }

  Future<void> _choose() async {
    final language = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          children: [
            for (final item in _languages)
              ListTile(
                title: Text(item.$2),
                trailing:
                    _selected == item.$1 ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(context).pop(item.$1),
              ),
          ],
        ),
      ),
    );

    if (language == null) return;
    await AppStrings.setLanguage(language);
    if (mounted) setState(() => _selected = language);
  }

  @override
  Widget build(BuildContext context) {
    final language = _languages.firstWhere(
      (item) => item.$1 == _selected,
      orElse: () => _languages.firstWhere((item) => item.$1 == 'en'),
    );

    return ListTile(
      leading: Icon(
        Icons.language_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(AppStrings.of(AppStrings.languageNotifier.value).language),
      subtitle: Text(language.$2),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: _choose,
    );
  }
}

class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  late final Future<String> _version =
      InstalledAppsService.instance.getAppVersion();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _version,
      builder: (context, snapshot) => ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('version')),
        subtitle: Text(snapshot.data ?? (snapshot.hasError ? 'Unknown' : '...')),
      ),
    );
  }
}

class AppSelectionPage extends StatefulWidget {
  const AppSelectionPage({super.key});

  @override
  State<AppSelectionPage> createState() => _AppSelectionPageState();
}

class _AppSelectionPageState extends State<AppSelectionPage> {
  List<InstalledApp> _apps = const [];
  Set<String> _selected = {};
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    AppStrings.languageNotifier.addListener(_onLanguageChanged);
    _load();
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStrings.languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final apps = await InstalledAppsService.instance.getLaunchableApps();
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;

      setState(() {
        _apps = apps;
        _selected = prefs.getStringList('vpn_app_selection')?.toSet() ?? {};
        _loading = false;
      });
    } catch (error) {
      if (mounted) setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _toggle(InstalledApp app, bool selected) async {
    final updated = {..._selected};
    if (selected) {
      updated.add(app.packageName);
    } else {
      updated.remove(app.packageName);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('vpn_app_selection', updated.toList());
    if (mounted) setState(() => _selected = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('appTunneling')), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('${AppStrings.of(AppStrings.languageNotifier.value).ui('appsLoadError')}$_error'))
              : ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('appsTunnelHelp')),
                    ),
                    for (final app in _apps)
                      CheckboxListTile(
                        title: Text(app.label),
                        subtitle: Text(app.packageName),
                        value: _selected.contains(app.packageName),
                        onChanged: (value) => _toggle(app, value ?? false),
                      ),
                  ],
                ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 54),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: onTap,
    );
  }
}
