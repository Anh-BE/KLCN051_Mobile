import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/model/user_model.dart';
import '../logic/scoring_service.dart';
import '../model/scoring_model.dart';
import 'lecturer_scoring_detail_screen.dart';

class LecturerScoringListScreen extends StatefulWidget {
  final UserModel user;

  const LecturerScoringListScreen({super.key, required this.user});

  @override
  State<LecturerScoringListScreen> createState() =>
      _LecturerScoringListScreenState();
}

class _LecturerScoringListScreenState extends State<LecturerScoringListScreen> {
  final ScoringService _service = ScoringService();
  final TextEditingController _searchController = TextEditingController();

  List<ScoringPeriodOption> _periods = [];
  int? _selectedPeriodId;

  List<DefenseCommitteeModel> _committees = [];
  bool _isLoadingCommittees = true;

  // Layer 2 state: Selected Committee
  DefenseCommitteeModel? _selectedCommittee;
  bool _isLoadingCommitteeDetail = false;
  bool _isUpdatingStatus = false;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    setState(() => _isLoadingCommittees = true);
    final periods = await _service.getPeriods();
    int? defaultPeriodId;
    if (periods.isNotEmpty) {
      final active = periods.where((p) => p.isCurrent).toList();
      defaultPeriodId =
          active.isNotEmpty ? active.first.periodId : periods.first.periodId;
    }

