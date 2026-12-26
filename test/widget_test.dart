import 'package:delta/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delta/ core/storage/token_storage.dart';

class _EmptyTokenStorage extends TokenStorage {
  @override
  Future<String?> readToken() async => null;
}

void main() {
  testWidgets('app opens the welcome screen and navigates to user login',
      (tester) async {
    await tester.pumpWidget(MyApp(tokenStorage: _EmptyTokenStorage()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Borrow Books Easily'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('User Login'), findsOneWidget);
  });
}
