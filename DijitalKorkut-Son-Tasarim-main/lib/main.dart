import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const KorkutApp());
const cream = Color(0xFFFAF6EC);
const wine = Color(0xFF861B36);
const gold = Color(0xFFC79443);
const navy = Color(0xFF20354B);
const titles = <String>[
  'Dede Korkut',
  'Dirse Han Oğlu Boğaç Han',
  'Kam Püre Oğlu Bamsı Beyrek',
  "Salur Kazan'ın Obasının Yağmalandığı Boyu",
  "Basat'ın Tepegözü Öldürdüğü Boy",
  'Geçmişten Gelen Sözler',
];

class Activity {
  final String title, url;
  const Activity(this.title, this.url);
}

const activities = <int, List<Activity>>{
  1: [
    Activity('Kelime Avı', 'https://wordwall.net/tr/resource/100511281/kelime-av%C4%B1'),
    Activity('Değerlerle Boğaç Han', 'https://wordwall.net/tr/resource/103443219/de%C4%9Ferlerle-bo%C4%9Fa%C3%A7-han'),
    Activity('Destansı Kavramlar', 'https://wordwall.net/tr/resource/103445337/destans%C4%B1-kavramlar'),
  ],
  2: [
    Activity('Bamsı Beyrek Çarkı', 'https://wordwall.net/tr/resource/103532166/bams%C4%B1-beyrek-%C3%A7ark%C4%B1'),
    Activity('Bir Soru Bir Değer', 'https://wordwall.net/tr/resource/103528737/bir-soru-bir-de%C4%9Fer'),
    Activity('Cümle Tamamlama', 'https://wordwall.net/tr/resource/103532979/c%C3%BCmle-tamamlama'),
    Activity('Ahlaki İkilem', 'https://wordwall.net/tr/resource/103530459/ahlaki-ikilem'),
    Activity('Dede Korkut ve Değerler', 'https://wordwall.net/tr/resource/103531433/dede-korkut-ve-de%C4%9Ferler'),
  ],
  3: [
    Activity('Kahramanın İzinde', 'https://wordwall.net/tr/resource/100970413/kahraman%C4%B1n-izinde'),
    Activity('Doğru Yanlış Çarkı', 'https://wordwall.net/tr/resource/100522921/do%C4%9Fru-yanl%C4%B1%C5%9F-%C3%A7ark%C4%B1'),
    Activity('Değer Kutum', 'https://wordwall.net/tr/resource/100521536/de%C4%9Fer-kutum'),
  ],
  4: [
    Activity('Bir Karakter Bir Özellik', 'https://wordwall.net/tr/resource/100512502/bir-karakter-bir-%C3%B6zellik'),
    Activity('Soru-Cevap', 'https://wordwall.net/tr/resource/100517361/soru-cevap'),
    Activity('Görsel Okuma', 'https://wordwall.net/tr/resource/100517945/g%C3%B6rsel-okuma'),
  ],
  5: [
    Activity("Korkut Ata'dan Atasözleri-1", 'https://wordwall.net/tr/resource/102389143/korkut-atadan-atas%C3%B6zleri-1'),
    Activity("Korkut Ata'dan Atasözleri-2", 'https://wordwall.net/tr/resource/102389699/korkut-atadan-atas%C3%B6zleri-2'),
  ],
};

