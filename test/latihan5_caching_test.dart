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
  group('Latihan 5 - Caching Sederhana & Force Refresh', () {
    Map<String, dynamic> buildUserJson(int id, String name) => {
          'id': id,
          'name': name,
          'username': 'user$id',
          'email': 'user$id@example.com',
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
        };

    test('fetchUsers caches loaded data and skips redundant API calls',
        () async {
      int requestCount = 0;
      final mockClient = MockClient((_) async {
        requestCount++;
        return http.Response(
          jsonEncode([buildUserJson(1, 'User Awal')]),
          200,
        );
      });

      final provider = UserProvider(apiService: ApiService(client: mockClient));
      expect(provider.isDataLoaded, isFalse);

      await provider.fetchUsers();
      expect(requestCount, 1);
      expect(provider.isDataLoaded, isTrue);
      expect(provider.users.first.name, 'User Awal');

      // Panggil fetchUsers() lagi tanpa forceRefresh -> tidak boleh hit API
      await provider.fetchUsers();
      expect(requestCount, 1);

      // Panggil dengan forceRefresh: true -> harus hit API lagi
      await provider.fetchUsers(forceRefresh: true);
      expect(requestCount, 2);
    });

    testWidgets('Force Refresh button reloads data from API', (tester) async {
      int requestCount = 0;
      final mockClient = MockClient((_) async {
        requestCount++;
        final name = requestCount == 1 ? 'Leanne Graham' : 'Leanne Updated';
        return http.Response(
          jsonEncode([buildUserJson(1, name)]),
          200,
        );
      });

      final provider = UserProvider(apiService: ApiService(client: mockClient));

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserListScreen()),
        ),
      );

      await tester.pumpAndSettle();
      expect(requestCount, 1);
      expect(find.text('Cache aktif'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsOneWidget);

      await tester.tap(find.text('Force Refresh'));
      await tester.pumpAndSettle();

      expect(requestCount, 2);
      expect(find.text('Leanne Updated'), findsOneWidget);
    });
  });
}
