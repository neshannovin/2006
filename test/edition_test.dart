import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shavix/core/store.dart';
import 'package:shavix/music/music_data.dart';
import 'package:shavix/music/music_ui.dart';
import 'package:shavix/ui/pages.dart';
import 'package:shavix/ui/dial.dart';
import 'package:shavix/classroom/desk.dart';
import 'dart:ui' as ui;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.init();
  });
  test('37 decodable covers and bounded translation links', () async {
    final tracks = await MusicCatalog.load();
    expect(tracks.length, 37);
    for (final t in tracks) {
      final data = await rootBundle.load('assets/music/covers/${t.id}.jpg');
      final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          targetWidth: 80);
      final frame = await codec.getNextFrame();
      expect(frame.image.height, greaterThan(0), reason: t.id);
      frame.image.dispose();
      codec.dispose();
      for (final l in t.lyrics) {
        expect(l.links.length, l.words.length);
        final count = l.translation.trim().split(RegExp(r'\s+')).length;
        for (final row in l.links) {
          expect(
              row.isNotEmpty && row.every((j) => j >= 0 && j < count), isTrue,
              reason: t.id);
        }
      }
    }
  });
  testWidgets('tap reads word and double tap reads translation once',
      (t) async {
    final calls = <String>[];
    const line = MusicLyricLine(
        text: 'سلام دنیا',
        translation: 'Hello world',
        start: 0,
        end: 1,
        links: [
          [0],
          [1]
        ]);
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MeaningLine(
                line: line,
                translation: line.translation,
                activeWord: 1,
                direction: TextDirection.ltr,
                speak: calls.add))));
    expect(t.widget<Text>(find.text('world')).style!.color,
        isNot(t.widget<Text>(find.text('Hello')).style!.color));
    await t.tap(find.text('world'));
    await t.pump(const Duration(milliseconds: 380));
    expect(calls, ['world']);
    await t.tap(find.text('Hello'));
    await t.pump(const Duration(milliseconds: 85));
    await t.tap(find.text('Hello'));
    await t.pump(const Duration(milliseconds: 420));
    expect(calls, ['world', 'Hello world']);
  });
  testWidgets('radio search, notes and intro on small screens', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => t.binding.setSurfaceSize(null));
    Widget wrap(Widget page) => MaterialApp(
        home: Scaffold(
            body:
                Directionality(textDirection: TextDirection.rtl, child: page)));
    await t.pumpWidget(wrap(Onboarding(onDone: () {})));
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('بعدی'));
      await t.pumpAndSettle();
    }
    expect(find.text('کارت عضویت رادیو'), findsOneWidget);
    await t.pumpWidget(wrap(const LessonDesk(room: 'demo')));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'my note');
    await t.pumpAndSettle();
    expect(Store.p.getString('lesson14_${Store.uid}_demo'), 'my note');
    await t.pumpWidget(wrap(SingleChildScrollView(child: Dial((_) {}))));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'photograph');
    await t.pumpAndSettle();
    expect(find.byType(MusicArtwork), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(t.takeException(), isNull);
  });
}
