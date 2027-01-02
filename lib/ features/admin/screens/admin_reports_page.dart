import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/ network/api_client.dart';
import '../../../ core/ network/api_configuration.dart';
import '../../../shared/models/admin_report_summary.dart';
import '../../../shared/services/admin_report_api_service.dart';
import '../widgets/admin_shell.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  static const _lastSevenDays = 'Last 7 days';
  static const _previousMonth = 'Previous month';
  static const _customDates = 'Custom dates';

  late final AdminReportApiService? _reports;
  late DateTimeRange _period;
  String _selectedPeriod = _previousMonth;
  AdminReportSummary? _summary;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _reports = AdminReportApiService.fromConfiguration();
    _period = _previousMonthRange(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReport());
  }

  @override
  void dispose() {
    _reports?.close();
    super.dispose();
  }

  Future<void> _loadReport() async {
    final reports = _reports;
    if (reports == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = ApiConfiguration.configurationError;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final summary = await reports.fetchSummary(
        from: _period.start,
        to: _period.end,
      );
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _summary = null;
        _errorMessage =
            error is ApiException ? error.message : error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _selectPeriod(String period) async {
    final today = _dateOnly(DateTime.now());
    DateTimeRange? range;

    if (period == _lastSevenDays) {
      range = DateTimeRange(
        start: today.subtract(const Duration(days: 6)),
        end: today,
      );
    } else if (period == _previousMonth) {
      range = _previousMonthRange(today);
    } else {
      range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: today,
        initialDateRange: DateTimeRange(
          start: _period.start,
          end: _period.end.isAfter(today) ? today : _period.end,
        ),
      );
      if (range == null) return;
      range = DateTimeRange(
        start: _dateOnly(range.start),
        end: _dateOnly(range.end),
      );
    }

    setState(() {
      _selectedPeriod = period;
      _period = range!;
      _summary = null;
    });
    await _loadReport();
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      selectedIndex: 2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth < 700 ? 18.0 : 30.0;
          final contentWidth = (constraints.maxWidth - horizontalPadding * 2)
              .clamp(0.0, 1180.0)
              .toDouble();
          final cardWidth =
              contentWidth < 780 ? contentWidth : (contentWidth - 20) / 2;

          return SingleChildScrollView(
            padding: EdgeInsets.all(horizontalPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'Manager Reports',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        AppText(
                          'A visual overview of borrowing activity.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _PeriodOverview(
                      selectedPeriod: _selectedPeriod,
                      period: _period,
                      onSelect: _selectPeriod,
                    ),
                    const SizedBox(height: 20),
                    _buildReportContent(cardWidth),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportContent(double cardWidth) {
    if (_isLoading) {
      return const _ReportMessage(
        icon: Icons.hourglass_top,
        message: 'Loading report data…',
        showProgress: true,
      );
    }

    if (_errorMessage != null) {
      return _ReportMessage(
        icon: Icons.cloud_off_outlined,
        message: _errorMessage!,
        actionLabel: 'Retry',
        onAction: _loadReport,
      );
    }

    final summary = _summary;
    if (summary == null) {
      return const _ReportMessage(
        icon: Icons.inbox_outlined,
        message: 'No report data is available for this period.',
      );
    }

    return Column(
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(
              width: cardWidth,
              child: _ReportCard(
                title: 'Books borrowed',
                description: 'Number of books checked out in this period.',
                total: summary.borrowedBooksCount,
                unit: 'books',
                icon: Icons.menu_book_outlined,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _ReportCard(
                title: 'Borrow orders',
                description: 'Number of borrowing requests in this period.',
                total: summary.ordersCount,
                unit: 'orders',
                icon: Icons.receipt_long_outlined,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        if (summary.borrowedBooksCount == 0 && summary.ordersCount == 0) ...[
          const SizedBox(height: 16),
          const _ReportMessage(
            icon: Icons.info_outline,
            message: 'No borrowing activity was recorded in this period.',
          ),
        ],
      ],
    );
  }
}

class _PeriodOverview extends StatelessWidget {
  const _PeriodOverview({
    required this.selectedPeriod,
    required this.period,
    required this.onSelect,
  });

  final String selectedPeriod;
  final DateTimeRange period;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DCD5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.date_range_outlined, color: AppColors.secondary),
              SizedBox(width: 9),
              Expanded(
                child: AppText(
                  'Reporting period',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PeriodPill(
                label: _AdminReportsPageState._lastSevenDays,
                selected:
                    selectedPeriod == _AdminReportsPageState._lastSevenDays,
                onTap: () => onSelect(_AdminReportsPageState._lastSevenDays),
              ),
              _PeriodPill(
                label: _AdminReportsPageState._previousMonth,
                selected:
                    selectedPeriod == _AdminReportsPageState._previousMonth,
                onTap: () => onSelect(_AdminReportsPageState._previousMonth),
              ),
              _PeriodPill(
                label: _AdminReportsPageState._customDates,
                selected: selectedPeriod == _AdminReportsPageState._customDates,
                onTap: () => onSelect(_AdminReportsPageState._customDates),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_month_outlined,
                    size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                AppText(
                  '${_formatDate(period.start)}  –  ${_formatDate(period.end)}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE8DCD5),
            ),
          ),
          child: AppText(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.description,
    required this.total,
    required this.unit,
    required this.icon,
    required this.color,
  });

  final String title;
  final String description;
  final int total;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DCD5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    AppText(
                      description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$total',
                    style: TextStyle(
                      color: color,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppText(
                    unit,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              AppText(
                'Weekly trend',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              AppText(
                'Waiting for API data',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 142,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8DCD5)),
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AppText(
                  'Weekly breakdown will appear when the report API provides it.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportMessage extends StatelessWidget {
  const _ReportMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showProgress = false,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DCD5)),
      ),
      child: Column(
        children: [
          if (showProgress) ...[
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 14),
          ] else ...[
            Icon(icon, color: AppColors.textSecondary, size: 28),
            const SizedBox(height: 10),
          ],
          AppText(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: AppText(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

DateTimeRange _previousMonthRange(DateTime date) {
  final start = DateTime(date.year, date.month - 1);
  final end = DateTime(date.year, date.month, 0);
  return DateTimeRange(start: start, end: end);
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final day = date.day.toString().padLeft(2, '0');
  return '$day ${months[date.month - 1]} ${date.year}';
}
