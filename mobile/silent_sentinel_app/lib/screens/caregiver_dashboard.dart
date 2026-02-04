import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class CaregiverDashboard extends StatelessWidget {
  const CaregiverDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caregiver Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
              icon: const Icon(CupertinoIcons.bell_fill), onPressed: () {}),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlassTheme.wellnessEmerald.withOpacity(0.1),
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
                _buildPatientGrid(),
                const SizedBox(height: 24),
                _buildAlerts(),
                const SizedBox(height: 24),
                _buildVitalsMonitoring(),
                const SizedBox(height: 24),
                _buildCommunication(),
                const SizedBox(height: 24),
                _buildTasks(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('My Patients',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _buildPatientCard(
                    'John Doe', '85', 'Excellent', GlassTheme.wellnessEmerald)),
            const SizedBox(width: 12),
            Expanded(
                child:
                    _buildPatientCard('Jane Smith', '72', 'Good', Colors.blue)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildPatientCard(
                    'Bob Wilson', '68', 'Fair', Colors.orange)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildPatientCard('Alice Brown', '91', 'Excellent',
                    GlassTheme.wellnessEmerald)),
          ],
        ),
      ],
    );
  }

  Widget _buildPatientCard(
      String name, String score, String status, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(CupertinoIcons.person_fill, color: color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(score,
                    style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(name,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(status, style: TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildAlerts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Active Alerts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: GlassTheme.emergencyRed.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('2 New',
                  style: TextStyle(
                      color: GlassTheme.emergencyRed,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildAlertCard('Bob Wilson', 'Low heart rate detected', '5 min ago',
            GlassTheme.emergencyRed, true),
        const SizedBox(height: 12),
        _buildAlertCard('Jane Smith', 'Medication reminder missed',
            '1 hour ago', Colors.orange, false),
      ],
    );
  }

  Widget _buildAlertCard(
      String patient, String message, String time, Color color, bool isUrgent) {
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
            child: Icon(
              isUrgent
                  ? CupertinoIcons.exclamationmark_triangle_fill
                  : CupertinoIcons.bell_fill,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(message,
                    style: TextStyle(fontSize: 12, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(time,
                    style: TextStyle(fontSize: 11, color: Colors.black45)),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(CupertinoIcons.phone_fill,
                    color: GlassTheme.medicalAzure),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.checkmark_alt,
                    color: GlassTheme.wellnessEmerald),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsMonitoring() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Live Vitals Monitoring',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildVitalMonitorCard(
            'John Doe', '72 BPM', '98%', 'Normal', GlassTheme.wellnessEmerald),
        const SizedBox(height: 12),
        _buildVitalMonitorCard('Jane Smith', '68 BPM', '97%', 'Normal',
            GlassTheme.wellnessEmerald),
      ],
    );
  }

  Widget _buildVitalMonitorCard(
      String name, String hr, String spo2, String status, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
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
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(CupertinoIcons.heart_fill,
                        color: GlassTheme.safetyCrimson, size: 20),
                    const SizedBox(width: 8),
                    Text(hr,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(CupertinoIcons.drop_fill,
                        color: GlassTheme.medicalAzure, size: 20),
                    const SizedBox(width: 8),
                    Text(spo2,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommunication() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Communication',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildCommunicationCard('John Doe', 'Feeling better today!',
            '10 min ago', CupertinoIcons.chat_bubble_fill),
        const SizedBox(height: 12),
        _buildCommunicationCard('Alice Brown', 'Need help with medication',
            '1 hour ago', CupertinoIcons.chat_bubble_fill),
      ],
    );
  }

  Widget _buildCommunicationCard(
      String name, String message, String time, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GlassTheme.medicalAzure.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: GlassTheme.medicalAzure, size: 20),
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
                Text(message,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(time,
                    style: TextStyle(fontSize: 11, color: Colors.black45)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }

  Widget _buildTasks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Today\'s Tasks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildTaskCard('Check vitals - John Doe', '9:00 AM', false),
        const SizedBox(height: 12),
        _buildTaskCard('Medication reminder - Jane Smith', '10:00 AM', true),
        const SizedBox(height: 12),
        _buildTaskCard('Follow-up call - Bob Wilson', '2:00 PM', false),
      ],
    );
  }

  Widget _buildTaskCard(String task, String time, bool completed) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            completed
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.circle,
            color: completed ? GlassTheme.wellnessEmerald : Colors.grey,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: completed ? TextDecoration.lineThrough : null,
                    color: completed ? Colors.black45 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(time,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
