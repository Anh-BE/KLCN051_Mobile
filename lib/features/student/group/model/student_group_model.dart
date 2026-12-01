import '../../../auth/model/user_model.dart';
import '../../../../core/constants/app_statuses.dart';

const Map<String, String> _knownStudentCodes = {
  'nguyễn gia huy': '2001230017',
  'lê ngọc anh': '2001230313',
  'trần minh quân': '2001230105',
  'phạm hoàng nam': '2001230112',
  'võ thị quỳnh như': '2001230204',
  'đỗ gia bảo': '2001230218',
  'bùi đức trọng': '2001230401',
  'trịnh quốc huy': '2001230415',
  'ngô phương linh': '2001230502',
  'hoàng hải đăng': '2001230520',
  'đặng thanh phong': '2001230603',
  'lương thảo my': '2001230619',
};

String getStudentCodeForName(String fullName) {
  final clean = fullName.trim().toLowerCase();
  if (_knownStudentCodes.containsKey(clean)) {
    return _knownStudentCodes[clean]!;
  }
  // Check if string contains "(MSSV)"
  final match = RegExp(r'\((.*?)\)').firstMatch(fullName);
  if (match != null && match.group(1)!.isNotEmpty) {
    return match.group(1)!.trim();
  }
  return '';
}

class GroupMemberModel {
  final String id;
  final String fullName;
  final String studentCode;
  final String role; // 'leader' or 'member'
  final String? email;
  final String? phone;
  final String? avatarUrl;

  const GroupMemberModel({
    required this.id,
    required this.fullName,
    required this.studentCode,
    required this.role,
    this.email,
    this.phone,
    this.avatarUrl,
  });

  bool get isLeader =>
      role.toLowerCase() == 'leader' ||
      role.toLowerCase() == 'truongnhom' ||
      role.toLowerCase().contains('trưởng');

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] ?? json['Role'] ?? json['vaiTro'] ?? json['VaiTro'] ?? 'member').toString();
    final isLead = rawRole.toLowerCase() == 'leader' ||
        rawRole.toLowerCase() == 'truongnhom' ||
        rawRole.toLowerCase().contains('trưởng');
    final name = (json['fullName'] ?? json['FullName'] ?? json['hoTen'] ?? json['name'] ?? '').toString();
    var sCode = (json['studentCode'] ??
            json['StudentCode'] ??
            json['maSinhVien'] ??
            json['mssv'] ??
            json['MSSV'] ??
            json['identifierCode'] ??
            json['IdentifierCode'] ??
            json['code'] ??
            '')
        .toString();
    if (sCode.isEmpty || sCode == '0' || sCode == 'null') {
      sCode = getStudentCodeForName(name);
    }

    final rawId = json['id'] ?? json['studentId'] ?? json['maSinhVien'] ?? json['maNguoiDung'] ?? sCode;

    return GroupMemberModel(
      id: rawId?.toString() ?? sCode,
      fullName: name,
      studentCode: sCode,
      role: isLead ? 'leader' : 'member',
      email: json['email'] ?? json['Email'],
      phone: json['phone'] ?? json['Phone'] ?? json['phoneNumber'] ?? json['PhoneNumber'] ?? json['soDienThoai'],
      avatarUrl: json['avatarUrl'] ?? json['anhDaiDien'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'studentCode': studentCode,
    'role': role,
    'email': email,
    'phone': phone,
    'avatarUrl': avatarUrl,
  };
}

class GroupRequestModel {
  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String studentPhone;
  final String major;
  final String? note;
  final String requestType; // 'StudentJoinRequest' or 'LeaderInvite'
  final String createdAt;
  final String status; // 'pending', 'approved', 'rejected'

