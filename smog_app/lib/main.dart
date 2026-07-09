import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const SmogApp());
}

class SmogApp extends StatelessWidget {
  const SmogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Punjab Motorway Smog Alert',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F3864)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> cities = [];
  bool isLoading = true;
  String errorMsg = '';

  // Flask API URL
  final String apiUrl = 'http://127.0.0.1:5000/latest_risk';

  @override
  void initState() {
    super.initState();
    fetchRiskData();
  }

  Future<void> fetchRiskData() async {
    setState(() { isLoading = true; errorMsg = ''; });
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cities = data['cities'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMsg = 'Server error: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Cannot connect to API. Is Flask running?';
        isLoading = false;
      });
    }
  }

  Color getRiskColor(String risk) {
    switch (risk) {
      case 'CRITICAL': return Colors.red;
      case 'HIGH':     return Colors.orange;
      case 'MODERATE': return Colors.yellow.shade700;
      case 'LOW':      return Colors.lightGreen;
      case 'SAFE':     return Colors.green;
      default:         return Colors.grey;
    }
  }

  IconData getRiskIcon(String risk) {
    switch (risk) {
      case 'CRITICAL': return Icons.dangerous;
      case 'HIGH':     return Icons.warning;
      case 'MODERATE': return Icons.warning_amber;
      case 'LOW':      return Icons.info;
      case 'SAFE':     return Icons.check_circle;
      default:         return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F3864),
        title: const Text(
          'Punjab Motorway Smog Alert',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchRiskData,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMsg.isNotEmpty
              ? Center(child: Text(errorMsg,
                  style: const TextStyle(color: Colors.red, fontSize: 16)))
              : RefreshIndicator(
                  onRefresh: fetchRiskData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F3864),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.cloud, color: Colors.white, size: 40),
                            SizedBox(height: 8),
                            Text('AI-Based Smog Risk Prediction',
                              style: TextStyle(color: Colors.white,
                                fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('M-2 | M-3 | M-4 Punjab Motorways',
                              style: TextStyle(color: Colors.white70, fontSize: 14)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // City Cards
                      const Text('Current Risk Levels',
                        style: TextStyle(fontSize: 18,
                          fontWeight: FontWeight.bold, color: Color(0xFF1F3864))),
                      const SizedBox(height: 12),

                      ...cities.map((city) => CityRiskCard(
                        cityName: city['city'],
                        riskLevel: city['risk_level'],
                        visibility: city['predicted_visibility'].toDouble(),
                        recommendation: city['recommendation'],
                        riskColor: getRiskColor(city['risk_level']),
                        riskIcon: getRiskIcon(city['risk_level']),
                      )),

                      const SizedBox(height: 20),

                      // Legend
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Risk Level Legend',
                              style: TextStyle(fontWeight: FontWeight.bold,
                                fontSize: 16, color: Color(0xFF1F3864))),
                            const SizedBox(height: 12),
                            _legendItem(Colors.red, 'CRITICAL', 'Motorway Closure Required'),
                            _legendItem(Colors.orange, 'HIGH', 'Speed Limit 40 km/h'),
                            _legendItem(Colors.yellow.shade700, 'MODERATE', 'Speed Limit 60 km/h'),
                            _legendItem(Colors.lightGreen, 'LOW', 'Speed Limit 80 km/h'),
                            _legendItem(Colors.green, 'SAFE', 'Normal Operations'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _legendItem(Color color, String risk, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(width: 16, height: 16,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text('$risk — $desc', style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

class CityRiskCard extends StatelessWidget {
  final String cityName;
  final String riskLevel;
  final double visibility;
  final String recommendation;
  final Color riskColor;
  final IconData riskIcon;

  const CityRiskCard({
    super.key,
    required this.cityName,
    required this.riskLevel,
    required this.visibility,
    required this.recommendation,
    required this.riskColor,
    required this.riskIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: riskColor, width: 2),
        boxShadow: [BoxShadow(
          color: Colors.grey.shade200, blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: riskColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(riskIcon, color: riskColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cityName,
                    style: const TextStyle(fontSize: 18,
                      fontWeight: FontWeight.bold, color: Color(0xFF1F3864))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(riskLevel,
                      style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  Text('Visibility: ${visibility.toStringAsFixed(1)} km',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  Text(recommendation,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1F3864))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}