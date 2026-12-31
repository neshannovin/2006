import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/store.dart';
import '../core/voice.dart';
import 'quiz.dart';
import 'ava.dart';

class Scene {
  final String title, en, fa, key;
  const Scene(this.title, this.en, this.fa, this.key);
}

class Station {
  final String name;
  final Color color, accent;
  final IconData icon;
  final List<Scene> scenes;
  const Station(this.name, this.color, this.accent, this.icon, this.scenes);
}

const stations = <Station>[
  Station('موج صبح', const Color(0xff145b59), const Color(0xffffce7b),
      Icons.radio_rounded, [
    Scene("ساعت گویا", "The morning show starts at seven.",
        "برنامهٔ صبح ساعت هفت شروع می‌شود.", "seven"),
    Scene("خبر محله", "The bakery opens before sunrise.",
        "نانوایی پیش از طلوع باز می‌شود.", "bakery"),
    Scene("پیام شنونده", "Please play a song for my mother.",
        "لطفاً برای مادرم آهنگی پخش کنید.", "mother"),
    Scene("اعلان ایستگاه", "The next train leaves from platform three.",
        "قطار بعدی از سکوی سه حرکت می‌کند.", "platform"),
    Scene("گزارش هوا", "Expect light rain in the afternoon.",
        "بعدازظهر منتظر باران ملایم باشید.", "rain"),
    Scene("مسابقهٔ زنده", "Name three things in your kitchen.",
        "سه وسیله در آشپزخانه‌ات نام ببر.", "kitchen"),
    Scene(
        "خبر فوری", "The bridge is open again.", "پل دوباره باز است.", "bridge")
  ]),
  Station('چاپخانهٔ واژه', const Color(0xff923f32), const Color(0xffffdfa6),
      Icons.local_printshop_outlined, [
    Scene("مهر سربی", "The printer needs more ink.",
        "چاپگر به جوهر بیشتری نیاز دارد.", "ink"),
    Scene("راستهٔ بازار", "How much is a roll of fabric?",
        "یک طاقه پارچه چند است؟", "fabric"),
    Scene("ویترین کتاب", "This edition has a cloth cover.",
        "این چاپ جلد پارچه‌ای دارد.", "cover"),
    Scene("دفتر صحاف", "Please bind these pages together.",
        "لطفاً این صفحه‌ها را به هم صحافی کنید.", "bind"),
    Scene("دوستان دروغین", "The actual price is lower.", "قیمت واقعی کمتر است.",
        "actual"),
    Scene("حروف گمشده", "The receipt is in the drawer.", "رسید داخل کشو است.",
        "receipt"),
    Scene("حراج آخر روز", "We sold every copy by noon.",
        "تا ظهر همهٔ نسخه‌ها را فروختیم.", "copy")
  ]),
  Station('سینما لاله‌زار', const Color(0xff632d42), const Color(0xffffcd94),
      Icons.theaters_outlined, [
    Scene("گیشهٔ دونفره", "Two seats in the back row please.",
        "لطفاً دو صندلی در ردیف آخر بدهید.", "row"),
    Scene("زنگ دوم", "The lights are about to go out.",
        "الان چراغ‌ها خاموش می‌شوند.", "lights"),
    Scene("یادداشت منتقد", "The ending took me by surprise.",
        "پایان فیلم غافلگیرم کرد.", "ending"),
    Scene("اتاق دوبله", "Try saying it without raising your voice.",
        "سعی کن بدون بلند کردن صدایت بگویی.", "voice"),
    Scene("مرمت نگاتیو", "The final frame is missing.", "آخرین قاب گم شده است.",
        "frame"),
    Scene("آپاراتچی", "The projector stopped halfway through the film.",
        "پروژکتور وسط فیلم از کار افتاد.", "projector"),
    Scene("دعوت به اکران", "Meet me under the cinema sign.",
        "زیر تابلوی سینما به دیدنم بیا.", "sign")
  ]),
  Station('خانهٔ هنر', const Color(0xff274f70), const Color(0xffffd19c),
      Icons.brush_outlined, [
    Scene("نامه از شیراز", "I wish you were here with us.",
        "کاش اینجا کنار ما بودی.", "wish"),
    Scene("نمایش رادیویی", "Who left the window open?",
        "چه کسی پنجره را باز گذاشت؟", "window"),
    Scene("توصیف مینیاتور", "A rider crosses a narrow stream.",
        "سواری از جوی باریکی می‌گذرد.", "stream"),
    Scene("کارگاه خط", "Hold the pen at an angle.", "قلم را مایل نگه دار.",
        "angle"),
    Scene("سفرنامه", "We reached the caravanserai at dusk.",
        "هنگام غروب به کاروان‌سرا رسیدیم.", "dusk"),
    Scene("گزارش نمایشگاه", "The artist painted this portrait from memory.",
        "هنرمند این پرتره را از حافظه کشید.", "memory"),
    Scene("قصهٔ نیمه‌تمام", "The key was hidden under a tile.",
        "کلید زیر کاشی پنهان شده بود.", "tile")
  ]),
  Station('مدرسهٔ حیاط‌دار', const Color(0xff245542), const Color(0xfff7d688),
      Icons.school_outlined, [
    Scene("نوبت مبصر", "Please pass the chalk to your partner.",
        "لطفاً گچ را به هم‌گروهی‌ات بده.", "chalk"),
    Scene("تختهٔ سبز", "Write the date in the corner.",
        "تاریخ را در گوشه بنویس.", "corner"),
    Scene("زنگ تفریح", "We shared our lunch in the yard.",
        "ناهارمان را در حیاط با هم خوردیم.", "yard"),
    Scene("درس دونفره", "Could you explain that in your own words?",
        "می‌توانی آن را با کلمات خودت توضیح دهی؟", "explain"),
    Scene("صندوق پیشنهاد", "Let us take turns reading aloud.",
        "بیایید به نوبت بلند بخوانیم.", "turns"),
    Scene("دفتر حضور", "Everyone except Mina is here.", "همه جز مینا حاضرند.",
        "except"),
    Scene("امتحان شفاهی", "Give an example before you finish.",
        "پیش از تمام کردن یک مثال بزن.", "example")
  ]),
  Station('دفتر خاطرات', const Color(0xff6e4236), const Color(0xffb8efd9),
      Icons.history_edu, [
    Scene("نامه به آینده", "Next year I will read a whole novel.",
        "سال بعد یک رمان کامل می‌خوانم.", "novel"),
    Scene("تمبر سفر", "My first trip was by train.", "اولین سفرم با قطار بود.",
        "trip"),
    Scene("قرار با خودم", "I set aside ten minutes every morning.",
        "هر صبح ده دقیقه کنار می‌گذارم.", "minutes"),
    Scene("عکس خانوادگی", "My grandmother is standing by the fountain.",
        "مادربزرگم کنار حوض ایستاده است.", "fountain"),
    Scene("مسیر پیشرفت", "I make fewer mistakes than before.",
        "کمتر از قبل اشتباه می‌کنم.", "fewer"),
    Scene("خاطره‌نویسی", "I used to collect postcards.",
        "قبلاً کارت‌پستال جمع می‌کردم.", "collect"),
    Scene("قول فردا", "Tomorrow I will try again.", "فردا دوباره تلاش می‌کنم.",
        "again")
  ]),
  Station('استودیو آوا', const Color(0xff175768), const Color(0xffffbd92),
      Icons.mic_none_rounded, [
    Scene("تست میکروفن", "Can you hear me clearly?", "صدایم را واضح می‌شنوی؟",
        "clearly"),
    Scene("تلفن سکه‌ای", "Could you put me through to the studio?",
        "ممکن است مرا به استودیو وصل کنید؟", "studio"),
    Scene("خبرنگار بازار", "The shops are closing early today.",
        "امروز مغازه‌ها زود تعطیل می‌شوند.", "early"),
    Scene("تمرین نفس", "Take a breath before the next sentence.",
        "قبل از جملهٔ بعد نفس بگیر.", "breath"),
    Scene("پشت صحنه", "Keep the microphone away from the speaker.",
        "میکروفن را از بلندگو دور نگه دار.", "speaker"),
    Scene("رفع سوءتفاهم", "I meant Thursday rather than Tuesday.",
        "منظورم پنجشنبه بود نه سه‌شنبه.", "Thursday"),
    Scene("پخش مستقیم", "We are broadcasting live from Tehran.",
        "از تهران زنده پخش می‌کنیم.", "live")
  ]),
  Station('صفحه‌فروشی', const Color(0xff763443), const Color(0xfff9cf70),
      Icons.album_outlined, [
    Scene("روی دوم صفحه", "Turn the record over to hear the rest.",
        "برای شنیدن ادامه، صفحه را برگردان.", "record"),
    Scene("استاد کوک", "The violin sounds slightly out of tune.",
        "صدای ویولن کمی ناکوک است.", "tune"),
    Scene("سوزن گرام", "Lower the needle gently.", "سوزن را آرام پایین بیاور.",
        "needle"),
    Scene("تمرین گروه", "The drummer missed a beat.",
        "نوازندهٔ درام یک ضرب را جا انداخت.", "beat"),
    Scene("فروشگاه نوار", "Can I listen before I buy it?",
        "می‌توانم پیش از خرید گوش کنم؟", "listen"),
    Scene("پوستر کنسرت", "The concert has been postponed until Friday.",
        "کنسرت تا جمعه به تعویق افتاده است.", "postponed"),
    Scene("پایان اجرا", "The audience asked for one more song.",
        "تماشاگران یک آهنگ دیگر خواستند.", "audience")
  ])
];
const modes = [
  'تشخیص پیام',
  'بازسازی جمله',
  'گوش و قلم',
  'پیدا کردن واژه',
  'تمرین اجرا',
  'املای واژه',
  'دور تند'
];
const _cream = Color(0xffffebc9), _ink = Color(0xff122d2d);
List<QItem> stationQuestions(int section, int mode, int index) {
  final a = stations[section].scenes;
  final e = a[index];
  final other = a.where((x) => x != e).toList()..shuffle();
  final explain = e.en + '\n' + e.fa;
  switch (mode) {
    case 0:
      return [
        QItem.mcq(
            audio: e.en,
            sub: 'پیام را بشنو و برداشت درست را انتخاب کن',
            opts: [e.fa, ...other.take(3).map((x) => x.fa)],
            optionsEn: false,
            explain: explain)
      ];
    case 1:
      return [
        QItem(
            prompt: e.fa,
            promptEn: false,
            tiles: true,
            accept: [e.en],
            sub: 'واژه‌ها را به ترتیب بچین',
            explain: explain)
      ];
    case 2:
      return [
        QItem(
            audio: e.en,
            accept: [e.en],
            rate: .42,
            sub: 'جمله را از روی صدا بنویس',
            explain: explain)
      ];
    case 3:
      return [
        QItem.mcq(
            prompt: e.en.replaceFirst(e.key, '_____'),
            sub: e.fa,
            opts: [e.key, ...other.take(3).map((x) => x.key)],
            explain: explain)
      ];
    case 4:
      return [QItem(speak: e.en, sub: e.fa, explain: explain)];
    case 5:
      return [
        QItem(
            audio: e.key,
            sub: e.en.replaceFirst(e.key, '_____'),
            accept: [e.key],
            explain: explain)
      ];
    default:
      return [
        for (int k = 0; k < 6; k++)
          ...stationQuestions(section, [3, 0, 1, 5][k % 4], (index + k) % 7)
      ];
  }
}

