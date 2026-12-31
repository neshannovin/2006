import 'package:flutter/material.dart';
import '../core/store.dart';
import '../core/voice.dart';
import '../music/music_service.dart';
import '../ui/press.dart';
import '../ui/marquee.dart';
import '../groups/share.dart';
import '../data/content.dart';

class LessonDesk extends StatefulWidget {
  final String room;
  final int mode;
  const LessonDesk({super.key, required this.room, this.mode = 0});
  @override
  State<LessonDesk> createState() => _Desk();
}

class _Desk extends State<LessonDesk> {
  late final String keyName = 'lesson14_${Store.uid}_${widget.room}';
  late final notes = TextEditingController(text: Store.p.getString(keyName));
  late final cards = <String, String>{
    for (final s in stations[4].scenes) s.en: s.fa,
    ...MusicProgress.savedWords()
  };
  final answer = TextEditingController();
  int index = 0, score = 0;
  bool shown = false;
  late final wrong = <String>[];
  @override
  void dispose() {
    notes.dispose();
    answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
      length: 3,
      initialIndex: widget.mode,
      child: Scaffold(
          appBar: AppBar(
              title: const Text('میز تحریر کلاس'),
              bottom: const TabBar(isScrollable: true, tabs: [
                Tab(text: 'دفتر جلسه'),
                Tab(text: 'تمرین شنیداری'),
                Tab(text: 'بلیت خروج')
              ])),
          body: TabBarView(children: [
            ListView(padding: const EdgeInsets.all(16), children: [
              const IranSign(4, title: 'دفتر جلسه'),
              Text('کلاس ${widget.room} • یادداشت خصوصی روی این دستگاه'),
              const SizedBox(height: 10),
              TextField(
                  controller: notes,
                  minLines: 7,
                  maxLines: 24,
                  onChanged: (v) => Store.p.setString(keyName, v),
                  decoration: const InputDecoration(
                      hintText: 'سؤال‌ها و نکته‌های کلاس را اینجا بنویس…',
                      border: OutlineInputBorder())),
              Wrap(spacing: 6, children: [
                for (final s in ['نکته', 'سؤال', 'تکلیف'])
                  ActionChip(
                      label: Text('+ $s'),
                      onPressed: () {
                        final v = '${notes.text}\n• $s   ';
                        notes.value = TextEditingValue(
                            text: v,
                            selection:
                                TextSelection.collapsed(offset: v.length));
                        Store.p.setString(keyName, v);
                      })
              ])
            ]),
            ListView(padding: const EdgeInsets.all(16), children: [
              const IranSign(4, title: 'زنگ شنیدن'),
              Text(
                  'جمله‌های کلاس و واژه‌های ذخیره‌شدهٔ موسیقی • ${cards.length} کارت'),
              if (index < cards.length) ...[
                const SizedBox(height: 14),
                FilledButton.icon(
                    onPressed: () => Voice.sayIn(cards.keys.elementAt(index),
                        language: 'en'),
                    icon: const Icon(Icons.headphones),
                    label: Text('پخش کارت ${index + 1}')),
                if (!shown)
                  OutlinedButton(
                      onPressed: () => setState(() => shown = true),
                      child: const Text('پاسخ را ببین'))
                else ...[
                  ListTile(
                      title: Text(cards.keys.elementAt(index),
                          textDirection: TextDirection.ltr),
                      subtitle: Text(cards.values.elementAt(index))),
                  Wrap(spacing: 6, children: [
                    for (final ok in [true, false])
                      ActionChip(
                          label: Text(ok ? 'بلد بودم' : 'دوباره تمرین کنم'),
                          onPressed: () => setState(() {
                                if (ok) {
                                  score++;
                                } else {
                                  wrong.add(cards.keys.elementAt(index));
                                }
                                index++;
                                shown = false;
                              }))
                  ])
                ]
              ] else ...[
                Text('نتیجهٔ خودسنجی  $score از ${cards.length}'),
                if (wrong.isNotEmpty)
                  FilledButton(
                      onPressed: () => setState(() {
                            cards.removeWhere((k, v) => !wrong.contains(k));
                            wrong.clear();
                            index = score = 0;
                          }),
                      child: const Text('مرور کارت‌های دشوار')),
                for (final w in wrong)
                  ListTile(title: Text(w), subtitle: Text(cards[w]!))
              ],
            ]),
            ListView(padding: const EdgeInsets.all(16), children: [
              const IranSign(4, title: 'بلیت خروج'),
              const Text(
                  'یک نکتهٔ تازه، یک مثال و یک سؤال به انگلیسی بنویس. با بلندگو نوشته‌ات را بشنو و برای تمرین گفتاری به کلاس بفرست.'),
              TextField(
                  controller: answer,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 650,
                  textDirection: TextDirection.ltr,
                  onChanged: (_) => setState(() {}),
                  decoration:
                      const InputDecoration(hintText: 'Today I learned…')),
              if (answer.text.trim().isNotEmpty)
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          icon: const Icon(Icons.volume_up),
                          label: const Text('بازشنوی'),
                          onPressed: () =>
                              Voice.sayIn(answer.text, language: 'en'))),
                  ShareToClassButton(
                      item: ShareItem.speak('بلیت خروج',
                          [SpeakItem(answer.text.trim(), 'تمرین پایان کلاس')]))
                ]),
              if (widget.room != 'عمومی' && answer.text.trim().isNotEmpty)
                FilledButton(
                    onPressed: () => Navigator.pop(context, answer.text.trim()),
                    child: const Text('انتقال به پیش‌نویس گفت‌وگو'))
            ])
          ])));
}
