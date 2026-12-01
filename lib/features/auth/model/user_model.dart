import '../../../../core/constants/app_roles.dart';

class UserModel {
  final int userId;
  final String identifierCode;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? avatarUrl;
  final List<String> roles;

  UserModel({
    required this.userId,
    required this.identifierCode,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.avatarUrl,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'] ?? json['vaiTro'] ?? json['danhSachVaiTro'];
    final List<String> parsedRoles = [];
    if (rawRoles is List) {
      for (final r in rawRoles) {
        if (r != null) parsedRoles.add(r.toString());
      }
    } else if (rawRoles is String && rawRoles.isNotEmpty) {
      parsedRoles.add(rawRoles);
    }

    final rawUserId = json['userId'] ?? json['maNguoiDung'] ?? json['id'] ?? 0;
    final int parsedUserId = rawUserId is int
        ? rawUserId
        : int.tryParse(rawUserId.toString()) ?? 0;

    final rawCode = json['identifierCode'] ??
        json['maDinhDanh'] ??
        json['maSinhVien'] ??
        json['maGiangVien'] ??
        json['maSo'] ??
        json['username'] ??
        '';

    final rawName = json['fullName'] ?? json['hoTen'] ?? json['ten'] ?? '';

    return UserModel(
      userId: parsedUserId,
      identifierCode: rawCode.toString(),
      fullName: rawName.toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? json['soDienThoai'] ?? json['phone'])?.toString(),
      avatarUrl: (json['avatarUrl'] ?? json['anhDaiDien'])?.toString(),
      roles: parsedRoles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'identifierCode': identifierCode,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'roles': roles,
      // Song ngữ hỗ trợ backend mới
      'maNguoiDung': userId,
      'maDinhDanh': identifierCode,
      'hoTen': fullName,
      'soDienThoai': phoneNumber,
      'anhDaiDien': avatarUrl,
      'vaiTro': roles,
    };
  }

  /// Kiểm tra vai trò Sinh viên (hỗ trợ cả 'SinhVien' và 'Student')
  bool get isStudent => roles.any((r) => AppRoles.isStudent(r));

  /// Kiểm tra vai trò Giảng viên (hỗ trợ cả 'GiangVien' và 'Lecturer')
  bool get isLecturer => roles.any((r) => AppRoles.isLecturer(r));

  /// Kiểm tra vai trò Trưởng Bộ Môn ('TruongBoMon' / 'HeadOfDepartment')
  bool get isHeadOfDepartment => roles.any((r) => AppRoles.isHeadOfDepartment(r));

  /// Kiểm tra vai trò Ban Chủ Nhiệm Khoa ('BanChuNhiemKhoa' / 'Dean')
  bool get isDean => roles.any((r) => AppRoles.isDean(r));

  /// Kiểm tra vai trò Quản trị viên ('QuanTri' / 'Admin')
  bool get isAdmin => roles.any((r) => AppRoles.isAdmin(r));

  /// Kiểm tra vai trò Giáo vụ khoa ('GiaoVuKhoa' / 'AcademicAffairs')
  bool get isAcademicAffairs => roles.any((r) => AppRoles.isAcademicAffairs(r));

  /// Kiểm tra có phải cấp Quản lý (Dean, Admin, Trưởng Bộ Môn, Giáo Vụ)
  bool get isDeanOrAdmin => roles.any((r) => AppRoles.isDeanOrAdmin(r));
}

class LoginResponseModel {
  final String token;
  final String tokenType;
  final String expiresAt;
  final UserModel user;

  LoginResponseModel({
    required this.token,
    required this.tokenType,
    required this.expiresAt,
    required this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'] ?? json['nguoiDung'] ?? {};
    return LoginResponseModel(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      tokenType: (json['tokenType'] ?? 'Bearer').toString(),
      expiresAt: (json['expiresAt'] ?? '').toString(),
      user: UserModel.fromJson(rawUser is Map<String, dynamic> ? rawUser : {}),
    );
  }
}
