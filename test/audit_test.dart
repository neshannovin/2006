import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shavix/core/store.dart';
import 'package:shavix/music/music_data.dart';
import 'package:shavix/music/music_service.dart';
import 'package:shavix/music/timing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.init();
  });
  test('manual edits respect silence and adjacent default timestamps',
      () async {
    final t = (await MusicCatalog.load()).first.withLines(
        parseSongLrc('[00:01]<00:01>one <00:02>two<00:03>\n[00:10]three', 20),
        'lrc');
    final c = SongClock(t, [1, 10], {'0:1': 2.1});
    expect(c.lineAt(3.1), -1);
    expect(c.wordAt(0, 3.1), -1);
    expect(c.canSetWord(0, 1, 1), isFalse);
    expect(c.canSetWord(0, 1, 1.8), isTrue);
    expect(c.canSetWord(0, 0, 2.2), isFalse);
    expect(c.canSetWord(0, 1, 3), isFalse);
  });
  test('import keeps the review flag on the remaining ambiguous line',
      () async {
    final t = (await MusicCatalog.load()).firstWhere((t) => t.id == 'pishe_to');
    final lines = t.lyrics.where((l) => l.review).toList();
    expect(lines.length, 1);
    await MusicProgress.replaceTiming(
        t, '[00:01]${lines.first.text}\n[00:06]${lines.last.text}');
    final rows = MusicProgress.effective(t).lyrics;
    expect(rows.length, 2);
    expect(rows.every((l) => l.review), isTrue);
  });
  test('audio gaps and punctuation in the revised catalog', () async {
    final tracks = await MusicCatalog.load();
    final t = tracks.firstWhere((t) => t.id == 'eyde_emsal');
    final clock = SongClock(t, MusicProgress.syncStarts(t), {});
    expect(clock.lineAt(95), -1);
    expect(clock.lineAt(113.6), 17);
    for (final track in tracks) {
      for (final row in track.lyrics) {
        expect(
            row.words
                .every((w) => RegExp(r'[a-zA-Z0-9آ-ی۰-۹]').hasMatch(w.text)),
            isTrue,
            reason: track.id);
        expect(row.words.first.start, row.start);
        expect(row.words.last.end, row.end);
      }
    }
  });
  test('review queue skips saved edits and covers all flagged words', () async {
    final tracks = await MusicCatalog.load();
    expect(tracks.length, 37);
    var n = 0;
    for (final t in tracks) {
      final c = SongClock(t, MusicProgress.syncStarts(t), {});
      final q = c.pending.toList();
      n += q.length;
      if (q.isEmpty) continue;
      final a = q.first;
      c.manual['${a.line}:${a.index}'] = a.time;
      expect(c.pending.length, q.length - 1);
    }
    expect(n, 1543);
  });
}
