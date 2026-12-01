/// Bảng ánh xạ chuẩn Trạng thái (Statuses) trong Dữ liệu & Giao diện:
///
/// [Đề tài / Thesis]:
/// - 'Draft'               --> 'BanNhap'
/// - 'Pending'             --> 'ChoPheDuyet'
/// - 'Approved'            --> 'DaDuyet'
/// - 'Rejected'            --> 'TuChoi'
/// - 'NeedsRevision'       --> 'YeuCauChinhSua'
/// - 'InReview'            --> 'DangPhanBien'
/// - 'ReadyForDefense'     --> 'DuDieuKienBaoVe'
/// - 'Defended'            --> 'DaBaoVe'
/// - 'Passed'              --> 'Dat'
/// - 'Failed'              --> 'KhongDat'
///
/// [Đăng ký đề tài & Nhóm sinh viên]:
/// - 'Draft'               --> 'BanNhap'
/// - 'Pending'             --> 'ChoPheDuyet'
/// - 'Approved'            --> 'DaDuyet'
/// - 'Rejected'            --> 'TuChoi'
/// - 'Cancelled'           --> 'DaHuy'
/// - 'Accepted'            --> 'DaChapNhan'
/// - 'Invited'             --> 'DaMoi'
///
/// [Đợt khóa luận / Registration Period]:
/// - 'Draft'               --> 'BanNhap'
/// - 'Upcoming'            --> 'SapDienRa'
/// - 'Open' / 'Active'     --> 'DangMo'
/// - 'Closed'              --> 'DaDong'
/// - 'Archived'            --> 'LuuTru'
///
/// [Báo cáo tiến độ tuần]:
/// - 'Draft'               --> 'BanNhap'
/// - 'Submitted'           --> 'DaNop'
/// - 'Reviewed' / 'Graded' --> 'DaDanhGia' (hoặc 'DaCham')
/// - 'Late'                --> 'NopTre'
///
/// [Hội đồng & Lịch bảo vệ]:
/// - 'Planned'             --> 'DaLap' (hoặc 'DangChuanBi')
/// - 'Active' / 'Ongoing'  --> 'DangDienRa'
/// - 'Completed'           --> 'HoanThanh'
/// - 'Cancelled'           --> 'DaHuy'
class AppStatuses {
  // --- [Đề tài / Thesis] ---
  static const String banNhap = 'BanNhap';
  static const String choPheDuyet = 'ChoPheDuyet';
  static const String daDuyet = 'DaDuyet';
  static const String tuChoi = 'TuChoi';
  static const String yeuCauChinhSua = 'YeuCauChinhSua';
  static const String dangPhanBien = 'DangPhanBien';
  static const String duDieuKienBaoVe = 'DuDieuKienBaoVe';
  static const String daBaoVe = 'DaBaoVe';
  static const String dat = 'Dat';
  static const String khongDat = 'KhongDat';

  // --- [Đăng ký đề tài & Nhóm sinh viên] ---
  static const String daHuy = 'DaHuy';
  static const String daChapNhan = 'DaChapNhan';
  static const String daMoi = 'DaMoi';

  // --- [Đợt khóa luận / Registration Period] ---
  static const String sapDienRa = 'SapDienRa';
  static const String dangMo = 'DangMo';
  static const String daDong = 'DaDong';
  static const String luuTru = 'LuuTru';

  // --- [Báo cáo tiến độ tuần] ---
  static const String daNop = 'DaNop';
  static const String daDanhGia = 'DaDanhGia';
  static const String daCham = 'DaCham';
  static const String nopTre = 'NopTre';

  // --- [Hội đồng & Lịch bảo vệ] ---
  static const String daLap = 'DaLap';
  static const String dangChuanBi = 'DangChuanBi';
  static const String dangDienRa = 'DangDienRa';
  static const String hoanThanh = 'HoanThanh';

  // =========================================================================
  // Helper methods: Hỗ trợ so sánh song song cả Tiếng Việt và Tiếng Anh
  // =========================================================================

