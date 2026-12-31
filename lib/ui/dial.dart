import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/store.dart';
import '../core/voice.dart';
import '../groups/share.dart';
import '../groups/group_ui.dart' show ClassesHome;
import '../music/music_data.dart';
import '../music/music_ui.dart';
import '../music/music_service.dart';
import '../series/series_data.dart';
import '../series/series_ui.dart';
import 'mailbox.dart';
import 'marquee.dart';
import 'studio.dart';
import 'press.dart';

const channels = {
  'listening': 'شنیدن',
  'speaking': 'گفتن',
  'reading': 'خواندن',
  'writing': 'نوشتن',
  'grammar': 'دستور زبان',
  'tprs': 'داستان',
  'games': 'بازی‌ها',
  'accent': 'لهجه',
  'roleplay': 'نقش‌آفرینی',
  'studio': 'آوا و مترجم',
  'music': 'آهنگ‌ها',
  'groups': 'کلاس‌های من',
  'mail': 'پیام‌ها',
  '1': 'واژگان',
  '2': 'سینما',
  '3': 'مهارت‌ها',
  '4': 'کلاس زنده',
  '5': 'پروفایل'
};

class Dial extends StatefulWidget {
  final ValueChanged<int> go;
  const Dial(this.go, {super.key});
  @override
  State<Dial> createState() => _Dial();
}

