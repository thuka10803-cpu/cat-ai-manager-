
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const CatAiManagerApp());

class CatAiManagerApp extends StatelessWidget {
  const CatAiManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B7BFF);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cat AI Manager',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
          surface: const Color(0xFF171722),
        ),
        scaffoldBackgroundColor: const Color(0xFF101018),
        useMaterial3: true,
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1A27),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF303044)),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class VideoPlan {
  VideoPlan({
    required this.title,
    required this.time,
    this.approved = false,
  });

  String title;
  String time;
  bool approved;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  bool _backendChecking = false;
  String _backendStatus = 'မစစ်ဆေးရသေးပါ';

  final List<VideoPlan> _videos = [
    VideoPlan(
      title: 'ကြောင်လေးရဲ့ မုန့်ခိုးစားတဲ့နေ့',
      time: '09:00',
    ),
    VideoPlan(
      title: 'ကြောင်နဲ့ စက်ရုပ်တို့ရဲ့ ဟာသပြိုင်ပွဲ',
      time: '13:00',
    ),
    VideoPlan(
      title: 'အိပ်ရာနိုးဖို့ ငြင်းနေတဲ့ ကြောင်',
      time: '19:00',
    ),
  ];

  int get _approved =>
      _videos.where((v) => v.approved).length;

  Future<void> _testBackend() async {
    if (_backendChecking) return;

    setState(() {
      _backendChecking = true;
      _backendStatus = 'ချိတ်ဆက်နေသည်...';
    });

    try {
      final response = await http
          .get(
            Uri.parse('https://cat-ai-manager.onrender.com'),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      setState(() {
        _backendStatus = response.statusCode == 200
            ? 'ချိတ်ဆက်အောင်မြင်ပါသည်'
            : 'Server Error: ${response.statusCode}';
      });

      _notice('Backend: ${response.statusCode}');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _backendStatus = 'ချိတ်ဆက်မှု မအောင်မြင်ပါ';
      });

      _notice('Backend ချိတ်ဆက်မှု မအောင်မြင်ပါ');
    } finally {
      if (mounted) {
        setState(() {
          _backendChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _videoLibrary(),
      _schedulePage(),
      _settingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.pets, color: Color(0xFFB79AFF)),
            SizedBox(width: 10),
            Text(
              'CAT AI MANAGER',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _notice(
              'Notification စနစ်ကို Backend ချိတ်ဆက်ပြီးမှ အသုံးပြုနိုင်ပါမယ်။',
            ),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() => _tab = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'ပင်မ',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library),
            label: 'ဗီဒီယို',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'အချိန်ဇယား',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'ဆက်တင်',
          ),
        ],
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF39265F),
                Color(0xFF20203A),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('မင်္ဂလာပါ 👋'),
              SizedBox(height: 8),
              Text(
                'ဒီနေ့ရဲ့ Cat Content',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text('ဟာသကြောင်ဗီဒီယို ၃ ပုဒ် • ၆၀–၉၀ စက္ကန့်'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _stat('နေ့စဉ်ပစ်မှတ်', '3', Icons.flag_outlined),
            const SizedBox(width: 10),
            _stat(
              'အတည်ပြုပြီး',
              '$_approved',
              Icons.check_circle_outline,
            ),
            const SizedBox(width: 10),
            _stat(
              'စောင့်ဆိုင်း',
              '${3 - _approved}',
              Icons.hourglass_empty,
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'ယနေ့ Video အစီအစဉ်',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ..._videos.asMap().entries.map(
          (entry) => _videoCard(entry.key, entry.value),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _notice(
            'AI Video Generation Engine မတည်ဆောက်ရသေးပါ။',
          ),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('AI နဲ့ Video ၃ ပုဒ် ဖန်တီးရန်'),
        ),
        const SizedBox(height: 8),
        const Text(
          'မှတ်ချက် - လက်ရှိ Build သည် UI နှင့် စီမံခန့်ခွဲမှု Prototype ဖြစ်သည်။ AI Video ဖန်တီးခြင်းနှင့် TikTok တင်ခြင်း မပါဝင်သေးပါ။',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFFB79AFF)),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoCard(int index, VideoPlan video) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'VIDEO 0${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB79AFF),
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    video.approved ? 'အတည်ပြုပြီး' : 'စစ်ဆေးရန်',
                  ),
                  avatar: Icon(
                    video.approved
                        ? Icons.check_circle
                        : Icons.pending_outlined,
                    size: 16,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            Container(
              height: 112,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF242438),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.smart_display_outlined,
                    size: 34,
                    color: Color(0xFFB79AFF),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Video Preview မရှိသေးပါ',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              video.title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  size: 17,
                  color: Colors.white60,
                ),
                const SizedBox(width: 6),
                Text('တင်ရန်စီစဉ်ထားသောအချိန်: ${video.time}'),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  video.approved = !video.approved;
                });
              },
              icon: Icon(
                video.approved ? Icons.undo : Icons.check,
              ),
              label: Text(
                video.approved
                    ? 'အတည်ပြုမှု ပြန်ရုပ်သိမ်းရန်'
                    : 'အတည်ပြုမယ်',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _videoLibrary() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Video Library',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ဖန်တီးထားသော Video များကို ဒီနေရာတွင် စုစည်းထားနိုင်မည်။',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 18),
          const Card(
            child: ListTile(
              leading: Icon(Icons.video_file),
              title: Text('မသိမ်းဆည်းရသေးပါ'),
              subtitle: Text(
                'AI Video Engine ချိတ်ဆက်ပြီးမှ Video များ ပေါ်လာပါမယ်။',
              ),
            ),
          ),
        ],
      );

  Widget _schedulePage() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'နေ့စဉ်အချိန်ဇယား',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'အချိန်ကို ပြောင်းလဲနိုင်ပါတယ်။ ယခုအချိန်ဇယားသည် ဖုန်းအတွင်း Demo အဖြစ်သာ သိမ်းထားသည်။',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 16),
          ..._videos.asMap().entries.map(
            (entry) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.alarm,
                  color: Color(0xFFB79AFF),
                ),
                title: Text(entry.value.title),
                subtitle: Text('လက်ရှိအချိန် ${entry.value.time}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _parseTime(entry.value.time),
                  );

                  if (picked != null) {
                    setState(() {
                      entry.value.time =
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                    });
                  }
                },
              ),
            ),
          ),
        ],
      );

  Widget _settingsPage() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'ဆက်တင်များ',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.language),
              title: Text('ဘာသာစကား'),
              subtitle: Text('မြန်မာ'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.timer_outlined),
              title: Text('Video ကြာချိန်'),
              subtitle: Text('၆၀–၉၀ စက္ကန့်'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tiktok),
              title: const Text('TikTok Account'),
              subtitle: const Text('မချိတ်ဆက်ရသေးပါ'),
              trailing: const Icon(Icons.lock_outline),
              onTap: () => _notice(
                'TikTok OAuth နဲ့ တရားဝင် API ချိတ်ဆက်မှု တည်ဆောက်ရန် လိုအပ်ပါတယ်။',
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: const Text('Cloud Backend'),
              subtitle: Text(_backendStatus),
              trailing: _backendChecking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.refresh),
              onTap: _testBackend,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Cat AI Manager • Starter Build 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38),
          ),
        ],
      );

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');

    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
