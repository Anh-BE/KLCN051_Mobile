import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/model/user_model.dart';
import '../logic/scoring_service.dart';
import '../model/scoring_model.dart';

class LecturerScoringDetailScreen extends StatefulWidget {
  final UserModel user;
  final DefenseCommitteeModel committee;
  final AssignedThesisModel thesis;
  final ScoringStudentModel? initialStudent;
  final String? evaluationType;

  const LecturerScoringDetailScreen({
    super.key,
    required this.user,
    required this.committee,
    required this.thesis,
    this.initialStudent,
    this.evaluationType,
  });

  @override
  State<LecturerScoringDetailScreen> createState() =>
      _LecturerScoringDetailScreenState();
}

class _LecturerScoringDetailScreenState
    extends State<LecturerScoringDetailScreen> {
  final ScoringService _service = ScoringService();

  // Tab: 'my-rubric' | 'summary'
  String _activeTab = 'my-rubric';

  bool _isLoadingRubric = true;
  bool _isSubmitting = false;
  bool _isSubmitted = false;

  List<RubricRowModel> _rubricRows = [];
  // studentId -> (itemId -> TextEditingController)
  final Map<int, Map<String, TextEditingController>> _controllers = {};
  int _selectedStudentIndex = 0;

  bool _isLoadingSummary = false;
  ThesisSummaryScoresModel? _summaryData;

  bool get _isGradingLocked {
    if (!widget.committee.isOpen) return true;
    if (!widget.thesis.isGradingOpen) return true;
    return false;
  }

  List<ScoringStudentModel> get _students => widget.thesis.students;

  ScoringStudentModel? get _currentStudent {
    if (_students.isEmpty) return null;
    final idx = _selectedStudentIndex.clamp(0, _students.length - 1);
    return _students[idx];
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    for (final map in _controllers.values) {
      for (final ctrl in map.values) {
        ctrl.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoadingRubric = true);
    final results = await Future.wait([
      _service.getThesisRubric(widget.thesis.thesisId),
      _service.getMyThesisScores(widget.thesis.thesisId),
      _service.getThesisSummaryScores(widget.thesis.thesisId),
    ]);

    if (!mounted) return;

    final rubricRows = results[0] as List<RubricRowModel>;
    final myScores = results[1] as MyThesisScoresModel;
    final summary = results[2] as ThesisSummaryScoresModel?;

    // Dispose old controllers if reloading
    for (final map in _controllers.values) {
      for (final ctrl in map.values) {
        ctrl.dispose();
      }
    }
    _controllers.clear();

    for (final st in _students) {
      final Map<String, TextEditingController> itemCtrls = {};
      final savedMap = myScores.scores[st.studentId] ?? {};
      for (final row in rubricRows) {
        final double? savedVal = savedMap[row.itemId];
        final text = savedVal != null ? _formatNumber(savedVal) : '';
        itemCtrls[row.itemId] = TextEditingController(text: text);
      }
      _controllers[st.studentId] = itemCtrls;
    }

    setState(() {
      _rubricRows = rubricRows;
      _isSubmitted = myScores.isSubmitted;
      _summaryData = summary;
      _isLoadingRubric = false;
    });
  }

  Future<void> _loadSummaryOnly() async {
    setState(() => _isLoadingSummary = true);
    final summary =
        await _service.getThesisSummaryScores(widget.thesis.thesisId);
    if (!mounted) return;
    setState(() {
      _summaryData = summary;
      _isLoadingSummary = false;
    });
  }

  String _formatNumber(double val) {
    final fixed = val.toStringAsFixed(2);
    if (fixed.endsWith('.00')) {
      return val.toStringAsFixed(1);
    }
    if (fixed.endsWith('0')) {
      return fixed.substring(0, fixed.length - 1);
    }
    return fixed;
  }

  void _validateAndClampCell(int studentId, RubricRowModel row, String rawVal) {
    final ctrl = _controllers[studentId]?[row.itemId];
    if (ctrl == null) return;
    final normalized = rawVal.replaceAll(',', '.').trim();
    if (normalized.isEmpty) {
      setState(() {});
      return;
    }
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      setState(() {});
      return;
    }
    if (parsed < 0) {
      ctrl.text = '0';
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    } else if (parsed > row.maxScore) {
      ctrl.text = _formatNumber(row.maxScore);
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
      AppToast.showWarning(
        context,
        'Điểm mục ${row.clo} không được vượt quá ${_formatNumber(row.maxScore)}',
      );
    }
    setState(() {});
  }

  double _calculateStudentTotal(int studentId) {
    final itemCtrls = _controllers[studentId];
    if (itemCtrls == null) return 0.0;
    double sum = 0.0;
    for (final row in _rubricRows) {
      final raw =
          (itemCtrls[row.itemId]?.text ?? '').replaceAll(',', '.').trim();
      final val = double.tryParse(raw);
      if (val != null && val >= 0) {
        sum += val > row.maxScore ? row.maxScore : val;
      }
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  bool _isStudentFullyScored(int studentId) {
    if (_rubricRows.isEmpty) return false;
    final itemCtrls = _controllers[studentId];
    if (itemCtrls == null) return false;
    for (final row in _rubricRows) {
      final raw =
          (itemCtrls[row.itemId]?.text ?? '').replaceAll(',', '.').trim();
      final val = double.tryParse(raw);
      if (val == null || val < 0 || val > row.maxScore) {
        return false;
      }
    }
    return true;
  }

  void _randomizeScores() {
    if (_isSubmitted || _isGradingLocked || _rubricRows.isEmpty) return;
    final rng = Random();
    for (final st in _students) {
      final itemCtrls = _controllers[st.studentId];
      if (itemCtrls == null) continue;
      for (final row in _rubricRows) {
        final minRatio = 0.7;
        final randomRatio = minRatio + rng.nextDouble() * (1.0 - minRatio);
        final rawScore = row.maxScore * randomRatio;
        final rounded = (rawScore * 20).round() / 20.0;
        final clamped = rounded.clamp(0.0, row.maxScore);
        itemCtrls[row.itemId]?.text = _formatNumber(clamped);
      }
    }
    setState(() {});
    AppToast.showInfo(
      context,
      'Đã tạo điểm ngẫu nhiên hợp lệ cho tất cả sinh viên.',
    );
  }

  Future<void> _confirmAndSubmitScores() async {
    if (_isSubmitted || _isGradingLocked || _isSubmitting) return;
    if (_rubricRows.isEmpty || _students.isEmpty) return;

    final List<Map<String, dynamic>> payload = [];
    for (final st in _students) {
      final itemCtrls = _controllers[st.studentId];
      for (final row in _rubricRows) {
        final raw =
            (itemCtrls?[row.itemId]?.text ?? '').replaceAll(',', '.').trim();
        final val = double.tryParse(raw);
        if (val == null || val < 0 || val > row.maxScore) {
          final stIdx = _students.indexOf(st);
          if (stIdx >= 0) {
            setState(() => _selectedStudentIndex = stIdx);
          }
          AppToast.showError(
            context,
            'Vui lòng nhập điểm hợp lệ (0 - ${_formatNumber(row.maxScore)}) cho mục ${row.clo} của sinh viên ${st.fullName}!',
          );
          return;
        }
        payload.add({
          'studentId': st.studentId,
          'itemId': row.itemId,
          'score': double.parse(val.toStringAsFixed(2)),
          'comments': '',
        });
      }
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = AppColors.of(ctx);
        return AlertDialog(
          backgroundColor: colors.cardBg,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: Color(0xFF16A34A),
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Xác nhận chốt điểm',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sau khi chốt điểm, bạn sẽ không thể sửa lại. Bạn có chắc chắn muốn chốt điểm cho đề tài này không?',
                style: TextStyle(
                  fontSize: 13.5,
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.subCardBorder),
                ),
                child: Column(
                  children: _students.map((st) {
                    final total = _calculateStudentTotal(st.studentId);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_rounded,
                            size: 16,
                            color: Color(0xFF0072E8),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              st.fullName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${total.toStringAsFixed(2)} / 10',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Hủy',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text(
                'Chốt điểm',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    final result = await _service.submitThesisScores(
      thesisId: widget.thesis.thesisId,
      scores: payload,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      setState(() => _isSubmitted = true);
      AppToast.showSuccess(context, result.message);
      await _loadSummaryOnly();
    } else {
      AppToast.showError(context, result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.isDark ? colors.scaffoldBg : Colors.transparent,
      body: Stack(
        children: [
          if (!colors.isDark)
            Positioned.fill(
              child: Image.asset(
                'assets/images/bg_main.png',
                fit: BoxFit.cover,
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                _buildFloatingPillHeader(),
                const SizedBox(height: 12),
                _buildTabSwitcher(colors),
                const SizedBox(height: 10),
                Expanded(
                  child: _activeTab == 'my-rubric'
                      ? _buildMyRubricTab(colors)
                      : _buildSummaryTab(colors),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingPillHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0072E8), Color(0xFF0091FF), Color(0xFF00A2FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF007AFF).withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context, _isSubmitted),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chấm điểm • ${widget.thesis.thesisCode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.committee.committeeName} • Vai trò: ${widget.committee.myRoleLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (_activeTab == 'my-rubric' &&
                !_isSubmitted &&
                !_isGradingLocked &&
                _rubricRows.isNotEmpty)
              InkWell(
                onTap: _randomizeScores,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.casino_rounded, color: Colors.white, size: 15),
                      SizedBox(width: 4),
                      Text(
                        'Ngẫu nhiên',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSwitcher(AppColors colors) {
    final submittedCount = _summaryData?.submittedMembersCount ?? 0;
    final totalMembers =
        _summaryData?.totalMembers ?? widget.committee.totalMembersCount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildTabItem(
                colors: colors,
                isActive: _activeTab == 'my-rubric',
                icon: Icons.edit_note_rounded,
                label: 'PHIẾU CHẤM CỦA TÔI',
                onTap: () => setState(() => _activeTab = 'my-rubric'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildTabItem(
                colors: colors,
                isActive: _activeTab == 'summary',
                icon: Icons.analytics_rounded,
                label: 'TỔNG HỢP ($submittedCount/$totalMembers)',
                onTap: () {
                  setState(() => _activeTab = 'summary');
                  _loadSummaryOnly();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required AppColors colors,
    required bool isActive,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0072E8) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : colors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyRubricTab(AppColors colors) {
    if (_isLoadingRubric) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0072E8)),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadInitialData,
            color: const Color(0xFF0072E8),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
              children: [
                _buildThesisSummaryCard(colors),
                const SizedBox(height: 10),
                if (_isSubmitted) _buildSubmittedBanner(colors),
                if (!_isSubmitted && _isGradingLocked)
                  _buildLockedBanner(colors),
                if (_students.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildStudentSelectorChips(colors),
                ],
                const SizedBox(height: 12),
                if (_rubricRows.isEmpty)
                  _buildEmptyRubricState(colors)
                else
                  ..._rubricRows.map((row) => _buildRubricRowCard(colors, row)),
              ],
            ),
          ),
        ),
        if (_rubricRows.isNotEmpty && _students.isNotEmpty)
          _buildBottomScoreBar(colors),
      ],
    );
  }

  Widget _buildThesisSummaryCard(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0072E8).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.thesis.thesisCode,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0072E8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (widget.thesis.supervisorName.isNotEmpty)
                Expanded(
                  child: Text(
                    'GVHD: ${widget.thesis.supervisorName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.thesis.thesisTitle,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedBanner(AppColors colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bạn đã hoàn thành chốt điểm cho đề tài này. Dữ liệu đã được khóa để đảm bảo tính minh bạch.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF166534),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedBanner(AppColors colors) {
    final reason = !widget.committee.isOpen
        ? 'Hội đồng hiện đang đóng hoặc đã kết thúc.'
        : 'Đề tài này hiện đang đóng chấm điểm.';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, color: Color(0xFFD97706), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Phiên chấm điểm hiện đang đóng: $reason',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF92400E),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentSelectorChips(AppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHỌN SINH VIÊN CHẤM ĐIỂM (${_students.length} SV)',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: colors.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_students.length, (idx) {
              final st = _students[idx];
              final isSelected = idx == _selectedStudentIndex;
              final total = _calculateStudentTotal(st.studentId);
              final isComplete = _isStudentFullyScored(st.studentId);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedStudentIndex = idx),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0072E8)
                          : colors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0072E8)
                            : colors.cardBorder,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isComplete
                              ? Icons.check_circle_rounded
                              : Icons.person_rounded,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : (isComplete
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF0072E8)),
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  st.fullName,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? Colors.white
                                        : colors.textPrimary,
                                  ),
                                ),
                                if (st.isLeader)
                                  Text(
                                    ' *',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: isSelected
                                          ? Colors.amberAccent
                                          : const Color(0xFFEF4444),
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              '${st.studentCode} • Tổng: ${total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyRubricState(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 42,
            color: Color(0xFFD97706),
          ),
          const SizedBox(height: 10),
          Text(
            'Đề tài này chưa có dữ liệu đề cương chuẩn đầu ra (CLO) trong CSDL.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Vui lòng cập nhật mục tiêu & tiêu chí chấm điểm CLO cho đề tài trước khi chấm.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRubricRowCard(AppColors colors, RubricRowModel row) {
    final st = _currentStudent;
    if (st == null) return const SizedBox.shrink();
    final ctrl = _controllers[st.studentId]?[row.itemId];
    final isLocked = _isSubmitted || _isGradingLocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${row.stt}. ${row.clo}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  row.groupName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tối đa: ${_formatNumber(row.maxScore)}đ',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            row.content,
            style: TextStyle(
              fontSize: 13,
              color: colors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Điểm chấm cho ${st.fullName}:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              SizedBox(
                width: 115,
                child: TextField(
                  controller: ctrl,
                  readOnly: isLocked,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  onTap: () {
                    if (!isLocked) {
                      SystemChannels.textInput.invokeMethod('TextInput.show');
                    }
                  },
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: isLocked
                        ? colors.textSecondary
                        : const Color(0xFF0072E8),
                  ),
                  decoration: InputDecoration(
                    hintText: '0 - ${_formatNumber(row.maxScore)}',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary.withValues(alpha: 0.6),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: isLocked
                        ? (colors.isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF1F5F9))
                        : (colors.isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF8FAFC)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.subCardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.subCardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF0072E8),
                        width: 1.6,
                      ),
                    ),
                  ),
                  onChanged: (val) =>
                      _validateAndClampCell(st.studentId, row, val),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomScoreBar(AppColors colors) {
    final st = _currentStudent;
    final total = st != null ? _calculateStudentTotal(st.studentId) : 0.0;
    final isLocked = _isSubmitted || _isGradingLocked;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        border: Border(top: BorderSide(color: colors.cardBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  st != null ? 'Tổng điểm (${st.fullName})' : 'Tổng điểm',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: total.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0072E8),
                        ),
                      ),
                      TextSpan(
                        text: ' / 10.0',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: isLocked || _isSubmitting ? null : _confirmAndSubmitScores,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isSubmitted
                  ? const Color(0xFF16A34A)
                  : const Color(0xFF0072E8),
              disabledBackgroundColor: _isSubmitted
                  ? const Color(0xFF16A34A).withValues(alpha: 0.85)
                  : Colors.grey.shade400,
              disabledForegroundColor: Colors.white,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    _isSubmitted
                        ? Icons.verified_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
            label: Text(
              _isSubmitted
                  ? 'Đã chốt điểm'
                  : (_isSubmitting ? 'Đang lưu...' : 'Chốt điểm'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab(AppColors colors) {
    if (_isLoadingSummary) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0072E8)),
      );
    }

    final summary = _summaryData;
    if (summary == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 48,
                color: colors.textSecondary,
              ),
              const SizedBox(height: 10),
              Text(
                'Chưa có dữ liệu tổng hợp điểm hội đồng.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadSummaryOnly,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Tải lại'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSummaryOnly,
      color: const Color(0xFF0072E8),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Progress banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: (summary.allMembersSubmitted
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF0072E8))
                        .withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    summary.allMembersSubmitted
                        ? Icons.verified_rounded
                        : Icons.hourglass_top_rounded,
                    color: summary.allMembersSubmitted
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF0072E8),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tiến độ chấm điểm của Hội đồng',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${summary.submittedMembersCount} / ${summary.totalMembers} Giảng viên đã chốt điểm',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (summary.hasScoreWarning) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cảnh báo: Có sự chênh lệch điểm lớn (> 2.0 điểm) giữa các thành viên trong hội đồng!',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF991B1B),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          ...summary.students.map((st) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: st.isDiscrepant
                      ? const Color(0xFFFCA5A5)
                      : colors.cardBorder,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: Color(0xFF0072E8),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${st.fullName} (${st.studentCode})',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      _buildRankBadge(st.evaluationStatus),
                    ],
                  ),
                  const Divider(height: 18),
                  ...summary.members.map((m) {
                    final sc = st.memberScores[m.lecturerId];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              m.roleLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              m.fullName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            sc != null ? sc.toStringAsFixed(2) : 'Chưa chấm',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: sc != null
                                  ? const Color(0xFF0072E8)
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Điểm TB Hội đồng:',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        st.averageScore != null
                            ? '${st.averageScore!.toStringAsFixed(2)} / 10'
                            : '--',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRankBadge(String status) {
    Color bg = const Color(0xFFF1F5F9);
    Color fg = const Color(0xFF64748B);
    if (status == 'Xuất sắc' || status == 'Giỏi') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF15803D);
    } else if (status == 'Khá') {
      bg = const Color(0xFFDBEAFE);
      fg = const Color(0xFF1D4ED8);
    } else if (status == 'Trung bình') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFB45309);
    } else if (status == 'Không đạt') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
