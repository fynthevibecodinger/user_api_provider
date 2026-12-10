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
  group('Latihan 2 - Pencarian User', () {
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
      {
        'id': 2,
        'name': 'Ervin Howell',
        'username': 'Antonette',
        'email': 'Shanna@melissa.tv',
        'address': {
          'street': 'Victor Plains',
          'suite': 'Suite 879',
          'city': 'Wisokyburgh',
          'zipcode': '90566-7771',
          'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
        },
        'phone': '010-692-6593',
        'website': 'anastasia.net',
        'company': {
          'name': 'Deckow-Crist',
          'catchPhrase': 'Proactive didactic contingency',
          'bs': 'synergize scalable supply-chains',
        },
      },
    ];

    test('UserProvider filters users by name and email', () async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(sampleUsersJson), 200),
      );
      final provider = UserProvider(apiService: ApiService(client: mockClient));
      await provider.fetchUsers();

      expect(provider.filteredUsers, hasLength(2));

      provider.setSearchQuery('leanne');
      expect(provider.filteredUsers, hasLength(1));
      expect(provider.filteredUsers.first.name, 'Leanne Graham');

      provider.setSearchQuery('melissa.tv');
      expect(provider.filteredUsers, hasLength(1));
      expect(provider.filteredUsers.first.name, 'Ervin Howell');

      provider.setSearchQuery('');
      expect(provider.filteredUsers, hasLength(2));
    });

    testWidgets('UserListScreen filters users in real-time via TextField',
        (tester) async {
      final mockClient = MockClient(
        (_) async => http.Response(jsonEncode(sampleUsersJson), 200),
      );
      final provider = UserProvider(apiService: ApiService(client: mockClient));

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>.value(
          value: provider,
          child: const MaterialApp(home: UserListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Leanne Graham'), findsOneWidget);
      expect(find.text('Ervin Howell'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'melissa');
      await tester.pump();

      expect(find.text('Leanne Graham'), findsNothing);
      expect(find.text('Ervin Howell'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(find.text('Leanne Graham'), findsOneWidget);
      expect(find.text('Ervin Howell'), findsOneWidget);
    });
  });
}
