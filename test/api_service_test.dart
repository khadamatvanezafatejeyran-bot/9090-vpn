import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vpn_9090/models/server_profile.dart';
import 'package:vpn_9090/services/api_service.dart';

void main() {
  group('ApiService', () {
    test(
      'loads public server metadata without requesting private profiles',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/v1/servers');
          expect(request.headers['cache-control'], 'no-store');
          return http.Response(
            jsonEncode([
              {
                'id': 'server-1',
                'name': 'Germany',
                'countryCode': 'DE',
                'engine': 'xray',
                'protocol': 'vless',
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        });
        final api = ApiService(
          client: client,
          baseUri: Uri.parse('https://api.example'),
        );

        final servers = await api.fetchServers();

        expect(servers.single.engine, VpnEngine.xray);
        expect(servers.single.config, isNull);
      },
    );

    test('fetches a profile only for a selected server', () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          endsWith('/api/v1/servers/server%2F1/profile'),
        );
        return http.Response(
          jsonEncode({
            'id': 'server/1',
            'name': 'WireGuard',
            'countryCode': 'DE',
            'engine': 'wireguard',
            'protocol': 'wireguard',
            'config': '[Interface]\\nPrivateKey = hidden',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final api = ApiService(
        client: client,
        baseUri: Uri.parse('https://api.example'),
      );

      final profile = await api.fetchProfile('server/1');

      expect(profile.engine, VpnEngine.wireguard);
      expect(profile.config, contains('PrivateKey'));
    });

    test('turns unavailable service errors into a user-safe message', () async {
      final client = MockClient((_) async => http.Response('{}', 503));
      final api = ApiService(
        client: client,
        baseUri: Uri.parse('https://api.example'),
      );

      await expectLater(api.fetchServers(), throwsA(isA<ApiException>()));
    });
  });
}
