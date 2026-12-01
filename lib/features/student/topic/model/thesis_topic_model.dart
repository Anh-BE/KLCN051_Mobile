import '../../../../core/constants/app_statuses.dart';

class ThesisTopicModel {
  final String id;
  final String topicCode;
  final String title;
  final String? titleEn;
  final String description;
  final String requirements;
  final String major;
  final String lecturerName;
  final String? lecturerTitle;
  final String? lecturerEmail;
  final String? lecturerPhone;
  final int? maxStudents;
  final int currentStudents;
  final String status; // 'DaDuyet', 'ChoPheDuyet', 'TuChoi', 'YeuCauChinhSua', 'DangMo', 'DaDong'...
  final bool isMyTopic;
  final String? registeredGroupId;
  final String? registeredGroupName;
  final List<String> memberNames;
  final String periodName;
  final String researchDirection; // Hướng đề tài: 'Tích hợp', 'Nghiên cứu', 'Ứng dụng'
  final String? targetOutput;

  const ThesisTopicModel({
    required this.id,
    required this.topicCode,
    required this.title,
    this.titleEn,
    required this.description,
    required this.requirements,
    required this.major,
    required this.lecturerName,
    this.lecturerTitle,
    this.lecturerEmail,
    this.lecturerPhone,
    this.maxStudents,
    this.currentStudents = 0,
    this.status = AppStatuses.daDuyet,
    this.isMyTopic = false,
    this.registeredGroupId,
    this.registeredGroupName,
    this.memberNames = const [],
    this.periodName = 'Đợt 1 - KLCN - CNTT',
    this.researchDirection = 'Ứng dụng',
    this.targetOutput,
  });

  bool get hasGroup {
    return (registeredGroupId != null && registeredGroupId!.isNotEmpty && registeredGroupId != '0') ||
        (registeredGroupName != null && registeredGroupName!.trim().isNotEmpty);
  }

  /// Kiểm tra đề tài có đang mở để đăng ký hay không (Đã duyệt hoặc Đang mở và chưa có nhóm)
  bool get isOpen {
    return AppStatuses.isOpen(status) && !hasGroup;
  }

  bool get isApproved => AppStatuses.isApproved(status);
  bool get isPending => AppStatuses.isPending(status);
  bool get isRejected => AppStatuses.isRejected(status);
  bool get isNeedsRevision => AppStatuses.isNeedsRevision(status);

  bool isRegisteredByOther(String? myGroupId) {
    if (registeredGroupId == null || registeredGroupId!.isEmpty || registeredGroupId == '0') {
      return false;
    }
    return myGroupId == null || registeredGroupId != myGroupId;
  }

  bool isRegisteredByMyGroup(String? myGroupId) {
    if (registeredGroupId == null || registeredGroupId!.isEmpty || registeredGroupId == '0') {
      return isMyTopic;
    }
    return isMyTopic || (myGroupId != null && registeredGroupId == myGroupId);
  }

  String statusDisplayForGroup(String? myGroupId) {
    if (isRegisteredByMyGroup(myGroupId)) return 'Đã đăng ký';
    if (isRegisteredByOther(myGroupId)) return 'Đã có nhóm';
    if (isOpen) return 'Mở';
    return 'Đóng';
  }

  String get statusDisplay {
    if (isMyTopic) return 'Đã đăng ký';
    if (isNeedsRevision) return 'Yêu cầu chỉnh sửa';
    if (isPending) return 'Chờ phê duyệt';
    if (isRejected) return 'Từ chối';
    if (isOpen) return 'Mở';
    return 'Đóng';
  }

  String get studentLimitDisplay {
    if (maxStudents == null || maxStudents! <= 0) {
      return 'Chưa giới hạn SV';
    }
    return 'Tối đa $maxStudents SV';
  }

