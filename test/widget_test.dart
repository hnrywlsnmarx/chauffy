import 'package:chauffy/app.dart';
import 'package:chauffy/features/shift/shift_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on shift page', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChauffyApp()));
    await tester.pumpAndSettle();

    expect(find.byType(ShiftPage), findsOneWidget);
  });
}
