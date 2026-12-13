import 'dart:async';
import 'dart:convert';

import 'package:flutter_v2ray_client/flutter_v2ray.dart';
import 'package:flutter_wireguard_tunnel/flutter_wireguard_tunnel.dart';

enum VpnConnectionState { disconnected, connecting, connected, error }

class VpnService {
  VpnService._() : _xray = V2ray(onStatusChanged: _publishXrayStatus);

  static final VpnService instance = VpnService._();
  static final WireGuardTunnel _wireGuard = WireGuardTunnel();
  static final StreamController<VpnConnectionState> _states =
      StreamController<VpnConnectionState>.broadcast();
  static bool _wireGuardActive = false;
  static bool _initialized = false;
  static Future<void>? _initializing;
  static VpnConnectionState _currentState = VpnConnectionState.disconnected;

  final V2ray _xray;
  bool _attemptInProgress = false;

  Stream<VpnConnectionState> get stateChanges => _states.stream;
  VpnConnectionState get currentState => _currentState;

  static void _setState(VpnConnectionState state) {
    _currentState = state;
    if (!_states.isClosed) _states.add(state);
  }

  static void _publishXrayStatus(V2RayStatus status) {
    switch (status.state.toString().toUpperCase()) {
      case 'CONNECTED':
        _setState(VpnConnectionState.connected);
        break;
      case 'CONNECTING':
        _setState(VpnConnectionState.connecting);
        break;
      case 'DISCONNECTED':
        if (!_wireGuardActive) _setState(VpnConnectionState.disconnected);
        break;
      default:
        break;
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    final pending = _initializing;
    if (pending != null) {
      await pending;
      return;
    }
    final initialization = _xray.initialize(
      notificationIconResourceType: 'mipmap',
      notificationIconResourceName: 'ic_launcher',
    );
    _initializing = initialization;
    try {
      await initialization;
      _initialized = true;
    } finally {
      _initializing = null;
    }
  }

  Future<void> connect({
    required String profile,
    required String remark,
    required bool wireguard,
  }) async {
    if (_attemptInProgress) throw const VpnConnectionBusyException();
    _attemptInProgress = true;
    _setState(VpnConnectionState.connecting);
    try {
      await initialize();
      if (wireguard) {
        await _connectWireGuard(profile);
      } else {
        await _connectXray(profile, remark);
      }
    } catch (_) {
      _setState(VpnConnectionState.error);
      rethrow;
    } finally {
      _attemptInProgress = false;
    }
  }

  Future<void> _connectWireGuard(String profile) async {
    await _stopOtherEngine(wireguard: true);
    final config = WireGuardConfig.parse(profile);
    if (!await _wireGuard.prepare()) throw const VpnPermissionException();
    try {
      await _wireGuard.start(config).timeout(const Duration(seconds: 30));
      if (await _wireGuard.state() != WireGuardState.up) {
        throw const VpnConnectionException();
      }
      _wireGuardActive = true;
      _setState(VpnConnectionState.connected);
    } catch (_) {
      try {
        await _wireGuard.stop();
      } catch (_) {}
      _wireGuardActive = false;
      rethrow;
    }
  }

  Future<void> _connectXray(String profile, String remark) async {
    await _stopOtherEngine(wireguard: false);
    if (!await _xray.requestPermission()) throw const VpnPermissionException();

    final config = _toXrayConfig(profile);
    final connected = Completer<void>();
    final seenConnecting = Completer<void>()..complete();
    final subscription = stateChanges.listen((state) {
      if (state == VpnConnectionState.connecting &&
          !seenConnecting.isCompleted) {
        seenConnecting.complete();
      } else if (state == VpnConnectionState.connected &&
          !connected.isCompleted) {
        connected.complete();
      } else if (state == VpnConnectionState.disconnected &&
          seenConnecting.isCompleted &&
          !connected.isCompleted) {
        connected.completeError(const VpnConnectionException());
      }
    });

    try {
      await _xray.startV2Ray(
        remark: remark,
        config: config,
        blockedApps: null,
        bypassSubnets: null,
        proxyOnly: false,
        notificationDisconnectButtonName: 'DISCONNECT',
      );
      await connected.future.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      await _stopXrayPreservingError();
      throw const VpnConnectionTimeoutException();
    } catch (_) {
      await _stopXrayPreservingError();
      rethrow;
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> _stopOtherEngine({required bool wireguard}) async {
    if (wireguard) {
      await _xray.stopV2Ray();
      return;
    }
    if (_wireGuardActive || await _wireGuard.state() == WireGuardState.up) {
      await _wireGuard.stop();
      _wireGuardActive = false;
    }
  }

  String _toXrayConfig(String profile) {
    final value = profile.trim();
    if (value.isEmpty) {
      throw const FormatException('VPN profile is empty');
    }
    if (value.contains('://')) {
      return V2ray.parseFromURL(value).getFullConfiguration();
    }
    final parsed = jsonDecode(value);
    if (parsed is! Map<String, dynamic>) {
      throw const FormatException(
        'Xray profile must be JSON or a supported share link',
      );
    }
    return value;
  }

  Future<void> _stopXrayPreservingError() async {
    try {
      await _xray.stopV2Ray();
    } catch (_) {}
  }

  Future<void> disconnect() async {
    _setState(VpnConnectionState.connecting);
    try {
      await initialize();
      if (_wireGuardActive || await _wireGuard.state() == WireGuardState.up) {
        await _wireGuard.stop();
        _wireGuardActive = false;
      } else {
        await _xray.stopV2Ray();
      }
      _setState(VpnConnectionState.disconnected);
    } catch (_) {
      _setState(VpnConnectionState.error);
      rethrow;
    }
  }
}

class VpnPermissionException implements Exception {
  const VpnPermissionException();
}

class VpnConnectionBusyException implements Exception {
  const VpnConnectionBusyException();
}

class VpnConnectionException implements Exception {
  const VpnConnectionException();
}

class VpnConnectionTimeoutException implements Exception {
  const VpnConnectionTimeoutException();
}
