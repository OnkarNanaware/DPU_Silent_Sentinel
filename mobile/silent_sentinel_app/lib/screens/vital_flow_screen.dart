import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/sensor_provider.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

/// Screen 2: Health Dashboard - "VitalFlow"
/// Detailed health metrics with real-time graphs
class VitalFlowScreen extends StatefulWidget {
  const VitalFlowScreen({super.key});

  @override
  State<VitalFlowScreen> createState() => _VitalFlowScreenState();
}

class _VitalFlowScreenState extends State<VitalFlowScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  String _selectedTimeRange = 'Day';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'VitalFlow',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<SensorProvider>(
        builder: (context, sensorProvider, child) {
          return SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time Range Selector
                    _buildTimeRangeSelector(),

                    const SizedBox(height: 24),

                    // Heart Rate Graph
                    _buildHeartRateGraph(sensorProvider),

                    const SizedBox(height: 24),

                    // SpO2 Trend
                    _buildSpO2Trend(sensorProvider),

                    const SizedBox(height: 24),

                    // Quick Stats Chips
                    _buildQuickStatsChips(),

                    const SizedBox(height: 24),

                    // Compare Trends Button
                    _buildCompareTrendsButton(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeRangeSelector() {
    return FadeTransition(
      opacity: _animationController,
      child: GlassCard(
        padding: const EdgeInsets.all(4),
        borderRadius: 14,
        child: Row(
          children: ['Day', 'Week', 'Month'].map((range) {
            final isSelected = _selectedTimeRange == range;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTimeRange = range;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? GlassTheme.medicalAzure.withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    range,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isSelected
                              ? GlassTheme.medicalAzure
                              : Theme.of(context).textTheme.bodyMedium?.color,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildHeartRateGraph(SensorProvider provider) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: GlassTheme.safetyCrimson.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: GlassTheme.safetyCrimson,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Heart Rate',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${provider.heartRate} BPM',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: GlassTheme.safetyCrimson,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: _buildAnimatedLineChart(
                  provider.heartRateHistory,
                  GlassTheme.safetyCrimson,
                  60,
                  100,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatChip('Avg', '72', 'BPM'),
                  _buildStatChip('Min', '65', 'BPM'),
                  _buildStatChip('Max', '85', 'BPM'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpO2Trend(SensorProvider provider) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: GlassTheme.medicalAzure.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.air_rounded,
                      color: GlassTheme.medicalAzure,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Blood Oxygen',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${provider.oxygenSaturation}%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: GlassTheme.medicalAzure,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: _buildAnimatedLineChart(
                  provider.spo2History,
                  GlassTheme.medicalAzure,
                  90,
                  100,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatChip('Avg', '97', '%'),
                  _buildStatChip('Min', '95', '%'),
                  _buildStatChip('Max', '99', '%'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLineChart(
    List<double> data,
    Color color,
    double minY,
    double maxY,
  ) {
    // Generate sample data if empty
    final chartData = data.isEmpty
        ? List.generate(24, (i) => minY + (maxY - minY) * 0.5 + (i % 3) * 5)
        : data;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.1),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: false,
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: chartData.length.toDouble() - 1,
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: chartData
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value))
                .toList(),
            isCurved: true,
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withOpacity(0.3),
                  color.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            text: value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            children: [
              TextSpan(
                text: ' $unit',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatsChips() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Additional Metrics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildMetricChip(
                  Icons.local_fire_department_rounded,
                  'Calories',
                  '1,842',
                  'kcal',
                  GlassTheme.warningOrange,
                ),
                _buildMetricChip(
                  Icons.water_drop_rounded,
                  'Water',
                  '6',
                  'glasses',
                  GlassTheme.medicalAzure,
                ),
                _buildMetricChip(
                  Icons.medication_rounded,
                  'Meds',
                  '2/3',
                  'taken',
                  Color(0xFF5E5CE6),
                ),
                _buildMetricChip(
                  Icons.directions_run_rounded,
                  'Activity',
                  '45',
                  'min',
                  GlassTheme.wellnessEmerald,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(
    IconData icon,
    String label,
    String value,
    String unit,
    Color color,
  ) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 14,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              RichText(
                text: TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  children: [
                    TextSpan(
                      text: ' $unit',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompareTrendsButton() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: GlassButton(
          text: 'Compare Trends',
          icon: Icons.analytics_rounded,
          onPressed: () {
            // Navigate to trends comparison
          },
          width: double.infinity,
        ),
      ),
    );
  }
}
