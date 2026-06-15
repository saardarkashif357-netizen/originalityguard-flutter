import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/app_config.dart';
import '../models/models.dart';

bool get _demoMode =>
    AppConfig.supabaseUrl.contains('YOUR_PROJECT_REF') ||
    AppConfig.supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY');

class DemoUploadedFile {
  final String url;
  final String fileName;
  final int sizeBytes;
  final DateTime uploadedAt;

  DemoUploadedFile({
    required this.url,
    required this.fileName,
    required this.sizeBytes,
    required this.uploadedAt,
  });
}

class DemoStorageBox {
  static final Map<String, DemoUploadedFile> _files = {};

  static String save({
    required String folder,
    required String fileName,
    required Uint8List bytes,
  }) {
    final url = 'demo://$folder/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    _files[url] = DemoUploadedFile(
      url: url,
      fileName: fileName,
      sizeBytes: bytes.length,
      uploadedAt: DateTime.now(),
    );
    return url;
  }

  static DemoUploadedFile? getFile(String? url) {
    if (url == null) return null;
    return _files[url];
  }
}

class DatabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  static final List<AppUser> _demoUsers = [
    AppUser(
      id: 'demo-admin',
      name: 'Admin User',
      email: 'admin@og.test',
      role: 'admin',
      regNo: 'ADMIN-001',
    ),
    AppUser(
      id: 'demo-teacher',
      name: 'Teacher User',
      email: 'teacher@og.test',
      role: 'teacher',
      regNo: 'TCH-001',
    ),
    AppUser(
      id: 'demo-student',
      name: 'Student User',
      email: 'student@og.test',
      role: 'student',
      regNo: 'SP24-BSE-004',
    ),
  ];

  static final List<Assessment> _demoAssessments = [
    Assessment(
      id: 'demo-assessment-1',
      teacherId: 'demo-teacher',
      title: 'Demo Web Assignment',
      slug: 'demo-web-assignment',
      assessmentType: 'assignment',
      courseName: 'Web Development',
      className: 'BSCS 7A',
      startTime: DateTime.now().subtract(const Duration(hours: 1)),
      endTime: DateTime.now().add(const Duration(hours: 6)),
      questionFileUrl: null,
      questionFileName: null,
      allowedFileTypes: 'pdf,docx,txt',
      totalMarks: 100,
      maxAttempts: 1,
      strictMode: true,
      instructions: 'Upload your answer file and paste text for originality analysis.',
    ),
  ];

  static final List<Submission> _demoSubmissions = [];
  static final List<OriginalityReport> _demoReports = [];

  static void addDemoReport(OriginalityReport report) {
    _demoReports.removeWhere((item) => item.submissionId == report.submissionId);
    _demoReports.insert(0, report);
  }

  Future<List<AppUser>> users(String role) async {
    if (_demoMode) {
      return _demoUsers.where((user) => user.role == role).toList();
    }

    final rows = await _client
        .from('profiles')
        .select()
        .eq('role', role)
        .order('created_at', ascending: false);
    return (rows as List).map((e) => AppUser.fromMap(e)).toList();
  }

  Future<List<Assessment>> teacherAssessments(String id) async {
    if (_demoMode) {
      return _demoAssessments.where((item) => item.teacherId == id).toList();
    }

    final rows = await _client
        .from('assessments')
        .select()
        .eq('teacher_id', id)
        .order('created_at', ascending: false);
    return (rows as List).map((e) => Assessment.fromMap(e)).toList();
  }

  Future<List<Assessment>> allAssessments() async {
    if (_demoMode) return List<Assessment>.from(_demoAssessments);

    final rows = await _client.from('assessments').select().order('created_at', ascending: false);
    return (rows as List).map((e) => Assessment.fromMap(e)).toList();
  }

  Future<Assessment?> assessmentBySlug(String slug) async {
    if (_demoMode) {
      try {
        return _demoAssessments.firstWhere((item) => item.slug == slug);
      } catch (_) {
        return null;
      }
    }

    final row = await _client.from('assessments').select().eq('slug', slug).maybeSingle();
    return row == null ? null : Assessment.fromMap(row);
  }

  Future<void> createAssessment(Map<String, dynamic> data) async {
    if (_demoMode) {
      _demoAssessments.insert(0, Assessment.fromMap(data));
      return;
    }

    await _client.from('assessments').insert(data);
  }

  Future<void> createCourse(Map<String, dynamic> data) async {
    if (_demoMode) return;
    await _client.from('courses').insert(data);
  }

  Future<void> createClassRoom(Map<String, dynamic> data) async {
    if (_demoMode) return;
    await _client.from('class_rooms').insert(data);
  }

  Future<String> createSubmission(Map<String, dynamic> data) async {
    if (_demoMode) {
      _demoSubmissions.insert(0, Submission.fromMap(data));
      return data['id'].toString();
    }

    final row = await _client.from('submissions').insert(data).select('id').single();
    return row['id'].toString();
  }

  Future<Submission?> submissionById(String id) async {
    if (_demoMode) {
      try {
        return _demoSubmissions.firstWhere((item) => item.id == id);
      } catch (_) {
        return null;
      }
    }

    final row = await _client.from('submissions').select().eq('id', id).maybeSingle();
    return row == null ? null : Submission.fromMap(row);
  }

  Future<List<Submission>> assessmentSubmissions(String id) async {
    if (_demoMode) {
      return _demoSubmissions.where((item) => item.assessmentId == id).toList();
    }

    final rows = await _client
        .from('submissions')
        .select()
        .eq('assessment_id', id)
        .order('submitted_at', ascending: false);
    return (rows as List).map((e) => Submission.fromMap(e)).toList();
  }

  Future<List<Submission>> studentSubmissions(String id) async {
    if (_demoMode) {
      return _demoSubmissions.where((item) => item.studentId == id).toList();
    }

    final rows = await _client
        .from('submissions')
        .select()
        .eq('student_id', id)
        .order('submitted_at', ascending: false);
    return (rows as List).map((e) => Submission.fromMap(e)).toList();
  }

  Future<List<OriginalityReport>> allReports() async {
    if (_demoMode) return List<OriginalityReport>.from(_demoReports);

    final rows = await _client.from('reports').select().order('created_at', ascending: false);
    return (rows as List).map((e) => OriginalityReport.fromMap(e)).toList();
  }

  Future<OriginalityReport?> report(String submissionId) async {
    if (_demoMode) {
      try {
        return _demoReports.firstWhere((item) => item.submissionId == submissionId);
      } catch (_) {
        return null;
      }
    }

    final row = await _client.from('reports').select().eq('submission_id', submissionId).maybeSingle();
    return row == null ? null : OriginalityReport.fromMap(row);
  }
}

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  String _safeName(String fileName) {
    final clean = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return clean.isEmpty ? 'uploaded_file' : clean;
  }

  Future<String> uploadQuestion({required Uint8List bytes, required String fileName}) async {
    final safeName = _safeName(fileName);
    if (_demoMode) {
      return DemoStorageBox.save(folder: 'questions', fileName: safeName, bytes: bytes);
    }

    final path = 'questions/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await _client.storage.from(AppConfig.questionBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from(AppConfig.questionBucket).getPublicUrl(path);
  }

  Future<String> uploadSubmission({required Uint8List bytes, required String fileName}) async {
    final safeName = _safeName(fileName);
    if (_demoMode) {
      return DemoStorageBox.save(folder: 'submissions', fileName: safeName, bytes: bytes);
    }

    final path = 'submissions/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await _client.storage.from(AppConfig.submissionBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from(AppConfig.submissionBucket).getPublicUrl(path);
  }
}

