import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'create_assessment_screen.dart';
import 'teacher_assessments_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  int assessments = 0;
  int reports = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final assessmentRows = await DatabaseService().teacherAssessments(user.id);
    final reportRows = await DatabaseService().allReports();

    if (!mounted) return;
    setState(() {
      assessments = assessmentRows.length;
      reports = reportRows.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OgShell(
      title: 'Teacher Dashboard',
      subtitle: 'Create assignments, track submissions and review originality reports.',
      children: [
        StatCard(title: 'My Assignments', value: '$assessments', icon: Icons.assignment),
        const SizedBox(height: 12),
        StatCard(title: 'Reports', value: '$reports', icon: Icons.analytics),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateAssessmentScreen()),
          ).then((result) {
            load();
            if (result is String && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Assessment created. Slug copied: $result')),
              );
            }
          }),
          icon: const Icon(Icons.add),
          label: const Text('Create Assessment'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TeacherAssessmentsScreen()),
          ),
          icon: const Icon(Icons.folder),
          label: const Text('My Assessments'),
        ),
      ],
    );
  }
}
