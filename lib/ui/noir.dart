import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../music/music_ui.dart';
import '../music/music_data.dart';
import '../music/music_service.dart';
import '../core/store.dart';
import 'studio.dart';

const jade = Color(0xffb7f6cb);

class NoirBackdrop extends StatelessWidget {
  final Widget child;
  const NoirBackdrop(this.child, {super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
            Color(0xff382c40),
            Color(0xff121316),
            Color(0xff101518),
            Color(0xff213832)
          ])),
      child: child);
}

class NoirHome extends StatefulWidget {
  final ValueChanged<int> go;
  const NoirHome(this.go, {super.key});
  @override
  State<NoirHome> createState() => _NoirHomeState();
}

class _NoirHomeState extends State<NoirHome> {
  late final catalog = MusicCatalog.load();
  void open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  Widget glass(Widget child, VoidCallback onTap) => ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
              color: Colors.white.withAlpha(15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                  side: BorderSide(color: Colors.white.withAlpha(31))),
              child: InkWell(
                  onTap: onTap,
                  child: Padding(
                      padding: const EdgeInsets.all(16), child: child)))));
  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 115),
              children: [
            Row(children: [
              const Expanded(
                  child: Text('SHAVIX    /    NOIR',
                      style: TextStyle(
                          letterSpacing: 3,
                          fontWeight: FontWeight.w900,
                          color: jade))),
              IconButton(
                  onPressed: () => widget.go(5),
                  icon: const Icon(Icons.tune),
                  tooltip: 'تم و پروفایل')
            ]),
            const Text('امروز چی گوش کنیم؟',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            ValueListenableBuilder<int>(
                valueListenable: Store.tick,
                builder: (_, v, c) => Text(
                    '${Store.streak} روز پیاپی     •     ${Store.todayXp} امتیاز امروز',
                    style: const TextStyle(color: Colors.white70))),
            const SizedBox(height: 20),
            glass(
                Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('جهان موسیقی',
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w900)),
                        const Text('۳۷ آهنگ با متن، تمرین و آزمون',
                            style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                            onPressed: () => open(const MusicHubPage()),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('کتابخانه'))
                      ])),
                  const SizedBox(width: 8),
                  FutureBuilder<List<MusicTrack>>(
                      future: catalog,
                      builder: (ctx, snap) {
                        final tracks = snap.data;
                        if (tracks == null || tracks.isEmpty)
                          return const Icon(Icons.headphones, size: 60);
                        return MusicArtwork(
                            track: tracks.firstWhere(
                                (t) => t.id == MusicProgress.lastTrackId,
                                orElse: () =>
                                    tracks[Store.today() % tracks.length]),
                            size:
                                MediaQuery.sizeOf(ctx).width < 400 ? 92 : 146);
                      })
                ]),
                () => open(const MusicHubPage())),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (_, c) {
              final columns = c.maxWidth > 760 ? 3 : 2;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final e in [
                  (1, 'واژه‌ها', Icons.style_outlined, jade),
                  (2, 'سریال‌ها', Icons.live_tv, const Color(0xffffc4aa)),
                  (
                    3,
                    'مهارت‌ها',
                    Icons.school_outlined,
                    const Color(0xffcdbaff)
                  ),
                  (4, 'کلاس', Icons.groups_outlined, const Color(0xffaccfff)),
                  (6, 'آوا ۱۱۳', Icons.graphic_eq, jade),
                  (7, 'رادیو ایران', Icons.radio_rounded, const Color(0xffffc0d1))
                ])
                  SizedBox(
                      width: (c.maxWidth - 12 * (columns - 1)) / columns,
                      child: glass(
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                    backgroundColor: e.$4,
                                    foregroundColor: Colors.black87,
                                    child: Icon(e.$3)),
                                const SizedBox(height: 20),
                                Text(e.$2,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold))
                              ]), () {
                        if (e.$1 == 6) {
                          open(const Studio());
                        } else if (e.$1 == 7) {
                          Store.setTheme('iran');
                        } else {
                          widget.go(e.$1);
                        }
                      }))
              ]);
            })
          ]));
}
