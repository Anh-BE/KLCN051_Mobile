import 'package:flutter/material.dart';
import '../../../../core/constants/app_statuses.dart';

/// Model thông tin tiến độ làm đề tài và báo cáo tuần của Giảng viên hướng dẫn
class LecturerThesisProgressModel {
  final int thesisId;
  final String thesisCode;
  final String thesisTitle;
  final int? groupId;
  final String groupName;
  final int? leaderId;
  final String leaderCode;
  final String leaderName;
  final String leaderEmail;
  final String leaderPhone;
  final int memberCount;
  final int totalWeeks;
  final int submittedWeeksCount;
  final int approvedWeeksCount;
  final int pendingWeeksCount;
  final double progressPercentage;

  LecturerThesisProgressModel({
    required this.thesisId,
    required this.thesisCode,
    required this.thesisTitle,
    this.groupId,
    required this.groupName,
    this.leaderId,
    required this.leaderCode,
    required this.leaderName,
    required this.leaderEmail,
    required this.leaderPhone,
    this.memberCount = 1,
    this.totalWeeks = 12,
    this.submittedWeeksCount = 0,
    this.approvedWeeksCount = 0,
    this.pendingWeeksCount = 0,
    this.progressPercentage = 0.0,
  });

  factory LecturerThesisProgressModel.fromJson(Map<String, dynamic> json) {
    final rawThesisId = json['thesisId'] ?? json['maDeTai'] ?? json['id'] ?? 0;
    final int tId = rawThesisId is int ? rawThesisId : int.tryParse(rawThesisId.toString()) ?? 0;

    final rawGId = json['groupId'] ?? json['maNhom'];
    final int? gId = rawGId is int ? rawGId : int.tryParse(rawGId?.toString() ?? '');

    final rawLeaderId = json['leaderId'] ?? json['maTruongNhom'];
    final int? lId = rawLeaderId is int ? rawLeaderId : int.tryParse(rawLeaderId?.toString() ?? '');

    final rawMemCount = json['memberCount'] ?? json['soThanhVien'] ?? 1;
    final int memCount = rawMemCount is int ? rawMemCount : int.tryParse(rawMemCount.toString()) ?? 1;

    final rawTotalWeeks = json['totalWeeks'] ?? json['tongSoTuan'] ?? 12;
    final int totalW = rawTotalWeeks is int ? rawTotalWeeks : int.tryParse(rawTotalWeeks.toString()) ?? 12;

    final rawSubWeeks = json['submittedWeeksCount'] ?? json['soTuanDaNop'] ?? 0;
    final int subW = rawSubWeeks is int ? rawSubWeeks : int.tryParse(rawSubWeeks.toString()) ?? 0;

    final rawAppWeeks = json['approvedWeeksCount'] ?? json['soTuanDaDuyet'] ?? 0;
    final int appW = rawAppWeeks is int ? rawAppWeeks : int.tryParse(rawAppWeeks.toString()) ?? 0;

    final rawPenWeeks = json['pendingWeeksCount'] ?? json['soTuanChoDuyet'] ?? 0;
    final int penW = rawPenWeeks is int ? rawPenWeeks : int.tryParse(rawPenWeeks.toString()) ?? 0;

    final rawProgress = json['progressPercentage'] ?? json['phanTramTienDo'] ?? 0.0;
    final double prog = rawProgress is num ? rawProgress.toDouble() : double.tryParse(rawProgress.toString()) ?? 0.0;

    return LecturerThesisProgressModel(
      thesisId: tId,
      thesisCode: (json['thesisCode'] ?? json['maSoDeTai'] ?? '').toString(),
      thesisTitle: (json['thesisTitle'] ?? json['tenDeTai'] ?? 'Đề tài chưa đặt tên').toString(),
      groupId: gId,
      groupName: (json['groupName'] ?? json['tenNhom'] ?? 'Chưa ghép nhóm').toString(),
      leaderId: lId,
      leaderCode: (json['leaderCode'] ?? json['mssvTruongNhom'] ?? '').toString(),
      leaderName: (json['leaderName'] ?? json['tenTruongNhom'] ?? json['hoTenTruongNhom'] ?? 'Chưa chỉ định').toString(),
      leaderEmail: (json['leaderEmail'] ?? json['emailTruongNhom'] ?? '').toString(),
      leaderPhone: (json['leaderPhone'] ?? json['soDienThoaiTruongNhom'] ?? '').toString(),
      memberCount: memCount,
      totalWeeks: totalW,
      submittedWeeksCount: subW,
      approvedWeeksCount: appW,
      pendingWeeksCount: penW,
      progressPercentage: prog,
    );
  }

