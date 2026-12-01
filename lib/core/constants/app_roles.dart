/// Bảng ánh xạ chuẩn Vai trò (Roles) trong Token và Phân quyền:
/// - 'Student' / 'SinhVien'             --> 'SinhVien'
/// - 'Lecturer' / 'GiangVien'           --> 'GiangVien'
/// - 'HeadOfDepartment' / 'TruongBoMon' --> 'TruongBoMon'
/// - 'Dean' / 'BanChuNhiemKhoa'         --> 'BanChuNhiemKhoa'
/// - 'Admin' / 'QuanTri'                --> 'QuanTri'
/// - 'AcademicAffairs' / 'GiaoVuKhoa'   --> 'GiaoVuKhoa'
class AppRoles {
  // Chuẩn Tiếng Việt PascalCase (Mới)
  static const String sinhVien = 'SinhVien';
  static const String giangVien = 'GiangVien';
  static const String truongBoMon = 'TruongBoMon';
  static const String banChuNhiemKhoa = 'BanChuNhiemKhoa';
  static const String quanTri = 'QuanTri';
  static const String giaoVuKhoa = 'GiaoVuKhoa';

  // Tương thích ngược Tiếng Anh
  static const String student = 'Student';
  static const String lecturer = 'Lecturer';
  static const String headOfDepartment = 'HeadOfDepartment';
  static const String dean = 'Dean';
  static const String admin = 'Admin';
  static const String academicAffairs = 'AcademicAffairs';

  /// Kiểm tra có phải vai trò Sinh viên hay không
  static bool isStudent(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'sinhvien' || r == 'student' || r.contains('sinhvien') || r.contains('student');
  }

  /// Kiểm tra có phải vai trò Giảng viên hay không
  static bool isLecturer(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'giangvien' || r == 'lecturer' || r.contains('giangvien') || r.contains('lecturer');
  }

  /// Kiểm tra có phải Trưởng Bộ Môn hay không
  static bool isHeadOfDepartment(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'truongbomon' ||
        r == 'headofdepartment' ||
        r.contains('truongbomon') ||
        r.contains('head');
  }

  /// Kiểm tra có phải Ban Chủ Nhiệm Khoa hay không
  static bool isDean(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'banchunhiemkhoa' ||
        r == 'dean' ||
        r.contains('banchunhiemkhoa') ||
        r.contains('dean');
  }

  /// Kiểm tra có phải Quản trị viên (Admin) hay không
  static bool isAdmin(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'quantri' || r == 'admin' || r.contains('quantri') || r.contains('admin');
  }

  /// Kiểm tra có phải Giáo vụ khoa hay không
  static bool isAcademicAffairs(dynamic role) {
    if (role == null) return false;
    final r = role.toString().trim().toLowerCase();
    return r == 'giaovukhoa' ||
        r == 'academicaffairs' ||
        r.contains('giaovukhoa') ||
        r.contains('academic');
  }

  /// Kiểm tra có phải Cán bộ quản lý (Dean, Admin, Trưởng bộ môn, Giáo vụ khoa)
  static bool isDeanOrAdmin(dynamic role) {
    return isDean(role) || isAdmin(role) || isHeadOfDepartment(role) || isAcademicAffairs(role);
  }
}

