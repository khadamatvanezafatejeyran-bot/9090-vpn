import 'package:flutter/material.dart';

import '../services/app_theme_controller.dart';
import 'speed_test_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: Theme.of(context).brightness == Brightness.dark
                    ? const [Color(0xFF172D43), Color(0xFF102238)]
                    : [Theme.of(context).colorScheme.primaryContainer, Theme.of(context).colorScheme.surfaceContainerHighest],
              ),
              border: Border.all(color: accent.withValues(alpha: .25)),
            ),
            child: Row(children: [
              Icon(Icons.tune_rounded, size: 34, color: accent),
              const SizedBox(width: 14),
              const Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تنظیمات 9090 VPN', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('مدیریت و شخصی‌سازی برنامه'),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 20),
          _Section(title: 'اتصال و عملکرد', children: [
            ListTile(
              leading: Icon(Icons.speed_rounded, color: accent),
              title: const Text('تست سرعت'),
              subtitle: const Text('اندازه‌گیری تأخیر و سرعت دانلود اینترنت'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SpeedTestPage())),
            ),
          ]),
          const SizedBox(height: 14),
          _Section(title: 'شخصی‌سازی', children: [
            AnimatedBuilder(
              animation: AppThemeController.instance,
              builder: (context, _) => SwitchListTile(
                secondary: Icon(Icons.palette_outlined, color: accent),
                title: const Text('تم تاریک'),
                subtitle: Text(AppThemeController.instance.isDark ? 'حالت تاریک فعال است' : 'حالت روشن فعال است'),
                value: AppThemeController.instance.isDark,
                onChanged: AppThemeController.instance.setDark,
              ),
            ),
          ]),
          const SizedBox(height: 14),
          _Section(title: 'راهنما و اطلاعات', children: [
            _InfoTile(
              icon: Icons.quiz_outlined,
              title: 'سوالات متداول',
              subtitle: 'پاسخ پرسش‌های رایج درباره برنامه',
              onTap: () => _openInfo(context, 'سوالات متداول', const [
                ('چگونه متصل شوم؟', 'از صفحه اصلی یک سرور فعال انتخاب کنید و دکمه اتصال را بزنید. برای اتصال، مجوز VPN اندروید را تأیید کنید.'),
                ('چرا فهرست سرورها خالی است؟', 'سرورها از پنل مدیریت دریافت می‌شوند. اگر فهرست خالی است، مدیر باید سرور فعال و معتبر در پنل ثبت کند.'),
                ('آیا نمایش وضعیت اتصال به معنی عبور قطعی ترافیک است؟', 'خیر. فعال شدن موتور VPN به‌تنهایی اثبات‌کننده عبور ترافیک یا برقراری Handshake موفق با سرور نیست.'),
                ('چرا اتصال قطع می‌شود؟', 'قطع اینترنت، از دسترس خارج شدن سرور، تغییر شبکه یا توقف VPN توسط سیستم‌عامل می‌تواند باعث قطع اتصال شود.'),
                ('اطلاعات کانفیگ کجا ذخیره می‌شود؟', 'برنامه کانفیگ سرور را هنگام اتصال از API دریافت می‌کند و طبق پیاده‌سازی فعلی آن را در حافظه دائمی برنامه ذخیره نمی‌کند.'),
              ]),
            ),
            _InfoTile(
              icon: Icons.privacy_tip_outlined,
              title: 'سیاست حریم خصوصی',
              subtitle: 'اطلاعات و نحوه استفاده برنامه',
              onTap: () => _openInfo(context, 'سیاست حریم خصوصی', const [
                ('اطلاعات اتصال', 'برنامه برای نمایش سرورها و دریافت کانفیگ انتخاب‌شده با API سرویس 9090 VPN ارتباط برقرار می‌کند.'),
                ('کانفیگ VPN', 'کانفیگ هنگام درخواست اتصال دریافت می‌شود و در پیاده‌سازی فعلی به‌صورت دائمی در حافظه برنامه نگهداری نمی‌شود.'),
                ('تبلیغات', 'برنامه از Google Mobile Ads برای نمایش تبلیغات استفاده می‌کند. Google ممکن است طبق سیاست‌ها و تنظیمات خودش داده‌های مربوط به تبلیغات را پردازش کند.'),
                ('ذخیره تنظیمات', 'انتخاب تم روشن یا تاریک فقط روی دستگاه و در فضای تنظیمات برنامه ذخیره می‌شود.'),
                ('امنیت', 'هیچ سرویس اینترنتی را نمی‌توان کاملاً بدون خطر دانست. از نصب نسخه‌های غیررسمی و اشتراک‌گذاری اطلاعات محرمانه خودداری کنید.'),
                ('به‌روزرسانی', 'این متن بر اساس قابلیت‌های فعلی برنامه نوشته شده و در صورت تغییر شیوه پردازش داده‌ها باید به‌روزرسانی شود.'),
              ]),
            ),
            _InfoTile(
              icon: Icons.info_outline_rounded,
              title: 'درباره ما',
              subtitle: 'درباره برنامه 9090 VPN',
              onTap: () => _openInfo(context, 'درباره ما', const [
                ('9090 VPN', 'یک برنامه VPN برای اندروید است که در نسخه فعلی از موتورهای Xray و WireGuard پشتیبانی می‌کند.'),
                ('مدیریت سرورها', 'فهرست سرورها و پروفایل‌های اتصال از سرویس API برنامه دریافت می‌شوند.'),
                ('وضعیت اتصال', 'وضعیت نمایش‌داده‌شده، وضعیت گزارش‌شده توسط موتور VPN است و به‌تنهایی تضمین‌کننده کیفیت یا عبور ترافیک نیست.'),
              ]),
            ),
          ]),
        ],
      ),
    );
  }

  static void _openInfo(BuildContext context, String title, List<(String, String)> entries) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _InformationPage(title: title, entries: entries),
    ));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
        child: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 15)),
      ),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 54),
            children[i],
          ],
        ]),
      ),
    ],
  );
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_left_rounded),
    onTap: onTap,
  );
}

class _InformationPage extends StatelessWidget {
  const _InformationPage({required this.title, required this.entries});
  final String title;
  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), centerTitle: true),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        for (final entry in entries) Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.$1, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 7),
              Text(entry.$2, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
            ],
          ),
        ),
      ],
    ),
  );
}
