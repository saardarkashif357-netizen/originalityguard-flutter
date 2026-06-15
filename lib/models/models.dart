class AppUser {
  final String id, name, email, role, regNo;
  AppUser({required this.id, required this.name, required this.email, required this.role, required this.regNo});
  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    id: m['id'].toString(), name: m['name'] ?? '', email: m['email'] ?? '',
    role: m['role'] ?? 'student', regNo: m['reg_no'] ?? '',
  );
}

class Assessment {
  final String id, teacherId, title, slug, assessmentType, courseName, className, allowedFileTypes, instructions;
  final DateTime? startTime, endTime;
  final String? questionFileUrl, questionFileName;
  final int totalMarks, maxAttempts;
  final bool strictMode;
  Assessment({
    required this.id, required this.teacherId, required this.title, required this.slug,
    required this.assessmentType, required this.courseName, required this.className,
    this.startTime, this.endTime, this.questionFileUrl, this.questionFileName,
    required this.allowedFileTypes, required this.totalMarks, required this.maxAttempts,
    required this.strictMode, required this.instructions,
  });
  factory Assessment.fromMap(Map<String, dynamic> m) => Assessment(
    id: m['id'].toString(), teacherId: m['teacher_id'].toString(), title: m['title'] ?? '',
    slug: m['slug'] ?? '', assessmentType: m['assessment_type'] ?? 'assignment',
    courseName: m['course_name'] ?? '', className: m['class_name'] ?? '',
    startTime: m['start_time'] == null ? null : DateTime.tryParse(m['start_time']),
    endTime: m['end_time'] == null ? null : DateTime.tryParse(m['end_time']),
    questionFileUrl: m['question_file_url'], questionFileName: m['question_file_name'],
    allowedFileTypes: m['allowed_file_types'] ?? 'pdf,docx,txt',
    totalMarks: m['total_marks'] ?? 100, maxAttempts: m['max_attempts'] ?? 1,
    strictMode: m['strict_mode'] ?? true, instructions: m['instructions'] ?? '',
  );
}

class Submission {
  final String id, assessmentId, studentId, studentName, regNo, email, extractedText, status;
  final String? fileUrl, fileName;
  final DateTime? submittedAt;
  final bool isLate;
  Submission({
    required this.id, required this.assessmentId, required this.studentId, required this.studentName,
    required this.regNo, required this.email, this.fileUrl, this.fileName, required this.extractedText,
    this.submittedAt, required this.isLate, required this.status,
  });
  factory Submission.fromMap(Map<String, dynamic> m) => Submission(
    id: m['id'].toString(), assessmentId: m['assessment_id'].toString(),
    studentId: (m['student_id'] ?? '').toString(), studentName: m['student_name'] ?? '',
    regNo: m['reg_no'] ?? '', email: m['email'] ?? '', fileUrl: m['file_url'],
    fileName: m['file_name'], extractedText: m['extracted_text'] ?? '',
    submittedAt: m['submitted_at'] == null ? null : DateTime.tryParse(m['submitted_at']),
    isLate: m['is_late'] ?? false, status: m['status'] ?? 'submitted',
  );
}

class OriginalityReport {
  final String id, submissionId, riskLevel, remarks;
  final double plagiarismScore, aiProbability, originalityScore;
  final List<dynamic> matchedSentences, recommendations;
  OriginalityReport({
    required this.id, required this.submissionId, required this.plagiarismScore,
    required this.aiProbability, required this.originalityScore, required this.riskLevel,
    required this.remarks, required this.matchedSentences, required this.recommendations,
  });
  factory OriginalityReport.fromMap(Map<String, dynamic> m) => OriginalityReport(
    id: m['id'].toString(), submissionId: m['submission_id'].toString(),
    plagiarismScore: (m['plagiarism_score'] ?? 0).toDouble(),
    aiProbability: (m['ai_probability'] ?? 0).toDouble(),
    originalityScore: (m['originality_score'] ?? 100).toDouble(),
    riskLevel: m['risk_level'] ?? 'safe', remarks: m['remarks'] ?? '',
    matchedSentences: m['matched_sentences'] ?? [], recommendations: m['recommendations'] ?? [],
  );
}