String _stamp(int s, int n) => 'iran11_${s}_stamp_$n';

class PressStrip extends StatefulWidget {
  final int section;
  const PressStrip(this.section, {super.key});
  @override
  State<PressStrip> createState() => _PressStripState();
}

class _PressStripState extends State<PressStrip> {
  @override
  Widget build(BuildContext context) {
    final id = widget.section;
    final s = stations[id];
    final done =
        List.generate(7, (i) => Store.p.getBool(_stamp(id, i)) ?? false);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Material(
            color: s.color,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
                side: BorderSide(color: s.accent.withAlpha(135)),
                borderRadius: BorderRadius.circular(20)),
            child: InkWell(
                onTap: () async {
                  await Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => PressRoom(id)));
                  if (mounted) setState(() {});
                },
                child: Stack(children: [
                  Positioned.fill(
                      child: IgnorePointer(
                          child: CustomPaint(painter: PressArt(id)))),
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 15),
                      child: Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(s.name,
                                  style: const TextStyle(
                                      color: _cream,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              Row(children: [
                                for (int i = 0; i < 7; i++)
                                  Container(
                                      width: 11,
                                      height: 6,
                                      margin: const EdgeInsetsDirectional.only(
                                          end: 3),
                                      decoration: BoxDecoration(
                                          color: done[i]
                                              ? s.accent
                                              : Colors.white24,
                                          borderRadius:
                                              BorderRadius.circular(2)))
                              ]),
                              const SizedBox(height: 5),
                              Text(
                                  'هفت تمرین  •  ${done.where((x) => x).length} مهر',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12))
                            ])),
                        SizedBox(
                            width: 70,
                            height: 62,
                            child: Center(
                                child: Icon(s.icon, color: _ink, size: 31))),
                        const Icon(Icons.chevron_left, color: _cream)
                      ]))
                ]))));
  }
}