void openPage(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
Future<void> openExternal(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
}


class RewardStore {
  static const _pointsKey = 'reward_points_v1';
  static const _booksKey = 'reward_completed_books_v1';
  static const _activitiesKey = 'reward_completed_activities_v1';

  static Future<int> points() async =>
      (await SharedPreferences.getInstance()).getInt(_pointsKey) ?? 0;

  static Future<Set<int>> completedBooks() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_booksKey) ?? <String>[]).map(int.parse).toSet();
  }

  static Future<Set<String>> completedActivities() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_activitiesKey) ?? <String>[]).toSet();
  }

  static Future<void> _addPoints(SharedPreferences p, int amount) async {
    await p.setInt(_pointsKey, (p.getInt(_pointsKey) ?? 0) + amount);
  }

  static String _today() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static Future<void> recordPage(int book, int page, int totalPages) async {
    final p = await SharedPreferences.getInstance();
    final key = 'visited_pages_book_${book + 1}';
    final visited = (p.getStringList(key) ?? <String>[]).toSet();
    final pageText = page.toString();
    if (visited.add(pageText)) {
      await p.setStringList(key, visited.toList());
    }
    final dailyKey = 'daily_read_pages_${_today()}';
    final dailyPages = (p.getStringList(dailyKey) ?? <String>[]).toSet();
    if (dailyPages.add('$book:$page')) {
      await p.setStringList(dailyKey, dailyPages.toList());
      if (dailyPages.length >= 5) await _checkDailyStreak(p);
    }
    if (visited.length >= totalPages) {
      final books = (p.getStringList(_booksKey) ?? <String>[]).toSet();
      if (books.add(book.toString())) {
        await p.setStringList(_booksKey, books.toList());
        await _addPoints(p, 100);
        final count = books.length;
        if (count == 2) await _addPoints(p, 100);
        if (count == 4) await _addPoints(p, 150);
        if (count == 6) await _addPoints(p, 200);
      }
    }
  }

  static Future<void> completeActivity(String url) async {
    final p = await SharedPreferences.getInstance();
    final items = (p.getStringList(_activitiesKey) ?? <String>[]).toSet();
    if (items.add(url)) {
      await p.setStringList(_activitiesKey, items.toList());
      await _addPoints(p, 25);
      final count = items.length;
      if (count == 4) await _addPoints(p, 50);
      if (count == 8) await _addPoints(p, 100);
      if (count == 12) await _addPoints(p, 150);
      if (count == 16) await _addPoints(p, 200);
    }
    await p.setBool('daily_activity_${_today()}', true);
    await _checkDailyStreak(p);
  }

  static Future<void> _checkDailyStreak(SharedPreferences p) async {
    final today = _today();
    if ((p.getStringList('daily_read_pages_$today')?.length ?? 0) < 5 ||
        !(p.getBool('daily_activity_$today') ?? false) ||
        p.getString('daily_streak_awarded_date') == today) return;

    final last = p.getString('daily_streak_last_date');
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayText =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    final streak = last == yesterdayText ? (p.getInt('daily_streak') ?? 0) + 1 : 1;
    await p.setInt('daily_streak', streak);
    await p.setString('daily_streak_last_date', today);
    await p.setString('daily_streak_awarded_date', today);
    if (streak % 3 == 0) await _addPoints(p, 15);
  }

  static Future<int> todayPages() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList('daily_read_pages_${_today()}') ?? <String>[]).length;
  }

  static Future<bool> todayActivity() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('daily_activity_${_today()}') ?? false;
  }

  static Future<int> streak() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt('daily_streak') ?? 0;
  }

  static const stages = <String>[
    'Hikâye Yolcusu',
    "Boğaç Han'ın İzinde",
    "Bamsı Beyrek'in Dostu",
    "Salur Kazan'ın Yiğidi",
    "Basat'ın Cesareti",
    "Korkut Ata'nın Varisi",
  ];
}