  // Helper getters
  bool get hasPendingReports => pendingWeeksCount > 0;
  bool get isCompleted => approvedWeeksCount >= totalWeeks && totalWeeks > 0;
  String get representativeInfo =>
      leaderName.isNotEmpty && leaderName != 'Chưa chỉ định'
          ? '$leaderName ($leaderCode)'
          : 'Chưa có trưởng nhóm';
}

/// Model 1 tuần trong lộ trình 12 tuần
class WeeklyTimelineItemModel {
  final int planId;
  final int thesisId;
  final int weekNumber;
  final String title;
  final String detailedRequirements;
  final DateTime deadline;
  final String formattedDeadline;

  // Dữ liệu báo cáo sinh viên nộp
  final int? reportId;
  final String? content;
  final String? reportFileUrl;
  final DateTime? submittedAt;
  final String? formattedSubmittedAt;
  final String submissionStatus; // BanNhap, DaNop, DaDanhGia, DaCham, NopTre, DaDuyet, YeuCauChinhSua

  // CỐ ĐỊNH SINH VIÊN ĐẠI DIỆN NỘP LÀ NHÓM TRƯỞNG
  final String submitterRole;
  final String? submitterName;
  final String? submitterCode;

  // Nhận xét của Giảng viên hướng dẫn
  final String? supervisorFeedback;
  final double? supervisorScore;
  final bool? isPassed;

  WeeklyTimelineItemModel({
    required this.planId,
    required this.thesisId,
    required this.weekNumber,
    required this.title,
    required this.detailedRequirements,
    required this.deadline,
    required this.formattedDeadline,
    this.reportId,
    this.content,
    this.reportFileUrl,
    this.submittedAt,
    this.formattedSubmittedAt,
    this.submissionStatus = AppStatuses.daNop,
    this.submitterRole = 'Nhóm trưởng (Đại diện nộp)',
    this.submitterName,
    this.submitterCode,
    this.supervisorFeedback,
    this.supervisorScore,
    this.isPassed,
  });

  factory WeeklyTimelineItemModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDeadline = DateTime(1900);
    final rawDeadline = json['deadline'] ?? json['hanChot'] ?? json['hanNop'];
    if (rawDeadline != null) {
      final dt = DateTime.tryParse(rawDeadline.toString());
      if (dt != null && dt.year > 2000) {
        parsedDeadline = dt;
      }
    }

    String formattedDeadline = (json['formattedDeadline'] ?? json['hanChotDinhDang'] ?? json['hanNopHienThi'])?.toString() ?? '';
    if (parsedDeadline.year <= 2000) {
      formattedDeadline = 'Chưa có hạn nộp';
    }

    DateTime? parsedSubmittedAt;
    final rawSubAt = json['submittedAt'] ?? json['ngayNop'];
    if (rawSubAt != null) {
      parsedSubmittedAt = DateTime.tryParse(rawSubAt.toString());
    }

    String? formattedSubmittedAt = (json['formattedSubmittedAt'] ?? json['ngayNopDinhDang'] ?? json['ngayNopHienThi'])?.toString();
    if (formattedSubmittedAt == null && parsedSubmittedAt != null) {
      formattedSubmittedAt =
          '${parsedSubmittedAt.hour.toString().padLeft(2, '0')}:${parsedSubmittedAt.minute.toString().padLeft(2, '0')} ${parsedSubmittedAt.day.toString().padLeft(2, '0')}/${parsedSubmittedAt.month.toString().padLeft(2, '0')}/${parsedSubmittedAt.year}';
    }

    final rawPlanId = json['planId'] ?? json['maKeHoach'] ?? json['id'] ?? 0;
    final int planId = rawPlanId is int ? rawPlanId : int.tryParse(rawPlanId.toString()) ?? 0;

    final rawThesisId = json['thesisId'] ?? json['maDeTai'] ?? 0;
    final int thesisId = rawThesisId is int ? rawThesisId : int.tryParse(rawThesisId.toString()) ?? 0;