class PressArt extends CustomPainter {
  final int id;
  const PressArt(this.id);
  @override
  void paint(Canvas c, Size s) {
    final col = stations[id].accent;
    final p = Paint()..color = col;
    c.translate(75, s.height * .5);
    c.drawCircle(Offset.zero, 25, p);
    p
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (int i = 0; i < 6; i++) {
      p.color = col.withAlpha(177 - i * 22);
      final r = 29.0 + i * 4;
      if (id == 7 || id == 0) {
        c.drawCircle(Offset.zero, r, p);
      } else if (id == 2 || id == 6) {
        c.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: Offset.zero, width: r * 1.7, height: r * 1.8),
                const Radius.circular(9)),
            p);
      } else {
        c.save();
        c.rotate(i * math.pi / 12);
        c.drawRect(
            Rect.fromCenter(
                center: Offset.zero, width: r * 1.5, height: r * 1.5),
            p);
        c.restore();
      }
    }
    for (double x = 60; x < s.width - 80; x += 9) {
      c.drawLine(
          Offset(x, -s.height / 2 + 2), Offset(x + 3, -s.height / 2 + 5), p);
      c.drawLine(
          Offset(x, s.height / 2 - 2), Offset(x + 3, s.height / 2 - 5), p);
    }
  }

  @override
  bool shouldRepaint(PressArt old) => id != old.id;
}

