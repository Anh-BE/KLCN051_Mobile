class ScoringPeriodOption {
  final int periodId;
  final String periodName;
  final bool isCurrent;

  ScoringPeriodOption({
    required this.periodId,
    required this.periodName,
    this.isCurrent = false,
  });

  factory ScoringPeriodOption.fromJson(Map<String, dynamic> json) {
    final rawId =
        json['periodId'] ?? json['PeriodId'] ?? json['maDot'] ?? json['id'] ?? 0;
    final int id = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;
    final String name = (json['periodName'] ??
            json['PeriodName'] ??
            json['tenDot'] ??
            json['name'] ??
            'Đợt $id')
        .toString();
    final String status =
        (json['status'] ?? json['Status'] ?? json['trangThai'] ?? '').toString();
    final bool active = (json['isActive'] == true) ||
        (json['isCurrent'] == true) ||
        status == 'Active' ||
        status == 'Open' ||
        status == 'DangMo';

    return ScoringPeriodOption(
      periodId: id,
      periodName: name,
      isCurrent: active,
    );
  }
}

class CommitteeMemberModel {
  final int memberId;
  final int lecturerId;
  final String fullName;
  final String academicDegree;
  final String role;

  CommitteeMemberModel({
    this.memberId = 0,
    required this.lecturerId,
    required this.fullName,
    this.academicDegree = '',
    required this.role,
  });

  factory CommitteeMemberModel.fromJson(Map<String, dynamic> json) {
    final rawMemberId = json['memberId'] ?? json['MemberId'] ?? 0;
    final rawLecturerId =
        json['lecturerId'] ?? json['LecturerId'] ?? json['maGiangVien'] ?? 0;

    return CommitteeMemberModel(
      memberId: rawMemberId is int
          ? rawMemberId
          : int.tryParse(rawMemberId.toString()) ?? 0,
      lecturerId: rawLecturerId is int
          ? rawLecturerId
          : int.tryParse(rawLecturerId.toString()) ?? 0,
      fullName: (json['fullName'] ??
              json['FullName'] ??
              json['hoTen'] ??
              'Giảng viên')
          .toString(),
      academicDegree: (json['academicDegree'] ??
              json['AcademicDegree'] ??
              json['hocVi'] ??
              '')
          .toString(),
      role: (json['role'] ?? json['Role'] ?? json['vaiTro'] ?? 'UyVien')
          .toString(),
    );
  }

  String get roleLabel {
    switch (role) {
      case 'ChuTich':
        return 'Chủ tịch';
      case 'ThuKy':
        return 'Thư ký';
      case 'UyVien':
        return 'Ủy viên';
      default:
        return role.isEmpty ? 'Ủy viên' : role;
    }
  }
}

class ScoringStudentModel {
  final int studentId;
  final String studentCode;
  final String fullName;
  final String classCode;
  final bool isLeader;

  ScoringStudentModel({
    required this.studentId,
    this.studentCode = '',
    required this.fullName,
    this.classCode = '',
    this.isLeader = false,
  });

  String get studentName => fullName;

  factory ScoringStudentModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['studentId'] ??
        json['StudentId'] ??
        json['maSinhVien'] ??
        json['id'] ??
        0;
    final int sId =
        rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return ScoringStudentModel(
      studentId: sId,
      studentCode: (json['studentCode'] ??
              json['StudentCode'] ??
              json['mssv'] ??
              json['MSSV'] ??
              '')
          .toString(),
      fullName: (json['fullName'] ??
              json['FullName'] ??
              json['studentName'] ??
              json['StudentName'] ??
              json['hoTen'] ??
              'Sinh viên')
          .toString(),
      classCode:
          (json['classCode'] ?? json['ClassCode'] ?? json['lop'] ?? '')
              .toString(),
      isLeader:
          json['isLeader'] ?? json['IsLeader'] ?? json['laTruongNhom'] ?? false,
    );
  }
}

