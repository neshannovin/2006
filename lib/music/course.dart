part of 'music_ui.dart';

bool persianText(String s) => RegExp(r'[آ-ی]').hasMatch(s);

const songModes = [
  (Icons.lyrics_outlined, 'معنی خط', 'گزینهٔ هم‌معنی را پیدا کن'),
  (Icons.hearing_rounded, 'دیکتهٔ انگلیسی', 'خوانش آموزشی را بشنو و بنویس'),
  (Icons.reorder_rounded, 'ترتیب کلمات', 'جمله را از روی معنی بساز'),
  (Icons.space_bar_rounded, 'جای خالی', 'کلمهٔ حذف‌شده را پیدا کن'),
  (
    Icons.record_voice_over_outlined,
    'سایه‌خوانی',
    'با آوا یا میکروفون تکرار کن'
  ),
  (Icons.compare_arrows_rounded, 'درست یا نادرست', 'متن و ترجمه را مقایسه کن'),
  (Icons.style_rounded, 'آزمون واژه‌ها', 'معنی واژه در فرهنگ شاویکس'),
  (Icons.timer_outlined, 'آزمون جامع', 'تا ۱۲ پرسش • ۳ دقیقه'),
  (
    Icons.headphones_rounded,
    'صدای خواننده',
    'قطعه را بشنو و خط درست را پیدا کن'
  ),
];

typedef SongQuestion = ({int line, int mode, QItem item});

List<SongQuestion> songQuestions(
    MusicTrack track, List<String> translations, int mode,
    {int? seed, Set<int>? only}) {
  final r = Random(seed);
  final rows = <({String en, String fa, int i})>[];
  final used = <String>{};
  for (final (i, line) in track.lyrics.indexed) {
    if (line.review) continue;
    final fa = persianText(line.text);
    final enText = (fa ? translations[i] : line.text).trim();
    final faText = (fa ? line.text : translations[i]).trim();
    if (!RegExp('[a-zA-Z]').hasMatch(enText) ||
        !persianText(faText) ||
        !used.add(enText.toLowerCase())) continue;
    rows.add((en: enText, fa: faText, i: i));
  }
  final all = <SongQuestion>[];
  final pool = rows
      .expand((e) => TextMatch.words(e.en))
      .where((w) => w.length > 2)
      .toSet()
      .toList()
    ..shuffle(r);
  final vocab = <String, String>{};
  if (mode == 6 || mode == 7) {
    final saved = MusicProgress.savedWords();
    for (final w in pool) {
      final meaning =
          MusicProgress.wordMeaning(track, w, sourceLanguage: 'en') ??
              saved[w] ??
              Vocab.lookup(w);
      if (meaning != null && persianText(meaning)) vocab[w] = meaning;
    }
  }
  rows.shuffle(r);
  for (final e in rows) {
    if (only != null && !only.contains(e.i)) continue;
    final words = TextMatch.words(e.en);
    if (words.isEmpty || words.length > 24) continue;
    final others = rows
        .where((a) => a.fa != e.fa && a.en != e.en)
        .map((a) => a.fa)
        .toSet()
        .toList()
      ..shuffle(r);
    final explain = e.en + '\n' + e.fa;
    void add(int k, QItem q) {
      if (mode == k || mode == 7) all.add((line: e.i, mode: k, item: q));
    }

    if (others.length >= 3) {
      final faSource = persianText(track.lyrics[e.i].text);
      final distract = rows
          .where((a) =>
              a.i != e.i && persianText(track.lyrics[a.i].text) == faSource)
          .map((a) => track.lyrics[a.i].text)
          .where((s) => s != track.lyrics[e.i].text)
          .toSet()
          .toList()
        ..shuffle(r);
      if (distract.length >= 3)
        add(
            8,
            QItem.mcq(
                sub: 'این بخش را بشنو. خواننده کدام خط را می‌خواند؟',
                opts: [track.lyrics[e.i].text, ...distract.take(3)],
                optionsEn: !faSource,
                r: r,
                explain: explain));
      add(
          0,
          QItem.mcq(
              prompt: e.en,
              sub: 'معنی این عبارت در متن آهنگ چیست؟',
              opts: [e.fa, ...others.take(3)],
              optionsEn: false,
              r: r,
              explain: explain));
      final right = r.nextBool();
      add(
          5,
          QItem.mcq(
              prompt: e.en,
              sub: right ? e.fa : others.first,
              opts: right ? ['درست', 'نادرست'] : ['نادرست', 'درست'],
              optionsEn: false,
              r: r,
              explain: explain));
    }
    if (words.length <= 14) {
      add(
          1,
          QItem(
              audio: e.en,
              sub: 'به خوانش انگلیسی گوش کن و بنویس',
              accept: [e.en],
              explain: explain));
      add(4, QItem(speak: e.en, sub: 'بلند تکرار کن', explain: explain));
      if (words.length >= 3)
        add(
            2,
            QItem(
                prompt: e.fa,
                promptEn: false,
                tiles: true,
                accept: [e.en],
                sub: 'جملهٔ انگلیسی را بساز',
                explain: explain));
    }
    final tokens = RegExp(r"[A-Za-z][A-Za-z'-]{2,}").allMatches(e.en).toList()
      ..shuffle(r);
    if (tokens.isNotEmpty) {
      final x = tokens.first;
      final w = x.group(0)!;
      final distractors = pool.where((a) => a != w.toLowerCase()).toList()
        ..shuffle(r);
      if (distractors.length >= 3)
        add(
            3,
            QItem.mcq(
                prompt: e.en.replaceRange(x.start, x.end, '_____'),
                sub: e.fa,
                opts: [w.toLowerCase(), ...distractors.take(3)],
                explain: explain,
                r: r));
    }
    final key = words.where(vocab.containsKey).firstOrNull;
    if (key != null) {
      final meaning = vocab[key]!;
      final other = vocab.values.where((v) => v != meaning).toSet().toList()
        ..shuffle(r);
      if (other.length >= 3)
        add(
            6,
            QItem.mcq(
                prompt: key,
                sub: e.en,
                opts: [meaning, ...other.take(3)],
                optionsEn: false,
                explain: explain,
                r: r));
    }
  }
  all.shuffle(r);
  if (mode != 7) return all.take(10).toList();
  final mixed = <SongQuestion>[];
  for (var round = 0; round < 2; round++) {
    for (int k = 0; k < 7; k++) {
      final item = all
          .where((q) => q.mode == k && !mixed.any((m) => m.line == q.line))
          .firstOrNull;
      if (item != null) mixed.add(item);
    }
  }
  return mixed.take(12).toList();
}