    final rawWeek = json['weekNumber'] ?? json['soTuan'] ?? json['tuan'] ?? 1;
    final int weekNumber = rawWeek is int ? rawWeek : int.tryParse(rawWeek.toString()) ?? 1;

    final rawRepId = json['reportId'] ?? json['maBaoCao'];
    final int? reportId = rawRepId is int ? rawRepId : int.tryParse(rawRepId?.toString() ?? '');

    final rawScore = json['supervisorScore'] ?? json['diemGiangVien'] ?? json['diemTienDo'] ?? json['diem'];
    final double? supervisorScore = rawScore != null
        ? (rawScore is num ? rawScore.toDouble() : double.tryParse(rawScore.toString()))
        : null;

    final rawStatus = (json['submissionStatus'] ?? json['trangThaiNop'] ?? json['trangThai'] ?? 'ChuaNop').toString();

    return WeeklyTimelineItemModel(
      planId: planId,
      thesisId: thesisId,
      weekNumber: weekNumber,
      title: (json['title'] ?? json['tieuDe'] ?? json['tieuDeCongViec'] ?? json['tenNhiemVu'] ?? 'Nhiệm vụ tuần').toString(),
      detailedRequirements: (json['detailedRequirements'] ?? json['yeuCauChiTiet'] ?? json['yeuCau'] ?? '').toString(),
      deadline: parsedDeadline,
      formattedDeadline: formattedDeadline,
      reportId: reportId,
      content: (json['content'] ?? json['noiDung'] ?? json['noiDungBaoCao'])?.toString(),
      reportFileUrl: (json['reportFileUrl'] ?? json['fileDinhKemUrl'] ?? json['duongDanFileBaoCao'] ?? json['fileBaoCao'] ?? json['urlFile'])?.toString(),
      submittedAt: parsedSubmittedAt,
      formattedSubmittedAt: formattedSubmittedAt,
      submissionStatus: rawStatus,
      submitterRole: (json['submitterRole'] ?? json['vaiTroNguoiNop'] ?? 'Nhóm trưởng (Đại diện nộp)').toString(),
      submitterName: (json['submitterName'] ?? json['tenNguoiNop'] ?? json['hoTen'])?.toString(),
      submitterCode: (json['submitterCode'] ?? json['maNguoiNop'] ?? json['mssvNguoiNop'] ?? json['mssv'])?.toString(),
      supervisorFeedback: (json['supervisorFeedback'] ?? json['nhanXetGiangVien'] ?? json['nhanXet'])?.toString(),
      supervisorScore: supervisorScore,
      isPassed: json['isPassed'] is bool
          ? json['isPassed']
          : (json['dat'] is bool
              ? json['dat']
              : (json['datYeuCau'] is bool ? json['datYeuCau'] : null)),
    );
  }

  WeeklyTimelineItemModel copyWith({
    DateTime? deadline,
    String? formattedDeadline,
    int? reportId,
    String? content,
    String? reportFileUrl,
    DateTime? submittedAt,
    String? formattedSubmittedAt,
    String? submissionStatus,
    String? submitterRole,
    String? submitterName,
    String? submitterCode,
    String? supervisorFeedback,
    double? supervisorScore,
    bool? isPassed,
  }) {
    return WeeklyTimelineItemModel(
      planId: planId,
      thesisId: thesisId,
      weekNumber: weekNumber,
      title: title,
      detailedRequirements: detailedRequirements,
      deadline: deadline ?? this.deadline,
      formattedDeadline: formattedDeadline ?? this.formattedDeadline,
      reportId: reportId ?? this.reportId,
      content: content ?? this.content,
      reportFileUrl: reportFileUrl ?? this.reportFileUrl,
      submittedAt: submittedAt ?? this.submittedAt,
      formattedSubmittedAt: formattedSubmittedAt ?? this.formattedSubmittedAt,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      submitterRole: submitterRole ?? this.submitterRole,
      submitterName: submitterName ?? this.submitterName,
      submitterCode: submitterCode ?? this.submitterCode,
      supervisorFeedback: supervisorFeedback ?? this.supervisorFeedback,
      supervisorScore: supervisorScore ?? this.supervisorScore,
      isPassed: isPassed ?? this.isPassed,
    );
  }

  // Getters trạng thái chuẩn xác (hỗ trợ cả Tiếng Việt PascalCase và Tiếng Anh cũ)
  bool get isSubmitted =>
      reportId != null ||
      submittedAt != null ||
      AppStatuses.isSubmitted(submissionStatus) ||
      (content != null && content!.trim().isNotEmpty);

  bool get isApproved =>
      AppStatuses.isApproved(submissionStatus) ||
      AppStatuses.isReviewed(submissionStatus) ||
      isPassed == true;

  bool get isNeedsRevision =>
      AppStatuses.isNeedsRevision(submissionStatus);

  bool get isPending =>
      isSubmitted && !isApproved && !isNeedsRevision;

  bool get hasValidDeadline => deadline.year > 2000;

  bool get isOverdue =>
      !isSubmitted &&
      hasValidDeadline &&
      (AppStatuses.isLate(submissionStatus) ||
          DateTime.now().isAfter(deadline));

  bool get isNotSubmitted => !isSubmitted;

  // Nhãn hiển thị trạng thái chuẩn
  String get statusDisplayText {
    if (isApproved) return 'Đã duyệt';
    if (isNeedsRevision) return 'Cần chỉnh sửa';
    if (isPending) {
      if (AppStatuses.isLate(submissionStatus)) {
        return 'Nộp muộn';
      }
      return 'Chờ duyệt';
    }
    if (isOverdue) return 'Quá hạn';
    if (!hasValidDeadline) return 'Chưa có hạn';
    return 'Chưa nộp';
  }

  // Màu sắc trạng thái theo Design System
  Color get statusColor {
    if (isApproved) return const Color(0xFF10B981); // Emerald Green
    if (isNeedsRevision) return const Color(0xFFEF4444); // Red
    if (isPending) {
      if (AppStatuses.isLate(submissionStatus)) {
        return const Color(0xFFF59E0B); // Amber
      }
      return const Color(0xFF0072E8); // HUIT Blue
    }
    if (isOverdue) return const Color(0xFFEF4444); // Red
    return const Color(0xFF64748B); // Slate Grey
  }

  Color get statusBgColor {
    if (isApproved) return const Color(0xFFD1FAE5);
    if (isNeedsRevision) return const Color(0xFFFEE2E2);
    if (isPending) {
      if (AppStatuses.isLate(submissionStatus)) {
        return const Color(0xFFFEF3C7);
      }
      return const Color(0xFFEFF6FF);
    }
    if (isOverdue) return const Color(0xFFFEE2E2);
    return const Color(0xFFF1F5F9);
  }

  IconData get statusIcon {
    if (isApproved) return Icons.check_circle_rounded;
    if (isNeedsRevision) return Icons.edit_note_rounded;
    if (isPending) return Icons.hourglass_top_rounded;
    if (isOverdue) return Icons.warning_amber_rounded;
    return Icons.radio_button_unchecked_rounded;
  }
}

