import 'dart:convert';
import '../../../../core/constants/app_statuses.dart';

String fixEncoding(String? text) {
  if (text == null || text.isEmpty) return '';
  try {
    if (text.contains('Ã') ||
        text.contains('á»') ||
        text.contains('áº') ||
        text.contains('Ä') ||
        text.contains('Æ') ||
        text.contains('Bá') ||
        text.contains('chÆ') ||
        text.contains('Ä‘') ||
        text.contains('Â')) {
      return utf8.decode(latin1.encode(text));
    }
  } catch (_) {}
  return text;
}

class StudentThesisProgressModel {
  final bool hasThesis;
  final String? message;
  final int thesisId;
  final String thesisTitle;
  final String supervisorName;
  final String periodName;
  final List<ThesisStudentMemberModel> students;
  final List<WeeklyPlanModel> weeklyPlans;

  StudentThesisProgressModel({
    this.hasThesis = true,
    this.message,
    this.thesisId = 0,
    this.thesisTitle = '',
    this.supervisorName = '',
    this.periodName = '',
    this.students = const [],
    this.weeklyPlans = const [],
  });

  int get submittedCount => weeklyPlans.where((p) => p.report?.submittedAt != null || (p.report != null && AppStatuses.isSubmitted(p.report!.submissionStatus))).length;

  int get completionPercent {
    if (weeklyPlans.isEmpty) return 0;
    return ((submittedCount / weeklyPlans.length) * 100).round();
  }

