import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:user_api_provider/providers/user_provider.dart';
import 'package:user_api_provider/screens/user_detail_screen.dart';
import 'package:user_api_provider/screens/user_list_screen.dart';
import 'package:user_api_provider/services/api_service.dart';

void main() {
  group('Latihan 4 - UserDetailScreen', () {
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

    testWidgets(
        'navigates from UserCard to UserDetailScreen and displays full details',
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

      await tester.tap(find.text('Leanne Graham'));
      await tester.pumpAndSettle();

      expect(find.byType(UserDetailScreen), findsOneWidget);
      expect(find.text('Kulas Light'), findsOneWidget);
      expect(find.text('Gwenborough'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('-37.3159'), 200);
      expect(find.text('-37.3159'), findsOneWidget);
      expect(find.text('81.1496'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Romaguera-Crona'), 200);
      expect(find.text('Romaguera-Crona'), findsOneWidget);
    });
  });
}