class PressRoom extends StatefulWidget {
  final int section;
  const PressRoom(this.section, {super.key});
  @override
  State<PressRoom> createState() => _PressRoomState();
}

class _PressRoomState extends State<PressRoom> {
  int get id => widget.section;
  Station get station => stations[id];
  int row = 0;
  late final note = TextEditingController(text: Store.p.getString(key) ?? '');
  String get key => 'iran11_note_${id}_$row';
  String get savedKey => 'iran11_fav_${id}_$row';
  bool reveal = false;
  int get mode => row;
  void choose(int next) {
    setState(() {
      row = next;
      reveal = false;
      note.text = Store.p.getString(key) ?? '';
    });
  }

  @override
  void dispose() {
    Voice.stop();
    note.dispose();
    super.dispose();
  }

  Future<void> run(int m) async {
    await Voice.stop();
    if (!mounted) return;
    final index = row;
    final section = id;
    final items = stationQuestions(section, m, index);
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => QuizRunner(
            title: station.scenes[index].title + ' • ' + modes[m],
            items: items,
            skill: [
              'listening',
              'writing',
              'listening',
              'vocab',
              'speaking',
              'writing',
              'mix'
            ][m],
            timeLimitSec: m == 6 ? 90 : 0,
            onDone: (r, given) {
              if (r.length == items.length && r.every((x) => x))
                Store.p.setBool(_stamp(section, index), true);
              Store.p.setInt(
                  'iran11_last_${section}_$index', r.where((v) => v).length);
              Store.p.setInt('iran11_total_${section}_$index', items.length);
            })));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = station, e = s.scenes[row];
    final fav = Store.p.getBool(savedKey) ?? false;
    final last = Store.p.getInt('iran11_last_${id}_$row');
    return Scaffold(
        backgroundColor: Color.lerp(_ink, s.color, .35),
        appBar: AppBar(
            backgroundColor: s.color,
            foregroundColor: _cream,
            title: Text(s.name),
            actions: [
              IconButton(
                  tooltip: 'نشان‌شده‌ها',
                  icon: const Icon(Icons.bookmarks_outlined),
                  onPressed: () {
                    final list = [
                      for (int i = 0; i < 7; i++)
                        if (Store.p.getBool('iran11_fav_${id}_$i') == true) i
                    ];
                    showModalBottomSheet<void>(
                        context: context,
                        builder: (ctx) => SafeArea(
                                child: ListView(shrinkWrap: true, children: [
                              if (list.isEmpty)
                                const ListTile(
                                    title: Text('هنوز تمرینی نشان نشده است')),
                              for (final i in list)
                                ListTile(
                                    title: Text(s.scenes[i].title),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      choose(i);
                                    })
                            ])));
                  })
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 690),
                    child:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Wrap(spacing: 6, runSpacing: 5, children: [
                        for (int i = 0; i < 7; i++)
                          ChoiceChip(
                              avatar: Store.p.getBool(_stamp(id, i)) == true
                                  ? const Icon(Icons.verified, size: 16)
                                  : null,
                              label: Text(s.scenes[i].title),
                              selected: i == row,
                              onSelected: (_) => choose(i),
                              showCheckmark: false,
                              backgroundColor: s.color,
                              selectedColor: s.accent,
                              labelStyle: TextStyle(
                                  color: i == row ? _ink : _cream,
                                  fontWeight: FontWeight.bold))
                      ]),
                      const SizedBox(height: 18),
                      Material(
                          color: _cream,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(children: [
                                      Icon(s.icon, color: s.color),
                                      const SizedBox(width: 9),
                                      Expanded(
                                          child: Text(e.title,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 20,
                                                  color: s.color))),
                                      IconButton(
                                          tooltip: 'نشان‌گذاری',
                                          icon: Icon(
                                              fav
                                                  ? Icons.bookmark
                                                  : Icons.bookmark_border,
                                              color: s.color),
                                          onPressed: () {
                                            Store.p.setBool(savedKey, !fav);
                                            setState(() {});
                                          })
                                    ]),
                                    Divider(color: s.color.withAlpha(90)),
                                    Text(e.fa,
                                        style: const TextStyle(
                                            color: _ink,
                                            fontSize: 17,
                                            height: 1.7)),
                                    if (reveal)
                                      Text(e.en,
                                          textDirection: TextDirection.ltr,
                                          style: const TextStyle(
                                              color: _ink,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold)),
                                    Wrap(children: [
                                      IconButton(
                                          tooltip: 'شنیدن',
                                          onPressed: () => Voice.say(e.en),
                                          icon: Icon(Icons.volume_up,
                                              color: s.color)),
                                      IconButton(
                                          tooltip: 'خوانش آهسته',
                                          onPressed: () => Voice.say(e.en,
                                              rate: Store.rate * .72),
                                          icon: Icon(Icons.slow_motion_video,
                                              color: s.color)),
                                      TextButton(
                                          onPressed: () =>
                                              setState(() => reveal = !reveal),
                                          child: Text(
                                              reveal
                                                  ? 'پنهان کن'
                                                  : 'نمایش انگلیسی',
                                              style: TextStyle(color: s.color)))
                                    ]),
                                    if (last != null)
                                      Text(
                                          'آخرین نتیجه  $last از ${Store.p.getInt("iran11_total_${id}_$row")}',
                                          style: TextStyle(color: s.color)),
                                    FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                            backgroundColor: s.color,
                                            foregroundColor: Colors.white),
                                        onPressed: () => run(mode),
                                        icon: const Icon(Icons.play_arrow),
                                        label: Text(modes[mode])),
                                    TextButton(
                                        onPressed: () => choose((row + 1) % 7),
                                        child: Text('تمرین بعدی',
                                            style: TextStyle(color: s.color)))
                                  ]))),
                      const SizedBox(height: 14),
                      Text('روش تمرین را عوض کن',
                          style: TextStyle(
                              color: s.accent, fontWeight: FontWeight.bold)),
                      Wrap(spacing: 7, children: [
                        for (int m = 0; m < 7; m++)
                          if (m != mode)
                            ActionChip(
                                backgroundColor: s.color,
                                label: Text(modes[m],
                                    style:
                                        const TextStyle(color: Colors.white)),
                                onPressed: () => run(m))
                      ]),
                      const SizedBox(height: 14),
                      TextField(
                          controller: note,
                          maxLines: 4,
                          minLines: 2,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                              fillColor: s.color,
                              filled: true,
                              labelText: 'یادداشت شخصی این کارت',
                              labelStyle: const TextStyle(color: Colors.white)),
                          onChanged: (val) => Store.p.raw.setString(key, val)),
                      TextButton.icon(
                          style:
                              TextButton.styleFrom(foregroundColor: s.accent),
                          onPressed: () async {
                            final idx = row;
                            final pair = await Ava.open(context,
                                lang: 'en', prompt: e.fa, spoken: true);
                            if (!mounted || idx != row || pair == null) return;
                            note.text = [
                              if (note.text.isNotEmpty) note.text,
                              pair.en,
                              pair.fa
                            ].join('\n');
                            Store.p.raw.setString(key, note.text);
                          },
                          icon: const Icon(Icons.mic_none),
                          label: const Text('افزودن یادداشت دوزبانه با آوا'))
                    ])))));
  }
}

