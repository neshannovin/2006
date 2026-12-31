import 'dial.dart';
import 'marquee.dart';
import '../ui/press.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/store.dart';
import '../music/music_ui.dart';
import 'studio.dart';
import 'iran_color.dart';

const _paper = Color(0xffffeaca),
    _ink = Color(0xff132d2b),
    _red = Color(0xffaa3828);

class IranBackdrop extends StatelessWidget {
  final Widget child;
  const IranBackdrop({super.key, required this.child});
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
            Color(0xff20514a),
            Color(0xff0c2526),
            Color(0xff1e2925)
          ])),
      child: Stack(fit: StackFit.expand, children: [
        const RepaintBoundary(child: CustomPaint(painter: _Print())),
        child
      ]));
}

void _lotus(Canvas c, Offset center, double size, Color color) {
  c.save();
  c.translate(center.dx, center.dy);
  final brush = Paint()..color = color;
  final petal = Path()
    ..moveTo(0, -size * .29)
    ..quadraticBezierTo(size * .34, -size * .58, 0, -size)
    ..quadraticBezierTo(-size * .34, -size * .58, 0, -size);
  for (int i = 0; i < 12; i++) {
    c.drawPath(petal, brush);
    c.rotate(math.pi / 6);
  }
  c.drawCircle(Offset.zero, size * .22, brush);
  c.restore();
}

class _Print extends CustomPainter {
  const _Print();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0x0affdb99)
      ..style = PaintingStyle.stroke;
    for (double y = 0; y < s.height + 140; y += 132) {
      for (double x = 0; x < s.width + 140; x += 132) {
        c.drawPath(
            Path()
              ..moveTo(x, y - 66)
              ..lineTo(x + 66, y)
              ..lineTo(x, y + 66)
              ..lineTo(x - 66, y)
              ..close(),
            p);
        _lotus(c, Offset(x, y), 38, const Color(0x09ffdb99));
      }
    }
  }

  @override
  bool shouldRepaint(_Print old) => false;
}

class _Poster extends CustomPainter {
  final int station;
  const _Poster(this.station);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 340, size.height / 181);
    final p = Paint()..isAntiAlias = true;
    void box(double x, double y, double w, double h, Color color,
        [double r = 0]) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          p..color = color);
    }

    void circle(double x, double y, double r, Color color) =>
        c.drawCircle(Offset(x, y), r, p..color = color);
    box(0, 0, 340, 181, _paper);
    circle(
        249,
        81,
        68,
        [
          const Color(0xfff37046),
          const Color(0xffefa632),
          const Color(0xffdf5941)
        ][station]);
    for (double y = 71; y < 147; y += 7) box(160, y, 165, 1.6, _paper);
    for (int i = 0; i < 2; i++) {
      final ridge = Path()..moveTo(0, 126);
      for (int k = 0; k <= 16; k++)
        ridge.lineTo(k * 22, 97 + 14 * math.sin(k * 1.64 + i) + i * 18);
      ridge.lineTo(340, 181);
      ridge.lineTo(0, 181);
      ridge.close();
      c.drawPath(
          ridge,
          p
            ..color =
                i == 0 ? const Color(0xff58968b) : const Color(0xff246660));
    }
    // Cypress silhouettes and a terraced stone colonnade.
    for (final x in [19.0, 45.0, 304.0, 324.0]) {
      final h = x == 19 || x == 304 ? 102.0 : 72.0;
      box(x - 2, 118, 4, 47, _ink);
      c.drawPath(
          Path()
            ..moveTo(x, 140 - h)
            ..cubicTo(x - 5, 150 - h, x - 25, 138, x, 144)
            ..cubicTo(x + 25, 138, x + 4, 157 - h, x, 140 - h),
          p..color = _ink);
    }
    for (double x = 219; x < 291; x += 19) {
      box(x, 72, 7, 62, _ink);
      box(x - 3, 67, 13, 7, _ink, 1);
      box(x - 3, 131, 13, 5, _ink);
      box(x + 1, 75, 1, 54, const Color(0xffb2986b));
    }
    box(211, 63, 82, 5, _ink);
    box(210, 136, 85, 5, _ink);
    box(204, 141, 97, 5, _ink);
    _lotus(c, const Offset(92, 32), 23, _red);
    box(0, 155, 340, 26, _ink);
    for (double x = 0; x < 350; x += 17) {
      _lotus(c, Offset(x, 169), 7, IranColor.brass);
    }
    // Walnut cabinet, cane speaker, lit tuning scale and brass knobs.
    box(61, 60, 148, 99, _ink, 12);
    box(60, 55, 148, 99, const Color(0xff743524), 11);
    box(63, 57, 142, 93, const Color(0xffad5231), 10);
    box(69, 64, 130, 79, const Color(0xff422a20), 7);
    box(73, 68, 122, 33, _ink, 4);
    for (int k = 0; k < 37; k++)
      box(79 + 3.04 * k, 72, .75, k % 4 == 0 ? 11 : 5, _paper);
    for (double x = 79; x < 191; x += 8) circle(x, 93, 1, IranColor.brass);
    box(82 + station * 46, 70, 2, 27, const Color(0xffff6942));
    for (double x = 77; x < 151; x += 4)
      box(x, 106, 2, 32, const Color(0xffdda862), 1);
    for (double y = 108; y < 139; y += 5)
      box(74, y, 77, 1, const Color(0xff91532a));
    for (double x in [164, 186]) {
      circle(x, 119, 10, _ink);
      circle(x, 118, 8, IranColor.brass);
      circle(x, 118, 6, _paper);
      box(x, 111, 1.5, 5, _ink);
    }
    box(158, 133, 34, 3, IranColor.brass);
    final rng = math.Random(1347);
    for (int i = 0; i < 1350; i++)
      circle(rng.nextDouble() * 340, rng.nextDouble() * 181, .43,
          const Color(0x23332217));
    c.restore();
  }

  @override
  bool shouldRepaint(_Poster old) => station != old.station;
}

