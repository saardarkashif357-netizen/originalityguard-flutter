import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'report_detail_screen.dart';

class TeacherSubmissionsScreen extends StatelessWidget {
  final Assessment assessment;

  const TeacherSubmissionsScreen({super.key, required this.assessment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Submissions')),
      body: FutureBuilder<List<Submission>>(
        future: DatabaseService().assessmentSubmissions(assessment.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snapshot.data!;
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SectionCard(
                  title: 'No Submissions Yet',
                  subtitle: 'Share slug with students to receive answer files',
                  icon: Icons.inbox,
                  children: [
                    SelectableText('Assessment slug: ${assessment.slug}'),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final submission = list[index];
              final uploadedFile = DemoStorageBox.getFile(submission.fileUrl);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0F0F172A), blurRadius: 18, offset: Offset(0, 10)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.primary.withOpacity(.12),
                          child: const Icon(Icons.person, color: AppTheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                submission.studentName,
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                              ),
                              Text(
                                '${submission.regNo} • ${submission.email}',
                                style: const TextStyle(color: AppTheme.muted, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(submission.isLate ? 'LATE' : 'ON TIME'),
                          backgroundColor: submission.isLate
                              ? AppTheme.warning.withOpacity(.12)
                              : AppTheme.success.withOpacity(.12),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    UploadedFileTile(
                      fileName: submission.fileName ?? 'Submitted file',
                      sizeBytes: uploadedFile?.sizeBytes,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReportDetailScreen(submissionId: submission.id),
                        ),
                      ),
                      icon: const Icon(Icons.analytics),
                      label: const Text('Open Originality Report'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