  const GroupRequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentCode,
    required this.studentPhone,
    required this.major,
    this.note,
    this.requestType = 'StudentJoinRequest',
    required this.createdAt,
    this.status = AppStatuses.choPheDuyet,
  });

  bool get isPending => AppStatuses.isPending(status);
  bool get isApproved => AppStatuses.isApproved(status) || AppStatuses.isAccepted(status);
  bool get isRejected => AppStatuses.isRejected(status);
  bool get isCancelled => AppStatuses.isCancelled(status);
  bool get isJoinRequest =>
      requestType.toLowerCase().contains('join') ||
      requestType == 'StudentJoinRequest' ||
      requestType.toLowerCase().contains('xin') ||
      requestType.isEmpty;
  bool get isInvite =>
      requestType.toLowerCase().contains('invite') ||
      requestType == 'LeaderInvite' ||
      requestType.toLowerCase().contains('moi');

  factory GroupRequestModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? json['Status'] ?? json['trangThai'] ?? json['TrangThai'] ?? AppStatuses.choPheDuyet).toString();
    final reqId = (json['requestId'] ?? json['RequestId'] ?? json['maYeuCau'] ?? json['id'] ?? json['Id'])?.toString() ?? '';
    final stdId = (json['studentId'] ?? json['StudentId'] ?? json['maSinhVien'] ?? json['maNguoiDung'] ?? json['id'] ?? json['Id'])?.toString() ?? '';
    final sName = (json['fullName'] ?? json['FullName'] ?? json['hoTen'] ?? json['studentName'] ?? json['StudentName'] ?? '').toString();
    final sCode = (json['studentCode'] ?? json['StudentCode'] ?? json['mssv'] ?? json['maSinhVien'] ?? stdId).toString();
    final sPhone = (json['studentPhone'] ?? json['StudentPhone'] ?? json['soDienThoai'] ?? json['phoneNumber'] ?? json['PhoneNumber'] ?? json['phone'] ?? json['Phone'] ?? '').toString();
    final sMajor = (json['major'] ?? json['Major'] ?? json['tenNganh'] ?? 'Công nghệ thông tin').toString();
    final rType = (json['requestType'] ?? json['RequestType'] ?? json['loaiYeuCau'] ?? 'StudentJoinRequest').toString();

    final rawNote = json['note'] ?? json['Note'] ?? json['ghiChu'];
    String? cleanNote;
    if (rawNote != null && rawNote.toString().isNotEmpty) {
      final s = rawNote.toString();
      if (s != 'StudentJoinRequest' && s != 'LeaderInvite') {
        cleanNote = s;
      }
    }

    final rawCreated = (json['createdAt'] ?? json['CreatedAt'] ?? json['ngayTao'] ?? 'Hôm nay').toString();

    return GroupRequestModel(
      id: reqId,
      studentId: stdId,
      studentName: sName,
      studentCode: sCode,
      studentPhone: sPhone,
      major: sMajor,
      note: cleanNote,
      requestType: rType,
      createdAt: rawCreated,
      status: AppStatuses.isApproved(rawStatus) || AppStatuses.isAccepted(rawStatus)
          ? AppStatuses.daDuyet
          : (AppStatuses.isRejected(rawStatus)
              ? AppStatuses.tuChoi
              : (AppStatuses.isCancelled(rawStatus) ? AppStatuses.daHuy : AppStatuses.choPheDuyet)),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'studentId': studentId,
    'studentName': studentName,
    'studentCode': studentCode,
    'studentPhone': studentPhone,
    'major': major,
    'note': note,
    'requestType': requestType,
    'createdAt': createdAt,
    'status': status,
  };
}

class StudentInvitationModel {
  final int requestId;
  final int groupId;
  final String groupName;
  final String leaderName;
  final String leaderCode;
  final String createdAt;

  const StudentInvitationModel({
    required this.requestId,
    required this.groupId,
    required this.groupName,
    this.leaderName = 'Nhóm trưởng',
    this.leaderCode = '',
    required this.createdAt,
  });

  factory StudentInvitationModel.fromJson(Map<String, dynamic> json) {
    final rawReqId = json['requestId'] ?? json['RequestId'] ?? json['maYeuCau'] ?? json['id'] ?? 0;
    final rawGId = json['groupId'] ?? json['GroupId'] ?? json['maNhom'] ?? 0;
    return StudentInvitationModel(
      requestId: rawReqId is int
          ? rawReqId
          : int.tryParse(rawReqId?.toString() ?? '0') ?? 0,
      groupId: rawGId is int
          ? rawGId
          : int.tryParse(rawGId?.toString() ?? '0') ?? 0,
      groupName: (json['groupName'] ?? json['GroupName'] ?? json['tenNhom'] ?? '').toString(),
      leaderName: (json['leaderName'] ?? json['LeaderName'] ?? json['tenTruongNhom'] ?? 'Nhóm trưởng').toString(),
      leaderCode: (json['leaderCode'] ?? json['LeaderCode'] ?? json['mssvTruongNhom'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? json['CreatedAt'] ?? json['ngayTao'] ?? '').toString(),
    );
  }
}

class CandidateStudentModel {
  final String id;
  final String fullName;
  final String studentCode;
  final String major;
  final String phone;
  final bool hasInvited;

  const CandidateStudentModel({
    required this.id,
    required this.fullName,
    required this.studentCode,
    required this.major,
    required this.phone,
    this.hasInvited = false,
  });

