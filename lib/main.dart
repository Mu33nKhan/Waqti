import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const WaqtiApp());
}

class WaqtiApp extends StatelessWidget {
  const WaqtiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Waqti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF4CAF50),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4CAF50),
          secondary: Color(0xFF4CAF50),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, String> prayerTimes = {};
  bool isLoading = true;
  String nextPrayer = '';
  String nextPrayerTime = '';

  final List<String> prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  @override
  void initState() {
    super.initState();
    fetchPrayerTimes();
  }

  Future<void> fetchPrayerTimes() async {
    try {
      final now = DateTime.now();
      final url =
          'https://api.aladhan.com/v1/timingsByCity/${now.day}-${now.month}-${now.year}?city=Sharjah&country=UAE&method=8';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timings = data['data']['timings'];
        setState(() {
          prayerTimes = {
            'Fajr': timings['Fajr'],
            'Dhuhr': timings['Dhuhr'],
            'Asr': timings['Asr'],
            'Maghrib': timings['Maghrib'],
            'Isha': timings['Isha'],
          };
          isLoading = false;
          _setNextPrayer();
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        prayerTimes = {
          'Fajr': '05:14',
          'Dhuhr': '12:18',
          'Asr': '15:42',
          'Maghrib': '18:21',
          'Isha': '19:42',
        };
        _setNextPrayer();
      });
    }
  }

  void _setNextPrayer() {
    final now = TimeOfDay.now();
    for (final name in prayerNames) {
      final parts = prayerTimes[name]!.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      if (hour > now.hour || (hour == now.hour && minute > now.minute)) {
        nextPrayer = name;
        nextPrayerTime = prayerTimes[name]!;
        return;
      }
    }
    nextPrayer = 'Fajr';
    nextPrayerTime = prayerTimes['Fajr']!;
  }

  bool _isPassed(String name) {
    if (prayerTimes.isEmpty) return false;
    final now = TimeOfDay.now();
    final parts = prayerTimes[name]!.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return hour < now.hour || (hour == now.hour && minute <= now.minute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A2A1A),
        title: const Text(
          'Waqti · وقتي',
          style: TextStyle(
            color: Color(0xFF4CAF50),
            letterSpacing: 2,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2A1A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF4CAF50),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'NEXT PRAYER',
                          style: TextStyle(
                            color: Color(0xFF4CAF50),
                            letterSpacing: 3,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$nextPrayer · $nextPrayerTime',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sharjah, UAE',
                          style: TextStyle(
                            color: Color(0xFF4CAF50),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "TODAY'S PRAYERS",
                    style: TextStyle(
                      color: Color(0xFF555555),
                      letterSpacing: 3,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...prayerNames.map(
                    (name) => prayerTile(
                      name,
                      prayerTimes[name] ?? '',
                      _isPassed(name),
                      isActive: name == nextPrayer,
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0D1117),
        selectedItemColor: const Color(0xFF4CAF50),
        unselectedItemColor: const Color(0xFF555555),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.mosque), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Qibla'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Quran'),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

Widget prayerTile(
  String name,
  String time,
  bool isDone, {
  bool isActive = false,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: isActive ? const Color(0xFF1A2A1A) : const Color(0xFF131920),
      borderRadius: BorderRadius.circular(10),
      border: isActive
          ? Border.all(color: const Color(0xFF4CAF50), width: 0.8)
          : null,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          name,
          style: TextStyle(
            color: isActive
                ? const Color(0xFF4CAF50)
                : isDone
                ? const Color(0xFF777777)
                : const Color(0xFF555555),
            fontSize: 15,
          ),
        ),
        Text(
          isDone
              ? '$time ✓'
              : isActive
              ? '$time ◀'
              : time,
          style: TextStyle(
            color: isActive
                ? const Color(0xFF4CAF50)
                : isDone
                ? const Color(0xFF555555)
                : const Color(0xFF444444),
            fontSize: 15,
          ),
        ),
      ],
    ),
  );
}