class RadioHome extends StatefulWidget {
  final ValueChanged<int> go;
  final VoidCallback classic;
  const RadioHome(this.go, {super.key, required this.classic});
  @override
  State<RadioHome> createState() => _RadioHomeState();
}

class _RadioHomeState extends State<RadioHome> {
  int station = Store.p.getInt('dial11') ?? 0;
  void open(Widget w) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
  @override
  Widget build(BuildContext context) {
    final waves = [
      (
        'دههٔ ۴۰',
        'صفحه و موسیقی',
        Icons.album_outlined,
        () => open(const MusicHubPage())
      ),
      ('دههٔ ۵۰', 'تماشاخانهٔ سریال', Icons.live_tv, () => widget.go(2)),
      ('دههٔ ۶۰', 'استودیوی گفتار', Icons.mic_none, () => open(const Studio()))
    ];
    final active = waves[station];
    return SafeArea(
        child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 125),
                    children: [
                      Row(children: [
                        const Expanded(child:IranSign(0)),
                        IconButton(
                            onPressed: () => widget.go(5),
                            icon: const Icon(Icons.tune, color: _paper),
                            tooltip: 'پروفایل و تم')
                      ]),
                      ValueListenableBuilder<int>(
                          valueListenable: Store.tick,
                          builder: (_, v, c) => Text(
                              '${Store.streak} روز پیاپی     •     ${Store.todayXp} امتیاز امروز',
                              style:
                                  const TextStyle(color: IranColor.inkSoft))),
                      const SizedBox(height: 15),
                      Material(
                          clipBehavior: Clip.antiAlias,
                          color: _paper,
                          borderRadius: BorderRadius.circular(24),
                          child: Column(children: [
                            InkWell(
                                onTap: active.$4,
                                child: Center(
                                    child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 520),
                                        child: AspectRatio(
                                            aspectRatio: 340 / 181,
                                            child: AnimatedSwitcher(
                                                duration: const Duration(
                                                    milliseconds: 300),
                                                child: CustomPaint(
                                                    key: ValueKey(station),
                                                    painter: _Poster(station),
                                                    child: const SizedBox
                                                        .expand())))))),
                            Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(children: [
                                  for (int i = 0; i < 3; i++)
                                    Expanded(
                                        child: Semantics(
                                            selected: i == station,
                                            child: InkWell(
                                                onTap: () =>
                                                    setState(() {station=i; Store.p.setInt('dial11',i);}),
                                                child: AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 210),
                                                    alignment: Alignment.center,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                            vertical: 12),
                                                    decoration: BoxDecoration(
                                                        color: i == station
                                                            ? _red
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                16)),
                                                    child: Text(waves[i].$1,
                                                        style: TextStyle(fontWeight: FontWeight.w900, color: i == station ? Colors.white : _ink))))))
                                ])),
                            ListTile(
                                contentPadding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                leading: Icon(active.$3, color: _red, size: 32),
                                title: Text(active.$2,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        color: _ink,
                                        fontWeight: FontWeight.w900)),
                                trailing: const CircleAvatar(
                                    backgroundColor: _ink,
                                    child:
                                        Icon(Icons.arrow_back, color: _paper)),
                                onTap: active.$4)
                          ])),
                      Dial(widget.go),
                      const PressStrip(0),
                      const PressStrip(2),
                      const ProgrammeIndex(),
                      Row(children: [
                        const Expanded(
                            child: Text('برنامه‌های امروز',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _paper,
                                    fontSize: 18))),
                        TextButton(
                            onPressed: widget.classic,
                            child: const Text('همهٔ درس‌ها'))
                      ]),
                      LayoutBuilder(builder: (_, c) {
                        final n = c.maxWidth > 640 ? 3 : 2;
                        return Wrap(spacing: 10, runSpacing: 10, children: [
                          for (final item in [
                            (
                              'واژه‌نامه',
                              Icons.book_outlined,
                              () => widget.go(1)
                            ),
                            (
                              'سریال‌ها',
                              Icons.movie_outlined,
                              () => widget.go(2)
                            ),
                            (
                              'مهارت‌ها',
                              Icons.school_outlined,
                              () => widget.go(3)
                            ),
                            ('کلاس', Icons.groups_outlined, () => widget.go(4)),
                            (
                              'آوا ۱۱۳',
                              Icons.graphic_eq,
                              () => open(const Studio())
                            ),
                            (
                              'موسیقی',
                              Icons.album,
                              () => open(const MusicHubPage())
                            )
                          ])
                            SizedBox(
                                width: (c.maxWidth - (n - 1) * 10) / n,
                                child: Material(
                                    color: stations[const {'واژه‌نامه':1,'سریال‌ها':2,'مهارت‌ها':3,'کلاس':4,'آوا ۱۱۳':6,'موسیقی':7}[item.$1]??0].color,
                                    shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            color: Color(0x40ffd894)),
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                        onTap: item.$3,
                                        child: Padding(
                                            padding: const EdgeInsets.all(15),
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Icon(item.$2,
                                                            color: IranColor
                                                                .turquoise,
                                                            size: 28),
                                                        const Icon(
                                                            Icons.north_west,
                                                            size: 16,
                                                            color:
                                                                IranColor.brass)
                                                      ]),
                                                  const SizedBox(height: 16),
                                                  Text(item.$1,
                                                      style: const TextStyle(
                                                          color: _paper,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold))
                                                ])))))
                        ]);
                      })
                    ]))));
  }
}