class KorkutApp extends StatelessWidget {
  const KorkutApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Dijital Korkut Hikâyeleri',
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(seedColor: wine),
      appBarTheme: const AppBarTheme(backgroundColor: cream, foregroundColor: navy),
      cardTheme: CardThemeData(color: Colors.white, elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    ),
    home: const MainShell(),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(onNavigate: (i) => setState(() => tab = i)),
      const BooksPage(),
      const ActivitiesPage(),
      const VideoPage(),
      const ProjectPage(),
      const AchievementsPage(),
    ];
    return Scaffold(body: SafeArea(child: pages[tab]), bottomNavigationBar: NavigationBar(
      height: 76, labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11)),
      backgroundColor: const Color(0xFFFFFCF7), selectedIndex: tab,
      indicatorColor: const Color(0xFFF4DCE1), onDestinationSelected: (i) => setState(() => tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: wine), label: 'Ana Sayfa'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: wine), label: 'Kitaplar'),
        NavigationDestination(icon: Icon(Icons.extension_outlined), selectedIcon: Icon(Icons.extension, color: wine), label: 'Etkinlikler'),
        NavigationDestination(icon: Icon(Icons.play_circle_outline), selectedIcon: Icon(Icons.play_circle, color: wine), label: 'Videolar'),
        NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info, color: wine), label: 'Proje'),
        NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events, color: wine), label: 'Ödüller'),
      ],
    ));
  }
}

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Center(
        child: Image.asset(
          'assets/images/logo.png',
          height: 190,
          fit: BoxFit.contain,
          semanticLabel: 'Dijital Korkut Hikâyeleri logosu',
        ),
      ),
    ),
    const SizedBox(height: 14),
    const InfoCard(icon: Icons.auto_awesome, heading: 'Projenin Amacı', body: 'Dede Korkut hikâyelerini kitaplar, videolar ve dijital etkinliklerle yeni nesillere ulaştırmak.'),
    const SizedBox(height: 10),
    Card(color: const Color(0xFFFFF0D6), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.wb_sunny_outlined, color: gold), SizedBox(width: 8), Text('Günün Sözü', style: TextStyle(color: wine, fontSize: 18, fontWeight: FontWeight.bold))]),
      const SizedBox(height: 8), const Text('“Eski pamuk bez olmaz, eski düşman dost olmaz.”', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      const SizedBox(height: 5), const Text('Dede Korkut'), const SizedBox(height: 10),
      FilledButton(style: FilledButton.styleFrom(backgroundColor: wine), onPressed: () => onNavigate(4), child: const Text('Projeyi Tanı →')),
    ]))),
    const SizedBox(height: 14), const Text('Kitaplar', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
    ...List.generate(3, (i) => Card(child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFF6E6C8), child: Text('${i + 1}', style: const TextStyle(color: wine))), title: Text(titles[i]), trailing: const Icon(Icons.chevron_right), onTap: () => openPage(context, BookDetailPage(index: i))))),
    OutlinedButton(onPressed: () => onNavigate(1), child: const Text('6 Kitabın Tamamı')),
    const SizedBox(height: 10),
    FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: wine), onPressed: () => onNavigate(2), icon: const Icon(Icons.extension), label: const Text('16 Dijital Oyun ve Etkinlik')),
    const SizedBox(height: 8),
    OutlinedButton.icon(onPressed: () => onNavigate(3), icon: const Icon(Icons.play_arrow), label: const Text('Tanıtım Videosunu İzle')),
  ]);
}
class InfoCard extends StatelessWidget {
  final IconData icon; final String heading, body;
  const InfoCard({super.key, required this.icon, required this.heading, required this.body});
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(17), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: gold), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(heading, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), const SizedBox(height: 5), Text(body)]))])));
}
class BooksPage extends StatelessWidget {
  const BooksPage({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Kitaplar', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: navy)),
    const SizedBox(height: 6), const Text('6 ayrı PDF • İnternet olmadan okunabilir'), const SizedBox(height: 14),
    ...List.generate(titles.length, (i) => Card(child: Padding(padding: const EdgeInsets.all(8), child: ListTile(
      leading: Container(width: 54, height: 64, decoration: BoxDecoration(color: const Color(0xFFF1E1C6), borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.menu_book, color: wine, size: 29)),
      title: Text(titles[i], style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('Kitap ${i + 1} • PDF${activities[i] == null ? '' : ' • ${activities[i]!.length} etkinlik'}'),
      trailing: const Icon(Icons.chevron_right, color: wine), onTap: () => openPage(context, BookDetailPage(index: i)),
    )))),
  ]);
}
class BookDetailPage extends StatelessWidget {
  final int index;
  const BookDetailPage({super.key, required this.index});
  @override Widget build(BuildContext context) {
    final items = activities[index] ?? const <Activity>[];
    return Scaffold(appBar: AppBar(title: Text(titles[index], style: const TextStyle(fontSize: 17))), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Icon(Icons.auto_stories, size: 78, color: gold), const SizedBox(height: 12),
      Text(titles[index], textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 14), FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: wine, padding: const EdgeInsets.all(16)),
        onPressed: () => openPage(context, PdfReader(index: index)), icon: const Icon(Icons.menu_book), label: const Text('Kitabı Oku')),
      const SizedBox(height: 20),
      Text('Dijital Oyunlar ve Etkinlikler (${items.length})', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy)),
      if (items.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('Bu kitap için henüz etkinlik bağlantısı eklenmedi.')),
      ...items.map((a) => ActivityTile(activity: a)),
    ]));
  }
}

