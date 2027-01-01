import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/server_profile.dart';
import 'services/ads_service.dart';
import 'services/api_service.dart';
import 'services/vpn_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovaVpnApp());
  unawaited(AdsService.instance.initialize());
}

class NovaVpnApp extends StatelessWidget {
  const NovaVpnApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '9090 VPN',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF35D0BA),
            brightness: Brightness.dark,
            surface: const Color(0xFF101A2B),
          ),
          scaffoldBackgroundColor: const Color(0xFF091321),
          useMaterial3: true,
        ),
        home: const HomePage(),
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
  final Set<String> _favoriteServerIds = {};
  final List<String> _recentServerIds = [];

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiService();
    _state = _vpn.currentState;
    _stateSubscription = _vpn.stateChanges.listen((state) {
      if (mounted) setState(() => _state = state);
    });
    unawaited(_loadPreferences());
    unawaited(_loadServers());
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favoriteServerIds
        ..clear()
        ..addAll(preferences.getStringList('favorite_server_ids') ?? const []);
      _recentServerIds
        ..clear()
        ..addAll(preferences.getStringList('recent_server_ids') ?? const []);
    });
  }

  Future<void> _savePreferences() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      'favorite_server_ids',
      _favoriteServerIds.toList(growable: false),
    );
    await preferences.setStringList(
      'recent_server_ids',
      _recentServerIds.toList(growable: false),
    );
  }

  @override
  void dispose() {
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
        _error = servers.isEmpty ? 'فعلاً سروری در پنل فعال نشده است.' : null;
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
      _showMessage('ابتدا یک سرور انتخاب کنید.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = await _api.fetchProfile(selected.id);
      await AdsService.instance.showBeforeConnect();
      await _vpn.connect(
        profile: profile.config!,
        remark: profile.name,
        wireguard: profile.engine == VpnEngine.wireguard,
      );
      await _recordRecentServer(selected.id);
      if (mounted) {
        _showMessage('موتور VPN فعال شد.');
        unawaited(AdsService.instance.showAfterConnected());
      }
    } catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connectAutomatically() async {
    if (_busy || _servers.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    Object? lastError;
    try {
      await AdsService.instance.showBeforeConnect();
      for (final server in _servers) {
        try {
          final profile = await _api.fetchProfile(server.id);
          await _vpn.connect(
            profile: profile.config!,
            remark: profile.name,
            wireguard: profile.engine == VpnEngine.wireguard,
          );
          if (!mounted) return;
          setState(() => _selected = server);
          await _recordRecentServer(server.id);
          _showMessage('اتصال خودکار به ${server.name} برقرار شد.');
          return;
        } catch (error) {
          lastError = error;
        }
      }
      if (mounted) {
        setState(() {
          _error = 'هیچ سرور فعالی پیدا نشد.';
        });
      }
    } catch (error) {
      lastError = error;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (lastError != null && mounted) {
      setState(() => _error = _errorMessage(lastError!));
    }
  }

  Future<void> _recordRecentServer(String id) async {
    _recentServerIds.remove(id);
    _recentServerIds.insert(0, id);
    if (_recentServerIds.length > 12) _recentServerIds.removeLast();
    await _savePreferences();
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (_favoriteServerIds.contains(id)) {
        _favoriteServerIds.remove(id);
      } else {
        _favoriteServerIds.add(id);
      }
    });
    await _savePreferences();
  }

  Future<void> _showServerSelector() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ServerSelectionSheet(
        servers: _servers,
        selectedId: _selected?.id,
        favoriteIds: Set<String>.from(_favoriteServerIds),
        recentIds: List<String>.from(_recentServerIds),
        onSelect: (server) {
          setState(() => _selected = server);
          Navigator.of(context).pop();
        },
        onFavorite: _toggleFavorite,
        onAutoConnect: () {
          Navigator.of(context).pop();
          unawaited(_connectAutomatically());
        },
      ),
    );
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
    if (error is VpnPermissionException) return 'مجوز اتصال VPN داده نشد.';
    if (error is VpnConnectionTimeoutException) {
      return 'اتصال در زمان مجاز برقرار نشد.';
    }
    if (error is FormatException) return 'قالب کانفیگ سرور معتبر نیست.';
    if (error is VpnConnectionBusyException) {
      return 'یک عملیات اتصال در حال انجام است.';
    }
    return 'اتصال انجام نشد. وضعیت سرور را بررسی و دوباره تلاش کنید.';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _stateLabel() => switch (_state) {
        VpnConnectionState.disconnected => 'آمادهٔ اتصال',
        VpnConnectionState.connecting => 'در حال اتصال...',
        VpnConnectionState.connected =>
          'موتور VPN فعال است؛ ترافیک جداگانه تأیید نشده',
        VpnConnectionState.error => 'اتصال برقرار نشد',
      };

  String _engineName(VpnEngine engine) =>
      engine == VpnEngine.wireguard ? 'WireGuard' : 'Xray';

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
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
            tooltip: 'بارگذاری دوبارهٔ سرورها',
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
                      gradient: const LinearGradient(
                        colors: [Color(0xFF172D43), Color(0xFF102238)],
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
                          connected ? 'ENGINE ACTIVE' : '9090 VPN',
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
                            color: connected ? accent : Colors.white70,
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
                              ? 'برای قطع اتصال لمس کنید'
                              : 'برای اتصال لمس کنید',
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  if (!_loading && _servers.isEmpty)
                    _EmptyServers(
                      message: _error ?? 'فهرست سرورها خالی است.',
                      onRetry: _loadServers,
                    ),
                  if (!_loading && _servers.isNotEmpty)
                    OutlinedButton(
                      onPressed: _busy ? null : _showServerSelector,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: BorderSide(color: accent, width: 1.2),
                        backgroundColor: accent.withValues(alpha: .06),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.dns_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'انتخاب سرور',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _selected == null
                                      ? 'انتخاب کنید'
                                      : '${_selected!.countryCode} · ${_selected!.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_up),
                        ],
                      ),
                    ),
                  if (_error != null && _servers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFFF9EAA)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'کانفیگ سرور هنگام اتصال از پنل دریافت می‌شود و در اپ ذخیره نمی‌شود. '
                    'در صورت آماده‌نبودن تبلیغ، اتصال ادامه می‌یابد.',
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