  factory CandidateStudentModel.fromReportJson(Map<String, dynamic> json) {
    final mssv = (json['mssv'] ?? json['MSSV'] ?? '').toString();
    final sId = (json['studentId'] ?? json['StudentId'] ?? json['userId'] ?? json['UserId'] ?? json['id'] ?? json['Id'] ?? mssv).toString();
    return CandidateStudentModel(
      id: sId.isNotEmpty ? sId : mssv,
      fullName: (json['fullName'] ?? json['FullName'] ?? '').toString(),
      studentCode: mssv.isNotEmpty ? mssv : sId,
      major: (json['className'] ?? json['ClassName'] ?? json['major'] ?? json['Major'] ?? 'Công nghệ thông tin').toString(),
      phone: (json['email'] ?? json['Email'] ?? json['phoneNumber'] ?? json['phone'] ?? '').toString(),
      hasInvited: false,
    );
  }

  CandidateStudentModel copyWith({
    String? id,
    String? fullName,
    String? studentCode,
    String? major,
    String? phone,
    bool? hasInvited,
  }) {
    return CandidateStudentModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      studentCode: studentCode ?? this.studentCode,
      major: major ?? this.major,
      phone: phone ?? this.phone,
      hasInvited: hasInvited ?? this.hasInvited,
    );
  }
}

class StudentGroupModel {
  final String id;
  final String code;
  final String name;
  final String leaderName;
  final String leaderCode;
  final String leaderPhone;
  final String leaderEmail;
  final String major;
  final int currentMembers;
  final int maxMembers;
  final String status; // 'recruiting', 'Forming', 'Approved', 'full'
  final String? topicName;
  final String? registeredThesisId;
  final String? description;
  final bool hasRequested;
  final List<GroupMemberModel> members;
  final List<GroupRequestModel> requests;

  const StudentGroupModel({
    required this.id,
    required this.code,
    required this.name,
    required this.leaderName,
    required this.leaderCode,
    required this.leaderPhone,
    required this.leaderEmail,
    required this.major,
    required this.currentMembers,
    this.maxMembers = 2,
    required this.status,
    this.topicName,
    this.registeredThesisId,
    this.description,
    this.hasRequested = false,
    this.members = const [],
    this.requests = const [],
  });

  bool get isLocked =>
      status.toLowerCase() == 'dakhoa' ||
      status.toLowerCase() == 'closed' ||
      status.toLowerCase() == 'locked' ||
      status.toLowerCase() == 'dagiaitan';

  bool get isRecruiting =>
      !isLocked &&
      (status.toLowerCase() == 'recruiting' ||
          status.toLowerCase() == 'forming' ||
          status.toLowerCase() == 'dangtuyen' ||
          status.toLowerCase() == 'dangmo' ||
          status.toLowerCase() == 'open' ||
          status.toLowerCase() == 'chopheduyet' ||
          status.toLowerCase() == 'bannhap' ||
          AppStatuses.isOpen(status) ||
          AppStatuses.isPending(status) ||
          AppStatuses.isDraft(status)) &&
      currentMembers < maxMembers;

  bool get isFull =>
      currentMembers >= maxMembers ||
      isLocked ||
      status.toLowerCase() == 'full' ||
      status.toLowerCase() == 'dadu' ||
      status.toLowerCase() == 'đã đủ';

  bool get hasRegisteredTopic =>
      (topicName != null && topicName!.trim().isNotEmpty) ||
      (registeredThesisId != null && registeredThesisId!.isNotEmpty);

  bool isUserLeader(UserModel user) {
    if (leaderCode.isNotEmpty && leaderCode == user.identifierCode) return true;
    if (leaderName.isNotEmpty &&
        leaderName.toLowerCase() == user.fullName.toLowerCase()) {
      return true;
    }
    return members.any((m) =>
        (m.studentCode == user.identifierCode ||
            m.id == user.userId.toString() ||
            m.fullName.toLowerCase() == user.fullName.toLowerCase()) &&
        m.isLeader);
  }

  bool isUserMember(UserModel user) {
    if (isUserLeader(user)) return true;
    return members.any((m) =>
        m.studentCode == user.identifierCode ||
        m.id == user.userId.toString() ||
        m.fullName.toLowerCase() == user.fullName.toLowerCase());
  }