class PdfReader extends StatefulWidget {
  final int index;
  const PdfReader({super.key, required this.index});
  @override State<PdfReader> createState() => _PdfReaderState();
}
class _PdfReaderState extends State<PdfReader> {
  PdfController? controller;
  int current = 1;
  int total = 0;
  bool loading = true;
  String? error;
  String get progressKey => 'last_page_book_${widget.index + 1}';
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final doc = await PdfDocument.openAsset('assets/books/kitap${widget.index + 1}.pdf');
      final initial = (prefs.getInt(progressKey) ?? 1).clamp(1, doc.pagesCount).toInt();
      if (!mounted) { await doc.close(); return; }
      setState(() {
        total = doc.pagesCount;
        current = initial;
        controller = PdfController(document: Future.value(doc), initialPage: initial);
        loading = false;
      });
      await RewardStore.recordPage(widget.index, initial, doc.pagesCount);
    } catch (e) {
      if (mounted) setState(() { error = 'PDF açılamadı: $e'; loading = false; });
    }
  }
  Future<void> _pageChanged(int page) async {
    if (!mounted) return;
    setState(() => current = page);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(progressKey, page);
    await RewardStore.recordPage(widget.index, page, total);
  }
  void _go(int page) {
    if (controller == null || page < 1 || page > total) return;
    controller!.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
  }
  Future<void> _choosePage() async {
    final input = TextEditingController(text: '$current');
    final page = await showDialog<int>(context: context, builder: (context) => AlertDialog(
      title: const Text('Sayfaya git'), content: TextField(controller: input, keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'Sayfa numarası (1–$total)')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        TextButton(onPressed: () => Navigator.pop(context, int.tryParse(input.text)), child: const Text('Git'))],
    ));
    input.dispose();
    if (page != null) _go(page);
  }
  @override void dispose() { controller?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(titles[widget.index], style: const TextStyle(fontSize: 16))),
    body: loading ? const Center(child: CircularProgressIndicator()) : error != null ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(error!))) : Column(children: [
      Expanded(child: PdfView(controller: controller!, scrollDirection: Axis.horizontal, pageSnapping: true,
        onPageChanged: _pageChanged, onDocumentError: (e) { if (mounted) setState(() => error = '$e'); })),
      SafeArea(top: false, child: Container(color: const Color(0xFFFFF8EC), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: current > 1 ? () => _go(current - 1) : null,
          icon: const Icon(Icons.chevron_left), label: const Text('Önceki'))),
        TextButton(onPressed: _choosePage, child: Text('$current / $total', style: const TextStyle(fontWeight: FontWeight.bold, color: wine))),
        Expanded(child: FilledButton(onPressed: current < total ? () => _go(current + 1) : null,
          style: FilledButton.styleFrom(backgroundColor: wine), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Sonraki'), Icon(Icons.chevron_right)]))),
      ]))),
    ]),
  );
}

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Dijital Oyunlar ve Etkinlikler', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: navy)),
    const SizedBox(height: 6), const Text('16 Wordwall etkinliği • Oynamak için internet gerekir'), const SizedBox(height: 14),
    for (final entry in activities.entries) ...[
      Padding(padding: const EdgeInsets.fromLTRB(4, 15, 4, 6), child: Text(titles[entry.key], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: wine))),
      ...entry.value.map((a) => ActivityTile(activity: a)),
    ],
  ]);
}
class ActivityTile extends StatefulWidget {
  final Activity activity;
  const ActivityTile({super.key, required this.activity});
  @override State<ActivityTile> createState() => _ActivityTileState();
}
class _ActivityTileState extends State<ActivityTile> {
  bool completed = false;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final items = await RewardStore.completedActivities();
    if (mounted) setState(() => completed = items.contains(widget.activity.url));
  }
  Future<void> _markCompleted() async {
    final wasCompleted = completed;
    await RewardStore.completeActivity(widget.activity.url);
    if (mounted) setState(() => completed = true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(wasCompleted
          ? 'Günlük etkinlik hedefin kaydedildi.'
          : 'Etkinlik tamamlandı! 25 puan kazandın.')));
  }
  Future<void> _confirmComplete() async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Etkinliği tamamladın mı?'),
      content: const Text('Wordwall etkinliğini bitirdiysen tamamlandı olarak işaretleyebilirsin. Puan yalnızca bir kez verilir.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Henüz değil')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Tamamladım')),
      ],
    ));
    if (confirm == true) await _markCompleted();
  }
  @override Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(completed ? Icons.check_circle : Icons.extension, color: completed ? Colors.green : gold),
    title: Text(widget.activity.title),
    subtitle: Text(completed ? 'Tamamlandı • Ödül alındı' : 'Wordwall • İnternet bağlantısı gerekli'),
    trailing: completed
        ? FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              foregroundColor: const Color(0xFF26734D),
              backgroundColor: const Color(0xFFE1F2E8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _confirmComplete,
            icon: const Icon(Icons.check_circle, size: 17),
            label: const Text('Tamamlandı', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          )
        : FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: wine,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _confirmComplete,
            icon: const Icon(Icons.done_all, size: 17),
            label: const Text('Bitirdim', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
    onTap: () => openExternal(context, widget.activity.url),
  ));
}
class ActivityWebPage extends StatefulWidget {
  final Activity activity;
  const ActivityWebPage({super.key, required this.activity});
  @override State<ActivityWebPage> createState() => _ActivityWebPageState();
}
class _ActivityWebPageState extends State<ActivityWebPage> {
  late final WebViewController web;
  int progress = 0;
  @override void initState() {
    super.initState();
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onProgress: (value) { if (mounted) setState(() => progress = value); }))
      ..loadRequest(Uri.parse(widget.activity.url));
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.activity.title, style: const TextStyle(fontSize: 16)), actions: [
      IconButton(tooltip: 'Tarayıcıda aç', onPressed: () => openExternal(context, widget.activity.url), icon: const Icon(Icons.open_in_browser)),
    ]),
    body: Column(children: [if (progress < 100) LinearProgressIndicator(value: progress / 100),
      Expanded(child: WebViewWidget(controller: web))]),
  );
}


