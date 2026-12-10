import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:user_api_provider/providers/user_provider.dart';
import 'package:user_api_provider/screens/user_list_screen.dart';
import 'package:user_api_provider/services/api_service.dart';

void main() {
  group('Latihan 3 - context.select pada UserListScreen', () {
    final sampleUsersJson = [
      {
        'id': 1,
        'name': 'Leanne Graham',
        'username': 'Bret',
        'email': 'Sincere@april.biz',
        'address': {
          'street': 'Kulas Light',
          'suite': 'Apt. 556',
          'city': 'Gwenborough',
          'zipcode': '92998-3874',
          'geo': {'lat': '-37.3159', 'lng': '81.1496'},
        },
        'phone': '1-770-736-8031',
        'website': 'hildegard.org',
        'company': {
          'name': 'Romaguera-Crona',
          'catchPhrase': 'Multi-layered client-server neural-net',
          'bs': 'harness real-time e-markets',
        },
      },
    ];

    testWidgets('shows loading indicator then renders user list',
        (tester) async {
      final completer = Completer<http.Response>();
      final mockClient = MockClient((_) => completer.future);
      final provider = UserProvider(apiService: ApiService(client: mockClient));

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserListScreen()),
        ),
      );

      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat data...'), findsOneWidget);

      completer.complete(http.Response(jsonEncode(sampleUsersJson), 200));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Leanne Graham'), findsOneWidget);
    });

    testWidgets('shows error state and retries successfully', (tester) async {
      int callCount = 0;
      final mockClient = MockClient((_) async {
        callCount++;
        if (callCount == 1) {
          return http.Response('Error', 500);
        }
        return http.Response(jsonEncode(sampleUsersJson), 200);
      });
      final provider = UserProvider(apiService: ApiService(client: mockClient));

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserListScreen()),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Terjadi Kesalahan'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Leanne Graham'), findsOneWidget);
    });
  });
}