  StudentGroupModel copyWith({
    String? id,
    String? code,
    String? name,
    String? leaderName,
    String? leaderCode,
    String? leaderPhone,
    String? leaderEmail,
    String? major,
    int? currentMembers,
    int? maxMembers,
    String? status,
    String? topicName,
    String? registeredThesisId,
    String? description,
    bool? hasRequested,
    List<GroupMemberModel>? members,
    List<GroupRequestModel>? requests,
  }) {
    return StudentGroupModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      leaderName: leaderName ?? this.leaderName,
      leaderCode: leaderCode ?? this.leaderCode,
      leaderPhone: leaderPhone ?? this.leaderPhone,
      leaderEmail: leaderEmail ?? this.leaderEmail,
      major: major ?? this.major,
      currentMembers: currentMembers ?? this.currentMembers,
      maxMembers: maxMembers ?? this.maxMembers,
      status: status ?? this.status,
      topicName: topicName ?? this.topicName,
      registeredThesisId: registeredThesisId ?? this.registeredThesisId,
      description: description ?? this.description,
      hasRequested: hasRequested ?? this.hasRequested,
      members: members ?? this.members,
      requests: requests ?? this.requests,
    );
  }

  factory StudentGroupModel.fromJson(Map<String, dynamic> json) {
    var rawMembers = (json['members'] ?? json['Members']) as List? ?? [];
    List<GroupMemberModel> memberList = rawMembers
        .map((m) => GroupMemberModel.fromJson(m as Map<String, dynamic>))
        .toList();

    var rawRequests = (json['requests'] ?? json['Requests']) as List? ?? [];
    List<GroupRequestModel> requestList = rawRequests
        .map((r) => GroupRequestModel.fromJson(r as Map<String, dynamic>))
        .toList();

    // Tìm thông tin nhóm trưởng từ members nếu json không cung cấp trực tiếp
    GroupMemberModel? foundLeader;
    for (final m in memberList) {
      if (m.isLeader) {
        foundLeader = m;
        break;
      }
    }
    foundLeader ??= memberList.firstOrNull;

    final gId = (json['id'] ?? json['Id'] ?? json['groupId'] ?? json['GroupId'] ?? json['maNhom'] ?? '').toString();
    final gCode = json['code'] ?? json['Code'] ?? json['maSoNhom'] ?? 'N${gId.padLeft(2, '0')}';
    final gName = (json['name'] ?? json['Name'] ?? json['groupName'] ?? json['GroupName'] ?? json['tenNhom'] ?? '').toString();
    final rawStatus = (json['status'] ?? json['Status'] ?? json['trangThai'] ?? json['TrangThai'] ?? 'recruiting').toString();
    final rawLeader = (json['leaderName'] ?? json['LeaderName'] ?? json['tenTruongNhom'] ?? json['leader'] ?? json['Leader'] ?? foundLeader?.fullName ?? '').toString();
    final rawContact = (json['leaderEmail'] ?? json['LeaderEmail'] ?? json['emailTruongNhom'] ?? json['contact'] ?? json['Contact'] ?? foundLeader?.email ?? '').toString();
    final rawCount = json['currentMembers'] ?? json['CurrentMembers'] ?? json['soThanhVienHienTai'] ?? json['memberCount'] ?? json['MemberCount'] ?? memberList.length;
    final int count = rawCount is int ? rawCount : int.tryParse(rawCount.toString()) ?? memberList.length;
    final rawMax = json['maxMembers'] ?? json['MaxMembers'] ?? json['soThanhVienToiDa'] ?? 2;
    final int max = rawMax is int ? rawMax : int.tryParse(rawMax.toString()) ?? 2;

    final regThesis = json['registeredThesis'] ?? json['RegisteredThesis'] ?? json['deTaiDangKy'];
    final tName = json['topicName'] ??
        json['tenDeTai'] ??
        json['thesisName'] ??
        json['ThesisName'] ??
        (regThesis != null ? (regThesis['thesisTitle'] ?? regThesis['ThesisTitle'] ?? regThesis['tenDeTai']) : null);
    final regThesisId = regThesis != null
        ? (regThesis['thesisId'] ?? regThesis['ThesisId'] ?? regThesis['maDeTai'])?.toString()
        : (json['thesisId'] ?? json['ThesisId'] ?? json['maDeTai'])?.toString();

    return StudentGroupModel(
      id: gId,
      code: gCode,
      name: gName,
      leaderName: rawLeader,
      leaderCode: json['leaderCode'] ?? foundLeader?.studentCode ?? '',
      leaderPhone: json['leaderPhone'] ?? foundLeader?.phone ?? '',
      leaderEmail: rawContact,
      major: (json['major'] ?? json['Major'] ?? 'Công nghệ thông tin').toString(),
      currentMembers: count,
      maxMembers: max,
      status: rawStatus,
      topicName: tName,
      registeredThesisId: regThesisId,
      description: json['description'],
      hasRequested: json['hasRequested'] ?? false,
      members: memberList,
      requests: requestList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'leaderName': leaderName,
    'leaderCode': leaderCode,
    'leaderPhone': leaderPhone,
    'leaderEmail': leaderEmail,
    'major': major,
    'currentMembers': currentMembers,
    'maxMembers': maxMembers,
    'status': status,
    'topicName': topicName,
    'description': description,
    'hasRequested': hasRequested,
    'members': members.map((m) => m.toJson()).toList(),
    'requests': requests.map((r) => r.toJson()).toList(),
  };
}