  /// Kiểm tra trạng thái "Đã duyệt" / Approved / Dat / Passed
  static bool isApproved(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'daduyet' ||
        s == 'approved' ||
        s == 'dat' ||
        s == 'passed' ||
        s == 'da_duyet' ||
        s == 'đã duyệt' ||
        s == 'active';
  }

  /// Kiểm tra trạng thái "Chờ duyệt" / Pending / PendingReview / ChoXacNhan
  static bool isPending(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'chopheduyet' ||
        s == 'pending' ||
        s == 'pendingreview' ||
        s == 'choduyet' ||
        s == 'choxacnhan' ||
        s == 'chogvhdxacnhan' ||
        s == 'choduyetlich' ||
        s == 'chờ duyệt' ||
        s == 'wait' ||
        s == 'waiting';
  }

  /// Kiểm tra trạng thái "Từ chối" / Rejected / KhongDat / Failed
  static bool isRejected(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'tuchoi' ||
        s == 'rejected' ||
        s == 'khongdat' ||
        s == 'failed' ||
        s == 'reject' ||
        s == 'tu_choi' ||
        s == 'từ chối';
  }

  /// Kiểm tra trạng thái "Yêu cầu chỉnh sửa" / NeedsRevision
  static bool isNeedsRevision(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'yeucauchinhsua' ||
        s == 'needsrevision' ||
        s == 'canchinhsua' ||
        s.contains('revision') ||
        s.contains('chinhsua');
  }

  /// Kiểm tra trạng thái "Bản nháp" / Draft
  static bool isDraft(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'bannhap' || s == 'draft' || s == 'bản nháp';
  }

  /// Kiểm tra trạng thái mở / đang diễn ra / khả dụng (Open, DangMo, Active)
  static bool isOpen(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'dangmo' ||
        s == 'open' ||
        s == 'active' ||
        s == 'available' ||
        isApproved(status);
  }

  /// Kiểm tra trạng thái đóng (Closed, DaDong)
  static bool isClosed(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'dadong' || s == 'closed' || s == 'đóng';
  }

  /// Kiểm tra trạng thái sắp diễn ra (Upcoming, SapDienRa)
  static bool isUpcoming(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'sapdienra' || s == 'upcoming' || s == 'sắp diễn ra';
  }

  /// Kiểm tra trạng thái nộp bài tiến độ (Submitted, DaNop, Reviewed, Late...)
  static bool isSubmitted(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'danop' ||
        s == 'submitted' ||
        s == 'turnedin' ||
        s == 'noptre' ||
        s == 'trehan' ||
        s == 'quahan' ||
        s == 'late' ||
        s == 'lateturnedin' ||
        isReviewed(status) ||
        isApproved(status);
  }

  /// Kiểm tra trạng thái đã đánh giá / đã chấm (Reviewed, Graded, DaDanhGia, DaCham, DaNhanXet)
  static bool isReviewed(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'dadanhgia' ||
        s == 'dacham' ||
        s == 'danhanxet' ||
        s == 'reviewed' ||
        s == 'graded';
  }

  /// Kiểm tra trạng thái nộp muộn (Late, NopTre, TreHan, Overdue...)
  static bool isLate(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'noptre' ||
        s == 'trehan' ||
        s == 'late' ||
        s == 'lateturnedin' ||
        s == 'muon' ||
        s == 'quahan' ||
        s == 'overdue';
  }

  /// Kiểm tra trạng thái hoàn thành (Completed, HoanThanh)
  static bool isCompleted(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'hoanthanh' || s == 'completed' || s == 'done';
  }

  /// Kiểm tra trạng thái đã hủy (Cancelled, DaHuy)
  static bool isCancelled(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'dahuy' || s == 'cancelled' || s == 'canceled';
  }

  /// Kiểm tra trạng thái đã chấp nhận (Accepted, DaChapNhan, DaDongY, Approved, DaDuyet)
  static bool isAccepted(String? status) {
    if (status == null) return false;
    final s = status.trim().toLowerCase();
    return s == 'dachapnhan' ||
        s == 'dadongy' ||
        s == 'accepted' ||
        isApproved(status);
  }
}

