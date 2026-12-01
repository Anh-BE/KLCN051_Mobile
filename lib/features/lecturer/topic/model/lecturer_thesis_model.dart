import '../../../../core/constants/app_statuses.dart';
import '../../review_report/model/weekly_report_model.dart';

class LecturerThesisModel {
  final int thesisId;
  final String thesisTitle;
  final String thesisType; // Định hướng: Nghiên cứu, Ứng dụng, Tích hợp
  final String requirements;
  final String status; // DaDuyet, ChoPheDuyet, TuChoi, YeuCauChinhSua
  final int? periodId;
  final String periodName;
  final String periodCode;
  final String gvhd;
  final List<RegisteredGroupItem> registeredGroups;
  final List<OutlineObjectiveItem> outlineObjectives;

  LecturerThesisModel({
    required this.thesisId,
    required this.thesisTitle,
    required this.thesisType,
    required this.requirements,
    required this.status,
    this.periodId,
    required this.periodName,
    required this.periodCode,
    required this.gvhd,
    required this.registeredGroups,
    required this.outlineObjectives,
  });

  factory LecturerThesisModel.fromJson(Map<String, dynamic> json) {
    var rawGroups = json['registeredGroups'] as List? ??
        json['RegisteredGroups'] as List? ??
        json['danhSachNhom'] as List? ??
        [];
    List<RegisteredGroupItem> groups = rawGroups
        .where((g) => g != null && g is Map)
        .map((g) => RegisteredGroupItem.fromJson(Map<String, dynamic>.from(g as Map)))
        .toList();

    var rawObjectives = json['outlineObjectives'] as List? ??
        json['OutlineObjectives'] as List? ??
        json['mucTieuDeCuong'] as List? ??
        [];
    List<OutlineObjectiveItem> objectives = rawObjectives
        .where((o) => o != null && o is Map)
        .map((o) => OutlineObjectiveItem.fromJson(Map<String, dynamic>.from(o as Map)))
        .toList();

    int? parsedPeriodId = json['periodId'] ?? json['PeriodId'] ?? json['maDot'];
    final periodName = (json['periodName'] ?? json['PeriodName'] ?? json['tenDot'] ?? '').toString();
    final periodCode = (json['periodCode'] ?? json['PeriodCode'] ?? json['maSoDot'] ?? '').toString();

    // Tự động suy luận periodId nếu backend chưa trả về field PeriodId trong object
    if (parsedPeriodId == null) {
      if (periodCode.contains('HK1') || periodName.contains('Đợt 1') || periodName.contains('D?t 1')) {
        parsedPeriodId = 1;
      } else if (periodCode.contains('HK2') || periodName.contains('Đợt 2') || periodName.contains('D?t 2')) {
        parsedPeriodId = 2;
      } else if (periodCode.contains('PeID01') || periodName.contains('TESTKL1')) {
        parsedPeriodId = 3;
      }
    }

    final rawId = json['thesisId'] ?? json['ThesisId'] ?? json['maDeTai'] ?? json['id'] ?? 0;
    final int id = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    final rawStatus = (json['status'] ??
            json['Status'] ??
            json['trangThai'] ??
            json['TrangThai'] ??
            AppStatuses.daDuyet)
        .toString();

    return LecturerThesisModel(
      thesisId: id,
      thesisTitle: (json['thesisTitle'] ?? json['ThesisTitle'] ?? json['tenDeTai'] ?? json['TenDeTai'] ?? '').toString(),
      thesisType: (json['thesisType'] ?? json['ThesisType'] ?? json['dinhHuong'] ?? json['DinhHuong'] ?? json['loaiDeTai'] ?? 'Ứng dụng').toString(),
      requirements: (json['requirements'] ?? json['Requirements'] ?? json['yeuCau'] ?? json['YeuCau'] ?? '').toString(),
      status: rawStatus,
      periodId: parsedPeriodId,
      periodName: periodName.isNotEmpty ? periodName : 'Khóa luận tốt nghiệp',
      periodCode: periodCode,
      gvhd: (json['gvhd'] ?? json['Gvhd'] ?? json['giangVienHuongDan'] ?? json['tenGiangVien'] ?? '').toString(),
      registeredGroups: groups,
      outlineObjectives: objectives,
    );
  }

  // Getters trạng thái chuẩn (hỗ trợ cả Tiếng Việt PascalCase và Tiếng Anh cũ)
  bool get isApproved => AppStatuses.isApproved(status);
  bool get isPending => AppStatuses.isPending(status);
  bool get isRejected => AppStatuses.isRejected(status);
  bool get isNeedsRevision => AppStatuses.isNeedsRevision(status);
  bool get hasGroup => registeredGroups.isNotEmpty;

  LecturerThesisProgressModel toProgressModel() {
    final group = registeredGroups.isNotEmpty ? registeredGroups.first : null;
    final leader = (group != null && group.members.isNotEmpty) ? group.members.first : null;
    return LecturerThesisProgressModel(
      thesisId: thesisId,
      thesisCode: periodCode.isNotEmpty ? periodCode : 'DT$thesisId',
      thesisTitle: thesisTitle,
      groupId: group?.groupId,
      groupName: group?.groupName ?? 'Chưa ghép nhóm',
      leaderId: leader?.studentId,
      leaderCode: leader?.studentCode ?? '',
      leaderName: leader?.fullName ?? 'Chưa có trưởng nhóm',
      leaderEmail: leader?.email ?? '',
      leaderPhone: leader?.phoneNumber ?? '',
      memberCount: group?.memberCount ?? 0,
      totalWeeks: 12,
      submittedWeeksCount: 0,
      approvedWeeksCount: 0,
      pendingWeeksCount: 0,
      progressPercentage: 0.0,
    );
  }
}

