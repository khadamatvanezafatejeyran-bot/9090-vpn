import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_9090/models/server_profile.dart';

void main() {
  group('ServerProfile', () {
    test('parses public metadata without profile contents', () {
      final profile = ServerProfile.fromJson({
        'id': 'server-1',
        'name': 'Germany',
        'countryCode': 'DE',
        'engine': 'xray',
        'protocol': 'vless',
      });

      expect(profile.engine, VpnEngine.xray);
      expect(profile.config, isNull);
    });

    test('requires profile content on the just-in-time response', () {
      expect(
        () => ServerProfile.fromJson({
          'id': 'server-1',
          'name': 'Germany',
          'countryCode': 'DE',
          'engine': 'wireguard',
          'protocol': 'wireguard',
        }, withConfig: true),
        throwsFormatException,
      );
    });

    test('rejects unknown engine and malformed country code', () {
      expect(
        () => ServerProfile.fromJson({
          'id': 'server-1',
          'name': 'Germany',
          'countryCode': 'DE',
          'engine': 'unknown',
          'protocol': 'vless',
        }),
        throwsFormatException,
      );
      expect(
        () => ServerProfile.fromJson({
          'id': 'server-1',
          'name': 'Germany',
          'countryCode': 'DEU',
          'engine': 'xray',
          'protocol': 'vless',
        }),
        throwsFormatException,
      );
    });
  });
}