  factory StudentThesisProgressModel.fromJson(Map<String, dynamic> json) {
    if (json['hasThesis'] == false || json['coDeTai'] == false) {
      final msg = fixEncoding((json['message'] ?? json['thongBao'])?.toString());
      return StudentThesisProgressModel(
        hasThesis: false,
        message: msg.isNotEmpty ? msg : 'Bạn chưa có đề tài được duyệt.',
      );
    }

    final rawStudents = (json['students'] ?? json['sinhVien'] ?? json['danhSachSinhVien']) as List<dynamic>? ?? [];
    final rawPlans = (json['weeklyPlans'] ?? json['keHoachTuan'] ?? json['danhSachKeHoach']) as List<dynamic>? ?? [];

    final rawThesisId = json['thesisId'] ?? json['maDeTai'] ?? json['id'] ?? 0;
    final int tId = rawThesisId is int ? rawThesisId : (int.tryParse(rawThesisId.toString()) ?? 0);

    return StudentThesisProgressModel(
      hasThesis: true,
      message: fixEncoding((json['message'] ?? json['thongBao'])?.toString()),
      thesisId: tId,
      thesisTitle: fixEncoding((json['thesisTitle'] ?? json['tenDeTai'])?.toString() ?? ''),
      supervisorName: fixEncoding((json['supervisorName'] ?? json['tenGiangVien'] ?? json['giangVienHuongDan'])?.toString() ?? 'Chưa phân công'),
      periodName: fixEncoding((json['periodName'] ?? json['tenDot'])?.toString() ?? 'Đợt khóa luận'),
      students: rawStudents.map((e) => ThesisStudentMemberModel.fromJson(e as Map<String, dynamic>)).toList(),
      weeklyPlans: rawPlans.map((e) => WeeklyPlanModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class ThesisStudentMemberModel {
  final int studentId;
  final String studentCode;
  final String fullName;
  final String classCode;
  final bool isLeader;

  ThesisStudentMemberModel({
    required this.studentId,
    required this.studentCode,
    required this.fullName,
    required this.classCode,
    required this.isLeader,
  });

  factory ThesisStudentMemberModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['studentId'] ?? json['maSinhVien'] ?? json['maNguoiDung'] ?? json['id'] ?? 0;
    final int sId = rawId is int ? rawId : (int.tryParse(rawId.toString()) ?? 0);

    return ThesisStudentMemberModel(
      studentId: sId,
      studentCode: (json['studentCode'] ?? json['mssv'] ?? json['maSinhVien'] ?? '').toString(),
      fullName: fixEncoding((json['fullName'] ?? json['hoTen'])?.toString() ?? ''),
      classCode: (json['classCode'] ?? json['maLop'] ?? json['lop'] ?? '').toString(),
      isLeader: json['isLeader'] == true || json['laTruongNhom'] == true,
    );
  }
}

class WeeklyPlanModel {
  final int planId;
  final int thesisId;
  final int weekNumber;
  final String title;
  final String detailedRequirements;
  final DateTime? deadline;
  final bool isOverdue;
  final ProgressReportItemModel? report;

  WeeklyPlanModel({
    required this.planId,
    required this.thesisId,
    required this.weekNumber,
    required this.title,
    required this.detailedRequirements,
    this.deadline,
    this.isOverdue = false,
    this.report,
  });

  bool get hasValidDeadline => deadline != null && deadline!.year > 2000;
  bool get isSubmitted => report?.submittedAt != null || (report != null && AppStatuses.isSubmitted(report!.submissionStatus));
  bool get isGraded => report?.isGraded ?? false;
  bool get isPassed => (report?.isGraded ?? false) && (report?.isPassed == true);

  factory WeeklyPlanModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDeadline;
    final rawDeadline = json['deadline'] ?? json['hanNop'];
    if (rawDeadline != null) {
      final dt = DateTime.tryParse(rawDeadline.toString());
      if (dt != null && dt.year > 2000) {
        parsedDeadline = dt;
      }
    }

    final hasValid = parsedDeadline != null && parsedDeadline.year > 2000;
    final bool overdue = hasValid && (json['isOverdue'] == true || DateTime.now().isAfter(parsedDeadline));

    final rawPlanId = json['planId'] ?? json['maKeHoach'] ?? json['id'] ?? 0;
    final int pId = rawPlanId is int ? rawPlanId : (int.tryParse(rawPlanId.toString()) ?? 0);

    final rawThesisId = json['thesisId'] ?? json['maDeTai'] ?? 0;
    final int tId = rawThesisId is int ? rawThesisId : (int.tryParse(rawThesisId.toString()) ?? 0);

    final rawWeek = json['weekNumber'] ?? json['soTuan'] ?? json['tuan'] ?? 0;
    final int wNum = rawWeek is int ? rawWeek : (int.tryParse(rawWeek.toString()) ?? 0);

    final rawReport = json['report'] ?? json['baoCao'];

    return WeeklyPlanModel(
      planId: pId,
      thesisId: tId,
      weekNumber: wNum,
      title: fixEncoding((json['title'] ?? json['tieuDe'])?.toString() ?? ''),
      detailedRequirements: fixEncoding((json['detailedRequirements'] ?? json['yeuCauChiTiet'] ?? json['yeuCau'])?.toString() ?? ''),
      deadline: parsedDeadline,
      isOverdue: overdue,
      report: rawReport != null && rawReport is Map<String, dynamic>
          ? ProgressReportItemModel.fromJson(rawReport)
          : null,
    );
  }
}

class ProgressReportItemModel {
  final int reportId;
  final String content;
  final String? reportFileUrl;
  final DateTime? submittedAt;
  final String submissionStatus;
  final String? supervisorFeedback;
  final double? supervisorScore;
  final bool? isPassed;
  final bool isGraded;

  ProgressReportItemModel({
    required this.reportId,
    required this.content,
    this.reportFileUrl,
    this.submittedAt,
    required this.submissionStatus,
    this.supervisorFeedback,
    this.supervisorScore,
    this.isPassed,
    required this.isGraded,
  });

  bool get isSubmitted => AppStatuses.isSubmitted(submissionStatus) || submittedAt != null;
  bool get isApproved => AppStatuses.isApproved(submissionStatus) || isPassed == true;
  bool get isReviewed => AppStatuses.isReviewed(submissionStatus) || isGraded;
  bool get isLate => AppStatuses.isLate(submissionStatus);

  factory ProgressReportItemModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedSubmittedAt;
    final rawSubAt = json['submittedAt'] ?? json['ngayNop'];
    if (rawSubAt != null) {
      parsedSubmittedAt = DateTime.tryParse(rawSubAt.toString());
    }

    final rawRepId = json['reportId'] ?? json['maBaoCao'] ?? json['id'] ?? 0;
    final int rId = rawRepId is int ? rawRepId : (int.tryParse(rawRepId.toString()) ?? 0);

    final rawScore = json['supervisorScore'] ?? json['diemGiangVien'] ?? json['diemTienDo'] ?? json['diem'];
    final double? parsedScore = rawScore != null
        ? (rawScore is num ? rawScore.toDouble() : double.tryParse(rawScore.toString()))
        : null;

    final rawStatus = (json['submissionStatus'] ?? json['trangThaiNop'] ?? json['trangThai'] ?? AppStatuses.daNop).toString();

    final isGradedVal = json['isGraded'] == true ||
        json['daCham'] == true ||
        json['daDanhGia'] == true ||
        json['daNhanXet'] == true ||
        AppStatuses.isReviewed(rawStatus);

    return ProgressReportItemModel(
      reportId: rId,
      content: fixEncoding((json['content'] ?? json['noiDung'])?.toString() ?? ''),
      reportFileUrl: (json['reportFileUrl'] ?? json['fileBaoCao'] ?? json['fileDinhKemUrl'] ?? json['urlFile'])?.toString(),
      submittedAt: parsedSubmittedAt,
      submissionStatus: rawStatus,
      supervisorFeedback: fixEncoding((json['supervisorFeedback'] ?? json['nhanXetGiangVien'] ?? json['nhanXet'])?.toString()),
      supervisorScore: parsedScore,
      isPassed: json['isPassed'] == true || json['dat'] == true || json['datYeuCau'] == true || rawStatus.toLowerCase() == 'dat',
      isGraded: isGradedVal,
    );
  }
}