class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});
  @override State<AchievementsPage> createState() => _AchievementsPageState();
}
class _AchievementsPageState extends State<AchievementsPage> {
  Future<Map<String, dynamic>> _load() async {
    final books = await RewardStore.completedBooks();
    final acts = await RewardStore.completedActivities();
    return {
      'points': await RewardStore.points(),
      'books': books.length,
      'activities': acts.length,
      'pages': await RewardStore.todayPages(),
      'dailyActivity': await RewardStore.todayActivity(),
      'streak': await RewardStore.streak(),
    };
  }
  Future<void> _printCertificate() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/OpenSans-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/OpenSans-Bold.ttf'));
    final logoBytes = await rootBundle.load('assets/images/logo.png');
    final logo = pw.MemoryImage(logoBytes.buffer.asUint8List());
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: pdf.PdfPageFormat.a4.landscape,
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      build: (context) => pw.Container(
        padding: const pw.EdgeInsets.all(34),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: pdf.PdfColor.fromHex('#861B36'), width: 4)),
        child: pw.Column(mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly, children: [
          pw.Image(logo, height: 92),
          pw.Text('BAŞARI SERTİFİKASI', style: pw.TextStyle(font: bold, fontSize: 30, color: pdf.PdfColor.fromHex('#861B36'))),
          pw.Text('Dijital Korkut Hikâyeleri', style: pw.TextStyle(font: bold, fontSize: 20)),
          pw.Text('Altı kitabın tamamını okuyarak Korkut Ata’nın Varisi unvanını kazandın.',
              textAlign: pw.TextAlign.center, style: pw.TextStyle(font: regular, fontSize: 16)),
          pw.Text('Tebrik ederiz!', style: pw.TextStyle(font: bold, fontSize: 22, color: pdf.PdfColor.fromHex('#C79443'))),
          pw.Text('Tarih: ${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}',
              style: pw.TextStyle(font: regular, fontSize: 12)),
        ]),
      ),
    ));
    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Başarılarım')),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _load(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final d = snap.data!;
        final books = d['books'] as int;
        final acts = d['activities'] as int;
        final points = d['points'] as int;
        final stage = books.clamp(0, 6);
        final earned = <String>[
          if (books >= 1) 'İlk Adım',
          if (books >= 2) 'Hikâye Kaşifi',
          if (books >= 4) 'Destan Yolcusu',
          if (books >= 6) "Korkut Ata'nın Öğrencisi",
          if (acts >= 1) 'İlk Başarı',
          if (acts >= 4) 'Meraklı Öğrenci',
          if (acts >= 8) 'Bilgi Avcısı',
          if (acts >= 12) 'Destan Ustası',
          if (acts >= 16) 'Büyük Korkut',
        ];
        return ListView(padding: const EdgeInsets.all(16), children: [
          Card(color: const Color(0xFFFFF0D6), child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const Icon(Icons.stars, size: 54, color: gold),
              const Text('Toplam Puan', style: TextStyle(fontSize: 18, color: navy)),
              Text('$points', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: wine)),
            ]),
          )),
          const SizedBox(height: 12),
          _progressCard('Kitaplar', books, 6, Icons.menu_book),
          _progressCard('Etkinlikler', acts, 16, Icons.extension),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Günlük Hedefler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 10),
            _goalRow('5 PDF sayfası oku', (d['pages'] as int) >= 5),
            _goalRow('1 dijital etkinliği tamamla', d['dailyActivity'] as bool),
            const SizedBox(height: 6),
            Text('Seri: ${d['streak']} gün • Her 3 günlük seri için +15 puan'),
          ]))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hikâye Yolculuğu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 10),
            for (int i = 0; i < 6; i++)
              ListTile(contentPadding: EdgeInsets.zero, leading: Icon(i < stage ? Icons.lock_open : Icons.lock_outline, color: i < stage ? gold : Colors.grey),
                title: Text(RewardStore.stages[i]), subtitle: Text(i < stage ? 'Açıldı' : 'Bir kitabı tamamlayarak aç')),
          ]))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Rozetler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 8),
            if (earned.isEmpty) const Text('İlk rozetini kazanmak için kitap okumaya veya etkinlik tamamlamaya başla.'),
            for (final badge in earned) ListTile(dense: true, leading: const Icon(Icons.workspace_premium, color: gold), title: Text(badge)),
          ]))),
          if (books == 6)
            Card(color: const Color(0xFFFFF0D6), child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
              const Icon(Icons.workspace_premium, size: 60, color: gold),
              const Text('Tebrikler!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: wine)),
              const Text('Altı kitabın tamamını bitirdin. Korkut Ata’nın Varisi oldun!', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: _printCertificate, icon: const Icon(Icons.picture_as_pdf), label: const Text('Sertifikayı Oluştur / Yazdır')),
            ]))),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh), label: const Text('İlerlemeyi Yenile')),
          const Padding(padding: EdgeInsets.only(top: 8), child: Text('Not: Etkinlik puanı, Wordwall etkinliğini bitirdikten sonra uygulamada “Tamamladım” seçilince verilir. Puanlar bu cihazda saklanır.', style: TextStyle(fontSize: 12, color: Colors.black54))),
        ]);
      },
    ),
  );

  Widget _progressCard(String title, int value, int max, IconData icon) => Card(child: Padding(
    padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: gold), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))), Text('$value / $max')]),
      const SizedBox(height: 8), LinearProgressIndicator(value: (value / max).clamp(0.0, 1.0).toDouble(), color: wine, backgroundColor: const Color(0xFFF1E1C6)),
    ]),
  ));
  Widget _goalRow(String title, bool done) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
    Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? Colors.green : Colors.grey),
    const SizedBox(width: 8), Expanded(child: Text(title)),
  ]));
}