class RegisteredGroupItem {
  final int groupId;
  final String groupName;
  final String registrationStatus;
  final String registeredAt;
  final int memberCount;
  final List<GroupStudentMember> members;

  RegisteredGroupItem({
    required this.groupId,
    required this.groupName,
    required this.registrationStatus,
    required this.registeredAt,
    required this.memberCount,
    required this.members,
  });

  factory RegisteredGroupItem.fromJson(Map<String, dynamic> json) {
    var rawMembers = json['members'] as List? ??
        json['Members'] as List? ??
        json['thanhVien'] as List? ??
        [];
    List<GroupStudentMember> membersList = rawMembers
        .where((m) => m != null && m is Map)
        .map((m) => GroupStudentMember.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList();

    final rawGId = json['groupId'] ?? json['GroupId'] ?? json['maNhom'] ?? 0;
    final int gId = rawGId is int ? rawGId : int.tryParse(rawGId.toString()) ?? 0;

    final rawStatus = (json['registrationStatus'] ??
            json['RegistrationStatus'] ??
            json['trangThaiDangKy'] ??
            json['trangThai'] ??
            AppStatuses.daDuyet)
        .toString();

    return RegisteredGroupItem(
      groupId: gId,
      groupName: (json['groupName'] ?? json['GroupName'] ?? json['tenNhom'] ?? 'Nhóm sinh viên').toString(),
      registrationStatus: rawStatus,
      registeredAt: (json['registeredAt'] ?? json['RegisteredAt'] ?? json['ngayDangKy'] ?? '').toString(),
      memberCount: json['memberCount'] ?? json['MemberCount'] ?? membersList.length,
      members: membersList,
    );
  }
}

class GroupStudentMember {
  final int studentId;
  final String studentCode;
  final String fullName;
  final String classCode;
  final String role;
  final String phoneNumber;
  final String email;

  GroupStudentMember({
    required this.studentId,
    required this.studentCode,
    required this.fullName,
    required this.classCode,
    required this.role,
    required this.phoneNumber,
    required this.email,
  });

  bool get isLeader {
    final r = role.toLowerCase();
    return r == 'leader' || r == 'truongnhom' || r == 'nhomtruong' || r.contains('trưởng') || r.contains('leader');
  }

  String get roleDisplayName {
    if (isLeader) return 'Trưởng nhóm';
    return 'Thành viên';
  }

  factory GroupStudentMember.fromJson(Map<String, dynamic> json) {
    final rawId = json['studentId'] ?? json['StudentId'] ?? json['maSinhVien'] ?? json['id'] ?? 0;
    final int id = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return GroupStudentMember(
      studentId: id,
      studentCode: (json['studentCode'] ?? json['StudentCode'] ?? json['mssv'] ?? json['MSSV'] ?? '').toString(),
      fullName: (json['fullName'] ?? json['FullName'] ?? json['hoTen'] ?? '').toString(),
      classCode: (json['classCode'] ?? json['ClassCode'] ?? json['lop'] ?? json['maLop'] ?? '').toString(),
      role: (json['role'] ?? json['Role'] ?? json['vaiTro'] ?? 'ThanhVien').toString(),
      phoneNumber: (json['phoneNumber'] ?? json['PhoneNumber'] ?? json['soDienThoai'] ?? '').toString(),
      email: (json['email'] ?? json['Email'] ?? '').toString(),
    );
  }
}

class OutlineObjectiveItem {
  final int objectiveId;
  final String clocode;
  final String outlineContent;
  final double weightPercentage;
  final double maxScore;
  final List<OutlineObjectiveItem> subObjectives;

  OutlineObjectiveItem({
    required this.objectiveId,
    required this.clocode,
    required this.outlineContent,
    required this.weightPercentage,
    required this.maxScore,
    this.subObjectives = const [],
  });

  factory OutlineObjectiveItem.fromJson(Map<String, dynamic> json) {
    var rawSubs = json['subObjectives'] as List? ??
        json['SubObjectives'] as List? ??
        json['mucTieuCon'] as List? ??
        [];
    List<OutlineObjectiveItem> subs = rawSubs
        .where((s) => s != null && s is Map)
        .map((s) => OutlineObjectiveItem.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList();

    final rawId = json['objectiveId'] ?? json['ObjectiveId'] ?? json['maMucTieu'] ?? 0;
    final int id = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return OutlineObjectiveItem(
      objectiveId: id,
      clocode: (json['clocode'] ?? json['Clocode'] ?? json['cloCode'] ?? json['maCdr'] ?? '').toString(),
      outlineContent: (json['outlineContent'] ?? json['OutlineContent'] ?? json['noiDungDeCuong'] ?? json['content'] ?? '').toString(),
      weightPercentage: (json['weightPercentage'] as num?)?.toDouble() ??
          (json['WeightPercentage'] as num?)?.toDouble() ??
          (json['tiLePhanTram'] as num?)?.toDouble() ??
          0.0,
      maxScore: (json['maxScore'] as num?)?.toDouble() ??
          (json['MaxScore'] as num?)?.toDouble() ??
          (json['diemToiDa'] as num?)?.toDouble() ??
          10.0,
      subObjectives: subs,
    );
  }
}
