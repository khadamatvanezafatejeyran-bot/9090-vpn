import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _sections = <_SettingsSection>[
    _SettingsSection(
      title: 'اتصال و عملکرد',
      items: [
        _SettingsItem(Icons.speed_rounded, 'تست سرعت', 'سنجش سرعت اینترنت'),
        _SettingsItem(Icons.apps_rounded, 'تونل کردن گوشی', 'انتخاب برنامه‌هایی که از VPN استفاده کنند'),
      ],
    ),
    _SettingsSection(
      title: 'شخصی‌سازی',
      items: [
        _SettingsItem(Icons.palette_outlined, 'تم صفحه', 'روشن و تاریک'),
        _SettingsItem(Icons.language_rounded, 'زبان برنامه', 'انتخاب از میان ۳۷ زبان'),
      ],
    ),
    _SettingsSection(
      title: 'راهنما و اطلاعات',
      items: [
        _SettingsItem(Icons.support_agent_rounded, 'تماس با ما', 'ارتباط با پشتیبانی ۹۰۹۰'),
        _SettingsItem(Icons.quiz_outlined, 'سوالات متداول', 'پاسخ پرسش‌های رایج'),
        _SettingsItem(Icons.privacy_tip_outlined, 'سیاست حریم خصوصی', 'نحوه استفاده و حفاظت از اطلاعات'),
        _SettingsItem(Icons.info_outline_rounded, 'درباره ما', 'اطلاعات برنامه 9090 VPN'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF172D43), Color(0xFF102238)],
              ),
              border: Border.all(color: accent.withValues(alpha: .25)),
            ),
            child: const Row(
              children: [
                Icon(Icons.tune_rounded, size: 34, color: Color(0xFF35D0BA)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تنظیمات 9090 VPN',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('مدیریت و شخصی‌سازی برنامه',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final section in _sections) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8, top: 8),
              child: Text(section.title,
                  style: TextStyle(
                    color: accent,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              color: const Color(0xFF101A2B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.white10),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < section.items.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 54, color: Colors.white12),
                    _SettingsTile(item: section.items[i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.item});

  final _SettingsItem item;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Icon(item.icon, color: Theme.of(context).colorScheme.primary),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(item.subtitle, style: const TextStyle(color: Colors.white60)),
        trailing: const Icon(Icons.chevron_left_rounded, color: Colors.white54),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(item.title),
            content: const Text(
              'بخش ظاهری تنظیمات اضافه شده است؛ اتصال عملکرد این گزینه در مرحله بعد انجام می‌شود.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('متوجه شدم'),
              ),
            ],
          ),
        ),
      );
}

class _SettingsSection {
  const _SettingsSection({required this.title, required this.items});
  final String title;
  final List<_SettingsItem> items;
}

class _SettingsItem {
  const _SettingsItem(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title;
  final String subtitle;
}
