import 'package:flutter_test/flutter_test.dart';
import 'package:app_mobile/core/constants/app_roles.dart';
import 'package:app_mobile/core/constants/app_statuses.dart';
import 'package:app_mobile/features/lecturer/scoring/model/scoring_model.dart';

void main() {
  group('AppRoles Tests', () {
    test('Check student role variants', () {
      expect(AppRoles.isStudent('SinhVien'), isTrue);
      expect(AppRoles.isStudent('Student'), isTrue);
      expect(AppRoles.isStudent('sinhvien'), isTrue);
      expect(AppRoles.isStudent('GiangVien'), isFalse);
    });

    test('Check lecturer role variants', () {
      expect(AppRoles.isLecturer('GiangVien'), isTrue);
      expect(AppRoles.isLecturer('Lecturer'), isTrue);
      expect(AppRoles.isLecturer('giangvien'), isTrue);
    });

    test('Check manager & administrative roles', () {
      expect(AppRoles.isHeadOfDepartment('TruongBoMon'), isTrue);
      expect(AppRoles.isHeadOfDepartment('HeadOfDepartment'), isTrue);
      expect(AppRoles.isDean('BanChuNhiemKhoa'), isTrue);
      expect(AppRoles.isDean('Dean'), isTrue);
      expect(AppRoles.isAdmin('QuanTri'), isTrue);
      expect(AppRoles.isAdmin('Admin'), isTrue);
      expect(AppRoles.isAcademicAffairs('GiaoVuKhoa'), isTrue);
      expect(AppRoles.isAcademicAffairs('AcademicAffairs'), isTrue);
      expect(AppRoles.isDeanOrAdmin('BanChuNhiemKhoa'), isTrue);
      expect(AppRoles.isDeanOrAdmin('QuanTri'), isTrue);
    });
  });

  group('AppStatuses Tests', () {
    test('Check approved and passed statuses', () {
      expect(AppStatuses.isApproved('DaDuyet'), isTrue);
      expect(AppStatuses.isApproved('Approved'), isTrue);
      expect(AppStatuses.isApproved('Dat'), isTrue);
      expect(AppStatuses.isApproved('Passed'), isTrue);
    });

    test('Check pending statuses', () {
      expect(AppStatuses.isPending('ChoPheDuyet'), isTrue);
      expect(AppStatuses.isPending('Pending'), isTrue);
      expect(AppStatuses.isPending('ChoDuyet'), isTrue);
      expect(AppStatuses.isPending('ChoXacNhan'), isTrue);
      expect(AppStatuses.isPending('ChoGVHDXacNhan'), isTrue);
    });

    test('Check revision and rejection statuses', () {
      expect(AppStatuses.isNeedsRevision('YeuCauChinhSua'), isTrue);
      expect(AppStatuses.isNeedsRevision('CanChinhSua'), isTrue);
      expect(AppStatuses.isNeedsRevision('NeedsRevision'), isTrue);

      expect(AppStatuses.isRejected('TuChoi'), isTrue);
      expect(AppStatuses.isRejected('Rejected'), isTrue);
      expect(AppStatuses.isRejected('KhongDat'), isTrue);
      expect(AppStatuses.isRejected('Failed'), isTrue);
    });

    test('Check report submission and review statuses', () {
      expect(AppStatuses.isSubmitted('DaNop'), isTrue);
      expect(AppStatuses.isSubmitted('Submitted'), isTrue);
      expect(AppStatuses.isSubmitted('TreHan'), isTrue);
      expect(AppStatuses.isSubmitted('NopTre'), isTrue);

      expect(AppStatuses.isLate('TreHan'), isTrue);
      expect(AppStatuses.isLate('NopTre'), isTrue);
      expect(AppStatuses.isLate('Late'), isTrue);

      expect(AppStatuses.isReviewed('DaDanhGia'), isTrue);
      expect(AppStatuses.isReviewed('DaCham'), isTrue);
      expect(AppStatuses.isReviewed('DaNhanXet'), isTrue);
      expect(AppStatuses.isReviewed('Reviewed'), isTrue);
    });
  });

  group('ScoringModel Tests', () {
    test('Parse DefenseCommitteeModel, RubricRowModel, and MyThesisScoresModel', () {
      final committee = DefenseCommitteeModel.fromJson({
        'committeeId': 12,
        'committeeName': 'Hội đồng CNPM 01',
        'status': 'DangDienRa',
        'myRole': 'ThuKy',
        'location': 'B.302',
        'assignedTheses': [
          {
            'scheduleId': 5,
            'committeeId': 12,
            'thesisId': 7,
            'thesisTitle': 'Hệ thống quản lý khóa luận',
            'gradingStatus': 'DangCham',
            'students': [
              {
                'studentId': 101,
                'studentCode': '2001220001',
                'fullName': 'Nguyễn Văn A',
                'isLeader': true,
              }
            ],
          }
        ],
      });

      expect(committee.isOpen, isTrue);
      expect(committee.isSecretary, isTrue);
      expect(committee.assignedTheses.first.thesisCode, 'DT007');
      expect(committee.assignedTheses.first.isGradingOpen, isTrue);

      final rubric = RubricRowModel.flattenFromGroups([
        {
          'stt': 1,
          'groupName': 'CLO1 - Phân tích',
          'clo': 'CLO1',
          'items': [
            {'itemId': 'CLO1', 'content': 'Phân tích yêu cầu', 'maxScore': 2.5}
          ],
        }
      ]);
      expect(rubric.length, 1);
      expect(rubric.first.maxScore, 2.5);

      final myScores = MyThesisScoresModel.fromJson({
        'isSubmitted': true,
        'scores': {
          '101': {'CLO1': 2.25}
        },
      });
      expect(myScores.isSubmitted, isTrue);
      expect(myScores.scores[101]?['CLO1'], 2.25);
    });
  });
}
