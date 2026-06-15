import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class ReportBundle {
  final Submission? submission;
  final OriginalityReport? report;

  const ReportBundle({required this.submission, required this.report});
}

class ReportDetailScreen extends StatelessWidget {
  final String submissionId;

  const ReportDetailScreen({super.key, required this.submissionId});

  Future<ReportBundle> _load() async {
    final db = DatabaseService();
    final submission = await db.submissionById(submissionId);
    final report = await db.report(submissionId);
    return ReportBundle(submission: submission, report: report);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Originality Report')),
      body: FutureBuilder<ReportBundle>(
        future: _load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final submission = snapshot.data!.submission;
          final report = snapshot.data!.report;

          if (report == null) {
            return const Center(child: Text('Report not found'));
          }

          final uploadedFile = DemoStorageBox.getFile(submission?.fileUrl);

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: report.riskLevel == 'safe'
                        ? const [AppTheme.navy, AppTheme.success]
                        : report.riskLevel == 'medium'
                            ? const [AppTheme.navy, AppTheme.warning]
                            : const [AppTheme.navy, AppTheme.danger],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(color: Color(0x200F172A), blurRadius: 22, offset: Offset(0, 12)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user, color: Colors.white, size: 38),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Originality Report',
                                style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                submission?.fileName ?? 'Uploaded submission file',
                                style: const TextStyle(color: Color(0xFFDBEAFE), fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InfoPill(icon: Icons.person, text: submission?.studentName ?? 'Student'),
                        InfoPill(icon: Icons.badge, text: submission?.regNo ?? 'Reg No'),
                        InfoPill(icon: Icons.cloud_done, text: submission?.status.toUpperCase() ?? 'SUBMITTED'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Uploaded File',
                subtitle: 'Submission file details',
                icon: Icons.description,
                children: [
                  if (submission?.fileName != null)
                    UploadedFileTile(
                      fileName: submission!.fileName!,
                      sizeBytes: uploadedFile?.sizeBytes,
                    )
                  else
                    const Text('No file information found.'),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 780;
                  final cards = [
                    ScoreCard(
                      title: 'Originality Score',
                      value: report.originalityScore,
                      color: AppTheme.success,
                      icon: Icons.check_circle,
                    ),
                    ScoreCard(
                      title: 'Plagiarism Score',
                      value: report.plagiarismScore,
                      color: AppTheme.danger,
                      icon: Icons.content_copy,
                    ),
                    ScoreCard(
                      title: 'AI Probability',
                      value: report.aiProbability,
                      color: Colors.purple,
                      icon: Icons.smart_toy,
                    ),
                  ];

                  if (!wide) {
                    return Column(
                      children: [
                        for (final card in cards) ...[card, const SizedBox(height: 12)],
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final card in cards) ...[
                        Expanded(child: card),
                        if (card != cards.last) const SizedBox(width: 12),
                      ],
                    ],
                  );
                },
              ),
              SectionCard(
                title: 'Final Review',
                subtitle: 'Risk level: ${report.riskLevel.toUpperCase()}',
                icon: Icons.rate_review,
                children: [
                  RiskBadge(risk: report.riskLevel),
                  const SizedBox(height: 12),
                  Text(report.remarks, style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Matched Sentences',
                subtitle: 'Detected similarity hints',
                icon: Icons.manage_search,
                children: [
                  if (report.matchedSentences.isEmpty)
                    const Text('No matched sentences found.')
                  else
                    ...report.matchedSentences.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $item'),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Recommendations',
                subtitle: 'How student can improve originality',
                icon: Icons.lightbulb_outline,
                children: [
                  ...report.recommendations.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('• $item'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
