import 'package:flutter_test/flutter_test.dart';
import 'package:konum_uygulamasi/main.dart';

void main() {
  testWidgets('welcome screen shows the existing entry actions', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Konumların,\nher zaman yanında.'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Yeni Hesap Oluştur'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });
}
