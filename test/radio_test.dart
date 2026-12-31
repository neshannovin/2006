import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shavix/ui/radio.dart';
import 'package:shavix/core/store.dart';
import 'package:shavix/music/music_data.dart';
import 'package:shavix/music/timing.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'theme': 'space'});
    await Store.init();
  });
  test('migrate legacy theme', () {
    expect(Store.theme.value, 'iran');
    expect(Store.dark.value, true);
  });
  test('vocal entries, pauses and reprise', () async {
    final tracks = await MusicCatalog.load();
    SongClock clock(int i) =>
        SongClock(tracks[i], tracks[i].lyrics.map((e) => e.start).toList(), {});
    for (final i in [21, 22, 23, 24, 25]) {
      final timing = clock(i);
      for (final (j, line) in tracks[i].lyrics.indexed) {
        for (final (k, word) in line.words.indexed) {
          final mid = (word.start! + word.end!) / 2;
          expect(timing.lineAt(mid), j);
          expect(timing.wordAt(j, mid), k);
        }
      }
    }
    expect(clock(21).lineAt(69), -1);
    expect(clock(21).lineAt(73), 0);
    expect(clock(21).lineAt(125), -1);
    expect(clock(21).lineAt(192), -1);
    expect(clock(21).lineAt(213), 20);
    expect(clock(22).lineAt(339), -1);
    expect(clock(23).lineAt(55), 4);
    expect(clock(24).lineAt(80), 16);
    expect(clock(25).lineAt(99), -1);
  });
  for (final width in [320.0, 1000.0]) {
    testWidgets('tuner at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      int tab = 0;
      await tester.pumpWidget(MaterialApp(
          home: IranBackdrop(
              child: Scaffold(
                  body: Directionality(
                      textDirection: TextDirection.rtl,
                      child: RadioHome((t) => tab = t, classic: () {}))))));
      await tester.tap(find.text('دههٔ ۵۰'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تماشاخانهٔ سریال'));
      expect(tab, 2);
      await tester.tap(find.text('دههٔ ۶۰'));
      await tester.pumpAndSettle();
      expect(find.text('استودیوی گفتار'), findsOneWidget);
      await tester.pump(const Duration(seconds:3));expect(tester.takeException(), isNull);
    });
  }
}