class AnalysisService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<OriginalityReport> analyze({required String submissionId, required String text}) async {
    if (_demoMode) {
      final cleanText = text.trim();
      final wordCount = cleanText.isEmpty ? 12 : cleanText.split(RegExp(r'\s+')).length;
      final plagiarism = ((wordCount * 3) % 38) + 9.0;
      final ai = ((wordCount * 5) % 42) + 11.0;
      final originality = (100 - ((plagiarism + ai) / 2)).clamp(0, 100).toDouble();
      final risk = originality < 50
          ? 'high'
          : originality < 75
              ? 'medium'
              : 'safe';

      final report = OriginalityReport(
        id: const Uuid().v4(),
        submissionId: submissionId,
        plagiarismScore: plagiarism,
        aiProbability: ai,
        originalityScore: originality,
        riskLevel: risk,
        remarks: 'File uploaded successfully. Demo originality report generated locally. Connect Supabase Edge Function for real AI/plagiarism scoring.',
        matchedSentences: cleanText.isEmpty
            ? ['File metadata analyzed in demo mode. Paste answer text for deeper sentence-level matching.']
            : [
                'Similar sentence pattern detected in the uploaded answer text.',
                'Some lines may need citations or paraphrasing.',
              ],
        recommendations: const [
          'Keep citations with copied or referenced content.',
          'Rewrite copied-looking lines in your own words.',
          'For final deployment, connect Supabase Storage and Edge Function.',
        ],
      );

      DatabaseService.addDemoReport(report);
      return report;
    }

    final res = await _client.functions.invoke(
      AppConfig.analyzeFunctionName,
      body: {'submission_id': submissionId, 'text': text},
    );
    if (res.data == null) throw Exception('Analysis failed');
    return OriginalityReport.fromMap(Map<String, dynamic>.from(res.data));
  }
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  Future<void> init() async {
    // Safe no-op. App still runs on Chrome and Android without notification setup errors.
  }

  Future<void> show(String title, String body) async {
    // Safe no-op. UI already shows SnackBars for important actions.
  }
}
