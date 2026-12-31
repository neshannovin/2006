import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shavix/ui/press.dart';
import 'package:shavix/core/store.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.init();
  });
  test('all activity combinations', () {
    expect(stations.length, 8);
    for (int i = 0; i < 8; i++) {
      expect(stations[i].scenes.length, 7);
      for (int j = 0; j < 7; j++) {
        final e = stations[i].scenes[j];
        expect(e.en.contains(e.key), true, reason: e.title);
        for (int k = 0; k < 7; k++) {
          final q = stationQuestions(i, k, j);
          expect(q.length, k == 6 ? 6 : 1);
          for (final item in q) {
            expect(item.correctText, isNotEmpty);
            expect(item.options.toSet().length, item.options.length);
          }
        }
      }
    }
  });
  testWidgets('booklet, reveal and notes at phone width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Directionality(
                textDirection: TextDirection.rtl, child: PressStrip(1)))));
    await tester.tap(find.text(stations[1].name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نمایش انگلیسی'));
    await tester.pumpAndSettle();
    expect(find.text(stations[1].scenes.first.en), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(TextField), 180,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'note');
    await tester.pump(const Duration(seconds: 3));
    expect(Store.p.getString('iran11_note_1_0'), 'note');
    expect(tester.takeException(), isNull);
  });
}
