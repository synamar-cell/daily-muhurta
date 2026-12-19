import 'package:flutter/material.dart';
import '../models/muhurta_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  bool telugu = false;

  String dateLabel(DateTime d) =>
      '${_month(d.month)} ${d.day}, ${d.year}';

  String _month(int m) => const [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ][m];

  String weekday(DateTime d) => (telugu
      ? const ['సోమవారం','మంగళవారం','బుధవారం','గురువారం','శుక్రవారం','శనివారం','ఆదివారం']
      : const ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'])[d.weekday - 1];

  Future<void> chooseDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (chosen != null) setState(() => selectedDate = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF10183B),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Daily Muhurta', style: TextStyle(color: Color(0xFF19BD91), fontWeight: FontWeight.bold)),
          Text(telugu ? 'దైనందిన ముహూర్తాలు' : 'Daily Panchang timings',
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [
          TextButton(
            onPressed: () => setState(() => telugu = !telugu),
            child: Text(telugu ? 'English' : 'తెలుగు'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF142D4B),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Hyderabad, Telangana · IST', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text('${weekday(selectedDate)} · ${dateLabel(selectedDate)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.icon(
                    onPressed: chooseDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(telugu ? 'తేదీ ఎంచుకోండి' : 'Choose date'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => selectedDate = DateTime.now()),
                    child: Text(telugu ? 'ఈరోజు' : 'Today'),
                  ),
                ]),
                const SizedBox(height: 8),
                const Text('Sunrise and sunset: awaiting verified astronomy engine',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ),
          _section(
            title: telugu ? 'శుభ సమయాలు' : 'AUSPICIOUS TIMINGS',
            items: auspiciousItems,
            color: green,
          ),
          _section(
            title: telugu ? 'వర్జించవలసిన సమయాలు' : 'TIMINGS TO AVOID',
            items: avoidItems,
            color: const Color(0xFFFF777D),
            panel: const Color(0xFF292044),
          ),
          Card(
            color: const Color(0xFF142D4B),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                telugu
                    ? 'గమనిక: పంచాంగ గణన ఇంజిన్ ధృవీకరణలో ఉంది. ధృవీకరించిన సమయాలు అందుబాటులోకి వచ్చే వరకు సమయాలను చూపించము.'
                    : 'Calculation engine is being validated. Timings will remain unavailable until the astronomical engine and Telugu Panchang rules are verified.',
                style: const TextStyle(color: Colors.white70, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<MuhurtaItem> items,
    required Color color,
    Color panel = const Color(0xFF142D4B),
  }) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(telugu ? item.teluguName : item.englishName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Text('—', style: TextStyle(color: Colors.white54, fontSize: 18)),
            ),
        ]),
      ),
    );
  }
}
