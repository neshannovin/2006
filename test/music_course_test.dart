import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shavix/core/store.dart';
import 'package:shavix/data/vocab.dart';
import 'package:shavix/music/music_data.dart';
import 'package:shavix/music/music_ui.dart';
import 'package:shavix/music/music_service.dart';
import 'package:shavix/music/timing.dart';
import 'package:shavix/ui/noir.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.init();
  });
  test('enhanced lyrics, breaks, multiple timestamps and override removal',
      () async {
    final original = (await MusicCatalog.load()).first;
    const src =
        '[00:01.25]<00:01.25>one <00:01.600>two<00:02.50>\n[00:04.00][00:08.0]صبح زیبا';
    await MusicProgress.replaceTiming(original, src);
    final t = MusicProgress.effective(original);
    expect(t.lyrics.length, 3);
    final clock = SongClock(t, MusicProgress.syncStarts(t), {});
    expect(clock.lineAt(.5), -1);
    expect(clock.lineAt(1.25), 0);
    expect(clock.wordAt(0, 1.599), 0);
    expect(clock.wordAt(0, 1.6), 1);
    expect(clock.lineAt(2.5), -1);
    expect(clock.lineAt(8.01), 2);
    expect(() => parseSongLrc('[00:01]<00:04>bad <00:02>order', 8),
        throwsFormatException);
    await MusicProgress.replaceTiming(t, null);
    expect(MusicProgress.effective(original), same(original));
  });
  testWidgets('all 37 tracks have bilingual learning activities',
      (tester) async {
    await tester.runAsync(() async {
      await Vocab.load();
      final tracks = await MusicCatalog.load();
      for (final t in tracks) {
        final translated = MusicProgress.translations(t);
        for (int mode = 0; mode < songModes.length; mode++) {
          final questions = songQuestions(t, translated, mode, seed: 42);
          expect(questions, isNotEmpty, reason: t.id + ' mode $mode');
          for (final q in questions) {
            expect(q.item.correctText, isNotEmpty);
            expect(q.line, inInclusiveRange(0, t.lyrics.length - 1));
          }
        }
      }
    });
    expect(tester.takeException(), isNull);
  });
  testWidgets('dark home and library at phone width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(340, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
            body: Directionality(
                textDirection: TextDirection.rtl, child: NoirHome((_) {})))));
    await tester.pumpAndSettle();
    expect(find.text('کتابخانه'), findsOneWidget);
    await tester.tap(find.text('کتابخانه'));
    await tester.pumpAndSettle();
    expect(find.text('جهان موسیقی'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