  String get lecturerInitials {
    final clean = lecturerName.replaceAll(RegExp(r'(TS\.|ThS\.|PGS\.TS\.|GS\.TS\.|Thầy|Cô)\s*'), '').trim();
    final parts = clean.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'GV';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get lecturerDisplayName {
    if (lecturerTitle != null && lecturerTitle!.isNotEmpty) {
      return '$lecturerTitle $lecturerName';
    }
    return lecturerName;
  }

  List<String> getDisplayMemberNames({List<String>? fallbackMembers}) {
    if (memberNames.isNotEmpty) return memberNames;
    if (fallbackMembers != null && fallbackMembers.isNotEmpty) {
      return fallbackMembers;
    }
    return [];
  }

  factory ThesisTopicModel.fromJson(Map<String, dynamic> json, {int? periodMaxStudents}) {
    final rawId = (json['thesisId'] ?? json['maDeTai'] ?? json['id'] ?? '').toString();
    final padId = rawId.isNotEmpty && int.tryParse(rawId) != null ? rawId.padLeft(3, '0') : '001';

    var rawMembers = json['memberNames'] as List? ??
        json['MemberNames'] as List? ??
        json['danhSachThanhVien'] as List? ??
        json['members'] as List? ??
        [];
    List<String> parsedMembers = [];
    for (var m in rawMembers) {
      if (m is String && m.trim().isNotEmpty) {
        parsedMembers.add(m.trim());
      } else if (m is Map) {
        final name = (m['fullName'] ?? m['FullName'] ?? m['hoTen'] ?? m['name'] ?? m['studentName'] ?? '').toString();
        if (name.trim().isNotEmpty) parsedMembers.add(name.trim());
      }
    }

    final rawMax = periodMaxStudents ??
        json['maxStudentsPerGroup'] ??
        json['MaxStudentsPerGroup'] ??
        json['soLuongSinhVienToiDa'] ??
        json['maxStudentsAllowed'] ??
        json['maxStudents'];
    final int? parsedMax = rawMax != null ? int.tryParse(rawMax.toString()) : null;

    final rawStatus = (json['status'] ??
            json['Status'] ??
            json['trangThai'] ??
            json['TrangThai'] ??
            AppStatuses.daDuyet)
        .toString();

    final rawCode = json['thesisCode'] ??
        json['maDeTaiHienThi'] ??
        json['maDeTai'] ??
        json['maSoDeTai'] ??
        json['topicCode'] ??
        json['code'] ??
        'CNTT-KLCN$padId';

    final rawTitle = json['thesisTitle'] ??
        json['tenDeTai'] ??
        json['thesisName'] ??
        json['title'] ??
        json['topicName'] ??
        '';

    final rawDesc = json['description'] ??
        json['moTa'] ??
        json['mucTieu'] ??
        json['objective'] ??
        '';

    final rawReq = json['requirements'] ??
        json['yeuCau'] ??
        json['yeuCauKyThuat'] ??
        json['techStack'] ??
        'Nắm vững kiến thức chuyên ngành.';

    final rawMajor = json['majorName'] ?? json['tenNganh'] ?? json['major'] ?? 'Công nghệ thông tin';

    final rawLecturer = json['supervisorName'] ??
        json['tenGiangVien'] ??
        json['giangVienHuongDan'] ??
        json['lecturerName'] ??
        'Chưa phân công';

    final rawTitleLecturer = json['lecturerTitle'] ?? json['hocHamHocVi'] ?? json['academicTitle'] ?? 'ThS.';

    final rawGroupId = (json['groupId'] ?? json['maNhom'])?.toString();
    final rawGroupName = json['groupName'] ?? json['tenNhom'] ?? json['registeredGroupName'];

    final rawPeriodName = json['periodName'] ?? json['tenDot'] ?? 'Đợt 1 - KLCN - CNTT';

    final rawDirection = json['researchDirection'] ??
        json['huongNghienCuu'] ??
        json['dinhHuong'] ??
        json['direction'] ??
        json['thesisType'] ??
        'Ứng dụng';

    final rawOutput = (json['targetOutput'] ?? json['sanPhamDauRa'])?.toString();

    return ThesisTopicModel(
      id: rawId,
      topicCode: rawCode.toString(),
      title: rawTitle.toString(),
      titleEn: (json['thesisNameEn'] ?? json['thesisTitleEn'] ?? json['tenDeTaiEn'] ?? json['titleEn'])?.toString(),
      description: rawDesc.toString(),
      requirements: rawReq.toString(),
      major: rawMajor.toString(),
      lecturerName: rawLecturer.toString(),
      lecturerTitle: rawTitleLecturer.toString(),
      lecturerEmail: (json['lecturerEmail'] ?? json['email'])?.toString(),
      lecturerPhone: (json['lecturerPhone'] ?? json['soDienThoai'] ?? json['phone'])?.toString(),
      maxStudents: parsedMax,
      currentStudents: json['currentStudents'] != null
          ? int.tryParse(json['currentStudents'].toString()) ?? 0
          : (json['soLuongSinhVienHienTai'] != null ? int.tryParse(json['soLuongSinhVienHienTai'].toString()) ?? 0 : 0),
      status: rawStatus,
      isMyTopic: json['isMyTopic'] == true,
      registeredGroupId: rawGroupId,
      registeredGroupName: rawGroupName?.toString(),
      memberNames: parsedMembers,
      periodName: rawPeriodName.toString(),
      researchDirection: rawDirection.toString(),
      targetOutput: rawOutput,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicCode': topicCode,
      'title': title,
      'titleEn': titleEn,
      'description': description,
      'requirements': requirements,
      'major': major,
      'lecturerName': lecturerName,
      'lecturerTitle': lecturerTitle,
      'lecturerEmail': lecturerEmail,
      'lecturerPhone': lecturerPhone,
      'maxStudents': maxStudents,
      'currentStudents': currentStudents,
      'status': status,
      'isMyTopic': isMyTopic,
      'registeredGroupName': registeredGroupName,
      'memberNames': memberNames,
      'periodName': periodName,
      'researchDirection': researchDirection,
      'targetOutput': targetOutput,
      // Song ngữ hỗ trợ backend mới
      'maDeTai': id,
      'tenDeTai': title,
      'tenDeTaiEn': titleEn,
      'moTa': description,
      'yeuCau': requirements,
      'tenNganh': major,
      'tenGiangVien': lecturerName,
      'trangThai': status,
    };
  }

  ThesisTopicModel copyWith({
    String? id,
    String? topicCode,
    String? title,
    String? titleEn,
    String? description,
    String? requirements,
    String? major,
    String? lecturerName,
    String? lecturerTitle,
    String? lecturerEmail,
    String? lecturerPhone,
    int? maxStudents,
    int? currentStudents,
    String? status,
    bool? isMyTopic,
    String? registeredGroupId,
    String? registeredGroupName,
    List<String>? memberNames,
    String? periodName,
    String? researchDirection,
    String? targetOutput,
  }) {
    return ThesisTopicModel(
      id: id ?? this.id,
      topicCode: topicCode ?? this.topicCode,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      major: major ?? this.major,
      lecturerName: lecturerName ?? this.lecturerName,
      lecturerTitle: lecturerTitle ?? this.lecturerTitle,
      lecturerEmail: lecturerEmail ?? this.lecturerEmail,
      lecturerPhone: lecturerPhone ?? this.lecturerPhone,
      maxStudents: maxStudents ?? this.maxStudents,
      currentStudents: currentStudents ?? this.currentStudents,
      status: status ?? this.status,
      isMyTopic: isMyTopic ?? this.isMyTopic,
      registeredGroupId: registeredGroupId ?? this.registeredGroupId,
      registeredGroupName: registeredGroupName ?? this.registeredGroupName,
      memberNames: memberNames ?? this.memberNames,
      periodName: periodName ?? this.periodName,
      researchDirection: researchDirection ?? this.researchDirection,
      targetOutput: targetOutput ?? this.targetOutput,
    );
  }
}
