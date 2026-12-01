import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/utils/storage_service.dart';
import '../model/scoring_model.dart';

class ScoringService {
  static final ScoringService _instance = ScoringService._internal();
  factory ScoringService() => _instance;
  ScoringService._internal();

  Future<Map<String, String>> _buildHeaders() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// 1. Lấy danh sách đợt đăng ký / bảo vệ
  Future<List<ScoringPeriodOption>> getPeriods() async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.registrationPeriods}',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final List<dynamic> list = raw is List
            ? raw
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List
                : const []);
        return list
            .whereType<Map>()
            .map((e) => ScoringPeriodOption.fromJson(Map<String, dynamic>.from(e)))
            .where((p) => p.periodId > 0)
            .toList();
      }
    } catch (e) {
      debugPrint('[ScoringService] getPeriods error: $e');
    }
    return [];
  }

  /// 2. Lấy danh sách Hội đồng bảo vệ được phân công của giảng viên
  Future<List<DefenseCommitteeModel>> getMyCommittees({int? periodId}) async {
    try {
      final headers = await _buildHeaders();
      final query = periodId != null && periodId > 0 ? '?periodId=$periodId' : '';
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.myDefenseCommittees}$query',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final List<dynamic> list = raw is List
            ? raw
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List
                : const []);
        final validStatuses = {
          'DaCongBo',
          'DangDienRa',
          'DaKetThuc',
          'Published',
          'Open',
          'InProgress',
          'Closed',
          'Finished',
        };
        return list
            .whereType<Map>()
            .map((e) =>
                DefenseCommitteeModel.fromJson(Map<String, dynamic>.from(e)))
            .where((c) => validStatuses.contains(c.status))
            .toList();
      } else {
        debugPrint(
          '[ScoringService] getMyCommittees failed: ${res.statusCode} ${res.body}',
        );
      }
    } catch (e) {
      debugPrint('[ScoringService] getMyCommittees error: $e');
    }
    return [];
  }

  /// 3. Lấy chi tiết 1 Hội đồng và danh sách các đề tài trong hội đồng
  Future<DefenseCommitteeModel?> getCommitteeDetail(int committeeId) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.defenseCommitteeDetail(committeeId)}',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final Map<String, dynamic>? map = raw is Map<String, dynamic>
            ? (raw['data'] is Map<String, dynamic>
                ? raw['data'] as Map<String, dynamic>
                : raw)
            : null;
        if (map != null) {
          return DefenseCommitteeModel.fromJson(map);
        }
      } else {
        debugPrint(
          '[ScoringService] getCommitteeDetail failed: ${res.statusCode} ${res.body}',
        );
      }
    } catch (e) {
      debugPrint('[ScoringService] getCommitteeDetail error: $e');
    }
    return null;
  }

  /// 4. Mở / Đóng phiên làm việc của Hội đồng (Dành cho Thư ký / Chủ tịch)
  /// status: 'DangDienRa' | 'DaKetThuc'
  Future<({bool success, String message})> updateCommitteeStatus({
    required int committeeId,
    required String status,
  }) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.updateCommitteeStatus(committeeId)}',
      );
      final res = await http
          .put(
            url,
            headers: headers,
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 10));

      final decoded = res.bodyBytes.isNotEmpty
          ? jsonDecode(utf8.decode(res.bodyBytes))
          : null;
      final msg = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : (res.statusCode == 200
              ? 'Cập nhật trạng thái hội đồng thành công.'
              : 'Không thể cập nhật trạng thái hội đồng.');

      return (success: res.statusCode == 200, message: msg);
    } catch (e) {
      debugPrint('[ScoringService] updateCommitteeStatus error: $e');
      return (
        success: false,
        message: 'Lỗi kết nối khi cập nhật trạng thái hội đồng.'
      );
    }
  }

  /// 5. Mở / Đóng phiên chấm điểm của từng Đề tài trong hội đồng (Dành cho Thư ký / Chủ tịch)
  /// gradingStatus: 'DangCham' | 'DaHoanThanh'
  Future<({bool success, String message})> updateScheduleGradingStatus({
    required int scheduleId,
    required String gradingStatus,
  }) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.updateScheduleGradingStatus(scheduleId)}',
      );
      final res = await http
          .put(
            url,
            headers: headers,
            body: jsonEncode({'gradingStatus': gradingStatus}),
          )
          .timeout(const Duration(seconds: 10));

      final decoded = res.bodyBytes.isNotEmpty
          ? jsonDecode(utf8.decode(res.bodyBytes))
          : null;
      final msg = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : (res.statusCode == 200
              ? 'Cập nhật trạng thái đề tài thành công.'
              : 'Không thể cập nhật trạng thái chấm điểm.');

      return (success: res.statusCode == 200, message: msg);
    } catch (e) {
      debugPrint('[ScoringService] updateScheduleGradingStatus error: $e');
      return (
        success: false,
        message: 'Lỗi kết nối khi cập nhật trạng thái đề tài.'
      );
    }
  }

  /// 6. Lấy danh sách tiêu chí CLO (Rubric) của đề tài
  Future<List<RubricRowModel>> getThesisRubric(int thesisId) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.thesisRubric(thesisId)}',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final List<dynamic> groups = raw is List
            ? raw
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List
                : const []);
        return RubricRowModel.flattenFromGroups(groups);
      } else {
        debugPrint(
          '[ScoringService] getThesisRubric failed: ${res.statusCode} ${res.body}',
        );
      }
    } catch (e) {
      debugPrint('[ScoringService] getThesisRubric error: $e');
    }
    return [];
  }

  /// 7. Lấy điểm đã chấm của giảng viên hiện tại cho đề tài
  Future<MyThesisScoresModel> getMyThesisScores(int thesisId) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.thesisMyScores(thesisId)}',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final Map<String, dynamic>? map = raw is Map<String, dynamic>
            ? (raw['data'] is Map<String, dynamic>
                ? raw['data'] as Map<String, dynamic>
                : raw)
            : null;
        if (map != null) {
          return MyThesisScoresModel.fromJson(map);
        }
      }
    } catch (e) {
      debugPrint('[ScoringService] getMyThesisScores error: $e');
    }
    return MyThesisScoresModel(isSubmitted: false, scores: {});
  }

  /// 8. Chốt điểm phiếu chấm của giảng viên
  Future<({bool success, String message})> submitThesisScores({
    required int thesisId,
    required List<Map<String, dynamic>> scores,
  }) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.thesisSubmitScores(thesisId)}',
      );
      final res = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode({'scores': scores}),
          )
          .timeout(const Duration(seconds: 12));

      final decoded = res.bodyBytes.isNotEmpty
          ? jsonDecode(utf8.decode(res.bodyBytes))
          : null;
      final msg = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : (res.statusCode == 200
              ? 'Đã chốt điểm thành công!'
              : 'Không thể lưu điểm (${res.statusCode}).');

      return (success: res.statusCode == 200, message: msg);
    } catch (e) {
      debugPrint('[ScoringService] submitThesisScores error: $e');
      return (success: false, message: 'Lỗi kết nối khi chốt điểm.');
    }
  }

  /// 9. Lấy bảng tổng hợp điểm của toàn bộ thành viên hội đồng cho đề tài
  Future<ThesisSummaryScoresModel?> getThesisSummaryScores(int thesisId) async {
    try {
      final headers = await _buildHeaders();
      final url = Uri.parse(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.thesisSummaryScores(thesisId)}',
      );
      final res = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final dynamic raw = jsonDecode(utf8.decode(res.bodyBytes));
        final Map<String, dynamic>? map = raw is Map<String, dynamic>
            ? (raw['data'] is Map<String, dynamic>
                ? raw['data'] as Map<String, dynamic>
                : raw)
            : null;
        if (map != null) {
          return ThesisSummaryScoresModel.fromJson(map);
        }
      } else {
        debugPrint(
          '[ScoringService] getThesisSummaryScores failed: ${res.statusCode} ${res.body}',
        );
      }
    } catch (e) {
      debugPrint('[ScoringService] getThesisSummaryScores error: $e');
    }
    return null;
  }
}
