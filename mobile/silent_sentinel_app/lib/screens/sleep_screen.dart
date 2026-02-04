import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildSleepScore(),
                      const SizedBox(height: 24),
                      _buildSleepStagesChart(),
                      const SizedBox(height: 24),
                      _buildSleepTrend(),
                      const SizedBox(height: 24),
                      _buildSleepSchedule(),
                      const SizedBox(height: 24),
                      _buildSleepTips(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(CupertinoIcons.back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              const Text(
                'Sleep Analysis',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.share, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSleepScore() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      color: Color(0xFF1A1A1A),
      child: Column(
        children: [
          const Text(
            'Sleep Score',
            style: TextStyle(fontSize: 16, color: Colors.white60),
          ),
          const SizedBox(height: 8),
          const Text(
            '85',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: GlassTheme.wellnessEmerald,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: GlassTheme.wellnessEmerald.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Excellent',
              style: TextStyle(
                color: GlassTheme.wellnessEmerald,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSleepStat('7h 32m', 'Duration'),
              _buildSleepStat('12:30 AM', 'Bedtime'),
              _buildSleepStat('8:02 AM', 'Wake up'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white60),
        ),
      ],
    );
  }

  Widget _buildSleepStagesChart() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sleep Stages',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Expanded(
                    flex: 25, child: _buildStageBar(Colors.indigo)), // Deep
                Expanded(flex: 50, child: _buildStageBar(Colors.blue)), // Light
                Expanded(flex: 20, child: _buildStageBar(Colors.purple)), // REM
                Expanded(
                    flex: 5, child: _buildStageBar(Colors.orange)), // Awake
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStageLegend('Deep', '25%', Colors.indigo),
              _buildStageLegend('Light', '50%', Colors.blue),
              _buildStageLegend('REM', '20%', Colors.purple),
              _buildStageLegend('Awake', '5%', Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStageBar(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildStageLegend(String label, String value, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildSleepTrend() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Last 7 Days',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        if (value.toInt() < days.length) {
                          return Text(
                            days[value.toInt()],
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _buildBarGroup(0, 7),
                  _buildBarGroup(1, 6.5),
                  _buildBarGroup(2, 8),
                  _buildBarGroup(3, 7.2),
                  _buildBarGroup(4, 5.5, isLow: true),
                  _buildBarGroup(5, 7.8),
                  _buildBarGroup(6, 8.2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, {bool isLow = false}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isLow ? Colors.orange : Color(0xFF5856D6),
          width: 12,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildSleepSchedule() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sleep Schedule',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '11:00 PM - 7:00 AM',
                style: TextStyle(fontSize: 14, color: Colors.white60),
              ),
            ],
          ),
          Switch(
            value: true,
            onChanged: (val) {},
            activeColor: Color(0xFF5856D6),
            activeTrackColor: Color(0xFF5856D6).withOpacity(0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sleep Tips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildTipCard(
          'Consistent Schedule',
          'Try to go to bed at the same time every night.',
          Icons.schedule,
        ),
        const SizedBox(height: 12),
        _buildTipCard(
          'Limit Screen Time',
          'Avoid screens 1 hour before bed.',
          Icons.phone_android,
        ),
      ],
    );
  }

  Widget _buildTipCard(String title, String description, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 14, color: Colors.white60),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
