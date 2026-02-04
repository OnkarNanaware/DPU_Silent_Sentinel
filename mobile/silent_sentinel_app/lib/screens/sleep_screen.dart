import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Analysis'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF5856D6).withOpacity(0.1),
              Colors.indigo.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSleepScore(),
                const SizedBox(height: 24),
                _buildSleepDuration(),
                const SizedBox(height: 24),
                _buildSleepStages(),
                const SizedBox(height: 24),
                _buildSleepChart(),
                const SizedBox(height: 24),
                _buildSleepSchedule(),
                const SizedBox(height: 24),
                _buildSleepTips(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSleepScore() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF5856D6), Colors.indigo],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('85',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const Text('Score',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Good Sleep',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Better than 75% of users',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: 0.85,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation(Color(0xFF5856D6)),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepDuration() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDurationStat('Total Sleep', '7h 32m', CupertinoIcons.moon_fill,
              Color(0xFF5856D6)),
          _buildDurationStat(
              'Deep Sleep', '1h 54m', CupertinoIcons.zzz, Colors.indigo),
          _buildDurationStat(
              'Awake', '12m', CupertinoIcons.eye_fill, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildDurationStat(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  Widget _buildSleepStages() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sleep Stages',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildStageBar('Deep', 0.25, Colors.indigo),
          const SizedBox(height: 12),
          _buildStageBar('Light', 0.50, Colors.blue),
          const SizedBox(height: 12),
          _buildStageBar('REM', 0.20, Colors.purple),
          const SizedBox(height: 12),
          _buildStageBar('Awake', 0.05, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStageBar(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 12),
        Text('${(value * 100).toInt()}%',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSleepChart() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sleep Trend (7 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun'
                        ];
                        return Text(days[value.toInt()],
                            style: TextStyle(fontSize: 10));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [
                    BarChartRodData(
                        toY: 7.5, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                        toY: 8.0, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 2, barRods: [
                    BarChartRodData(
                        toY: 6.5, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 3, barRods: [
                    BarChartRodData(
                        toY: 7.8, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 4, barRods: [
                    BarChartRodData(
                        toY: 7.2, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 5, barRods: [
                    BarChartRodData(
                        toY: 8.5, color: Color(0xFF5856D6), width: 20)
                  ]),
                  BarChartGroupData(x: 6, barRods: [
                    BarChartRodData(
                        toY: 7.5, color: Color(0xFF5856D6), width: 20)
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepSchedule() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sleep Schedule',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Switch(
                  value: true,
                  onChanged: (v) {},
                  activeColor: Color(0xFF5856D6)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildScheduleTime(
                    'Bedtime', '10:30 PM', CupertinoIcons.moon_fill),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildScheduleTime(
                    'Wake Up', '6:30 AM', CupertinoIcons.sun_max_fill),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTime(String label, String time, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Color(0xFF5856D6), size: 24),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(time,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSleepTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sleep Tips',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildTipCard('Maintain consistent sleep schedule',
            CupertinoIcons.clock_fill, Colors.blue),
        const SizedBox(height: 12),
        _buildTipCard('Avoid screens 1 hour before bed',
            CupertinoIcons.device_phone_portrait, Colors.orange),
        const SizedBox(height: 12),
        _buildTipCard('Keep bedroom cool and dark', CupertinoIcons.moon_fill,
            Colors.indigo),
      ],
    );
  }

  Widget _buildTipCard(String tip, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(tip, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