class AssignedThesisModel {
  final int scheduleId;
  final int committeeId;
  final int thesisId;
  final String thesisTitle;
  final String supervisorName;
  final String reviewerName;
  final String room;
  final String defenseDate;
  final String startTime;
  final String endTime;
  final bool isPublished;
  final bool isGraded;
  final String gradingStatus;
  final List<ScoringStudentModel> students;

  AssignedThesisModel({
    required this.scheduleId,
    required this.committeeId,
    required this.thesisId,
    required this.thesisTitle,
    this.supervisorName = '',
    this.reviewerName = '',
    this.room = '',
    this.defenseDate = '',
    this.startTime = '',
    this.endTime = '',
    this.isPublished = true,
    this.isGraded = false,
    this.gradingStatus = 'ChuaCham',
    this.students = const [],
  });

  String get thesisCode =>
      thesisId > 0 ? 'DT${thesisId.toString().padLeft(3, '0')}' : 'DT---';

  bool get isGradingOpen =>
      gradingStatus == 'DangCham' || gradingStatus == 'InProgress';

  bool get isGradingPending =>
      gradingStatus.isEmpty ||
      gradingStatus == 'ChuaCham' ||
      gradingStatus == 'Pending';

  bool get isGradingClosed =>
      gradingStatus == 'DaHoanThanh' || gradingStatus == 'Closed';

  String get gradingStatusLabel {
    if (isGradingOpen) return 'Đang mở chấm';
    if (isGradingClosed) return 'Đã đóng chấm';
    return 'Chưa mở';
  }

