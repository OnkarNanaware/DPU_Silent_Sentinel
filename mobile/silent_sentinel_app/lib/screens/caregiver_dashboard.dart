import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class CaregiverDashboard extends StatelessWidget {
  const CaregiverDashboard({super.key});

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
                      _buildPatientOverview(),
                      const SizedBox(height: 24),
                      _buildActiveAlerts(),
                      const SizedBox(height: 24),
                      _buildLiveVitals(),
                      const SizedBox(height: 24),
                      _buildCommunication(),
                      const SizedBox(height: 24),
                      _buildTaskList(),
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
                'Caregiver Dashboard',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(CupertinoIcons.bell, color: Colors.white),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPatientOverview() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'John Doe',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Age: 65 • Male',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Status: Stable',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveAlerts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Alerts',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildAlertCard(
          'Low Activity',
          'John hasn\'t moved for 2 hours',
          Colors.orange,
          CupertinoIcons.exclamationmark_triangle,
        ),
      ],
    );
  }

  Widget _buildAlertCard(
      String title, String message, Color color, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveVitals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Live Vitals',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildVitalItem(
                  'Heart Rate', '72', 'BPM', Colors.red, CupertinoIcons.heart),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildVitalItem(
                  'SpO₂', '98', '%', Colors.blue, CupertinoIcons.wind),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVitalItem(
      String label, String value, String unit, Color color, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            '$label ($unit)',
            style: TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunication() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCommAction('Call', CupertinoIcons.phone_fill, Colors.green),
          _buildCommAction(
              'Message', CupertinoIcons.chat_bubble_fill, Colors.blue),
          _buildCommAction(
              'Video', CupertinoIcons.video_camera_solid, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildCommAction(String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Care Tasks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            IconButton(
              icon: const Icon(CupertinoIcons.add_circled, color: Colors.blue),
              onPressed: () {},
            ),
          ],
        ),
        _buildTaskItem('Morning Meds', true),
        const SizedBox(height: 8),
        _buildTaskItem('Afternoon Walk', false),
        const SizedBox(height: 8),
        _buildTaskItem('Check Blood Pressure', false),
      ],
    );
  }

  Widget _buildTaskItem(String task, bool isCompleted) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Row(
        children: [
          Icon(
            isCompleted
                ? CupertinoIcons.check_mark_circled_solid
                : CupertinoIcons.circle,
            color: isCompleted ? Colors.green : Colors.white60,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              task,
              style: TextStyle(
                fontSize: 16,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted ? Colors.white38 : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
