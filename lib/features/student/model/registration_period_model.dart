import '../../../core/constants/app_statuses.dart';

class RegistrationPeriodModel {
  final int periodId;
  final String periodCode;
  final String periodName;
  final String semester;
  final String academicYear;
  final String degreeType;
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? thesisTitle;
  final String? supervisorName;
  final String? groupName;
  final int currentWeek;
  final int totalWeeks;
  final int? maxStudentsPerGroup;

  RegistrationPeriodModel({
    required this.periodId,
    required this.periodCode,
    required this.periodName,
    required this.semester,
    required this.academicYear,
    required this.degreeType,
    this.status,
    this.startDate,
    this.endDate,
    this.thesisTitle,
    this.supervisorName,
    this.groupName,
    this.currentWeek = 1,
    this.totalWeeks = 12,
    this.maxStudentsPerGroup,
  });

  factory RegistrationPeriodModel.fromJson(Map<String, dynamic> json) {
    final rawPeriodId = json['periodId'] ??
        json['PeriodId'] ??
        json['maDot'] ??
        json['MaDot'] ??
        json['id'] ??
        0;
    final int parsedPeriodId = rawPeriodId is int
        ? rawPeriodId
        : int.tryParse(rawPeriodId.toString()) ?? 0;

    final String rawPeriodCode = (json['periodCode'] ??
            json['PeriodCode'] ??
            json['maSoDot'] ??
            json['MaSoDot'] ??
            json['maDot'] ??
            '')
        .toString();
    final String rawPeriodName = (json['periodName'] ??
            json['PeriodName'] ??
            json['tenDot'] ??
            json['TenDot'] ??
            '')
        .toString();
    final String rawSemester = (json['semester'] ??
            json['Semester'] ??
            json['hocKy'] ??
            json['HocKy'] ??
            '')
        .toString();
    final String rawAcademicYear = (json['academicYear'] ??
            json['AcademicYear'] ??
            json['namHoc'] ??
            json['NamHoc'] ??
            '')
        .toString();
    final String rawDegreeType = (json['degreeType'] ??
            json['DegreeType'] ??
            json['heDaoTao'] ??
            json['HeDaoTao'] ??
            json['loaiHinhDaoTao'] ??
            'Bachelor')
        .toString();
    final String? rawStatus = (json['status'] ??
            json['Status'] ??
            json['trangThai'] ??
            json['TrangThai'])
        ?.toString();

    DateTime? parsedStartDate;
    final rawStart = json['startDate'] ?? json['StartDate'] ?? json['ngayBatDau'] ?? json['NgayBatDau'];
    if (rawStart != null) {
      parsedStartDate = DateTime.tryParse(rawStart.toString());
    }

    DateTime? parsedEndDate;
    final rawEnd = json['endDate'] ?? json['EndDate'] ?? json['ngayKetThuc'] ?? json['NgayKetThuc'];
    if (rawEnd != null) {
      parsedEndDate = DateTime.tryParse(rawEnd.toString());
    }

    final rawTotalWeeks = json['executionDurationWeeks'] ??
        json['totalWeeks'] ??
        json['soTuanThucHien'] ??
        12;
    final int totalWeeksParsed = rawTotalWeeks is int
        ? rawTotalWeeks
        : int.tryParse(rawTotalWeeks.toString()) ?? 12;

    int computedWeek = 1;
    if (parsedStartDate != null) {
      final now = DateTime.now();
      if (now.isAfter(parsedStartDate)) {
        final diffDays = now.difference(parsedStartDate).inDays;
        final week = (diffDays / 7).ceil();
        if (week > 0) {
          computedWeek = week;
        }
      }
    }
    if (computedWeek > totalWeeksParsed) {
      computedWeek = totalWeeksParsed;
    }

    final rawMaxStudents = json['maxStudentsPerGroup'] ??
        json['MaxStudentsPerGroup'] ??
        json['soLuongSinhVienToiDa'] ??
        json['maxStudentsAllowed'];
    final int? parsedMaxStudents = rawMaxStudents != null
        ? (rawMaxStudents is int ? rawMaxStudents : int.tryParse(rawMaxStudents.toString()))
        : null;

    final tTitle = json['thesisTitle'] ?? json['ThesisTitle'] ?? json['tenDeTai'] ?? json['TenDeTai'];
    final supName = json['supervisorName'] ??
        json['SupervisorName'] ??
        json['tenGiangVien'] ??
        json['TenGiangVien'] ??
        json['giangVienHuongDan'];
    final gName = json['groupName'] ?? json['GroupName'] ?? json['tenNhom'] ?? json['TenNhom'];

    return RegistrationPeriodModel(
      periodId: parsedPeriodId,
      periodCode: rawPeriodCode,
      periodName: rawPeriodName,
      semester: rawSemester,
      academicYear: rawAcademicYear,
      degreeType: rawDegreeType,
      status: rawStatus,
      startDate: parsedStartDate,
      endDate: parsedEndDate,
      thesisTitle: tTitle?.toString(),
      supervisorName: supName?.toString(),
      groupName: gName?.toString(),
      currentWeek: computedWeek,
      totalWeeks: totalWeeksParsed,
      maxStudentsPerGroup: parsedMaxStudents,
    );
  }

  /// Trạng thái đợt đang mở ('DangMo' / 'Open' / 'Active')
  bool get isOpen => AppStatuses.isOpen(status);

  /// Trạng thái đợt đã đóng ('DaDong' / 'Closed')
  bool get isClosed => AppStatuses.isClosed(status);

  /// Trạng thái đợt sắp diễn ra ('SapDienRa' / 'Upcoming')
  bool get isUpcoming => AppStatuses.isUpcoming(status);

  /// Trạng thái bản nháp ('BanNhap' / 'Draft')
  bool get isDraft => AppStatuses.isDraft(status);

  /// Trạng thái lưu trữ ('LuuTru' / 'Archived')
  bool get isArchived {
    final s = status?.toLowerCase();
    return s == 'luutru' || s == 'archived';
  }

  bool get isEngineer {
    final lower = degreeType.toLowerCase();
    return lower.contains('kỹ sư') || lower.contains('engineer') || lower.contains('kysu');
  }

  String get degreeBadgeText {
    if (isEngineer) {
      return 'Bậc Kỹ sư';
    }
    return 'Bậc Cử nhân';
  }
}