class _ServerSelectionSheet extends StatefulWidget {
  const _ServerSelectionSheet({
    required this.servers,
    required this.selectedId,
    required this.favoriteIds,
    required this.recentIds,
    required this.onSelect,
    required this.onFavorite,
    required this.onAutoConnect,
  });

  final List<ServerProfile> servers;
  final String? selectedId;
  final Set<String> favoriteIds;
  final List<String> recentIds;
  final ValueChanged<ServerProfile> onSelect;
  final Future<void> Function(String id) onFavorite;
  final VoidCallback onAutoConnect;

  @override
  State<_ServerSelectionSheet> createState() =>
      _ServerSelectionSheetState();
}

class _ServerSelectionSheetState extends State<_ServerSelectionSheet> {
  int _tabIndex = 0;
  late Set<String> _favoriteIds;

  @override
  void initState() {
    super.initState();
    _favoriteIds = Set<String>.from(widget.favoriteIds);
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
    await widget.onFavorite(id);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final media = MediaQuery.of(context);
    final favorites = widget.servers
        .where((server) => _favoriteIds.contains(server.id))
        .toList(growable: false);
    final recent = widget.recentIds
        .map((id) {
          for (final server in widget.servers) {
            if (server.id == id) return server;
          }
          return null;
        })
        .whereType<ServerProfile>()
        .toList(growable: false);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: media.size.height * 0.68,
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF101A2B),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'انتخاب سرور',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'بستن',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onAutoConnect,
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: const Text('اتصال خودکار'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accent,
                        side: BorderSide(color: accent),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _SheetTab(
                      label: 'کشورها',
                      selected: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    _SheetTab(
                      label: 'مورد علاقه',
                      selected: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                    _SheetTab(
                      label: 'اخیر',
                      selected: _tabIndex == 2,
                      onTap: () => setState(() => _tabIndex = 2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _tabIndex == 0
                  ? _CountryServerList(
                      servers: widget.servers,
                      selectedId: widget.selectedId,
                      favoriteIds: _favoriteIds,
                      onSelect: widget.onSelect,
                      onFavorite: _toggleFavorite,
                    )
                  : _FlatServerList(
                      servers: _tabIndex == 1 ? favorites : recent,
                      emptyText: _tabIndex == 1
                          ? 'هنوز سروری به علاقه‌مندی‌ها اضافه نشده است.'
                          : 'سرور اخیری انتخاب نشده است.',
                      selectedId: widget.selectedId,
                      favoriteIds: _favoriteIds,
                      onSelect: widget.onSelect,
                      onFavorite: _toggleFavorite,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetTab extends StatelessWidget {
  const _SheetTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          height: 42,
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF07111F) : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryServerList extends StatelessWidget {
  const _CountryServerList({
    required this.servers,
    required this.selectedId,
    required this.favoriteIds,
    required this.onSelect,
    required this.onFavorite,
  });

  final List<ServerProfile> servers;
  final String? selectedId;
  final Set<String> favoriteIds;
  final ValueChanged<ServerProfile> onSelect;
  final Future<void> Function(String id) onFavorite;

  @override
  Widget build(BuildContext context) {
    final countries = <String, List<ServerProfile>>{};
    for (final server in servers) {
      countries.putIfAbsent(server.countryCode, () => []).add(server);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      children: countries.entries.map((entry) {
        final code = entry.key;
        final countryServers = entry.value;
        return Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF17263A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: ExpansionTile(
              initiallyExpanded: countryServers.any(
                (server) => server.id == selectedId,
              ),
              leading: Text(
                _flagEmoji(code),
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(
                code,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                '${countryServers.length} سرور',
                style: const TextStyle(color: Colors.white54),
              ),
              children: countryServers
                  .map(
                    (server) => _ServerTile(
                      server: server,
                      selected: server.id == selectedId,
                      favorite: favoriteIds.contains(server.id),
                      onSelect: onSelect,
                      onFavorite: onFavorite,
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _FlatServerList extends StatelessWidget {
  const _FlatServerList({
    required this.servers,
    required this.emptyText,
    required this.selectedId,
    required this.favoriteIds,
    required this.onSelect,
    required this.onFavorite,
  });

  final List<ServerProfile> servers;
  final String emptyText;
  final String? selectedId;
  final Set<String> favoriteIds;
  final ValueChanged<ServerProfile> onSelect;
  final Future<void> Function(String id) onFavorite;

  @override
  Widget build(BuildContext context) {
    if (servers.isEmpty) {
      return Center(
        child: Text(
          emptyText,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      children: servers
          .map(
            (server) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF17263A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: _ServerTile(
                server: server,
                selected: server.id == selectedId,
                favorite: favoriteIds.contains(server.id),
                onSelect: onSelect,
                onFavorite: onFavorite,
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _ServerTile extends StatelessWidget {
  const _ServerTile({
    required this.server,
    required this.selected,
    required this.favorite,
    required this.onSelect,
    required this.onFavorite,
  });

  final ServerProfile server;
  final bool selected;
  final bool favorite;
  final ValueChanged<ServerProfile> onSelect;
  final Future<void> Function(String id) onFavorite;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
      leading: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accent.withValues(alpha: selected ? .18 : .06),
          border: Border.all(
            color: selected ? accent : Colors.white24,
            width: selected ? 2 : 1,
          ),
        ),
        child: selected
            ? Icon(Icons.radio_button_checked, color: accent)
            : const Icon(Icons.radio_button_off, color: Colors.white54),
      ),
      title: Text(
        server.name,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        '${_engineName(server.engine)} · ${server.protocol}',
        style: const TextStyle(color: Colors.white54),
      ),
      trailing: IconButton(
        tooltip: favorite ? 'حذف از مورد علاقه' : 'افزودن به مورد علاقه',
        onPressed: () => onFavorite(server.id),
        icon: Icon(
          favorite ? Icons.star_rounded : Icons.star_border_rounded,
          color: favorite ? const Color(0xFFFFB84D) : Colors.white54,
        ),
      ),
      onTap: () => onSelect(server),
    );
  }
}

String _flagEmoji(String countryCode) {
  if (countryCode.length != 2) return '🌐';
  final codePoints = countryCode.toUpperCase().codeUnits
      .map((char) => char + 127397)
      .toList(growable: false);
  return String.fromCharCodes(codePoints);
}

String _engineName(VpnEngine engine) =>
    engine == VpnEngine.wireguard ? 'WireGuard' : 'Xray';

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
            label: const Text('تلاش دوباره'),
          ),
        ],
      );
}
