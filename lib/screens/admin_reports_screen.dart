import 'package:flutter/material.dart';

import '../services/services.dart';
import '../widgets/widgets.dart';
import 'report_detail_screen.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Reports')),
      body: FutureBuilder(
        future: DatabaseService().allReports(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reports = snapshot.data!;
          if (reports.isEmpty) {
            return const Center(child: Text('No reports yet'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: reports.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final report = reports[index];
              return Card(
                child: ListTile(
                  title: Text('Originality ${report.originalityScore.toStringAsFixed(1)}%'),
                  subtitle: Text(
                    'Plagiarism ${report.plagiarismScore.toStringAsFixed(1)}% • AI ${report.aiProbability.toStringAsFixed(1)}%',
                  ),
                  trailing: RiskBadge(risk: report.riskLevel),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportDetailScreen(submissionId: report.submissionId),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