  factory AssignedThesisModel.fromJson(Map<String, dynamic> json) {
    final rawScheduleId =
        json['scheduleId'] ?? json['ScheduleId'] ?? json['maLich'] ?? 0;
    final rawCommitteeId =
        json['committeeId'] ?? json['CommitteeId'] ?? json['maHoiDong'] ?? 0;
    final rawThesisId =
        json['thesisId'] ?? json['ThesisId'] ?? json['maDeTai'] ?? 0;

    final rawStudents =
        json['students'] ?? json['Students'] ?? json['sinhVien'] ?? [];
    final List<ScoringStudentModel> studentList = rawStudents is List
        ? rawStudents
            .whereType<Map>()
            .map((e) => ScoringStudentModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [];

    return AssignedThesisModel(
      scheduleId: rawScheduleId is int
          ? rawScheduleId
          : int.tryParse(rawScheduleId.toString()) ?? 0,
      committeeId: rawCommitteeId is int
          ? rawCommitteeId
          : int.tryParse(rawCommitteeId.toString()) ?? 0,
      thesisId: rawThesisId is int
          ? rawThesisId
          : int.tryParse(rawThesisId.toString()) ?? 0,
      thesisTitle: (json['thesisTitle'] ??
              json['ThesisTitle'] ??
              json['tenDeTai'] ??
              'Đề tài khóa luận')
          .toString(),
      supervisorName: (json['supervisorName'] ??
              json['SupervisorName'] ??
              json['giangVienHuongDan'] ??
              '')
          .toString(),
      reviewerName: (json['reviewerName'] ??
              json['ReviewerName'] ??
              json['giangVienPhanBien'] ??
              '')
          .toString(),
      room: (json['room'] ?? json['Room'] ?? json['phong'] ?? '').toString(),
      defenseDate: (json['defenseDate'] ?? json['DefenseDate'] ?? '').toString(),
      startTime: (json['startTime'] ?? json['StartTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? json['EndTime'] ?? '').toString(),
      isPublished: json['isPublished'] ?? json['IsPublished'] ?? true,
      isGraded: json['isGraded'] ?? json['IsGraded'] ?? false,
      gradingStatus: (json['gradingStatus'] ??
              json['GradingStatus'] ??
              json['trangThaiCham'] ??
              'ChuaCham')
          .toString(),
      students: studentList,
    );
  }

  AssignedThesisModel copyWith({
    String? gradingStatus,
    bool? isGraded,
  }) {
    return AssignedThesisModel(
      scheduleId: scheduleId,
      committeeId: committeeId,
      thesisId: thesisId,
      thesisTitle: thesisTitle,
      supervisorName: supervisorName,
      reviewerName: reviewerName,
      room: room,
      defenseDate: defenseDate,
      startTime: startTime,
      endTime: endTime,
      isPublished: isPublished,
      isGraded: isGraded ?? this.isGraded,
      gradingStatus: gradingStatus ?? this.gradingStatus,
      students: students,
    );
  }
}

class DefenseCommitteeModel {
  final int committeeId;
  final int? periodId;
  final String periodName;
  final String committeeName;
  final String defenseDate;
  final String defenseShift;
  final String location;
  final String status;
  final String myRole;
  final int totalThesesCount;
  final int totalMembersCount;
  final List<CommitteeMemberModel> members;
  final List<AssignedThesisModel> assignedTheses;

  DefenseCommitteeModel({
    required this.committeeId,
    this.periodId,
    this.periodName = '',
    required this.committeeName,
    this.defenseDate = '',
    this.defenseShift = '',
    this.location = '',
    this.status = 'DaCongBo',
    this.myRole = '',
    this.totalThesesCount = 0,
    this.totalMembersCount = 0,
    this.members = const [],
    this.assignedTheses = const [],
  });

  bool get isSecretary =>
      myRole == 'ThuKy' ||
      myRole == 'Secretary' ||
      myRole.toLowerCase().contains('thư ký');

  bool get isOpen =>
      status == 'DangDienRa' || status == 'Open' || status == 'InProgress';

  bool get isScheduled =>
      status == 'DaCongBo' || status == 'Published' || status == 'Scheduled';

  bool get isClosed =>
      status == 'DaKetThuc' || status == 'Closed' || status == 'Finished';

  String get statusLabel {
    if (isOpen) return 'Đang mở chấm';
    if (isScheduled) return 'Đã công bố';
    if (isClosed) return 'Đã kết thúc';
    return status;
  }

  String get myRoleLabel {
    switch (myRole) {
      case 'ChuTich':
        return 'Chủ tịch';
      case 'ThuKy':
        return 'Thư ký';
      case 'UyVien':
        return 'Ủy viên';
      default:
        return myRole;
    }
  }

  String get formattedDefenseTime {
    String dateText = '';
    if (defenseDate.isNotEmpty) {
      final parsed = DateTime.tryParse(defenseDate);
      if (parsed != null) {
        final d = parsed.day.toString().padLeft(2, '0');
        final m = parsed.month.toString().padLeft(2, '0');
        dateText = '$d/$m/${parsed.year}';
      } else {
        dateText = defenseDate;
      }
    }
    String shiftText = '';
    if (defenseShift == 'Morning' || defenseShift == 'Sang') {
      shiftText = 'Ca Sáng (07:30 - 11:30)';
    } else if (defenseShift == 'Afternoon' || defenseShift == 'Chieu') {
      shiftText = 'Ca Chiều (13:00 - 17:00)';
    } else if (defenseShift.isNotEmpty) {
      shiftText = defenseShift;
    }

    if (dateText.isNotEmpty && shiftText.isNotEmpty) {
      return '$dateText • $shiftText';
    }
    if (dateText.isNotEmpty) return dateText;
    if (shiftText.isNotEmpty) return shiftText;
    return 'Chưa xếp ngày';
  }

  factory DefenseCommitteeModel.fromJson(Map<String, dynamic> json) {
    final rawId =
        json['committeeId'] ?? json['CommitteeId'] ?? json['maHoiDong'] ?? 0;
    final rawPeriodId = json['periodId'] ?? json['PeriodId'];
    final rawMembers = json['members'] ?? json['Members'] ?? [];
    final rawTheses = json['assignedTheses'] ?? json['AssignedTheses'] ?? [];

    final List<CommitteeMemberModel> memberList = rawMembers is List
        ? rawMembers
            .whereType<Map>()
            .map((e) =>
                CommitteeMemberModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [];

    final List<AssignedThesisModel> thesisList = rawTheses is List
        ? rawTheses
            .whereType<Map>()
            .map((e) =>
                AssignedThesisModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [];

    final rawTotalTheses =
        json['totalThesesCount'] ?? json['TotalThesesCount'] ?? thesisList.length;
    final rawTotalMembers =
        json['totalMembersCount'] ?? json['TotalMembersCount'] ?? memberList.length;

    return DefenseCommitteeModel(
      committeeId: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
      periodId: rawPeriodId is int
          ? rawPeriodId
          : (rawPeriodId != null ? int.tryParse(rawPeriodId.toString()) : null),
      periodName: (json['periodName'] ?? json['PeriodName'] ?? '').toString(),
      committeeName: (json['committeeName'] ??
              json['CommitteeName'] ??
              json['tenHoiDong'] ??
              'Hội đồng bảo vệ')
          .toString(),
      defenseDate: (json['defenseDate'] ?? json['DefenseDate'] ?? '').toString(),
      defenseShift:
          (json['defenseShift'] ?? json['DefenseShift'] ?? '').toString(),
      location:
          (json['location'] ?? json['Location'] ?? json['diaDiem'] ?? '')
              .toString(),
      status:
          (json['status'] ?? json['Status'] ?? json['trangThai'] ?? 'DaCongBo')
              .toString(),
      myRole: (json['myRole'] ?? json['MyRole'] ?? '').toString(),
      totalThesesCount: rawTotalTheses is int
          ? rawTotalTheses
          : int.tryParse(rawTotalTheses.toString()) ?? thesisList.length,
      totalMembersCount: rawTotalMembers is int
          ? rawTotalMembers
          : int.tryParse(rawTotalMembers.toString()) ?? memberList.length,
      members: memberList,
      assignedTheses: thesisList,
    );
  }

  DefenseCommitteeModel copyWith({
    String? status,
    List<AssignedThesisModel>? assignedTheses,
  }) {
    return DefenseCommitteeModel(
      committeeId: committeeId,
      periodId: periodId,
      periodName: periodName,
      committeeName: committeeName,
      defenseDate: defenseDate,
      defenseShift: defenseShift,
      location: location,
      status: status ?? this.status,
      myRole: myRole,
      totalThesesCount: totalThesesCount,
      totalMembersCount: totalMembersCount,
      members: members,
      assignedTheses: assignedTheses ?? this.assignedTheses,
    );
  }
}

class RubricRowModel {
  final int stt;
  final String groupName;
  final String clo;
  final String itemId;
  final String content;
  final double maxScore;

  RubricRowModel({
    required this.stt,
    required this.groupName,
    required this.clo,
    required this.itemId,
    required this.content,
    required this.maxScore,
  });

  static List<RubricRowModel> flattenFromGroups(List<dynamic> rawGroups) {
    final List<RubricRowModel> rows = [];
    for (int gIdx = 0; gIdx < rawGroups.length; gIdx++) {
      final group = rawGroups[gIdx];
      if (group is! Map) continue;
      final groupMap = Map<String, dynamic>.from(group);
      final rawStt = groupMap['stt'] ?? groupMap['Stt'] ?? (gIdx + 1);
      final int stt =
          rawStt is int ? rawStt : int.tryParse(rawStt.toString()) ?? (gIdx + 1);
      final String groupName =
          (groupMap['groupName'] ?? groupMap['GroupName'] ?? '').toString();
      final String clo =
          (groupMap['clo'] ?? groupMap['Clo'] ?? 'CLO').toString();

      final rawItems = groupMap['items'] ?? groupMap['Items'] ?? [];
      if (rawItems is List && rawItems.isNotEmpty) {
        for (final item in rawItems) {
          if (item is! Map) continue;
          final itemMap = Map<String, dynamic>.from(item);
          final String itemId =
              (itemMap['itemId'] ?? itemMap['ItemId'] ?? clo).toString();
          final String content = (itemMap['content'] ??
                  itemMap['Content'] ??
                  groupName)
              .toString();
          final rawMax = itemMap['maxScore'] ?? itemMap['MaxScore'] ?? 0;
          final double maxScore = rawMax is num
              ? rawMax.toDouble()
              : double.tryParse(rawMax.toString()) ?? 0.0;

          rows.add(
            RubricRowModel(
              stt: stt,
              groupName: groupName,
              clo: clo,
              itemId: itemId,
              content: content,
              maxScore: maxScore,
            ),
          );
        }
      }
    }
    return rows;
  }
}

class MyThesisScoresModel {
  final bool isSubmitted;
  final Map<int, Map<String, double>> scores;

  MyThesisScoresModel({
    required this.isSubmitted,
    required this.scores,
  });

  factory MyThesisScoresModel.fromJson(Map<String, dynamic> json) {
    final bool submitted = json['isSubmitted'] ?? json['IsSubmitted'] ?? false;
    final Map<int, Map<String, double>> parsedScores = {};

    final rawScores = json['scores'] ?? json['Scores'];
    if (rawScores is Map) {
      rawScores.forEach((studentKey, itemMap) {
        final int? studentId = int.tryParse(studentKey.toString());
        if (studentId != null && itemMap is Map) {
          final Map<String, double> inner = {};
          itemMap.forEach((itemKey, val) {
            final double? sc = val is num
                ? val.toDouble()
                : double.tryParse(val.toString());
            if (sc != null) {
              inner[itemKey.toString()] = sc;
            }
          });
          parsedScores[studentId] = inner;
        }
      });
    }

    return MyThesisScoresModel(
      isSubmitted: submitted,
      scores: parsedScores,
    );
  }
}

class SummaryMemberModel {
  final int lecturerId;
  final String fullName;
  final String role;
  final String roleLabel;

  SummaryMemberModel({
    required this.lecturerId,
    required this.fullName,
    required this.role,
    required this.roleLabel,
  });

  factory SummaryMemberModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['lecturerId'] ?? json['LecturerId'] ?? 0;
    final String role = (json['role'] ?? json['Role'] ?? 'UyVien').toString();
    final String label = (json['roleLabel'] ??
            json['RoleLabel'] ??
            (role == 'ChuTich'
                ? 'Chủ tịch'
                : role == 'ThuKy'
                    ? 'Thư ký'
                    : 'Ủy viên'))
        .toString();

    return SummaryMemberModel(
      lecturerId: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
      fullName:
          (json['fullName'] ?? json['FullName'] ?? 'Giảng viên').toString(),
      role: role,
      roleLabel: label,
    );
  }
}

class SummaryStudentScoreModel {
  final int studentId;
  final String studentCode;
  final String fullName;
  final String classCode;
  final bool isLeader;
  final Map<int, double?> memberScores;
  final double? averageScore;
  final bool isDiscrepant;
  final String evaluationStatus;

  SummaryStudentScoreModel({
    required this.studentId,
    required this.studentCode,
    required this.fullName,
    required this.classCode,
    this.isLeader = false,
    required this.memberScores,
    this.averageScore,
    this.isDiscrepant = false,
    this.evaluationStatus = 'Chưa hoàn thành',
  });

  factory SummaryStudentScoreModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['studentId'] ?? json['StudentId'] ?? 0;
    final rawAvg = json['averageScore'] ?? json['AverageScore'];
    final double? avg = rawAvg == null
        ? null
        : (rawAvg is num
            ? rawAvg.toDouble()
            : double.tryParse(rawAvg.toString()));

    final Map<int, double?> mScores = {};
    final rawMemberScores = json['memberScores'] ?? json['MemberScores'];
    if (rawMemberScores is Map) {
      rawMemberScores.forEach((key, val) {
        final int? lId = int.tryParse(key.toString());
        if (lId != null) {
          if (val == null) {
            mScores[lId] = null;
          } else if (val is num) {
            mScores[lId] = val.toDouble();
          } else {
            mScores[lId] = double.tryParse(val.toString());
          }
        }
      });
    }

    return SummaryStudentScoreModel(
      studentId: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
      studentCode:
          (json['studentCode'] ?? json['StudentCode'] ?? '').toString(),
      fullName:
          (json['fullName'] ?? json['FullName'] ?? 'Sinh viên').toString(),
      classCode: (json['classCode'] ?? json['ClassCode'] ?? '').toString(),
      isLeader: json['isLeader'] ?? json['IsLeader'] ?? false,
      memberScores: mScores,
      averageScore: avg,
      isDiscrepant: json['isDiscrepant'] ?? json['IsDiscrepant'] ?? false,
      evaluationStatus: (json['evaluationStatus'] ??
              json['EvaluationStatus'] ??
              'Chưa hoàn thành')
          .toString(),
    );
  }
}

class ThesisSummaryScoresModel {
  final int thesisId;
  final String thesisTitle;
  final int committeeId;
  final String committeeName;
  final int totalMembers;
  final int submittedMembersCount;
  final bool allMembersSubmitted;
  final bool hasScoreWarning;
  final List<SummaryMemberModel> members;
  final List<SummaryStudentScoreModel> students;

  ThesisSummaryScoresModel({
    required this.thesisId,
    required this.thesisTitle,
    required this.committeeId,
    required this.committeeName,
    required this.totalMembers,
    required this.submittedMembersCount,
    required this.allMembersSubmitted,
    required this.hasScoreWarning,
    required this.members,
    required this.students,
  });

  factory ThesisSummaryScoresModel.fromJson(Map<String, dynamic> json) {
    final rawThesisId = json['thesisId'] ?? json['ThesisId'] ?? 0;
    final rawCommitteeId = json['committeeId'] ?? json['CommitteeId'] ?? 0;
    final rawTotalMembers = json['totalMembers'] ?? json['TotalMembers'] ?? 0;
    final rawSubmittedCount =
        json['submittedMembersCount'] ?? json['SubmittedMembersCount'] ?? 0;

    final rawMembers = json['members'] ?? json['Members'] ?? [];
    final rawStudents = json['students'] ?? json['Students'] ?? [];

    return ThesisSummaryScoresModel(
      thesisId: rawThesisId is int
          ? rawThesisId
          : int.tryParse(rawThesisId.toString()) ?? 0,
      thesisTitle:
          (json['thesisTitle'] ?? json['ThesisTitle'] ?? '').toString(),
      committeeId: rawCommitteeId is int
          ? rawCommitteeId
          : int.tryParse(rawCommitteeId.toString()) ?? 0,
      committeeName:
          (json['committeeName'] ?? json['CommitteeName'] ?? '').toString(),
      totalMembers: rawTotalMembers is int
          ? rawTotalMembers
          : int.tryParse(rawTotalMembers.toString()) ?? 0,
      submittedMembersCount: rawSubmittedCount is int
          ? rawSubmittedCount
          : int.tryParse(rawSubmittedCount.toString()) ?? 0,
      allMembersSubmitted:
          json['allMembersSubmitted'] ?? json['AllMembersSubmitted'] ?? false,
      hasScoreWarning:
          json['hasScoreWarning'] ?? json['HasScoreWarning'] ?? false,
      members: rawMembers is List
          ? rawMembers
              .whereType<Map>()
              .map((e) =>
                  SummaryMemberModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [],
      students: rawStudents is List
          ? rawStudents
              .whereType<Map>()
              .map((e) => SummaryStudentScoreModel.fromJson(
                  Map<String, dynamic>.from(e)))
              .toList()
          : [],
    );
  }
}
