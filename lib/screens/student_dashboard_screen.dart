import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'report_detail_screen.dart';
import 'student_submission_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final slug = TextEditingController();

  void openAssessment() {
    final value = slug.text.trim();
    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste assessment slug/code first.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentSubmissionScreen(slug: value),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return OgShell(
      title: 'Student Dashboard',
      subtitle: 'Open assessments, upload answer files and view originality reports.',
      children: [
        SectionCard(
          title: 'Open Assessment',
          subtitle: 'Paste slug shared by teacher',
          icon: Icons.link,
          children: [
            TextField(
              controller: slug,
              decoration: const InputDecoration(
                labelText: 'Assessment Link / Slug',
                hintText: 'Example: demo-web-assignment',
                prefixIcon: Icon(Icons.link),
              ),
              onSubmitted: (_) => openAssessment(),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: openAssessment,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open Assessment'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FutureBuilder<List<Submission>>(
          future: user == null ? Future.value(<Submission>[]) : DatabaseService().studentSubmissions(user.id),
          builder: (context, snapshot) {
            final list = snapshot.data ?? [];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatCard(
                  title: 'My Submissions',
                  value: '${list.length}',
                  icon: Icons.cloud_done,
                  color: AppTheme.success,
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Recent Submissions',
                  subtitle: 'Tap any file to open report',
                  icon: Icons.history,
                  children: [
                    if (!snapshot.hasData) const Center(child: CircularProgressIndicator()),
                    if (snapshot.hasData && list.isEmpty)
                      const Text('No submissions yet. Open assessment and upload your answer file.'),
                    ...list.map(
                      (submission) {
                        final uploadedFile = DemoStorageBox.getFile(submission.fileUrl);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReportDetailScreen(submissionId: submission.id),
                              ),
                            ),
                            child: UploadedFileTile(
                              fileName: submission.fileName ?? 'Submitted File',
                              sizeBytes: uploadedFile?.sizeBytes,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    slug.dispose();
    super.dispose();
  }
}