class _Dial extends State<Dial> {
  String get prefix => 'dial14_${Store.uid}';
  late final pins =
      Store.p.getStringList('${prefix}_pins')?.toSet() ?? <String>{};
  late final recent =
      Store.p.getStringList('${prefix}_recent')?.toList() ?? <String>[];
  List<MusicTrack> songs = [];
  List<SeriesInfo> films = [];
  String filter = '', mode = 'پیشنهاد روز';
  static const modes = [
    'پیشنهاد روز',
    'صفحه‌ها',
    'سانس سینما',
    'سنجاق‌ها',
    'اخیراً',
    'رادیوگردی'
  ];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final s = await MusicCatalog.load();
    final f = jsonDecode(
            await rootBundle.loadString('assets/series/catalog.json'))['series']
        as List;
    if (!mounted) return;
    setState(() {
      songs = s;
      films = f.map((e) => SeriesInfo.fromJson(e)).toList();
    });
  }

  Map<String, String> get titles => {
        ...channels,
        for (final s in songs) 'm/${s.id}': '${s.displayTitle} • ${s.artist}',
        for (final f in films) 'c/${f.id}': '${f.titleFa} • ${f.episodeLabel}'
      };
  Future<void> open(String id) async {
    final i = int.tryParse(id);
    final Widget? page = switch (id) {
      'studio' => const Studio(),
      'music' => const MusicHubPage(),
      'groups' => const ClassesHome(),
      'mail' => const MailboxPage(),
      _ when id.startsWith('m/') => MusicPlayerPage(
          tracks: songs,
          initialIndex: songs.indexWhere((s) => id == 'm/${s.id}')),
      _ when id.startsWith('c/') =>
        SeriesSeasonPage(info: films.firstWhere((f) => id == 'c/${f.id}')),
      _ => hubPage(id)
    };
    setState(() {
      recent.remove(id);
      recent.insert(0, id);
      if (recent.length > 12) recent.removeLast();
    });
    Store.p.setStringList('${prefix}_recent', recent);
    if (i != null) {
      widget.go(i);
      return;
    }
    if (page != null) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      if (mounted) setState(() {});
    }
  }

  final q = TextEditingController();
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = titles;
    final day = Store.today();
    final items = filter.isNotEmpty
        ? labels.keys.where((id) {
            var name = labels[id]!;
            if (id.startsWith('m/')) {
              final t = songs.firstWhere((e) => id == 'm/${e.id}');
              name += ' ${t.titleFa} ${t.titleEn}';
            }
            if (id.startsWith('c/'))
              name += ' ${films.firstWhere((e) => id == 'c/${e.id}').titleEn}';
            return name.toLowerCase().contains(filter.toLowerCase());
          }).toList()
        : switch (mode) {
            'صفحه‌ها' => [for (final t in songs) 'm/${t.id}'],
            'سانس سینما' => [for (final t in films) 'c/${t.id}'],
            'سنجاق‌ها' => pins.where(labels.containsKey).toList(),
            'اخیراً' => recent.where(labels.containsKey).toList(),
            'رادیوگردی' => channels.keys.toList(),
            _ => [
                if (songs.isNotEmpty) 'm/${songs[day % songs.length].id}',
                if (films.isNotEmpty) 'c/${films[day % films.length].id}',
                channels.keys.elementAt(day % 9)
              ]
          };
    final resume = MusicProgress.lastTrackId;
    return Card(
        color: const Color(0xff123633),
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                const Expanded(
                    child: Text('انتخاب موج',
                        style: TextStyle(
                            color: ivory,
                            fontWeight: FontWeight.w900,
                            fontSize: 18))),
                if (labels.containsKey('m/$resume'))
                  IconButton(
                      tooltip: 'آخرین آهنگ',
                      onPressed: () => open('m/$resume'),
                      icon: const Icon(Icons.replay, color: ivory)),
                IconButton(
                    tooltip: 'موج شانسی',
                    onPressed: items.isEmpty
                        ? null
                        : () => open(items[Random().nextInt(items.length)]),
                    icon: const Icon(Icons.shuffle, color: ivory))
              ]),
              TextField(
                  controller: q,
                  onChanged: (v) => setState(() => filter = v.trim()),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.black26,
                      hintText: 'آهنگ، خواننده، فیلم یا درس',
                      hintStyle:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: ivory),
                      suffixIcon: filter.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear, color: ivory),
                              onPressed: () => setState(() {
                                    q.clear();
                                    filter = '';
                                  })))),
              SizedBox(
                  height: 56,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final m in modes)
                      Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                              label: Text(m),
                              selected: filter.isEmpty && mode == m,
                              onSelected: (_) => setState(() {
                                    mode = m;
                                    q.clear();
                                    filter = '';
                                  })))
                  ])),
              if (items.isEmpty)
                Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                        filter.isNotEmpty
                            ? 'موردی پیدا نشد'
                            : mode == 'سنجاق‌ها'
                                ? 'با سنجاق کنار هر عنوان آن را اینجا نگه دار.'
                                : 'از این پنل یک برنامه باز کن.',
                        style: const TextStyle(color: ivory))),
              if (items.isNotEmpty)
                SizedBox(
                    height: 145,
                    child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, i) => const SizedBox(width: 9),
                        itemBuilder: (_, i) {
                          final id = items[i],
                              song = id.startsWith('m/'),
                              movie = id.startsWith('c/');
                          return SizedBox(
                              width: 146,
                              child: Material(
                                  color: velvet[movie
                                      ? 2
                                      : song
                                          ? 7
                                          : i % 8],
                                  borderRadius: BorderRadius.circular(16),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                      onTap: () => open(id),
                                      child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(children: [
                                                  if (song)
                                                    MusicArtwork(
                                                        track: songs.firstWhere(
                                                            (t) =>
                                                                id ==
                                                                'm/${t.id}'),
                                                        size: 61)
                                                  else
                                                    Icon(
                                                        movie
                                                            ? Icons.local_movies
                                                            : Icons.radio,
                                                        size: 44,
                                                        color: ivory),
                                                  const Spacer(),
                                                  IconButton(
                                                      tooltip: pins.contains(id)
                                                          ? 'برداشتن سنجاق'
                                                          : 'سنجاق کردن',
                                                      onPressed: () {
                                                        setState(() {
                                                          if (!pins.remove(id))
                                                            pins.add(id);
                                                        });
                                                        Store.p.setStringList(
                                                            '${prefix}_pins',
                                                            pins.toList());
                                                      },
                                                      icon: Icon(
                                                          pins.contains(id)
                                                              ? Icons.push_pin
                                                              : Icons
                                                                  .push_pin_outlined,
                                                          color: ivory))
                                                ]),
                                                const Spacer(),
                                                Text(labels[id]!,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        height: 1.35,
                                                        fontWeight:
                                                            FontWeight.bold))
                                              ])))));
                        })),
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.campaign, color: ivory),
                  title:
                      const Text('گویندهٔ روز', style: TextStyle(color: ivory)),
                  subtitle: Text(stations[0].scenes[day % 7].en,
                      style: const TextStyle(color: Colors.white70),
                      textDirection: TextDirection.ltr),
                  onTap: () => Voice.sayIn(stations[0].scenes[day % 7].en,
                      language: 'en'),
                  trailing: IconButton(
                      tooltip: 'تمرین در آوا',
                      icon: const Icon(Icons.mic, color: ivory),
                      onPressed: () => open('studio')))
            ])));
  }
}