class VideoPage extends StatelessWidget {
  const VideoPage({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Video Kütüphanesi', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: navy)),
    const SizedBox(height: 6), const Text('Dede Korkut tanıtım videosu'), const SizedBox(height: 15),
    Card(child: ListTile(contentPadding: const EdgeInsets.all(14), leading: const Icon(Icons.ondemand_video, size: 45, color: wine), title: const Text('Dijital Korkut Tanıtım Videosu', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Çevrimdışı izlenebilir'), trailing: const Icon(Icons.play_circle_fill, color: wine, size: 34), onTap: () => openPage(context, const VideoScreen()))),
  ]);
}
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});
  @override State<VideoScreen> createState() => _VideoScreenState();
}
class _VideoScreenState extends State<VideoScreen> {
  late final VideoPlayerController player;
  late final Future<void> loading;
  @override void initState() { super.initState(); player = VideoPlayerController.asset('assets/videos/tanitimvideo.mp4'); loading = player.initialize(); }
  @override void dispose() { player.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Tanıtım Videosu')), body: FutureBuilder<void>(future: loading, builder: (context, snapshot) {
    if (snapshot.hasError) return const Center(child: Text('Video açılamadı.'));
    if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [AspectRatio(aspectRatio: player.value.aspectRatio, child: VideoPlayer(player)), const SizedBox(height: 18), ValueListenableBuilder<VideoPlayerValue>(valueListenable: player, builder: (context, value, _) => FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: wine), onPressed: () => value.isPlaying ? player.pause() : player.play(), icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow), label: Text(value.isPlaying ? 'Duraklat' : 'Oynat')))]));
  }));
}

