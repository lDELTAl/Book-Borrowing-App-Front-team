import 'package:delta/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens the welcome screen and navigates to user login',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Borrow Books Easily'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('User Login'), findsOneWidget);
  });
}
