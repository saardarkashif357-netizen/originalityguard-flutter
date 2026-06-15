import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_theme.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'teacher_submissions_screen.dart';

class TeacherAssessmentsScreen extends StatefulWidget {
  const TeacherAssessmentsScreen({super.key});

  @override
  State<TeacherAssessmentsScreen> createState() => _TeacherAssessmentsScreenState();
}

class _TeacherAssessmentsScreenState extends State<TeacherAssessmentsScreen> {
  late Future<List<Assessment>> future;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser!;
    future = DatabaseService().teacherAssessments(user.id);
  }

  void _copySlug(String slug) {
    Clipboard.setData(ClipboardData(text: slug));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Slug copied: $slug')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Assessments')),
      body: FutureBuilder<List<Assessment>>(
        future: future,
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
                  title: 'No Assessments Found',
                  subtitle: 'Create an assessment first from teacher dashboard',
                  icon: Icons.assignment_late,
                  children: const [Text('Your created assessments will appear here.')],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, index) {
              final assessment = list[index];
              final uploadedFile = DemoStorageBox.getFile(assessment.questionFileUrl);

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x100F172A), blurRadius: 22, offset: Offset(0, 12)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.assignment, color: AppTheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                assessment.title,
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${assessment.assessmentType} • ${assessment.courseName} • ${assessment.className}',
                                style: const TextStyle(color: AppTheme.muted, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.link, color: AppTheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SelectableText(
                              assessment.slug,
                              style: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy slug',
                            onPressed: () => _copySlug(assessment.slug),
                            icon: const Icon(Icons.copy),
                          ),
                        ],
                      ),
                    ),
                    if (assessment.questionFileName != null) ...[
                      const SizedBox(height: 12),
                      UploadedFileTile(
                        fileName: assessment.questionFileName!,
                        sizeBytes: uploadedFile?.sizeBytes,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Share.share('Assessment Link Code: ${assessment.slug}'),
                            icon: const Icon(Icons.share),
                            label: const Text('Share Slug'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TeacherSubmissionsScreen(assessment: assessment),
                              ),
                            ),
                            icon: const Icon(Icons.analytics),
                            label: const Text('Reports'),
                          ),
                        ),
                      ],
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