class ProgrammeIndex extends StatefulWidget {
  const ProgrammeIndex({super.key});
  @override
  State<ProgrammeIndex> createState() => _ProgrammeIndexState();
}

class _ProgrammeIndexState extends State<ProgrammeIndex> {
  @override
  Widget build(BuildContext context) {
    final total = [
      for (int i = 0; i < 8; i++)
        [
          for (int j = 0; j < 7; j++)
            if (Store.p.getBool(_stamp(i, j)) == true) j
        ].length
    ];
    return Material(
        color: const Color(0xff203d39),
        borderRadius: BorderRadius.circular(16),
        child: ExpansionTile(
            leading:
                const Icon(Icons.local_post_office_outlined, color: _cream),
            title: const Text('دفتر مُهرها',
                style: TextStyle(color: _cream, fontWeight: FontWeight.bold)),
            subtitle: Text('${total.reduce((a, b) => a + b)} از ۵۶ تمرین',
                style: const TextStyle(color: Colors.white70)),
            children: [
              for (int i = 0; i < stations.length; i++)
                ListTile(
                    leading: Icon(stations[i].icon, color: stations[i].accent),
                    title: Text(stations[i].name,
                        style: const TextStyle(color: _cream)),
                    trailing: Text('${total[i]} / 7',
                        style: const TextStyle(color: _cream)),
                    onTap: () async {
                      await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => PressRoom(i)));
                      if (mounted) setState(() {});
                    })
            ]));
  }
}
