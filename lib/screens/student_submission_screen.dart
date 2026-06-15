import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../core/app_theme.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class StudentSubmissionScreen extends StatefulWidget {
  final String slug;

  const StudentSubmissionScreen({super.key, required this.slug});

  @override
  State<StudentSubmissionScreen> createState() => _StudentSubmissionScreenState();
}

class _StudentSubmissionScreenState extends State<StudentSubmissionScreen> {
  Assessment? assessment;
  Uint8List? fileBytes;
  String? fileName;
  final text = TextEditingController();
  bool loading = false;
  bool loaded = false;
  Duration remaining = Duration.zero;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final assessmentRow = await DatabaseService().assessmentBySlug(widget.slug);
    if (!mounted) return;

    setState(() {
      assessment = assessmentRow;
      loaded = true;
    });

    timer?.cancel();
    final end = assessmentRow?.endTime;
    if (end != null) {
      setState(() {
        final diff = end.difference(DateTime.now());
        remaining = diff.isNegative ? Duration.zero : diff;
      });
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final diff = end.difference(DateTime.now());
        if (mounted) {
          setState(() => remaining = diff.isNegative ? Duration.zero : diff);
        }
      });
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> pick() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'docx', 'txt'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    if (file.bytes == null) {
      _message('File could not be read. Please choose another file.');
      return;
    }

    setState(() {
      fileBytes = file.bytes;
      fileName = file.name;
    });

    if (file.name.toLowerCase().endsWith('.txt')) {
      text.text = utf8.decode(file.bytes!, allowMalformed: true);
    }

    _message('Answer file selected: ${file.name}');
  }

  Future<void> download() async {
    final url = assessment?.questionFileUrl;
    if (url == null) return;

    if (url.startsWith('demo://')) {
      _message('Demo mode: question file is attached and visible, but browser download needs Supabase/public hosting.');
      return;
    }

    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> submit() async {
    final user = context.read<AuthProvider>().currentUser;
    final assessmentRow = assessment;

    if (user == null) {
      _message('Please login again as student.');
      return;
    }

    if (assessmentRow == null) {
      _message('Assessment not found. Check slug/code.');
      return;
    }

    if (fileBytes == null || fileName == null) {
      _message('Please choose your answer file first.');
      return;
    }

    if (assessmentRow.strictMode &&
        assessmentRow.endTime != null &&
        DateTime.now().isAfter(assessmentRow.endTime!)) {
      _message('Submission time is over.');
      return;
    }

    setState(() => loading = true);
    try {
      final url = await StorageService().uploadSubmission(
        bytes: fileBytes!,
        fileName: fileName ?? 'answer_file',
      );
      final id = const Uuid().v4();
      final isLate = assessmentRow.endTime != null && DateTime.now().isAfter(assessmentRow.endTime!);
      final analysisText = text.text.trim().isEmpty
          ? 'Uploaded file: $fileName. File size: ${fileBytes!.length} bytes. Course: ${assessmentRow.courseName}. Assessment: ${assessmentRow.title}.'
          : text.text.trim();

      await DatabaseService().createSubmission({
        'id': id,
        'assessment_id': assessmentRow.id,
        'student_id': user.id,
        'student_name': user.name,
        'reg_no': user.regNo,
        'email': user.email,
        'file_url': url,
        'file_name': fileName,
        'extracted_text': analysisText,
        'submitted_at': DateTime.now().toIso8601String(),
        'is_late': isLate,
        'status': 'submitted',
      });

      await AnalysisService().analyze(
        submissionId: id,
        text: analysisText,
      );

      await NotificationService.instance.show(
        'Report Ready',
        'Originality report has been generated.',
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Uploaded Successfully'),
          content: Text('Your file "$fileName" has been uploaded and originality report is ready.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _message('Upload failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final item = assessment;

    if (!loaded) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Submission Portal')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Submission Portal')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SectionCard(
              title: 'Assessment Not Found',
              subtitle: 'Check the slug/code and try again',
              icon: Icons.error_outline,
              children: [
                SelectableText('Entered slug: ${widget.slug}'),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Student Submission Portal')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.navy, AppTheme.primary]),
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
                    const Icon(Icons.assignment, color: Colors.white, size: 34),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    InfoPill(icon: Icons.menu_book, text: item.courseName),
                    InfoPill(icon: Icons.groups, text: item.className),
                    InfoPill(icon: Icons.grade, text: '${item.totalMarks} Marks'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StatCard(
            title: 'Time Remaining',
            value: formatDuration(remaining),
            icon: Icons.timer,
            color: remaining.inMinutes < 30 ? AppTheme.warning : AppTheme.primary,
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Question File & Instructions',
            subtitle: 'Read details before uploading your answer',
            icon: Icons.fact_check,
            children: [
              if (item.questionFileName != null)
                UploadedFileTile(
                  fileName: item.questionFileName!,
                  sizeBytes: DemoStorageBox.getFile(item.questionFileUrl)?.sizeBytes,
                )
              else
                const Text('No question file attached by teacher.'),
              if (item.questionFileUrl != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: download,
                  icon: const Icon(Icons.download),
                  label: const Text('Open / Download Question File'),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                item.instructions.isEmpty ? 'No extra instructions.' : item.instructions,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Upload Answer File',
            subtitle: 'PDF, DOCX or TXT accepted',
            icon: Icons.upload_file,
            children: [
              if (fileName != null && fileBytes != null)
                UploadedFileTile(
                  fileName: fileName!,
                  sizeBytes: fileBytes!.length,
                  onRemove: () => setState(() {
                    fileBytes = null;
                    fileName = null;
                  }),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: AppTheme.primary, size: 38),
                      SizedBox(height: 8),
                      Text('Choose answer file to submit', style: TextStyle(fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('After upload, report will be generated automatically.', style: TextStyle(color: AppTheme.muted)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: pick,
                icon: const Icon(Icons.attach_file),
                label: Text(fileName == null ? 'Choose Answer File' : 'Change Answer File'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: text,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'Optional: Paste Answer Text',
                  hintText: 'TXT files auto-fill here. For PDF/DOCX, paste text for better demo analysis.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: loading ? null : submit,
            icon: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_done),
            label: Text(loading ? 'Uploading...' : 'Upload File & Generate Report'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    text.dispose();
    super.dispose();
  }
}
