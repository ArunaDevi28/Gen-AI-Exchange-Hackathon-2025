import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ for opening links

void main() {
  runApp(TruthLensApp());
}

class TruthLensApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TruthLens - AI Misinformation Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: HomePage(),
    );
  }
}

class AnalysisRecord {
  final String headline;
  final String analysis;
  final int credibility;
  final DateTime time;

  AnalysisRecord({
    required this.headline,
    required this.analysis,
    required this.credibility,
    required this.time,
  });
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  String _analysis = "";
  int _credibilityScore = 0;
  bool _isLoading = false;
  List<AnalysisRecord> _history = [];

  Future<void> _analyzeNews() async {
    final newsText = _controller.text.trim();
    if (newsText.isEmpty) return;

    setState(() {
      _isLoading = true;
      _analysis = "";
    });

    await Future.delayed(Duration(seconds: 1)); // simulate delay

    final random = Random();
    final messages = [
      "⚠️ This news may contain sensitive or misleading information. Verify with trusted sources.",
      "✅ The headline seems factually safe but always double-check with official channels.",
      "❓ Limited data available. Consider cross-referencing before sharing.",
      "🚨 Potentially false or manipulated claim detected. Use caution!",
      "📌 Informational content, but verify context for accuracy.",
    ];

    final credibility = 30 + random.nextInt(65);

    setState(() {
      _analysis = messages[random.nextInt(messages.length)];
      _credibilityScore = credibility;

      _history.insert(
        0,
        AnalysisRecord(
          headline: newsText,
          analysis: _analysis,
          credibility: _credibilityScore,
          time: DateTime.now(),
        ),
      );
      _isLoading = false;
    });
  }

  Widget _buildCredibilityMeter() {
    Color barColor;
    if (_credibilityScore > 70) {
      barColor = Colors.green;
    } else if (_credibilityScore > 50) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.red;
    }

    return Column(
      children: [
        Text("Credibility Score 🎯", style: TextStyle(fontSize: 18)),
        SizedBox(height: 10),
        LinearProgressIndicator(
          value: _credibilityScore / 100,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation(barColor),
          minHeight: 14,
        ),
        SizedBox(height: 5),
        Text("$_credibilityScore / 100"),
      ],
    );
  }

  void _openDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DashboardPage()),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HistoryPage(history: _history)),
    );
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open $url")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: Text("TruthLens 🔍"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: Colors.white),
            tooltip: "History",
            onPressed: _openHistory,
          ),
          IconButton(
            icon: Icon(Icons.dashboard, color: Colors.white),
            tooltip: "Dashboard",
            onPressed: _openDashboard,
          ),
          IconButton(
            icon: Icon(Icons.share, color: Colors.white),
            tooltip: "Share",
            onPressed: () {
              if (_analysis.isNotEmpty) {
                Share.share(
                    "📰 News Analysis:\n$_analysis\n\nCredibility Score: $_credibilityScore/100");
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: "📰 Enter News Headline",
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.search, color: Colors.deepPurple),
                  onPressed: _analyzeNews,
                ),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _analyzeNews,
              icon: Icon(Icons.search, color: Colors.white),
              label: Text("Analyze"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
            ),
            SizedBox(height: 20),
            if (_isLoading) Center(child: CircularProgressIndicator()),
            if (_analysis.isNotEmpty) ...[
              Text("AI Analysis 🤖:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(_analysis),
              SizedBox(height: 20),
              _buildCredibilityMeter(),
            ],
            Divider(),
            Text("🔗 Trusted Sources",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
            SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.public, color: Colors.blue),
              title: Text("World Health Organization (WHO)"),
              onTap: () => _openLink("https://www.who.int/"),
            ),
            ListTile(
              leading: Icon(Icons.verified, color: Colors.green),
              title: Text("PIB Fact Check (India)"),
              onTap: () => _openLink("https://factcheck.pib.gov.in/"),
            ),
            ListTile(
              leading: Icon(Icons.article, color: Colors.orange),
              title: Text("Reuters Fact Check"),
              onTap: () => _openLink("https://www.reuters.com/fact-check/"),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: Text("📊 Dashboard"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📊 Misinformation Stats",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
            SizedBox(height: 250, child: PieChart(PieChartData(
              centerSpaceRadius: 40,
              sections: [
                PieChartSectionData(color: Colors.blue, value: 40, title: "Health"),
                PieChartSectionData(color: Colors.red, value: 30, title: "Politics"),
                PieChartSectionData(color: Colors.green, value: 20, title: "Finance"),
                PieChartSectionData(color: Colors.orange, value: 10, title: "Other"),
              ],
            ))),
            Divider(),
            Text("📈 Growth of Misinformation (Line Chart)",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 200, child: LineChart(LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    FlSpot(1, 10),
                    FlSpot(2, 20),
                    FlSpot(3, 40),
                    FlSpot(4, 30),
                    FlSpot(5, 50),
                  ],
                  isCurved: true,
                  color: Colors.deepOrange,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                )
              ],
            ))),
            Divider(),
            Text("📊 Category Comparison (Bar Chart)",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 200, child: BarChart(BarChartData(
              barGroups: [
                BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: Colors.blue)]),
                BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: Colors.red)]),
                BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: Colors.green)]),
                BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 5, color: Colors.orange)]),
              ],
            ))),
            Divider(),
            Text("🗺️ Global Misinformation Map",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(
              height: 250,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(20.5937, 78.9629), // India
                  initialZoom: 4,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(19.0760, 72.8777),
                        width: 40,
                        height: 40,
                        child: Icon(Icons.location_on, color: Colors.red, size: 30),
                      ),
                      Marker(
                        point: LatLng(28.7041, 77.1025),
                        width: 40,
                        height: 40,
                        child: Icon(Icons.location_on, color: Colors.red, size: 30),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  final List<AnalysisRecord> history;

  HistoryPage({required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("📜 History Log"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {
          final record = history[index];
          return Card(
            child: ListTile(
              leading: Icon(Icons.article,
                  color: record.credibility > 60 ? Colors.green : Colors.red),
              title: Text(record.headline),
              subtitle: Text(
                  "${record.analysis}\nScore: ${record.credibility}/100\n${record.time}"),
            ),
          );
        },
      ),
    );
  }
}