class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Image.asset('assets/images/logo.png', height: 170), const SizedBox(height: 12),
    const Text('Dijital Korkut Hikâyeleri', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: navy)),
    const SizedBox(height: 18),
    const InfoCard(icon: Icons.flag_outlined, heading: 'Projenin Amacı', body: 'Dede Korkut hikâyeleri aracılığıyla kültürel mirasımızı ve değerlerimizi çocuklara ve gençlere tanıtmak; okuma, anlama, yorumlama ve değerler eğitimi süreçlerini dijital kitaplar, video ve etkileşimli oyunlarla desteklemek.'),
    const InfoCard(icon: Icons.school_outlined, heading: 'Hedeflerimiz', body: 'Türk kültürüne ait anlatıları erişilebilir kılmak, öğrencilerin okuma alışkanlığını desteklemek ve hikâyelerdeki değerleri eğlenceli etkinliklerle pekiştirmek.'),
    const SizedBox(height: 10),
    FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: wine), onPressed: () => openPage(context, const ContactPage()), icon: const Icon(Icons.contact_mail_outlined), label: const Text('Bize Ulaşın')),
    const SizedBox(height: 8),
    OutlinedButton.icon(onPressed: () => openExternal(context, 'https://sites.google.com/view/dede-korkut'), icon: const Icon(Icons.language), label: const Text('Proje Web Sitesi')),
  ]);
}
class ContactPage extends StatelessWidget {
  const ContactPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Bize Ulaşın')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const InfoCard(icon: Icons.location_on_outlined, heading: 'Adresimiz', body: 'Atatürk, Hatice Beyaztaş Caddesi, 62000 Tunceli Merkez/Tunceli'),
    FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: wine), onPressed: () => openExternal(context, 'https://www.google.com/maps/place//data=!4m2!3m1!1s0x407123a293ff225b:0x12eedaded23ea2e4'), icon: const Icon(Icons.map_outlined), label: const Text('Google Haritalar’da Aç')),
    const SizedBox(height: 12),
    const InfoCard(icon: Icons.mail_outline, heading: 'E-posta Adresimiz', body: 'rehafurkan023@gmail.com'),
    OutlinedButton.icon(onPressed: () => openExternal(context, 'mailto:rehafurkan023@gmail.com'), icon: const Icon(Icons.email_outlined), label: const Text('E-posta Gönder')),
    const SizedBox(height: 12),
    const InfoCard(icon: Icons.language, heading: 'Web Sitemiz', body: 'https://sites.google.com/view/dede-korkut'),
    OutlinedButton.icon(onPressed: () => openExternal(context, 'https://sites.google.com/view/dede-korkut'), icon: const Icon(Icons.open_in_new), label: const Text('Web Sitesini Aç')),
  ]));
}
