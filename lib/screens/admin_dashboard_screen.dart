import 'package:flutter/material.dart';

import '../services/services.dart';
import '../widgets/widgets.dart';
import 'admin_academics_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int teachers = 0;
  int students = 0;
  int assessments = 0;
  int reports = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final db = DatabaseService();
    final teacherRows = await db.users('teacher');
    final studentRows = await db.users('student');
    final assessmentRows = await db.allAssessments();
    final reportRows = await db.allReports();

    if (!mounted) return;
    setState(() {
      teachers = teacherRows.length;
      students = studentRows.length;
      assessments = assessmentRows.length;
      reports = reportRows.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OgShell(
      title: 'Admin Dashboard',
      subtitle: 'Manage users, academics and system reports.',
      children: [
        StatCard(title: 'Teachers', value: '$teachers', icon: Icons.school),
        const SizedBox(height: 12),
        StatCard(title: 'Students', value: '$students', icon: Icons.people),
        const SizedBox(height: 12),
        StatCard(title: 'Assessments', value: '$assessments', icon: Icons.assignment),
        const SizedBox(height: 12),
        StatCard(title: 'Reports', value: '$reports', icon: Icons.analytics),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
          ),
          icon: const Icon(Icons.people),
          label: const Text('Manage Users'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminAcademicsScreen()),
          ),
          icon: const Icon(Icons.menu_book),
          label: const Text('Courses & Classes'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminReportsScreen()),
          ),
          icon: const Icon(Icons.analytics),
          label: const Text('System Reports'),
        ),
      ],
    );
  }
}
