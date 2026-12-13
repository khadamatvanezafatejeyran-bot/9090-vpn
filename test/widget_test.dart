import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vpn_9090/main.dart';
import 'package:vpn_9090/services/api_service.dart';

void main() {
  testWidgets('home screen loads server list and exposes VPN controls', (
    tester,
  ) async {
    final api = ApiService(
      client: MockClient((_) async => http.Response('[]', 200)),
      baseUri: Uri.parse('https://api.example'),
    );

    await tester.pumpWidget(MaterialApp(home: HomePage(api: api)));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('9090 VPN'),
      ),
      findsOneWidget,
    );
    expect(find.text('آمادهٔ اتصال'), findsOneWidget);
    expect(find.text('فعلاً سروری در پنل فعال نشده است.'), findsOneWidget);
  });
}
