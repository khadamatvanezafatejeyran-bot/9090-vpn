import 'package:flutter/services.dart';

class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
  });

  final String packageName;
  final String label;
}

class InstalledAppsService {
  InstalledAppsService._();

  static final instance = InstalledAppsService._();

  static const _channel =
      MethodChannel('com.nova9090.vpn_9090/installed_apps');

  Future<List<InstalledApp>> getLaunchableApps() async {
    final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'getLaunchableApps',
    );

    if (result == null) {
      throw PlatformException(
        code: 'empty_result',
        message: 'فهرست برنامه‌های نصب‌شده دریافت نشد.',
      );
    }

    return result.map((item) {
      final packageName = item['packageName'];
      final label = item['label'];

      if (packageName is! String || label is! String) {
        throw const FormatException('اطلاعات یکی از برنامه‌ها معتبر نیست.');
      }

      return InstalledApp(packageName: packageName, label: label);
    }).toList();
  }

  Future<String> getAppVersion() async {
    final version = await _channel.invokeMethod<String>('getAppVersion');

    if (version == null || version.isEmpty) {
      throw PlatformException(
        code: 'empty_version',
        message: 'نسخهٔ برنامه دریافت نشد.',
      );
    }

    return version;
  }
}
