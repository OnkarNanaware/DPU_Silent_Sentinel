import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';

class HealthTab extends StatelessWidget {
  const HealthTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlassTheme.safetyCrimson.withOpacity(0.1),
              GlassTheme.medicalAzure.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Health',
                    style:
                        TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                _buildVitalsOverview(),
                const SizedBox(height: 24),
                _buildHeartRateChart(),
                const SizedBox(height: 24),
                _buildBreathingSection(),
                const SizedBox(height: 24),
                _buildSleepSection(),
                const SizedBox(height: 24),
                _buildOxygenSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVitalsOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Vitals Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildVitalCard('Heart Rate', '72', 'BPM', 'Normal',
                    GlassTheme.safetyCrimson)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildVitalCard('Blood Oxygen', '98', '%', 'Excellent',
                    GlassTheme.medicalAzure)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildVitalCard(
                    'Breathing', '16', 'BPM', 'Normal', Colors.teal)),
            const SizedBox(width: 12),
            Expanded(
                child:
                    _buildVitalCard('HRV', '45', 'ms', 'Good', Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildVitalCard(
      String label, String value, String unit, String status, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(status,
                    style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(unit,
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeartRateChart() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Heart Rate Trend',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      FlSpot(0, 68),
                      FlSpot(1, 72),
                      FlSpot(2, 70),
                      FlSpot(3, 75),
                      FlSpot(4, 73),
                      FlSpot(5, 71),
                      FlSpot(6, 74),
                    ],
                    isCurved: true,
                    color: GlassTheme.safetyCrimson,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: GlassTheme.safetyCrimson.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreathingSection() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(CupertinoIcons.wind, color: Colors.teal, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Breathing Analysis',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('16 breaths/min • Normal pattern',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }

  Widget _buildSleepSection() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sleep Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: GlassTheme.wellnessEmerald.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Good',
                    style: TextStyle(
                        color: GlassTheme.wellnessEmerald,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('7h 32m',
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                    Text('Total Sleep',
                        style: TextStyle(fontSize: 14, color: Colors.black54)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('85/100',
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                    Text('Sleep Score',
                        style: TextStyle(fontSize: 14, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSleepStages(),
        ],
      ),
    );
  }

  Widget _buildSleepStages() {
    return Column(
      children: [
        _buildSleepStage('Deep', 0.25, Colors.indigo),
        const SizedBox(height: 8),
        _buildSleepStage('Light', 0.50, Colors.blue),
        const SizedBox(height: 8),
        _buildSleepStage('REM', 0.20, Colors.purple),
        const SizedBox(height: 8),
        _buildSleepStage('Awake', 0.05, Colors.orange),
      ],
    );
  }

  Widget _buildSleepStage(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: const TextStyle(fontSize: 14)),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Text('${(value * 100).toInt()}%',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildOxygenSection() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: GlassTheme.medicalAzure.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.drop_fill,
                color: GlassTheme.medicalAzure, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Blood Oxygen',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('98% • Excellent saturation',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }
}
