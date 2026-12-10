import 'package:flutter_test/flutter_test.dart';
import 'package:user_api_provider/main.dart';

void main() {
  testWidgets('MyApp renders UserListScreen smoke test', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Daftar Pengguna'), findsOneWidget);
    expect(find.text('Force Refresh'), findsOneWidget);

    await tester.pumpAndSettle();
  });
}
