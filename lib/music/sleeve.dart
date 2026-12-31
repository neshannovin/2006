part of 'music_ui.dart';

final _vintage = ValueNotifier<bool>(Store.p.getBool('iran_sleeve14') ?? true);
void _flipSleeve() {
  _vintage.value = !_vintage.value;
  Store.p.setBool('iran_sleeve14', _vintage.value);
}

class MusicArtwork extends StatelessWidget {
  final MusicTrack track;
  final double size;
  final bool? vintage;
  const MusicArtwork(
      {super.key, required this.track, this.size = 160, this.vintage});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
      valueListenable: _vintage,
      builder: (context, printing, _) {
        final retro = vintage ?? printing;
        final n = track.colorSeed.abs();
        final ink = velvet[n % 8];
        final photo = Image.asset('assets/music/covers/${track.id}.jpg',
            fit: BoxFit.cover,
            width: size,
            height: size,
            cacheWidth: (size * 2.5).ceil().clamp(96, 900).toInt(),
            errorBuilder: (_, e, s) => CustomPaint(
                painter: _MusicArtworkPainter(seed: n, accent: ink)));
        return Semantics(
            label: retro ? 'چاپ دههٔ پنجاه' : 'کاور آلبوم',
            child: Container(
                width: size,
                height: size,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                    color: ivory,
                    borderRadius: BorderRadius.circular(size * .063),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black45,
                          offset: Offset(0, size * .043),
                          blurRadius: size * .1)
                    ]),
                child: !retro
                    ? photo
                    : Stack(fit: StackFit.expand, children: [
                        Positioned(
                            left: size * .055,
                            right: size * .055,
                            top: size * .05,
                            bottom: size * .22,
                            child: ClipPath(
                                clipper: _Arch(n),
                                child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      1.02,
                                      .23,
                                      .07,
                                      0,
                                      12,
                                      .14,
                                      .87,
                                      .09,
                                      0,
                                      5,
                                      .1,
                                      .22,
                                      .52,
                                      0,
                                      8,
                                      0,
                                      0,
                                      0,
                                      1,
                                      0
                                    ]),
                                    child: photo))),
                        CustomPaint(painter: _RecordPrint(n, ink)),
                        Positioned(
                            right: size * .04,
                            bottom: size * .036,
                            left: size * .19,
                            height: size * .14,
                            child: FittedBox(
                                fit: BoxFit.contain,
                                alignment: Alignment.centerRight,
                                child: Text(track.displayTitle,
                                    style: TextStyle(
                                        color: ink,
                                        fontWeight: FontWeight.w900)))),
                        Positioned(
                            left: size * .043,
                            bottom: size * .045,
                            child: Icon(Icons.album,
                                color: ink, size: size * .115)),
                        if (size >= 90)
                          Positioned(
                              top: size * .05,
                              right: size * .045,
                              child: Container(
                                  color: ink,
                                  padding: EdgeInsets.all(size * .025),
                                  child: Text('صفحه  •  ۵۰',
                                      style: TextStyle(
                                          fontSize: size * .061,
                                          color: ivory,
                                          fontWeight: FontWeight.bold))))
                      ])));
      });
}

class _Arch extends CustomClipper<Path> {
  final int n;
  _Arch(this.n);
  @override
  Path getClip(Size s) => Path()
    ..addRRect(RRect.fromRectAndCorners(Offset.zero & s,
        topLeft: Radius.circular(s.width * (n.isEven ? 0.45 : 0.12)),
        topRight: Radius.circular(s.width * (n % 3 == 1 ? 0.1 : 0.45)),
        bottomRight: Radius.circular(s.width * .09)));
  @override
  bool shouldReclip(_Arch old) => n != old.n;
}

class _RecordPrint extends CustomPainter {
  final int n;
  final Color ink;
  _RecordPrint(this.n, this.ink);
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 200);
    final p = Paint();
    for (int i = 0; i < 3; i++) {
      c.drawArc(
          Rect.fromCircle(center: const Offset(9, 106), radius: 43 + i * 9),
          -.15,
          pi * .55,
          false,
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..color =
                [ink, const Color(0xffdb532d), const Color(0xffe7ab3c)][i]);
    }
    final rng = Random(n);
    p
      ..style = PaintingStyle.fill
      ..color = const Color(0x252c2214);
    for (int i = 0; i < 420; i++)
      c.drawCircle(
          Offset(rng.nextDouble() * 200, rng.nextDouble() * 200), .56, p);
    c.drawLine(
        const Offset(10, 160),
        const Offset(190, 160),
        p
          ..strokeWidth = 1.4
          ..color = ink);
  }

  @override
  bool shouldRepaint(_RecordPrint old) => old.n != n;
}

class MeaningLine extends StatelessWidget {
  final MusicLyricLine line;
  final String translation;
  final int activeWord;
  final TextDirection direction;
  final ValueChanged<String> speak;
  const MeaningLine(
      {super.key,
      required this.line,
      required this.translation,
      required this.activeWord,
      required this.direction,
      required this.speak});
  @override
  Widget build(BuildContext context) {
    final tokens = translation.trim().split(RegExp(r'\s+'));
    final lit = line.translation == translation &&
            activeWord >= 0 &&
            activeWord < line.links.length
        ? line.links[activeWord]
        : const <int>[];
    return Directionality(
        textDirection: direction,
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: () => speak(translation),
            child: Wrap(spacing: 2, runSpacing: 2, children: [
              for (final (j, w) in tokens.indexed)
                GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => speak(w),
                    onDoubleTap: () => speak(translation),
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 2),
                        decoration: BoxDecoration(
                            color: lit.contains(j) ? _mint : Colors.transparent,
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(w,
                            style: TextStyle(
                                color: lit.contains(j)
                                    ? _musicBg
                                    : activeWord >= 0
                                        ? _mint
                                        : _musicSoft,
                                fontSize: 14,
                                fontWeight: FontWeight.w700))))
            ])));
  }
}
