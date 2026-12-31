import 'dart:math' as math;
import 'package:flutter/material.dart';

const velvet = [
  Color(0xff115551),
  Color(0xff913b29),
  Color(0xff653348),
  Color(0xff234863),
  Color(0xff285549),
  Color(0xff6f3832),
  Color(0xff145765),
  Color(0xff812b40)
];
const ivory = Color(0xffffe7b2);

class IranSign extends StatelessWidget {
  final int id;
  final String? title;
  const IranSign(this.id, {super.key, this.title});
  @override
  Widget build(BuildContext context) {
    final era = ['۴۰', '۵۰', '۶۰', '۷۰'][id % 4];
    final label = title ??
        const [
          'رادیو ایران',
          'چاپخانهٔ واژه',
          'سینما لاله‌زار',
          'خانهٔ مهارت',
          'مدرسهٔ توکان',
          'دفتر خاطرات',
          'استودیوی آوا',
          'صفحه‌فروشی'
        ][id];
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: RepaintBoundary(
            child: CustomPaint(
                painter: _Lamp(id),
                child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 19, vertical: 16),
                    child: Row(children: [
                      Icon(
                          const [
                            Icons.radio,
                            Icons.menu_book,
                            Icons.theaters,
                            Icons.palette,
                            Icons.school,
                            Icons.person_pin,
                            Icons.mic,
                            Icons.album
                          ][id],
                          size: 29,
                          color: ivory),
                      const SizedBox(width: 9),
                      Expanded(
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(label,
                                  style: const TextStyle(
                                      color: ivory,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(
                                            color: Colors.black54,
                                            offset: Offset(1, 3)),
                                        Shadow(
                                            color: Colors.orange,
                                            blurRadius: 10)
                                      ])))),
                      const SizedBox(width: 8),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('دههٔ',
                            style: TextStyle(color: ivory, fontSize: 10)),
                        Text(era,
                            style: const TextStyle(
                                color: ivory,
                                height: 1.1,
                                fontSize: 18,
                                fontWeight: FontWeight.w900))
                      ])
                    ])))));
  }
}

class _Lamp extends CustomPainter {
  final int id;
  _Lamp(this.id);
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    final p = Paint();
    RRect panel(double n) =>
        RRect.fromRectAndRadius(r.deflate(n), Radius.circular(16 - n * .5));
    c.drawRRect(panel(0), p..color = const Color(0xff341f18));
    c.drawRRect(
        panel(10),
        p
          ..shader = LinearGradient(colors: [
            velvet[id],
            Color.lerp(velvet[id], Colors.black, .47)!
          ], begin: Alignment.topCenter, end: Alignment.bottomCenter)
              .createShader(r));
    p
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xffda9654);
    for (final n in [1.0, 10.0, 13.0]) c.drawRRect(panel(n), p);
    p.style = PaintingStyle.fill;
    void bulb(Offset pt, int i) {
      final lit = (i + id) % 4 != 0;
      c.drawCircle(
          pt,
          4,
          p
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
            ..color = lit ? Colors.orange : Colors.deepOrange.shade700);
      c.drawCircle(
          pt,
          2.1,
          p
            ..maskFilter = null
            ..color = lit ? const Color(0xfffff3bc) : const Color(0xffff9862));
    }

    final n = math.max(1, ((s.width - 32) / 14).round());
    for (int i = 0; i <= n; i++) {
      final x = 16 + i * (s.width - 32) / n;
      bulb(Offset(x, 5.6), i);
      bulb(Offset(x, s.height - 5.6), n - i);
    }
    for (double y = 18; y < s.height - 12; y += 13) {
      bulb(Offset(5.5, y), 1);
      bulb(Offset(s.width - 5.5, y), 1);
    }
  }

  @override
  bool shouldRepaint(_Lamp old) => old.id != id;
}
