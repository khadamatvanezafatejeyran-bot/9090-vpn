import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'models/server_profile.dart';
import 'services/ads_service.dart';
import 'services/api_service.dart';
import 'services/vpn_service.dart';
import 'pages/settings_page.dart';
import 'pages/connection_progress_page.dart';
import 'services/app_theme_controller.dart';
import 'localization/app_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppThemeController.instance.load();
  await AppStrings.loadSavedLanguage();
  runApp(const NovaVpnApp());
  unawaited(AdsService.instance.initialize());
}

class NovaVpnApp extends StatelessWidget {
  const NovaVpnApp({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppThemeController.instance,
        builder: (context, _) => ValueListenableBuilder<String>(
          valueListenable: AppStrings.languageNotifier,
          builder: (context, languageCode, _) {
            final strings = AppStrings.of(languageCode);
            return MaterialApp(
            title: strings.appName,
            debugShowCheckedModeBanner: false,
            themeMode: AppThemeController.instance.mode,
            theme: ThemeData(
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF159C8C),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF35D0BA),
                brightness: Brightness.dark,
                surface: const Color(0xFF101A2B),
              ),
              scaffoldBackgroundColor: const Color(0xFF091321),
              useMaterial3: true,
            ),
            builder: (context, child) => Directionality(
              textDirection: strings.textDirection,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomePage(),
          );
          },
        ),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.api});

  final ApiService? api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiService _api;
  final _vpn = VpnService.instance;
  final List<ServerProfile> _servers = [];
  StreamSubscription<VpnConnectionState>? _stateSubscription;
  ServerProfile? _selected;
  VpnConnectionState _state = VpnConnectionState.disconnected;
  String? _error;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    AppStrings.languageNotifier.addListener(_onLanguageChanged);
    _api = widget.api ?? ApiService();
    _state = _vpn.currentState;
    _stateSubscription = _vpn.stateChanges.listen((state) {
      if (mounted) setState(() => _state = state);
    });
    unawaited(_loadServers());
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStrings.languageNotifier.removeListener(_onLanguageChanged);
    _stateSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadServers() async {
    try {
      final servers = await _api.fetchServers();
      if (!mounted) return;
      setState(() {
        _servers
          ..clear()
          ..addAll(servers);
        _selected ??= servers.isEmpty ? null : servers.first;
        if (_selected != null &&
            !servers.any((item) => item.id == _selected!.id)) {
          _selected = servers.isEmpty ? null : servers.first;
        }
        _error = servers.isEmpty ? AppStrings.of(AppStrings.languageNotifier.value).ui('noServerInPanel') : null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _connectOrDisconnect() async {
    if (_busy) return;
    if (_state == VpnConnectionState.connected) {
      await _disconnect();
      return;
    }

    final selected = _selected;
    if (selected == null) {
      _showMessage(
        AppStrings.of(AppStrings.languageNotifier.value).ui('selectServerFirst'),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final progressRoute = PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => const ConnectionProgressPage(),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    );
    final minimumDisplayTime =
        Future<void>.delayed(const Duration(milliseconds: 3500));

    setState(() {
      _busy = true;
      _error = null;
    });
    unawaited(navigator.push<void>(progressRoute));

    try {
      final profile = await _api.fetchProfile(selected.id);
      await AdsService.instance.showBeforeConnect();

      await _vpn.connect(
        profile: profile.config!,
        remark: profile.name,
        wireguard: profile.engine == VpnEngine.wireguard,
      );

      if (_vpn.currentState != VpnConnectionState.connected) {
        throw const VpnConnectionException();
      }

      await minimumDisplayTime;
      if (progressRoute.isActive && navigator.mounted) {
        navigator.removeRoute(progressRoute);
      }

      if (mounted) {
        _showMessage(
          AppStrings.of(AppStrings.languageNotifier.value).ui('vpnEngineActive'),
        );
        unawaited(AdsService.instance.showAfterConnected());
      }
    } catch (error) {
      if (progressRoute.isActive && navigator.mounted) {
        navigator.removeRoute(progressRoute);
      }
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<void> _disconnect() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _vpn.disconnect();
    } catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is VpnPermissionException) return AppStrings.of(AppStrings.languageNotifier.value).ui('vpnPermissionError');
    if (error is VpnConnectionTimeoutException) {
      return AppStrings.of(AppStrings.languageNotifier.value).ui('connectionTimeout');
    }
    if (error is FormatException) return AppStrings.of(AppStrings.languageNotifier.value).ui('invalidConfig');
    if (error is VpnConnectionBusyException) {
      return AppStrings.of(AppStrings.languageNotifier.value).ui('connectionBusy');
    }
    return AppStrings.of(AppStrings.languageNotifier.value).ui('connectionFailed');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _stateLabel() {
    final strings = AppStrings.of(AppStrings.languageNotifier.value);
    return switch (_state) {
      VpnConnectionState.disconnected => strings.disconnected,
      VpnConnectionState.connecting => strings.connecting,
      VpnConnectionState.connected => strings.connected,
      VpnConnectionState.error => strings.error,
    };
  }

  String _engineName(VpnEngine engine) =>
      engine == VpnEngine.wireguard ? 'WireGuard' : 'Xray';

  String _countryFlag(String countryCode) {
    final code = countryCode.toUpperCase();
    if (code.length != 2 ||
        code.codeUnits.any((letter) => letter < 0x41 || letter > 0x5A)) {
      return '';
    }
    final flag = String.fromCharCodes(
      code.codeUnits.map((letter) => 0x1F1E6 + letter - 0x41),
    );
    return '$flag ';
  }

  String _countryFlag(String countryCode) {
    final code = countryCode.toUpperCase();
    if (code.length != 2 || code.codeUnits.any((letter) => letter < 0x41 || letter > 0x5A)) return '';
    final flag = String.fromCharCodes(
      code.codeUnits.map((letter) => 0x1F1E6 + letter - 0x41),
    );
    return '$flag ';
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    final connected = _state == VpnConnectionState.connected;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          '9090 VPN',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4),
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.of(AppStrings.languageNotifier.value).settings,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: AppStrings.of(AppStrings.languageNotifier.value).refresh,
            onPressed: _loading || _busy ? null : _loadServers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        colors: dark
                            ? const [Color(0xFF172D43), Color(0xFF102238)]
                            : [Theme.of(context).colorScheme.primaryContainer, Theme.of(context).colorScheme.surfaceContainerHighest],
                      ),
                      border: Border.all(color: accent.withValues(alpha: .28)),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/9090-vpn-logo.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          connected ? AppStrings.of(AppStrings.languageNotifier.value).ui('engineActive') : '9090 VPN',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _stateLabel(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: connected ? accent : foreground.withValues(alpha: .7),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: OutlinedButton(
                            onPressed:
                                _loading || _busy ? null : _connectOrDisconnect,
                            style: OutlinedButton.styleFrom(
                              shape: const CircleBorder(),
                              side: BorderSide(color: accent, width: 2),
                              backgroundColor: accent.withValues(alpha: .09),
                            ),
                            child: _busy
                                ? const CircularProgressIndicator()
                                : Icon(
                                    connected
                                        ? Icons.stop_rounded
                                        : Icons.power_settings_new,
                                    size: 54,
                                    color: accent,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          connected
                              ? AppStrings.of(AppStrings.languageNotifier.value).ui('tapDisconnect')
                              : AppStrings.of(AppStrings.languageNotifier.value).ui('tapConnect'),
                          style: TextStyle(color: foreground.withValues(alpha: .6)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppStrings.of(AppStrings.languageNotifier.value).selectServer,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  if (!_loading && _servers.isEmpty)
                    _EmptyServers(
                      message: _error ?? AppStrings.of(AppStrings.languageNotifier.value).ui('emptyServers'),
                      onRetry: _loadServers,
                    ),
                  ..._servers.map((server) {
                    final chosen = server.id == _selected?.id;
                    return Card(
                      color: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: chosen ? accent : Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        enabled: !connected && !_busy,
                        leading: Icon(
                          chosen
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: chosen ? accent : Colors.white54,
                        ),
                        title: Text(server.name),
                        subtitle: Text(
                          '${_countryFlag(server.countryCode)}${server.countryCode} · ${_engineName(server.engine)} · ${server.protocol}',
                        ),
                        onTap: () => setState(() => _selected = server),
                      ),
                    );
                  }),
                  if (_error != null && _servers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFFF9EAA)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.of(AppStrings.languageNotifier.value).ui('configFetched'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const _HomeBanner(),
          ],
        ),
      ),
    );
  }
}

class _HomeBanner extends StatelessWidget {
  const _HomeBanner();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AdsService.instance,
        builder: (context, _) {
          final ad = AdsService.instance.bannerAd;
          if (ad == null) return const SizedBox.shrink();
          return SafeArea(
            top: false,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(
                width: ad.size.width.toDouble(),
                height: ad.size.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
            ),
          );
        },
      );
}

class _EmptyServers extends StatelessWidget {
  const _EmptyServers({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Text(message, textAlign: TextAlign.center),
          ),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('retry')),
          ),
        ],
      );
}
).hasMatch(code)) return '';
    final flag = String.fromCharCodes(
      code.codeUnits.map((letter) => 0x1F1E6 + letter - 0x41),
    );
    return '$flag ';
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    final connected = _state == VpnConnectionState.connected;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          '9090 VPN',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4),
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.of(AppStrings.languageNotifier.value).settings,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: AppStrings.of(AppStrings.languageNotifier.value).refresh,
            onPressed: _loading || _busy ? null : _loadServers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        colors: dark
                            ? const [Color(0xFF172D43), Color(0xFF102238)]
                            : [Theme.of(context).colorScheme.primaryContainer, Theme.of(context).colorScheme.surfaceContainerHighest],
                      ),
                      border: Border.all(color: accent.withValues(alpha: .28)),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/9090-vpn-logo.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          connected ? AppStrings.of(AppStrings.languageNotifier.value).ui('engineActive') : '9090 VPN',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _stateLabel(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: connected ? accent : foreground.withValues(alpha: .7),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: OutlinedButton(
                            onPressed:
                                _loading || _busy ? null : _connectOrDisconnect,
                            style: OutlinedButton.styleFrom(
                              shape: const CircleBorder(),
                              side: BorderSide(color: accent, width: 2),
                              backgroundColor: accent.withValues(alpha: .09),
                            ),
                            child: _busy
                                ? const CircularProgressIndicator()
                                : Icon(
                                    connected
                                        ? Icons.stop_rounded
                                        : Icons.power_settings_new,
                                    size: 54,
                                    color: accent,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          connected
                              ? AppStrings.of(AppStrings.languageNotifier.value).ui('tapDisconnect')
                              : AppStrings.of(AppStrings.languageNotifier.value).ui('tapConnect'),
                          style: TextStyle(color: foreground.withValues(alpha: .6)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppStrings.of(AppStrings.languageNotifier.value).selectServer,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  if (!_loading && _servers.isEmpty)
                    _EmptyServers(
                      message: _error ?? AppStrings.of(AppStrings.languageNotifier.value).ui('emptyServers'),
                      onRetry: _loadServers,
                    ),
                  ..._servers.map((server) {
                    final chosen = server.id == _selected?.id;
                    return Card(
                      color: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: chosen ? accent : Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        enabled: !connected && !_busy,
                        leading: Icon(
                          chosen
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: chosen ? accent : Colors.white54,
                        ),
                        title: Text(server.name),
                        subtitle: Text(
                          '${_countryFlag(server.countryCode)}${server.countryCode} · ${_engineName(server.engine)} · ${server.protocol}',
                        ),
                        onTap: () => setState(() => _selected = server),
                      ),
                    );
                  }),
                  if (_error != null && _servers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFFF9EAA)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.of(AppStrings.languageNotifier.value).ui('configFetched'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const _HomeBanner(),
          ],
        ),
      ),
    );
  }
}

class _HomeBanner extends StatelessWidget {
  const _HomeBanner();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AdsService.instance,
        builder: (context, _) {
          final ad = AdsService.instance.bannerAd;
          if (ad == null) return const SizedBox.shrink();
          return SafeArea(
            top: false,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(
                width: ad.size.width.toDouble(),
                height: ad.size.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
            ),
          );
        },
      );
}

class _EmptyServers extends StatelessWidget {
  const _EmptyServers({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Text(message, textAlign: TextAlign.center),
          ),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('retry')),
          ),
        ],
      );
}