/// Request nộp nhận xét & chấm điểm tiến độ
class FeedbackRequestModel {
  final int reportId;
  final int planId;
  final int thesisId;
  final String supervisorFeedback;
  final double? supervisorScore;
  final bool isPassed;
  final String submissionStatus; // "DaDuyet" / "Approved" hoặc "YeuCauChinhSua" / "NeedsRevision"

  FeedbackRequestModel({
    required this.reportId,
    required this.planId,
    required this.thesisId,
    required this.supervisorFeedback,
    this.supervisorScore,
    required this.isPassed,
    required this.submissionStatus,
  });

  Map<String, dynamic> toJson() {
    final statusStr = isPassed ? 'Dat' : 'CanChinhSua';
    return {
      'reportId': reportId,
      'planId': planId,
      'thesisId': thesisId,
      'supervisorFeedback': supervisorFeedback,
      'supervisorScore': supervisorScore,
      'isPassed': isPassed,
      'submissionStatus': statusStr,
      // Song ngữ cho Backend
      'maBaoCao': reportId,
      'maKeHoach': planId,
      'maDeTai': thesisId,
      'nhanXetGiangVien': supervisorFeedback,
      'diemGiangVien': supervisorScore,
      'dat': isPassed,
      'datYeuCau': isPassed,
      'trangThaiNop': statusStr,
    };
  }
}