    final committees =
        await _service.getMyCommittees(periodId: defaultPeriodId);
    if (!mounted) return;
    setState(() {
      _periods = periods;
      _selectedPeriodId = defaultPeriodId;
      _committees = committees;
      _isLoadingCommittees = false;
    });
  }

  Future<void> _loadCommittees() async {
    setState(() => _isLoadingCommittees = true);
    final committees =
        await _service.getMyCommittees(periodId: _selectedPeriodId);
    if (!mounted) return;
    setState(() {
      _committees = committees;
      _isLoadingCommittees = false;
    });
  }

  Future<void> _openCommitteeTheses(DefenseCommitteeModel committee) async {
    setState(() {
      _selectedCommittee = committee;
      _isLoadingCommitteeDetail = true;
      _searchController.clear();
      _searchQuery = '';
    });

    final detail = await _service.getCommitteeDetail(committee.committeeId);
    if (!mounted) return;
    setState(() {
      if (detail != null) {
        _selectedCommittee = detail;
      }
      _isLoadingCommitteeDetail = false;
    });
  }

  Future<void> _refreshSelectedCommittee() async {
    final current = _selectedCommittee;
    if (current == null) return;
    setState(() => _isLoadingCommitteeDetail = true);
    final detail = await _service.getCommitteeDetail(current.committeeId);
    if (!mounted) return;
    setState(() {
      if (detail != null) {
        _selectedCommittee = detail;
      }
      _isLoadingCommitteeDetail = false;
    });
    _loadCommittees();
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    Color confirmColor = const Color(0xFF0072E8),
    IconData icon = Icons.help_outline_rounded,
  }) {
    return showDialog<bool>(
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
                  color: confirmColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: confirmColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 13.5,
              color: colors.textSecondary,
              height: 1.45,
            ),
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
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                confirmText,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleToggleCommitteeStatus(
    DefenseCommitteeModel committee,
    String newStatus, {
    bool enterAfterOpen = false,
  }) async {
    final isOpening = newStatus == 'DangDienRa';
    final isReopen = committee.isClosed && isOpening;

    final confirmed = await _showConfirmDialog(
      title: isReopen
          ? 'Mở lại hội đồng'
          : (isOpening ? 'Mở phiên hội đồng' : 'Đóng phiên hội đồng'),
      message: isReopen
          ? 'Xác nhận mở lại phiên làm việc của hội đồng "${committee.committeeName}" để tiếp tục chấm điểm?'
          : (isOpening
              ? 'Xác nhận mở phiên làm việc của hội đồng "${committee.committeeName}"? Các thành viên sẽ có thể truy cập chấm điểm.'
              : 'Xác nhận đóng hội đồng "${committee.committeeName}"? Sau khi đóng, các thành viên chỉ có thể xem lại điểm.'),
      confirmText: isReopen
          ? 'Mở lại'
          : (isOpening ? 'Mở hội đồng' : 'Đóng hội đồng'),
      confirmColor:
          isOpening ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
      icon: isOpening ? Icons.lock_open_rounded : Icons.lock_rounded,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdatingStatus = true);
    final res = await _service.updateCommitteeStatus(
      committeeId: committee.committeeId,
      status: newStatus,
    );
    if (!mounted) return;
    setState(() => _isUpdatingStatus = false);

    if (res.success) {
      AppToast.showSuccess(context, res.message);
    } else {
      AppToast.showError(context, res.message);
    }

    if (res.success) {
      final updated = committee.copyWith(status: newStatus);
      await _loadCommittees();
      if (_selectedCommittee?.committeeId == committee.committeeId) {
        await _refreshSelectedCommittee();
      } else if (enterAfterOpen) {
        await _openCommitteeTheses(updated);
      }
    }
  }

  Future<void> _handleToggleThesisGradingStatus(
    AssignedThesisModel thesis,
    String newStatus,
  ) async {
    final isOpening = newStatus == 'DangCham';
    final confirmed = await _showConfirmDialog(
      title: isOpening ? 'Mở chấm điểm đề tài' : 'Đóng chấm điểm đề tài',
      message: isOpening
          ? 'Bạn có chắc chắn muốn mở chấm điểm cho đề tài "${thesis.thesisTitle}" không?'
          : 'Bạn có chắc chắn muốn đóng phiên chấm điểm của đề tài "${thesis.thesisTitle}" không?',
      confirmText: isOpening ? 'Mở đề tài' : 'Đóng đề tài',
      confirmColor:
          isOpening ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
      icon: isOpening ? Icons.play_circle_fill_rounded : Icons.stop_circle_rounded,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdatingStatus = true);
    final res = await _service.updateScheduleGradingStatus(
      scheduleId: thesis.scheduleId,
      gradingStatus: newStatus,
    );
    if (!mounted) return;
    setState(() => _isUpdatingStatus = false);

    if (res.success) {
      AppToast.showSuccess(context, res.message);
    } else {
      AppToast.showError(context, res.message);
    }

    if (res.success) {
      await _refreshSelectedCommittee();
    }
  }

  Future<void> _handleEnterThesisScoring(AssignedThesisModel thesis) async {
    final committee = _selectedCommittee;
    if (committee == null) return;

    // 1. Nếu đề tài chưa mở chấm
    if (thesis.isGradingPending) {
      if (committee.isSecretary && committee.isOpen) {
        final openAndGrade = await _showConfirmDialog(
          title: 'Mở và chấm điểm đề tài',
          message:
              'Đề tài "${thesis.thesisTitle}" hiện chưa mở chấm. Với vai trò Thư ký, bạn có muốn mở đề tài này và vào chấm điểm ngay không?',
          confirmText: 'Mở & Chấm điểm',
          confirmColor: const Color(0xFF16A34A),
          icon: Icons.play_circle_fill_rounded,
        );
        if (openAndGrade != true || !mounted) return;

        setState(() => _isUpdatingStatus = true);
        final res = await _service.updateScheduleGradingStatus(
          scheduleId: thesis.scheduleId,
          gradingStatus: 'DangCham',
        );
        if (!mounted) return;
        setState(() => _isUpdatingStatus = false);

        if (!res.success) {
          AppToast.showError(context, res.message);
          return;
        }
        final openedThesis = thesis.copyWith(gradingStatus: 'DangCham');
        await _navigateToDetail(committee, openedThesis);
        return;
      } else {
        AppToast.showWarning(
          context,
          'Đề tài này chưa được Thư ký mở chấm điểm. Vui lòng chờ Thư ký mở đề tài!',
        );
        return;
      }
    }

    // 2. Hiện thông báo xác nhận trước khi vào màn hình CLO chấm điểm / xem điểm
    final isViewingOnly = !committee.isOpen || thesis.isGradingClosed;
    final confirmed = await _showConfirmDialog(
      title: isViewingOnly ? 'Xác nhận xem bảng điểm' : 'Xác nhận chấm điểm',
      message: isViewingOnly
          ? 'Bạn có chắc chắn muốn xem thông tin và bảng điểm của đề tài "${thesis.thesisTitle}" không?'
          : 'Bạn có chắc chắn muốn vào chấm điểm cho đề tài "${thesis.thesisTitle}" không?',
      confirmText: isViewingOnly ? 'Xem điểm' : 'Vào chấm điểm',
      confirmColor: const Color(0xFF0072E8),
      icon: isViewingOnly ? Icons.visibility_rounded : Icons.fact_check_rounded,
    );

    if (confirmed != true || !mounted) return;
    await _navigateToDetail(committee, thesis);
  }

  Future<void> _navigateToDetail(
    DefenseCommitteeModel committee,
    AssignedThesisModel thesis,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LecturerScoringDetailScreen(
          user: widget.user,
          committee: committee,
          thesis: thesis,
        ),
      ),
    );
    if (mounted) {
      await _refreshSelectedCommittee();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return PopScope(
      canPop: _selectedCommittee == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedCommittee != null) {
          setState(() {
            _selectedCommittee = null;
            _searchController.clear();
            _searchQuery = '';
          });
        }
      },
      child: Scaffold(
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
                  _buildFilterAndSearchBar(colors),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _selectedCommittee == null
                        ? _buildCommitteesLayer(colors)
                        : _buildThesesLayer(colors),
                  ),
                ],
              ),
            ),
            if (_isUpdatingStatus)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.2),
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0072E8)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingPillHeader() {
    final committee = _selectedCommittee;
    final title = committee == null
        ? 'Hội đồng chấm điểm'
        : committee.committeeName;
    final subtitle = committee == null
        ? 'Danh sách hội đồng bảo vệ được phân công'
        : '${committee.assignedTheses.length} đề tài • Vai trò: ${committee.myRoleLabel}';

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
              onTap: () {
                if (_selectedCommittee != null) {
                  setState(() {
                    _selectedCommittee = null;
                    _searchController.clear();
                    _searchQuery = '';
                  });
                } else {
                  Navigator.pop(context);
                }
              },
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
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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
            if (committee != null && committee.isSecretary)
              _buildHeaderSecretaryButton(committee),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSecretaryButton(DefenseCommitteeModel committee) {
    final isOpen = committee.isOpen;
    final label = isOpen
        ? 'Đóng HĐ'
        : (committee.isClosed ? 'Mở lại HĐ' : 'Mở HĐ');
    final targetStatus = isOpen ? 'DaKetThuc' : 'DangDienRa';

    return InkWell(
      onTap: () => _handleToggleCommitteeStatus(committee, targetStatus),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isOpen
              ? const Color(0xFFEF4444)
              : const Color(0xFF16A34A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOpen ? Icons.lock_rounded : Icons.lock_open_rounded,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterAndSearchBar(AppColors colors) {
    final isLayer1 = _selectedCommittee == null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (isLayer1 && _periods.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_note_rounded,
                    size: 18,
                    color: Color(0xFF0072E8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Đợt:',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedPeriodId,
                        isExpanded: true,
                        dropdownColor: colors.cardBg,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                        items: _periods.map((p) {
                          return DropdownMenuItem<int>(
                            value: p.periodId,
                            child: Text(
                              p.periodName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null && val != _selectedPeriodId) {
                            setState(() => _selectedPeriodId = val);
                            _loadCommittees();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.cardBorder),
            ),
            child: TextField(
              controller: _searchController,
              keyboardType: TextInputType.visiblePassword,
              autocorrect: false,
              enableSuggestions: false,
              onTap: () => SystemChannels.textInput.invokeMethod('TextInput.show'),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              style: TextStyle(fontSize: 13.5, color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: isLayer1
                    ? 'Tìm kiếm tên hội đồng, phòng, thành viên...'
                    : 'Tìm kiếm tên đề tài, mã đề tài, sinh viên...',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: colors.textSecondary,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: Color(0xFF0072E8),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // LAYER 1: DANH SÁCH HỘI ĐỒNG CHẤM ĐIỂM
  // ===========================================================================
  Widget _buildCommitteesLayer(AppColors colors) {
    if (_isLoadingCommittees) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0072E8)),
      );
    }

    final q = _searchQuery.toLowerCase();
    final filtered = _committees.where((c) {
      if (q.isEmpty) return true;
      final inName = c.committeeName.toLowerCase().contains(q);
      final inLoc = c.location.toLowerCase().contains(q);
      final inMembers =
          c.members.any((m) => m.fullName.toLowerCase().contains(q));
      return inName || inLoc || inMembers;
    }).toList();

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadCommittees,
        color: const Color(0xFF0072E8),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.groups_2_outlined,
                    size: 52,
                    color: colors.textSecondary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chưa có hội đồng chấm điểm',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bạn hiện chưa được phân công vào hội đồng bảo vệ nào đã công bố trong đợt này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCommittees,
      color: const Color(0xFF0072E8),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
        itemCount: filtered.length,
        itemBuilder: (ctx, idx) =>
            _buildCommitteeCard(colors, filtered[idx], idx + 1),
      ),
    );
  }

  Widget _buildCommitteeCard(
    AppColors colors,
    DefenseCommitteeModel c,
    int stt,
  ) {
    Color statusBg = const Color(0xFFDBEAFE);
    Color statusFg = const Color(0xFF1D4ED8);
    if (c.isOpen) {
      statusBg = const Color(0xFFDCFCE7);
      statusFg = const Color(0xFF15803D);
    } else if (c.isClosed) {
      statusBg = const Color(0xFFF1F5F9);
      statusFg = const Color(0xFF475569);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.isOpen
              ? const Color(0xFF16A34A).withValues(alpha: 0.45)
              : colors.cardBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: STT + Committee Name + Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF0072E8).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$stt',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0072E8),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.committeeName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF7C3AED).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Vai trò: ${c.myRoleLabel}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• ${c.totalThesesCount} đề tài',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  c.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Time & Room info
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.isDark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.subCardBorder),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: Color(0xFF0072E8),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.formattedDefenseTime,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.meeting_room_rounded,
                      size: 15,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      c.location.isNotEmpty ? c.location : 'Chưa xếp phòng',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (c.members.isNotEmpty) ...[
                  const Divider(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: c.members.map((m) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.cardBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Text(
                            '${m.roleLabel}: ${m.fullName}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Action buttons row matching Web logic
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: _buildCommitteeActionButtons(colors, c),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCommitteeActionButtons(
    AppColors colors,
    DefenseCommitteeModel c,
  ) {
    if (c.isOpen) {
      return [
        if (c.isSecretary) ...[
          OutlinedButton.icon(
            onPressed: () => _handleToggleCommitteeStatus(c, 'DaKetThuc'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
              side: const BorderSide(color: Color(0xFFFCA5A5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            ),
            icon: const Icon(Icons.lock_rounded, size: 16),
            label: const Text(
              'Đóng HĐ',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton.icon(
          onPressed: () => _openCommitteeTheses(c),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0072E8),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.fact_check_rounded, size: 17),
          label: const Text(
            'Vào chấm',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
      ];
    }

    if (c.isScheduled) {
      if (c.isSecretary) {
        return [
          ElevatedButton.icon(
            onPressed: () => _handleToggleCommitteeStatus(
              c,
              'DangDienRa',
              enterAfterOpen: true,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            icon: const Icon(Icons.lock_open_rounded, size: 17),
            label: const Text(
              'Mở hội đồng',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
        ];
      }
      return [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.hourglass_empty_rounded,
                size: 15,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Chờ Thư ký mở',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ];
    }

    // Closed / Finished
    return [
      if (c.isSecretary) ...[
        OutlinedButton.icon(
          onPressed: () => _handleToggleCommitteeStatus(c, 'DangDienRa'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFD97706),
            side: const BorderSide(color: Color(0xFFFCD34D)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text(
            'Mở lại',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
      ],
      ElevatedButton.icon(
        onPressed: () => _openCommitteeTheses(c),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF475569),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        ),
        icon: const Icon(Icons.visibility_rounded, size: 17),
        label: const Text(
          'Xem điểm',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
    ];
  }

  // ===========================================================================
  // LAYER 2: DANH SÁCH ĐỀ TÀI TRONG HỘI ĐỒNG
  // ===========================================================================
  Widget _buildThesesLayer(AppColors colors) {
    if (_isLoadingCommitteeDetail) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0072E8)),
      );
    }

    final committee = _selectedCommittee!;
    final q = _searchQuery.toLowerCase();
    final theses = committee.assignedTheses.where((t) {
      if (q.isEmpty) return true;
      final inTitle = t.thesisTitle.toLowerCase().contains(q);
      final inCode = t.thesisCode.toLowerCase().contains(q);
      final inSup = t.supervisorName.toLowerCase().contains(q);
      final inStu = t.students.any(
        (s) =>
            s.fullName.toLowerCase().contains(q) ||
            s.studentCode.toLowerCase().contains(q),
      );
      return inTitle || inCode || inSup || inStu;
    }).toList();

    if (theses.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshSelectedCommittee,
        color: const Color(0xFF0072E8),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_off_outlined,
                    size: 48,
                    color: colors.textSecondary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Không có đề tài nào trong hội đồng này',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshSelectedCommittee,
      color: const Color(0xFF0072E8),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
        itemCount: theses.length,
        itemBuilder: (ctx, idx) =>
            _buildThesisCard(colors, committee, theses[idx], idx + 1),
      ),
    );
  }

  Widget _buildThesisCard(
    AppColors colors,
    DefenseCommitteeModel committee,
    AssignedThesisModel t,
    int stt,
  ) {
    Color badgeBg = const Color(0xFFFEF3C7);
    Color badgeFg = const Color(0xFFB45309);
    if (t.isGradingOpen) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeFg = const Color(0xFF15803D);
    } else if (t.isGradingClosed) {
      badgeBg = const Color(0xFFF1F5F9);
      badgeFg = const Color(0xFF475569);
    }

    return InkWell(
      onTap: () => _handleEnterThesisScoring(t),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: t.isGradingOpen
                ? const Color(0xFF0072E8).withValues(alpha: 0.45)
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
            // Row 1: STT + ThesisCode + GradingStatus Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0072E8).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#$stt • ${t.thesisCode}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0072E8),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    t.gradingStatusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Thesis Title
            Text(
              t.thesisTitle,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                height: 1.35,
              ),
            ),

            if (t.supervisorName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.school_rounded,
                    size: 15,
                    color: Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'GVHD: ${t.supervisorName}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // Student list box
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.subCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nhóm SV báo cáo (${t.students.length} SV):',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...t.students.map((st) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.5),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 15,
                            color: Color(0xFF0072E8),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                                children: [
                                  TextSpan(text: st.fullName),
                                  if (st.isLeader)
                                    const TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  if (st.studentCode.isNotEmpty)
                                    TextSpan(
                                      text: ' (${st.studentCode})',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Action Buttons Row
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: _buildThesisActionButtons(colors, committee, t),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildThesisActionButtons(
    AppColors colors,
    DefenseCommitteeModel committee,
    AssignedThesisModel t,
  ) {
    if (!committee.isOpen) {
      return [
        ElevatedButton.icon(
          onPressed: () => _handleEnterThesisScoring(t),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF475569),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          ),
          icon: const Icon(Icons.visibility_rounded, size: 16),
          label: const Text(
            'Xem điểm',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
      ];
    }

    if (t.isGradingOpen) {
      return [
        if (committee.isSecretary) ...[
          OutlinedButton.icon(
            onPressed: () =>
                _handleToggleThesisGradingStatus(t, 'DaHoanThanh'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
              side: const BorderSide(color: Color(0xFFFCA5A5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: const Icon(Icons.stop_circle_outlined, size: 16),
            label: const Text(
              'Đóng',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton.icon(
          onPressed: () => _handleEnterThesisScoring(t),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0072E8),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          ),
          icon: const Icon(Icons.edit_note_rounded, size: 17),
          label: const Text(
            'Chấm điểm',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
      ];
    }

    if (t.isGradingPending) {
      if (committee.isSecretary) {
        return [
          ElevatedButton.icon(
            onPressed: () => _handleToggleThesisGradingStatus(t, 'DangCham'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            ),
            icon: const Icon(Icons.play_circle_fill_rounded, size: 16),
            label: const Text(
              'Mở đề tài',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
          ),
        ];
      }
      return [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: colors.isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            'Chờ Thư ký mở',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        ),
      ];
    }

    // DaHoanThanh / Closed
    return [
      if (committee.isSecretary) ...[
        OutlinedButton.icon(
          onPressed: () => _handleToggleThesisGradingStatus(t, 'DangCham'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFD97706),
            side: const BorderSide(color: Color(0xFFFCD34D)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 15),
          label: const Text(
            'Mở lại',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
      ],
      ElevatedButton.icon(
        onPressed: () => _handleEnterThesisScoring(t),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF475569),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        ),
        icon: const Icon(Icons.visibility_rounded, size: 16),
        label: const Text(
          'Xem điểm',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
        ),
      ),
    ];
  }
}