class _Course extends StatefulWidget {
  final MusicTrack track;
  final List<String> translations;
  final MusicPlaybackController player;
  final List<double> starts;
  const _Course(
      {super.key,
      required this.track,
      required this.translations,
      required this.player,
      required this.starts});
  @override
  State<_Course> createState() => _CourseState();
}

class _CourseState extends State<_Course> {
  String get prefix => 'music_course_' + widget.track.id;
  int count = 0;
  bool show = false;
  late final cards = List.generate(widget.track.lyrics.length, (i) => i).where((i) => !widget.track.lyrics[i].review).toList()
    ..shuffle();
  Set<String> get errors =>
      (Store.p.getStringList(prefix + '_miss') ?? []).toSet();
  Future<void> start(int mode, {bool retry = false}) async {
    final missed = errors;
    final list = retry
        ? <SongQuestion>[]
        : songQuestions(widget.track, widget.translations, mode);
    if (retry) {
      for (int m = 0; m < songModes.length; m++) {
        if (m == 7) continue;
        final only = missed
            .where((k) => k.startsWith('$m:'))
            .map((s) => int.parse(s.split(':').last))
            .toSet();
        if (only.isNotEmpty)
          list.addAll(
              songQuestions(widget.track, widget.translations, m, only: only));
      }
    }
    if (list.isEmpty) {
      toast(context,
          'برای این تمرین معنی بیشتری ذخیره کن یا ترجمه‌ها را تکمیل کن.');
      return;
    }
    widget.player.clearLoop();
    if (widget.player.playing) await widget.player.toggle();
    if (!mounted) return;
    final key = prefix;
    final title = retry ? 'مرور اشتباهات' : songModes[mode].$2;
    final song = widget.track.displayTitle;
    final player = widget.player;
    final starts = widget.starts;
    final recording = widget.track;
    void excerpt(int question) {
      final j = list[question].line;
      final end = j + 1 < starts.length ? starts[j + 1] : recording.duration;
      player.playRange(
          starts[j],
          min(end,
              starts[j] + recording.lyrics[j].end - recording.lyrics[j].start));
    }

    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => QuizRunner(
                title: title + ' • ' + song,
                items: list.map((q) => q.item).toList(),
                playExcerpt: mode == 8 || retry ? excerpt : null,
                skill: mode == 4 ? 'speaking' : 'listening',
                timeLimitSec: mode == 7 && !retry ? 180 : 0,
                onDone: (answers, given) {
                  for (final (i, ok) in answers.indexed) {
                    final q = list[i];
                    final token = q.mode.toString() + ':' + q.line.toString();
                    if (ok) {
                      missed.remove(token);
                    } else {
                      missed.add(token);
                    }
                  }
                  Store.p.setStringList(key + '_miss', missed.toList());
                  if (!retry)
                    Store.p.setString(
                        key + '_$mode',
                        '\u200e' +
                            answers.where((e) => e).length.toString() +
                            ' / ' +
                            answers.length.toString());
                })));
    player.clearLoop();
    if (player.playing) await player.toggle();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final i = cards[count % cards.length], l = widget.track.lyrics[i];
    return ListView(
        padding: const EdgeInsets.fromLTRB(15, 4, 15, 36),
        children: [
          _Frost(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('فلش‌کارت شنیداری   •   خط ' + (i + 1).toString(),
                            style: const TextStyle(color: _musicSoft)),
                        const SizedBox(height: 8),
                        if (show) ...[
                          Text(l.text,
                              textDirection: persianText(l.text)
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: const TextStyle(
                                  color: _musicInk,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold)),
                          Text(widget.translations[i],
                              style: const TextStyle(color: _musicSoft))
                        ] else
                          const Text('گوش کن، معنی را حدس بزن و پاسخ را ببین.',
                              style: TextStyle(color: _musicInk)),
                        Wrap(spacing: 5, children: [
                          IconButton(
                              tooltip: 'پخش همین خط',
                              color: _musicInk,
                              onPressed: () => widget.player.playRange(
                                  widget.starts[i],
                                  i + 1 < widget.starts.length
                                      ? widget.starts[i + 1]
                                      : l.end),
                              icon: const Icon(Icons.play_circle)),
                          TextButton(
                              onPressed: () => setState(() => show = !show),
                              child: Text(show ? 'پنهان' : 'نمایش پاسخ',
                                  style: const TextStyle(color: _mint))),
                          TextButton(
                              onPressed: () {
                                widget.player.clearLoop();
                                setState(() {
                                  count++;
                                  show = false;
                                });
                              },
                              child: const Text('کارت بعدی',
                                  style: TextStyle(color: _mint))),
                          if (show)
                            AvaButton(
                                seed: persianText(l.text)
                                    ? widget.translations[i]
                                    : l.text,
                                prompt: 'ترجمه و بازگویی این خط')
                        ])
                      ]))),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
            FilledButton.tonalIcon(
                onPressed: () => start(0, retry: true),
                icon: const Icon(Icons.replay_rounded),
                label: Text('مرور اشتباهات • ' + errors.length.toString())),
          for (final (m, item) in songModes.indexed)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _Frost(
                    child: ListTile(
                        onTap: () => start(m),
                        leading: Icon(item.$1,
                            color: _musicColors[m % _musicColors.length]),
                        title: Text(item.$2,
                            style: const TextStyle(
                                color: _musicInk, fontWeight: FontWeight.bold)),
                        subtitle: Text(item.$3,
                            style: const TextStyle(
                                color: _musicSoft, fontSize: 12)),
                        trailing: Text(Store.p.getString(prefix + '_$m') ?? '‹',
                            style: const TextStyle(
                                color: _mint, fontWeight: FontWeight.bold))))),
        ]);
  }
}
