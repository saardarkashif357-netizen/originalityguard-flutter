import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class CreateAssessmentScreen extends StatefulWidget {
  const CreateAssessmentScreen({super.key});

  @override
  State<CreateAssessmentScreen> createState() => _CreateAssessmentScreenState();
}

class _CreateAssessmentScreenState extends State<CreateAssessmentScreen> {
  String type = 'assignment';
  final title = TextEditingController();
  final course = TextEditingController(text: 'Web Development');
  final className = TextEditingController(text: 'BSCS 7A');
  final allowed = TextEditingController(text: 'pdf,docx,txt');
  final marks = TextEditingController(text: '100');
  final attempts = TextEditingController(text: '1');
  final instructions = TextEditingController(text: 'Upload your answer file before the deadline. Add citations where needed.');

  bool strict = true;
  bool loading = false;
  Uint8List? fileBytes;
  String? fileName;

  Future<void> pick() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'docx', 'txt'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    if (file.bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File could not be read. Please choose another file.')),
      );
      return;
    }

    setState(() {
      fileBytes = file.bytes;
      fileName = file.name;
      if (title.text.trim().isEmpty) {
        title.text = _cleanTitleFromFile(file.name);
      }
    });

    _message('Question file selected: ${file.name}');
  }

  String _cleanTitleFromFile([String? value]) {
    final name = value ?? fileName;
    if (name == null || name.trim().isEmpty) return '';
    final withoutExtension = name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    return withoutExtension.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  }

  String _slugFromTitle(String value) {
    final base = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return base.isEmpty ? 'assessment' : base;
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> save() async {
    final autoTitle = _cleanTitleFromFile();
    final finalTitle = title.text.trim().isEmpty ? autoTitle : title.text.trim();

    if (finalTitle.isEmpty) {
      _message('Please enter assessment title or upload a question file.');
      return;
    }

    if (course.text.trim().isEmpty) {
      _message('Please enter course name.');
      return;
    }

    if (className.text.trim().isEmpty) {
      _message('Please enter class/section.');
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      _message('Please login again as teacher.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => loading = true);

    try {
      String? url;

      if (fileBytes != null) {
        url = await StorageService().uploadQuestion(
          bytes: fileBytes!,
          fileName: fileName ?? 'question_file',
        );
      }

      final slug = '${_slugFromTitle(finalTitle)}-${DateTime.now().millisecondsSinceEpoch}';

      await DatabaseService().createAssessment({
        'id': const Uuid().v4(),
        'teacher_id': user.id,
        'title': finalTitle,
        'slug': slug,
        'assessment_type': type,
        'course_name': course.text.trim(),
        'class_name': className.text.trim(),
        'start_time': DateTime.now().toIso8601String(),
        'end_time': DateTime.now().add(const Duration(hours: 6)).toIso8601String(),
        'question_file_url': url,
        'question_file_name': fileName,
        'allowed_file_types': allowed.text.trim().isEmpty ? 'pdf,docx,txt' : allowed.text.trim(),
        'total_marks': int.tryParse(marks.text.trim()) ?? 100,
        'max_attempts': int.tryParse(attempts.text.trim()) ?? 1,
        'strict_mode': strict,
        'instructions': instructions.text.trim(),
      });

      await Clipboard.setData(ClipboardData(text: slug));
      await NotificationService.instance.show(
        'Assessment created',
        'Student link code is copied.',
      );

      if (!mounted) return;
      setState(() => loading = false);

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Assessment Created Successfully'),
          content: SelectableText(
            'Question file: ${fileName ?? "No question file attached"}\n\nStudent Link / Slug:\n$slug\n\nSlug copied. Student can paste it on Student Dashboard.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.pop(context, slug);
    } catch (e) {
      _message('Assessment create error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Timed Assessment')),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.assignment_add, color: Colors.white, size: 36),
                SizedBox(height: 12),
                Text(
                  'New Assessment',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text(
                  'Upload question file, set class details and share slug with students.',
                  style: TextStyle(color: Color(0xFFDBEAFE), fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Assessment Details',
            subtitle: 'Basic information shown to students',
            icon: Icons.info_outline,
            children: [
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'Assessment Type'),
                items: const [
                  DropdownMenuItem(value: 'assignment', child: Text('Assignment')),
                  DropdownMenuItem(value: 'quiz', child: Text('Quiz')),
                  DropdownMenuItem(value: 'lab_mid', child: Text('Lab Mid')),
                  DropdownMenuItem(value: 'lab_final', child: Text('Lab Final')),
                  DropdownMenuItem(value: 'project_report', child: Text('Project Report')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => type = value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Assessment Title'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: course,
                      decoration: const InputDecoration(labelText: 'Course'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: className,
                      decoration: const InputDecoration(labelText: 'Class / Section'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Question File Upload',
            subtitle: 'Attach PDF, DOCX or TXT question file',
            icon: Icons.cloud_upload_outlined,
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
                      Icon(Icons.upload_file, color: AppTheme.primary, size: 36),
                      SizedBox(height: 8),
                      Text('No question file selected', style: TextStyle(fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('Students will see this file with the assessment.', style: TextStyle(color: AppTheme.muted)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: pick,
                icon: const Icon(Icons.attach_file),
                label: Text(fileName == null ? 'Choose Question File' : 'Change Question File'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Rules & Instructions',
            subtitle: 'Deadline, marks and upload rules',
            icon: Icons.rule,
            children: [
              TextField(
                controller: allowed,
                decoration: const InputDecoration(labelText: 'Allowed File Types'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: marks,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Total Marks'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: attempts,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Max Attempts'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: instructions,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Instructions'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                value: strict,
                onChanged: (value) => setState(() => strict = value),
                contentPadding: EdgeInsets.zero,
                title: const Text('Strict Mode', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Upload locks after end time'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: loading ? null : save,
            icon: loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(loading ? 'Creating...' : 'Create Assessment & Copy Slug'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    title.dispose();
    course.dispose();
    className.dispose();
    allowed.dispose();
    marks.dispose();
    attempts.dispose();
    instructions.dispose();
    super.dispose();
  }
}
