class AppNotification {
  final int notificationId;
  final int? userId;
  final String title;
  final String message;
  final String type; // info, success, warning, danger
  final String category; // thesis_approval, thesis_registration, weekly_report, general
  final String? actionUrl;
  final bool isRead;
  final DateTime createdAt;
  final String timeAgo;

  AppNotification({
    required this.notificationId,
    this.userId,
    required this.title,
    required this.message,
    this.type = 'info',
    this.category = 'general',
    this.actionUrl,
    this.isRead = false,
    DateTime? createdAt,
    this.timeAgo = '',
  }) : createdAt = createdAt ?? DateTime.now();

  factory AppNotification.fromJson(Map<dynamic, dynamic> json) {
    int parseId(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    final rawId = json['notificationId'] ?? json['maThongBao'] ?? json['id'];
    final rawUserId = json['userId'] ?? json['maNguoiDung'];
    final rawTitle = json['title'] ?? json['tieuDe'] ?? 'Thông báo';
    final rawMessage = json['message'] ?? json['noiDung'] ?? '';
    final rawType = (json['type'] ?? json['loai'] ?? 'info').toString().toLowerCase();
    final rawCat = (json['category'] ?? json['danhMuc'] ?? 'general').toString().toLowerCase();
    final rawIsRead = json['isRead'] == true || json['daDoc'] == true;
    final rawCreated = json['createdAt'] ?? json['ngayTao'];

    return AppNotification(
      notificationId: parseId(rawId),
      userId: parseId(rawUserId),
      title: rawTitle.toString(),
      message: rawMessage.toString(),
      type: rawType,
      category: rawCat,
      actionUrl: (json['actionUrl'] ?? json['duongDan'])?.toString(),
      isRead: rawIsRead,
      createdAt: rawCreated != null
          ? DateTime.tryParse(rawCreated.toString()) ?? DateTime.now()
          : DateTime.now(),
      timeAgo: (json['timeAgo'] ?? json['thoiGian'])?.toString() ?? '',
    );
  }

  AppNotification copyWith({
    int? notificationId,
    int? userId,
    String? title,
    String? message,
    String? type,
    String? category,
    String? actionUrl,
    bool? isRead,
    DateTime? createdAt,
    String? timeAgo,
  }) {
    return AppNotification(
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      category: category ?? this.category,
      actionUrl: actionUrl ?? this.actionUrl,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      timeAgo: timeAgo ?? this.timeAgo,
    );
  }
}

typedef NotificationModel = AppNotification;
