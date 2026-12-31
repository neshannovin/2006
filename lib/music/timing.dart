import 'music_data.dart';

String normalizeSong(String s) => s
    .toLowerCase()
    .replaceAll('ي', 'ی')
    .replaceAll('ك', 'ک')
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[^a-z0-9آ-ی]'), '');

/// Enhanced LRC uses angle brackets for word starts; a trailing tag ends the last word.
List<MusicLyricLine> parseSongLrc(String input, double duration) {
  final lineTag = RegExp(r'\[(\d{1,3}):([0-5]\d)(?:[.:](\d{1,3}))?\]');
  final wordTag = RegExp(r'<(\d{1,3}):([0-5]\d)(?:[.:](\d{1,3}))?>');
  final offset = (int.tryParse(
              RegExp(r'\[offset:\s*([+-]?\d+)\]', caseSensitive: false)
                      .firstMatch(input)
                      ?.group(1) ??
                  '0') ??
          0) /
      1000;
  double seconds(RegExpMatch m) =>
      int.parse(m[1]!) * 60 +
      int.parse(m[2]!) +
      double.parse('0.' + (m[3] ?? '0')) -
      offset;
  final entries = <({double start, String body})>[];
  for (final raw in input.split('\n')) {
    final text = raw.replaceAll(lineTag, '').trim();
    if (text.isEmpty) continue;
    for (final tag in lineTag.allMatches(raw)) {
      final time = seconds(tag);
      if (time < -.25 || time >= duration)
        throw const FormatException('زمان بیرون از آهنگ');
      entries.add((start: time < 0 ? 0.0 : time, body: text));
    }
  }
  entries.sort((a, b) => a.start.compareTo(b.start));
  if (entries.isEmpty) throw const FormatException('زمانی پیدا نشد');
  final result = <MusicLyricLine>[];
  for (final (i, row) in entries.indexed) {
    var end = i + 1 < entries.length ? entries[i + 1].start : duration;
    if (row.start >= end) throw const FormatException('زمان تکراری');
    final tags = wordTag.allMatches(row.body).toList();
    final words = <MusicLyricWord>[];
    if (tags.isNotEmpty) {
      final prefix = row.body.substring(0, tags.first.start).trim();
      if (prefix.isNotEmpty)
        words.add(MusicLyricWord(
            text: prefix, start: row.start, end: seconds(tags.first)));
      for (final (j, tag) in tags.indexed) {
        final next = j + 1 < tags.length ? tags[j + 1] : null;
        final start = seconds(tag), stop = next == null ? end : seconds(next);
        final token = row.body.substring(tag.end, next?.start).trim();
        if (start < row.start - .001 ||
            stop > end + .001 ||
            stop < start ||
            token.isNotEmpty && start >= stop)
          throw const FormatException('مرز واژه نامعتبر است');
        if (token.isEmpty && next == null) {
          end = start;
          break;
        }
        if (token.isNotEmpty)
          words.add(MusicLyricWord(text: token, start: start, end: stop));
      }
    }
    final text = row.body
        .replaceAll(wordTag, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty || end <= row.start)
      throw const FormatException('خط خالی');
    result.add(
        MusicLyricLine(text: text, start: row.start, end: end, words: words));
  }
  return result;
}

class SongClock {
  final MusicTrack track;
  final List<double> starts;
  final Map<String, double> manual;
  SongClock(this.track, this.starts, this.manual);
  double end(int i) {
    final l = track.lyrics[i];
    final cap = i + 1 < starts.length ? starts[i + 1] : track.duration;
    final shifted = l.end + starts[i] - l.start;
    if (shifted <= starts[i] || shifted > cap) return cap;
    return shifted;
  }

  double? word(int i, int j) {
    final l = track.lyrics[i];
    if (j < 0) return null;
    final value = manual['$i:$j'];
    if (value != null) return value;
    if (j >= l.words.length || !l.words[j].hasTiming) return null;
    return l.words[j].start! + starts[i] - l.start;
  }

  bool canSetWord(int i, int j, double t) {
    if (i < 0 ||
        i >= starts.length ||
        j < 0 ||
        !t.isFinite ||
        t < starts[i] ||
        t >= end(i)) return false;
    final l = track.lyrics[i];
    final count = l.words.isEmpty
        ? l.text.trim().split(RegExp(r'\s+')).length
        : l.words.length;
    if (j >= count) return false;
    for (var k = 0; k < count; k++) {
      final other = word(i, k);
      if (other != null && (k < j && other >= t || k > j && other <= t))
        return false;
    }
    return true;
  }

  Iterable<({int line, int index, double time, String text})>
      get pending sync* {
    for (final (i, l) in track.lyrics.indexed) {
      for (final (j, w) in l.words.indexed) {
        if (!w.approximate || manual.containsKey('$i:$j')) continue;
        final t = word(i, j);
        if (t != null && t >= starts[i] && t < end(i)) {
          yield (line: i, index: j, time: t, text: w.text);
        }
      }
    }
  }

  int lineAt(double t) {
    int a = 0, b = starts.length;
    while (a < b) {
      final m = (a + b) ~/ 2;
      if (starts[m] <= t) {
        a = m + 1;
      } else {
        b = m;
      }
    }
    return a > 0 && t < end(a - 1) ? a - 1 : -1;
  }

  int wordAt(int i, double time) {
    if (i < 0 || i >= starts.length || time < starts[i] || time >= end(i))
      return -1;
    final l = track.lyrics[i];
    final n = l.words.isEmpty
        ? l.text.trim().split(RegExp(r'\s+')).length
        : l.words.length;
    for (int j = n - 1; j >= 0; j--) {
      final start = word(i, j);
      if (start == null || start > time) continue;
      final next = word(i, j + 1) ?? end(i);
      final stop =
          manual.containsKey('$i:$j') || manual.containsKey('$i:${j + 1}')
              ? next
              : l.words[j].end! + starts[i] - l.start;
      return time < stop && time < next ? j : -1;
    }
    return -1;
  }
}
