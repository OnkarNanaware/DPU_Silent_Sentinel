import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class MedicationScreen extends StatelessWidget {
  const MedicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.add_circled_solid),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.withOpacity(0.1),
              Colors.red.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTodaySchedule(),
                const SizedBox(height: 24),
                _buildMedicationList(),
                const SizedBox(height: 24),
                _buildRefillReminders(),
                const SizedBox(height: 24),
                _buildAdherence(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodaySchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Today\'s Schedule',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildScheduleCard('Aspirin', '100mg', '8:00 AM', true, Colors.red),
        const SizedBox(height: 12),
        _buildScheduleCard(
            'Vitamin D', '1000 IU', '12:00 PM', true, Colors.orange),
        const SizedBox(height: 12),
        _buildScheduleCard('Omega-3', '500mg', '6:00 PM', false, Colors.blue),
      ],
    );
  }

  Widget _buildScheduleCard(
      String name, String dosage, String time, bool taken, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(CupertinoIcons.capsule_fill, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('$dosage • $time',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: taken
                  ? GlassTheme.wellnessEmerald.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              taken ? 'Taken' : 'Pending',
              style: TextStyle(
                color: taken ? GlassTheme.wellnessEmerald : Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('All Medications',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () {}, child: const Text('Manage')),
          ],
        ),
        const SizedBox(height: 12),
        _buildMedicationCard(
            'Aspirin', '100mg', 'Once daily', '30 pills left', Colors.red),
        const SizedBox(height: 12),
        _buildMedicationCard('Vitamin D', '1000 IU', 'Once daily',
            '45 pills left', Colors.orange),
        const SizedBox(height: 12),
        _buildMedicationCard(
            'Omega-3', '500mg', 'Twice daily', '20 pills left', Colors.blue),
        const SizedBox(height: 12),
        _buildMedicationCard(
            'Calcium', '600mg', 'Once daily', '60 pills left', Colors.teal),
      ],
    );
  }

  Widget _buildMedicationCard(
      String name, String dosage, String frequency, String stock, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(CupertinoIcons.capsule_fill, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('$dosage • $frequency',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(stock,
                    style: TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }

  Widget _buildRefillReminders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Refill Reminders',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildRefillCard('Omega-3', 'Refill in 5 days', Colors.orange),
        const SizedBox(height: 12),
        _buildRefillCard('Aspirin', 'Refill in 10 days', Colors.blue),
      ],
    );
  }

  Widget _buildRefillCard(String name, String reminder, Color color) {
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
            child: Icon(CupertinoIcons.bell_fill, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(reminder,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Order'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdherence() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Adherence Rate',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('92%',
                        style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.wellnessEmerald)),
                    const SizedBox(height: 4),
                    Text('This Month',
                        style: TextStyle(fontSize: 14, color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                width: 100,
                height: 100,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      value: 0.92,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                      valueColor:
                          AlwaysStoppedAnimation(GlassTheme.wellnessEmerald),
                    ),
                    Center(
                      child: Icon(CupertinoIcons.checkmark_alt,
                          color: GlassTheme.wellnessEmerald, size: 40),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: 0.92,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(GlassTheme.wellnessEmerald),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Text('23 out of 25 doses taken on time',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}
